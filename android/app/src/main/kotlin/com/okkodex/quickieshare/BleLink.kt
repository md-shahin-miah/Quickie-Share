package com.okkodex.quickieshare

import android.annotation.SuppressLint
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCallback
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothGattDescriptor
import android.bluetooth.BluetoothGattServer
import android.bluetooth.BluetoothGattServerCallback
import android.bluetooth.BluetoothGattService
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.bluetooth.le.AdvertiseCallback
import android.bluetooth.le.AdvertiseData
import android.bluetooth.le.AdvertiseSettings
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanFilter
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelUuid
import java.util.UUID

/**
 * Bluetooth Low Energy is used only to find phones and agree a link, never to
 * move file data (plan: "Discovery and handshake only, never bulk data").
 *
 *  - A receiving phone advertises a small Quickie record: device id, name,
 *    colour and TCP port.
 *  - A sending phone scans for those records, so a phone that is not on the
 *    same Wi-Fi still appears on the radar as "Direct link".
 *  - To connect, the sender writes a request over GATT; the receiver starts its
 *    local-only hotspot and answers with the hotspot name and password. The
 *    file transfer then runs over Wi-Fi with full end-to-end encryption.
 *
 * On Android 12+ scanning needs only BLUETOOTH_SCAN (declared
 * neverForLocation). Older Android lets apps scan only with location access
 * and the phone's Location switched on, as other sharing apps ask for there;
 * without them a sender still finds phones on the same Wi-Fi or by QR code.
 */
@SuppressLint("MissingPermission")
class BleLink(
    private val ctx: Context,
    private val onPeer: (address: String, data: ByteArray, rssi: Int) -> Unit,
    private val onLinkRequested: (address: String) -> Unit,
) {
    companion object {
        val SERVICE: UUID = UUID.fromString("7a1f0b6e-2c4d-4e8a-9b3f-51c0d1e2a001")
        val REQUEST: UUID = UUID.fromString("7a1f0b6e-2c4d-4e8a-9b3f-51c0d1e2a002")
        val RESPONSE: UUID = UUID.fromString("7a1f0b6e-2c4d-4e8a-9b3f-51c0d1e2a003")
        val CCCD: UUID = UUID.fromString("00002902-0000-1000-8000-00805f9b34fb")

        /** Bluetooth SIG "testing" company id. Replace with an assigned id before launch. */
        const val MANUFACTURER_ID = 0xFFFF
    }

    private val manager = ctx.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager?
    private val adapter: BluetoothAdapter? get() = manager?.adapter
    private val main = Handler(Looper.getMainLooper())

    private var advertiseCallback: AdvertiseCallback? = null
    private var gattServer: BluetoothGattServer? = null
    private var scanCallback: ScanCallback? = null
    private val lastSeen = HashMap<String, Long>()
    private val subscribers = HashSet<String>()

    val supported: Boolean
        get() = adapter != null && ctx.packageManager.hasSystemFeature("android.hardware.bluetooth_le")

    val enabled: Boolean get() = adapter?.isEnabled == true

    val canScan: Boolean
        get() = Build.VERSION.SDK_INT >= 31 || (LocationGate.permitted(ctx) && LocationGate.isOn(ctx))

    // -------------------------------------------------------------------------
    // Receiving side

    fun startAdvertising(payload: ByteArray): Boolean {
        val advertiser = adapter?.bluetoothLeAdvertiser ?: return false
        stopAdvertising()
        openGattServer()
        val settings = AdvertiseSettings.Builder()
            .setAdvertiseMode(AdvertiseSettings.ADVERTISE_MODE_LOW_LATENCY)
            .setTxPowerLevel(AdvertiseSettings.ADVERTISE_TX_POWER_MEDIUM)
            .setConnectable(true)
            .build()
        val data = AdvertiseData.Builder()
            .addServiceUuid(ParcelUuid(SERVICE))
            .setIncludeDeviceName(false)
            .build()
        val response = AdvertiseData.Builder()
            .addManufacturerData(MANUFACTURER_ID, payload.copyOf(minOf(payload.size, 27)))
            .setIncludeDeviceName(false)
            .build()
        val cb = object : AdvertiseCallback() {}
        advertiseCallback = cb
        advertiser.startAdvertising(settings, data, response, cb)
        return true
    }

    fun stopAdvertising() {
        advertiseCallback?.let {
            try {
                adapter?.bluetoothLeAdvertiser?.stopAdvertising(it)
            } catch (_: Exception) {
            }
        }
        advertiseCallback = null
        gattServer?.close()
        gattServer = null
        subscribers.clear()
    }

    private fun openGattServer() {
        if (gattServer != null) return
        val server = manager?.openGattServer(ctx, object : BluetoothGattServerCallback() {
            override fun onConnectionStateChange(device: BluetoothDevice, status: Int, newState: Int) {
                if (newState == BluetoothProfile.STATE_DISCONNECTED) subscribers.remove(device.address)
            }

            override fun onCharacteristicWriteRequest(
                device: BluetoothDevice,
                requestId: Int,
                characteristic: BluetoothGattCharacteristic,
                preparedWrite: Boolean,
                responseNeeded: Boolean,
                offset: Int,
                value: ByteArray?,
            ) {
                if (responseNeeded) {
                    gattServer?.sendResponse(device, requestId, BluetoothGatt.GATT_SUCCESS, 0, null)
                }
                if (characteristic.uuid == REQUEST) main.post { onLinkRequested(device.address) }
            }

            override fun onDescriptorWriteRequest(
                device: BluetoothDevice,
                requestId: Int,
                descriptor: BluetoothGattDescriptor,
                preparedWrite: Boolean,
                responseNeeded: Boolean,
                offset: Int,
                value: ByteArray?,
            ) {
                if (descriptor.uuid == CCCD) subscribers.add(device.address)
                if (responseNeeded) {
                    gattServer?.sendResponse(device, requestId, BluetoothGatt.GATT_SUCCESS, 0, null)
                }
            }
        }) ?: return
        val service = BluetoothGattService(SERVICE, BluetoothGattService.SERVICE_TYPE_PRIMARY)
        service.addCharacteristic(
            BluetoothGattCharacteristic(
                REQUEST,
                BluetoothGattCharacteristic.PROPERTY_WRITE,
                BluetoothGattCharacteristic.PERMISSION_WRITE,
            ),
        )
        val response = BluetoothGattCharacteristic(
            RESPONSE,
            BluetoothGattCharacteristic.PROPERTY_NOTIFY or BluetoothGattCharacteristic.PROPERTY_READ,
            BluetoothGattCharacteristic.PERMISSION_READ,
        )
        response.addDescriptor(
            BluetoothGattDescriptor(
                CCCD,
                BluetoothGattDescriptor.PERMISSION_READ or BluetoothGattDescriptor.PERMISSION_WRITE,
            ),
        )
        service.addCharacteristic(response)
        server.addService(service)
        gattServer = server
    }

    /** Sends the link details to the phone that asked for them. */
    fun respondLink(address: String, payload: ByteArray) {
        val server = gattServer ?: return
        val device = adapter?.getRemoteDevice(address) ?: return
        val ch = server.getService(SERVICE)?.getCharacteristic(RESPONSE) ?: return
        if (Build.VERSION.SDK_INT >= 33) {
            server.notifyCharacteristicChanged(device, ch, false, payload)
        } else {
            @Suppress("DEPRECATION")
            ch.value = payload
            @Suppress("DEPRECATION")
            server.notifyCharacteristicChanged(device, ch, false)
        }
    }

    // -------------------------------------------------------------------------
    // Sending side

    fun startScan(): Boolean {
        if (!canScan) return false
        val scanner = adapter?.bluetoothLeScanner ?: return false
        stopScan()
        val cb = object : ScanCallback() {
            override fun onScanResult(callbackType: Int, result: ScanResult) {
                val data = result.scanRecord?.getManufacturerSpecificData(MANUFACTURER_ID) ?: return
                val addr = result.device.address
                val now = System.currentTimeMillis()
                if (now - (lastSeen[addr] ?: 0L) < 1000) return
                lastSeen[addr] = now
                onPeer(addr, data, result.rssi)
            }
        }
        scanCallback = cb
        scanner.startScan(
            listOf(ScanFilter.Builder().setServiceUuid(ParcelUuid(SERVICE)).build()),
            ScanSettings.Builder().setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY).build(),
            cb,
        )
        return true
    }

    fun stopScan() {
        scanCallback?.let {
            try {
                adapter?.bluetoothLeScanner?.stopScan(it)
            } catch (_: Exception) {
            }
        }
        scanCallback = null
    }

    /**
     * Connects to [address], asks for a link and calls [done] with the answer
     * (or null on failure or after 25 seconds).
     */
    fun requestLink(address: String, done: (ByteArray?) -> Unit) {
        val device = adapter?.getRemoteDevice(address)
        if (device == null) {
            done(null)
            return
        }
        var finished = false
        var gattRef: BluetoothGatt? = null
        fun finish(result: ByteArray?) {
            if (finished) return
            finished = true
            main.post {
                try {
                    gattRef?.disconnect()
                    gattRef?.close()
                } catch (_: Exception) {
                }
                done(result)
            }
        }
        main.postDelayed({ finish(null) }, 25_000)

        val callback = object : BluetoothGattCallback() {
            override fun onConnectionStateChange(gatt: BluetoothGatt, status: Int, newState: Int) {
                when (newState) {
                    BluetoothProfile.STATE_CONNECTED -> gatt.requestMtu(247)
                    BluetoothProfile.STATE_DISCONNECTED -> finish(null)
                }
            }

            override fun onMtuChanged(gatt: BluetoothGatt, mtu: Int, status: Int) {
                gatt.discoverServices()
            }

            override fun onServicesDiscovered(gatt: BluetoothGatt, status: Int) {
                val service = gatt.getService(SERVICE) ?: return finish(null)
                val response = service.getCharacteristic(RESPONSE) ?: return finish(null)
                gatt.setCharacteristicNotification(response, true)
                val cccd = response.getDescriptor(CCCD) ?: return finish(null)
                val enable = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
                if (Build.VERSION.SDK_INT >= 33) {
                    gatt.writeDescriptor(cccd, enable)
                } else {
                    @Suppress("DEPRECATION")
                    cccd.value = enable
                    @Suppress("DEPRECATION")
                    gatt.writeDescriptor(cccd)
                }
            }

            override fun onDescriptorWrite(gatt: BluetoothGatt, descriptor: BluetoothGattDescriptor, status: Int) {
                val request = gatt.getService(SERVICE)?.getCharacteristic(REQUEST) ?: return finish(null)
                val body = "LINK".toByteArray()
                if (Build.VERSION.SDK_INT >= 33) {
                    gatt.writeCharacteristic(request, body, BluetoothGattCharacteristic.WRITE_TYPE_DEFAULT)
                } else {
                    @Suppress("DEPRECATION")
                    request.value = body
                    @Suppress("DEPRECATION")
                    gatt.writeCharacteristic(request)
                }
            }

            override fun onCharacteristicChanged(
                gatt: BluetoothGatt,
                characteristic: BluetoothGattCharacteristic,
                value: ByteArray,
            ) {
                if (characteristic.uuid == RESPONSE) finish(value)
            }

            @Deprecated("Deprecated in Java")
            override fun onCharacteristicChanged(gatt: BluetoothGatt, characteristic: BluetoothGattCharacteristic) {
                @Suppress("DEPRECATION")
                if (characteristic.uuid == RESPONSE) finish(characteristic.value)
            }
        }
        gattRef = device.connectGatt(ctx, false, callback, BluetoothDevice.TRANSPORT_LE)
    }

    fun dispose() {
        stopScan()
        stopAdvertising()
    }
}

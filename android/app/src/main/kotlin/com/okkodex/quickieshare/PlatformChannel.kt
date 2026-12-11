package com.okkodex.quickieshare

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Parcelable
import android.media.MediaScannerConnection
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.wifi.SoftApConfiguration
import android.net.wifi.WifiManager
import android.net.wifi.WifiNetworkSpecifier
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.os.StatFs
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The Android pieces Dart cannot reach: local-only hotspot, joining a
 * hotspot, the multicast lock discovery needs, media scanning, free space and
 * the transfer foreground service.
 *
 * No location APIs are used. On Android 13+ the hotspot needs only
 * NEARBY_WIFI_DEVICES (declared neverForLocation).
 */
class PlatformChannel(private val activity: Activity, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, "quickie/platform")
    private val ctx: Context = activity.applicationContext
    private val wifi = ctx.getSystemService(Context.WIFI_SERVICE) as WifiManager
    private val cm = ctx.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
    private val main = Handler(Looper.getMainLooper())

    private val ble = BleLink(
        ctx,
        onPeer = { address, data, rssi ->
            main.post { channel.invokeMethod("onBlePeer", mapOf("address" to address, "data" to data, "rssi" to rssi)) }
        },
        onLinkRequested = { address -> channel.invokeMethod("onLinkRequested", mapOf("address" to address)) },
    )
    private val pendingShared = ArrayList<Map<String, Any?>>()
    private var pendingSharedText: String? = null
    private val fastLink = FastLink(activity.applicationContext)
    private var pickResult: MethodChannel.Result? = null

    companion object {
        private const val PICK_FILES = 7301
        private const val PICK_FOLDER = 7302

        /** The transfer core's message limit (TransferOffer.maxText). */
        private const val MAX_SHARED_TEXT = 50000
    }

    private var multicastLock: WifiManager.MulticastLock? = null
    private var hotspot: WifiManager.LocalOnlyHotspotReservation? = null
    private var joinCallback: ConnectivityManager.NetworkCallback? = null

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        ble.dispose()
        setMulticast(false)
        stopHotspot()
        leaveWifi()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "sdkInt" -> result.success(Build.VERSION.SDK_INT)
                "deviceModel" -> result.success(deviceModel())
                "multicastLock" -> {
                    setMulticast(call.argument<Boolean>("on") == true)
                    result.success(null)
                }
                "startHotspot" -> {
                    // High-speed mode: Wi-Fi Direct on 5 GHz first, the
                    // ordinary local-only hotspot if that is not possible.
                    if (call.argument<Boolean>("fast") == true && fastLink.supported()) {
                        fastLink.start { info ->
                            if (info != null) result.success(info) else startHotspot(result)
                        }
                    } else {
                        startHotspot(result)
                    }
                }
                "fastLinkSupported" -> result.success(fastLink.supported())
                // Settings → Sound when done: the phone's own notification
                // sound, so it follows the user's volume and Do Not Disturb.
                "playDone" -> {
                    try {
                        val uri = android.media.RingtoneManager.getDefaultUri(android.media.RingtoneManager.TYPE_NOTIFICATION)
                        android.media.RingtoneManager.getRingtone(ctx, uri)?.play()
                    } catch (_: Exception) {
                    }
                    result.success(null)
                }
                "stopHotspot" -> {
                    stopHotspot()
                    result.success(null)
                }
                "joinWifi" -> joinWifi(
                    call.argument<String>("ssid") ?: "",
                    call.argument<String>("passphrase") ?: "",
                    call.argument<String>("security"),
                    result,
                )
                "leaveWifi" -> {
                    leaveWifi()
                    result.success(null)
                }
                "wifiState" -> result.success(
                    mapOf("enabled" to wifi.isWifiEnabled, "connected" to isOnWifi()),
                )
                "openWifiSettings" -> {
                    val intent = if (Build.VERSION.SDK_INT >= 29) {
                        Intent(Settings.Panel.ACTION_WIFI)
                    } else {
                        Intent(Settings.ACTION_WIFI_SETTINGS)
                    }
                    activity.startActivity(intent)
                    result.success(null)
                }
                "scanFile" -> {
                    val path = call.argument<String>("path")
                    if (path != null) MediaScannerConnection.scanFile(ctx, arrayOf(path), null, null)
                    result.success(null)
                }
                "freeSpace" -> {
                    val path = call.argument<String>("path") ?: ctx.filesDir.absolutePath
                    result.success(StatFs(path).availableBytes)
                }
                // Where received files may go, without All files access:
                // public Download or Documents, or Quickie's own folder on an
                // SD card (removed with the app).
                "saveDirs" -> {
                    @Suppress("DEPRECATION")
                    val downloads = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
                    @Suppress("DEPRECATION")
                    val documents = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOCUMENTS)
                    val sd = ctx.getExternalFilesDirs(null).drop(1).firstOrNull { dir ->
                        dir != null && Environment.getExternalStorageState(dir) == Environment.MEDIA_MOUNTED &&
                            Environment.isExternalStorageRemovable(dir)
                    }
                    result.success(
                        mapOf(
                            "download" to "${downloads.absolutePath}/Quickie",
                            "documents" to "${documents.absolutePath}/Quickie",
                            "sdcard" to sd?.let { "${it.absolutePath}/Quickie" },
                        ),
                    )
                }
                "publicSaveDir" -> {
                    @Suppress("DEPRECATION")
                    val downloads = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
                    result.success("${downloads.absolutePath}/Quickie")
                }
                "startTransferService" -> {
                    TransferService.start(
                        ctx,
                        call.argument<String>("title") ?: "Quickie",
                        call.argument<String>("text") ?: "Transferring files",
                    )
                    result.success(null)
                }
                "stopTransferService" -> {
                    TransferService.stop(ctx)
                    result.success(null)
                }
                // Documents and the share sheet
                "pickDocuments" -> pick(PICK_FILES, result, call.argument<List<String>>("mimes"))
                "pickFolder" -> pick(PICK_FOLDER, result)
                "openFd" -> result.success(Documents.openFd(ctx, Uri.parse(call.argument<String>("uri"))))
                "closeFd" -> {
                    Documents.closeFd(call.argument<Int>("fd") ?: -1)
                    result.success(null)
                }
                // Quickie's own APK, to send to a phone that does not have it.
                // A split install (base plus parts) cannot be passed on.
                "ownApk" -> {
                    val ai = ctx.applicationInfo
                    val splits = ai.splitSourceDirs?.size ?: 0
                    result.success(
                        mapOf(
                            "path" to ai.sourceDir,
                            "size" to java.io.File(ai.sourceDir).length(),
                            "splits" to splits,
                        ),
                    )
                }
                "takeSharedText" -> {
                    result.success(pendingSharedText)
                    pendingSharedText = null
                }
                "takeSharedFiles" -> {
                    result.success(ArrayList(pendingShared))
                    pendingShared.clear()
                }
                // Phone Clone
                "mediaStats" -> Thread {
                    val stats = Migration.mediaStats(ctx)
                    main.post { result.success(stats) }
                }.start()
                "contactCount" -> result.success(Migration.contactCount(ctx))
                "mediaFiles" -> {
                    val kind = call.argument<String>("kind") ?: "images"
                    Thread {
                        val files = Migration.mediaFiles(ctx, kind)
                        main.post { result.success(files) }
                    }.start()
                }
                "exportContacts" -> Thread {
                    try {
                        val r = Migration.exportContacts(ctx, call.argument<List<String>>("keys"))
                        main.post { result.success(r) }
                    } catch (e: Exception) {
                        main.post { result.error("contacts", e.message, null) }
                    }
                }.start()
                "installedApps" -> result.success(Migration.installedApps(ctx))
                // Send screen: Apps and Contacts tabs
                "appPackages" -> Thread {
                    val apps = try { Migration.appPackages(ctx) } catch (_: Exception) { emptyList() }
                    main.post { result.success(apps) }
                }.start()
                "appIcon" -> {
                    val pkg = call.argument<String>("package") ?: ""
                    val px = call.argument<Int>("px") ?: 96
                    Thread {
                        val png = Migration.appIcon(ctx, pkg, px)
                        main.post { result.success(png) }
                    }.start()
                }
                "contactList" -> Thread {
                    try {
                        val list = Migration.contactList(ctx)
                        main.post { result.success(list) }
                    } catch (e: SecurityException) {
                        main.post { result.error("contacts", e.message, null) }
                    }
                }.start()
                "isInstalled" -> result.success(Migration.isInstalled(ctx, call.argument<String>("package") ?: ""))
                "openPlayStore" -> {
                    Migration.openPlayStore(ctx, call.argument<String>("package") ?: "")
                    result.success(null)
                }
                "openUrl" -> {
                    // Web links only (the privacy policy, links in received
                    // messages): never intent:, file: or other schemes.
                    val url = call.argument<String>("url") ?: ""
                    val scheme = Uri.parse(url).scheme?.lowercase()
                    if (scheme != "https" && scheme != "http") {
                        result.success(false)
                    } else {
                        try {
                            activity.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
                            result.success(true)
                        } catch (_: ActivityNotFoundException) {
                            result.success(false)
                        }
                    }
                }
                // Bluetooth discovery
                "bleState" -> result.success(
                    mapOf("supported" to ble.supported, "enabled" to ble.enabled, "canScan" to ble.canScan),
                )
                "bleStartAdvertising" -> result.success(ble.startAdvertising(call.argument<ByteArray>("payload") ?: ByteArray(0)))
                "bleStopAdvertising" -> {
                    ble.stopAdvertising()
                    result.success(null)
                }
                "bleStartScan" -> result.success(ble.startScan())
                "bleStopScan" -> {
                    ble.stopScan()
                    result.success(null)
                }
                "bleRespondLink" -> {
                    ble.respondLink(
                        call.argument<String>("address") ?: "",
                        call.argument<ByteArray>("payload") ?: ByteArray(0),
                    )
                    result.success(null)
                }
                "bleRequestLink" -> ble.requestLink(call.argument<String>("address") ?: "") { bytes ->
                    result.success(bytes)
                }
                "openBluetoothSettings" -> {
                    activity.startActivity(Intent(Settings.ACTION_BLUETOOTH_SETTINGS))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (e: SecurityException) {
            result.error("permission", e.message ?: "Permission needed", null)
        } catch (e: Exception) {
            result.error("error", e.message ?: e.toString(), null)
        }
    }

    // -------------------------------------------------------------------------
    // Share sheet and document picker

    /** Files shared to Quickie from another app (ACTION_SEND / SEND_MULTIPLE). */
    fun handleIntent(intent: Intent?) {
        if (intent == null) return
        val uris = ArrayList<Uri>()
        when (intent.action) {
            Intent.ACTION_SEND -> {
                @Suppress("DEPRECATION")
                (intent.getParcelableExtra<Parcelable>(Intent.EXTRA_STREAM) as? Uri)?.let { uris.add(it) }
            }
            Intent.ACTION_SEND_MULTIPLE -> {
                @Suppress("DEPRECATION")
                intent.getParcelableArrayListExtra<Parcelable>(Intent.EXTRA_STREAM)
                    ?.mapNotNull { it as? Uri }
                    ?.let { uris.addAll(it) }
            }
            else -> return
        }
        if (uris.isEmpty()) {
            // A link or note shared from a browser or chat: send it as text.
            val text = intent.getStringExtra(Intent.EXTRA_TEXT)?.takeIf { it.isNotBlank() } ?: return
            pendingSharedText = text.take(MAX_SHARED_TEXT)
            main.post { channel.invokeMethod("onShared", null) }
            intent.action = Intent.ACTION_MAIN
            return
        }
        val described = Documents.describe(ctx, uris)
        pendingShared.addAll(described)
        main.post { channel.invokeMethod("onShared", null) }
        // Consume the intent so a rotation does not deliver it again.
        intent.action = Intent.ACTION_MAIN
    }

    /** Opens the system picker; [mimes] narrows it to those types (Documents, eBooks, Archives...). */
    private fun pick(code: Int, result: MethodChannel.Result, mimes: List<String>? = null) {
        pickResult?.success(emptyList<Any>())
        pickResult = result
        val intent = if (code == PICK_FILES) {
            Intent(Intent.ACTION_OPEN_DOCUMENT)
                .addCategory(Intent.CATEGORY_OPENABLE)
                .setType("*/*")
                .putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
                .apply { if (!mimes.isNullOrEmpty()) putExtra(Intent.EXTRA_MIME_TYPES, mimes.toTypedArray()) }
        } else {
            Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
        }
        @Suppress("DEPRECATION")
        activity.startActivityForResult(intent, code)
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != PICK_FILES && requestCode != PICK_FOLDER) return
        val result = pickResult ?: return
        pickResult = null
        if (resultCode != Activity.RESULT_OK || data == null) {
            result.success(emptyList<Any>())
            return
        }
        if (requestCode == PICK_FILES) {
            val uris = ArrayList<Uri>()
            data.data?.let { uris.add(it) }
            data.clipData?.let { clip -> for (i in 0 until clip.itemCount) uris.add(clip.getItemAt(i).uri) }
            result.success(Documents.describe(ctx, uris.distinct()))
        } else {
            val tree = data.data ?: return result.success(emptyList<Any>())
            Thread {
                val files = try {
                    Documents.walkTree(ctx, tree)
                } catch (_: Exception) {
                    emptyList()
                }
                main.post { result.success(files) }
            }.start()
        }
    }

    /** The user-facing device name ("Galaxy A15") when the system has one. */
    private fun deviceModel(): String {
        val named = try {
            Settings.Global.getString(ctx.contentResolver, "device_name")
        } catch (_: Exception) {
            null
        }
        if (!named.isNullOrBlank()) return named
        val maker = Build.MANUFACTURER.replaceFirstChar { it.uppercase() }
        return if (Build.MODEL.startsWith(Build.MANUFACTURER, ignoreCase = true)) Build.MODEL
        else "$maker ${Build.MODEL}"
    }

    private fun setMulticast(on: Boolean) {
        if (on) {
            if (multicastLock == null) {
                multicastLock = wifi.createMulticastLock("quickie-discovery").apply {
                    setReferenceCounted(false)
                    acquire()
                }
            }
        } else {
            multicastLock?.let { if (it.isHeld) it.release() }
            multicastLock = null
        }
    }

    private fun isOnWifi(): Boolean {
        @Suppress("DEPRECATION")
        for (n in cm.allNetworks) {
            val caps = cm.getNetworkCapabilities(n) ?: continue
            if (caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)) return true
        }
        return false
    }

    // -------------------------------------------------------------------------
    // Local-only hotspot

    private fun startHotspot(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 26) {
            result.error("unsupported", "A direct link needs Android 8 or newer", null)
            return
        }
        hotspot?.let {
            result.success(describe(it))
            return
        }
        var replied = false
        wifi.startLocalOnlyHotspot(object : WifiManager.LocalOnlyHotspotCallback() {
            override fun onStarted(reservation: WifiManager.LocalOnlyHotspotReservation) {
                hotspot = reservation
                if (!replied) {
                    replied = true
                    result.success(describe(reservation))
                }
            }

            override fun onFailed(reason: Int) {
                if (!replied) {
                    replied = true
                    val message = when (reason) {
                        ERROR_TETHERING_DISALLOWED -> "Hotspots are turned off on this phone"
                        ERROR_INCOMPATIBLE_MODE -> "Turn off your Wi-Fi hotspot and try again"
                        ERROR_NO_CHANNEL -> "No free Wi-Fi channel right now"
                        else -> "The phone could not start a direct link"
                    }
                    result.error("hotspot_failed", message, reason)
                }
            }

            override fun onStopped() {
                hotspot = null
            }
        }, main)
    }

    private fun describe(r: WifiManager.LocalOnlyHotspotReservation): Map<String, String?> {
        if (Build.VERSION.SDK_INT >= 30) {
            val c = r.softApConfiguration
            val ssid = if (Build.VERSION.SDK_INT >= 33) {
                c.wifiSsid?.toString()?.trim('"')
            } else {
                @Suppress("DEPRECATION")
                c.ssid
            }
            val security = when (c.securityType) {
                SoftApConfiguration.SECURITY_TYPE_WPA3_SAE -> "wpa3"
                SoftApConfiguration.SECURITY_TYPE_WPA3_SAE_TRANSITION -> "wpa3-transition"
                else -> "wpa2"
            }
            return mapOf("ssid" to ssid, "passphrase" to c.passphrase, "security" to security)
        }
        @Suppress("DEPRECATION")
        val c = r.wifiConfiguration
        @Suppress("DEPRECATION")
        return mapOf(
            "ssid" to c?.SSID?.trim('"'),
            "passphrase" to c?.preSharedKey?.trim('"'),
            "security" to "wpa2",
        )
    }

    private fun stopHotspot() {
        fastLink.stop()
        hotspot?.close()
        hotspot = null
    }

    // -------------------------------------------------------------------------
    // Joining another phone's hotspot

    private fun joinWifi(ssid: String, pass: String, security: String?, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 29 || ssid.isEmpty()) {
            result.success(mapOf("ok" to false))
            return
        }
        leaveWifi()
        val spec = WifiNetworkSpecifier.Builder().setSsid(ssid).apply {
            if (security == "wpa3") setWpa3Passphrase(pass) else setWpa2Passphrase(pass)
        }.build()
        val request = NetworkRequest.Builder()
            .addTransportType(NetworkCapabilities.TRANSPORT_WIFI)
            .removeCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
            .setNetworkSpecifier(spec)
            .build()
        var replied = false
        val callback = object : ConnectivityManager.NetworkCallback() {
            override fun onAvailable(network: Network) {
                // Route this app's sockets over the hotspot for the transfer.
                cm.bindProcessToNetwork(network)
                val gateway = cm.getLinkProperties(network)?.routes
                    ?.firstOrNull { it.isDefaultRoute && it.gateway != null }
                    ?.gateway?.hostAddress
                main.post {
                    if (!replied) {
                        replied = true
                        result.success(mapOf("ok" to true, "gateway" to gateway))
                    }
                }
            }

            override fun onUnavailable() {
                main.post {
                    if (!replied) {
                        replied = true
                        result.success(mapOf("ok" to false))
                    }
                }
            }
        }
        joinCallback = callback
        cm.requestNetwork(request, callback, 30_000)
    }

    private fun leaveWifi() {
        cm.bindProcessToNetwork(null)
        joinCallback?.let {
            try {
                cm.unregisterNetworkCallback(it)
            } catch (_: Exception) {
            }
        }
        joinCallback = null
    }
}

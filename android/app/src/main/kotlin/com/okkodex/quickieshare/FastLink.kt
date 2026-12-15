package com.okkodex.quickieshare

import android.annotation.SuppressLint
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.net.wifi.WifiManager
import android.net.wifi.p2p.WifiP2pConfig
import android.net.wifi.p2p.WifiP2pInfo
import android.net.wifi.p2p.WifiP2pManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import java.security.SecureRandom

/**
 * The direct link as a Wi-Fi Direct group. Other phones (and iPhones) join it
 * like any Wi-Fi network with its name and password, so nothing changes for
 * them.
 *
 * Two uses:
 * - High-speed mode: on 5 GHz, like Xender's "High-speed Mode".
 * - Phones whose Wi-Fi chip runs Wi-Fi and Wi-Fi Direct together but not
 *   Wi-Fi and a hotspot (the Moto g45, for one): there Android refuses the
 *   local-only hotspot while Wi-Fi is on, and a group on any band (the
 *   Wi-Fi's own) opens beside it instead.
 *
 * [onStopped] runs when Android removes a group that was up.
 */
class FastLink(private val ctx: Context, private val onStopped: () -> Unit) {
    private val manager = ctx.getSystemService(Context.WIFI_P2P_SERVICE) as WifiP2pManager?
    private val main = Handler(Looper.getMainLooper())
    private var channel: WifiP2pManager.Channel? = null
    private var active = false

    /** The running group's details, handed out again instead of a new group. */
    private var current: Map<String, String?>? = null
    private var watcher: BroadcastReceiver? = null

    /** Android 10+ (group name and band can be set) and Wi-Fi Direct; 5 GHz when asked. */
    fun supported(fiveGhz: Boolean = true): Boolean {
        if (Build.VERSION.SDK_INT < 29 || manager == null) return false
        if (!ctx.packageManager.hasSystemFeature(PackageManager.FEATURE_WIFI_DIRECT)) return false
        if (!fiveGhz) return true
        val wifi = ctx.applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
        return wifi.is5GHzBandSupported
    }

    /** The group that is up now, if any. */
    fun running(): Map<String, String?>? = if (active) current else null

    /** Starts the group; [done] gets its name and password, or null to fall back. */
    @SuppressLint("MissingPermission")
    fun start(fiveGhz: Boolean, done: (Map<String, String?>?) -> Unit) {
        val m = manager
        if (!supported(fiveGhz) || m == null) return done(null)
        // One group at a time: a second start (Receive and Share to PC, say)
        // gets the same one, so the first keeps working.
        running()?.let { return done(it) }
        val ch = channel ?: m.initialize(ctx, Looper.getMainLooper(), null).also { channel = it }
        val name = "DIRECT-Qk-" + random(6)
        val pass = random(12)
        val band = if (fiveGhz) WifiP2pConfig.GROUP_OWNER_BAND_5GHZ else WifiP2pConfig.GROUP_OWNER_BAND_AUTO
        val config = WifiP2pConfig.Builder()
            .setNetworkName(name)
            .setPassphrase(pass)
            .setGroupOperatingBand(band)
            .build()
        var replied = false
        fun reply(v: Map<String, String?>?) {
            if (!replied) {
                replied = true
                if (v != null) {
                    current = v
                    watch()
                }
                done(v)
            }
        }
        // A group left over from before blocks a new one.
        m.removeGroup(ch, object : WifiP2pManager.ActionListener {
            override fun onSuccess() = create(m, ch, config, name, pass, fiveGhz, ::reply)
            override fun onFailure(reason: Int) = create(m, ch, config, name, pass, fiveGhz, ::reply)
        })
        main.postDelayed({ reply(null) }, 8000)
    }

    @SuppressLint("MissingPermission")
    private fun create(
        m: WifiP2pManager,
        ch: WifiP2pManager.Channel,
        config: WifiP2pConfig,
        name: String,
        pass: String,
        fiveGhz: Boolean,
        reply: (Map<String, String?>?) -> Unit,
    ) {
        val bandName = if (fiveGhz) "5ghz" else null
        val listener = object : WifiP2pManager.ActionListener {
            override fun onSuccess() {
                active = true
                // The group needs a moment before it reports its details.
                fun ask(tries: Int) {
                    m.requestGroupInfo(ch) { g ->
                        when {
                            g != null -> reply(mapOf("ssid" to g.networkName, "passphrase" to g.passphrase, "security" to "wpa2", "band" to bandName))
                            tries > 0 -> main.postDelayed({ ask(tries - 1) }, 400)
                            else -> reply(mapOf("ssid" to name, "passphrase" to pass, "security" to "wpa2", "band" to bandName))
                        }
                    }
                }
                ask(8)
            }

            override fun onFailure(reason: Int) = reply(null)
        }
        // Runs from a callback, outside the method call's own error handling:
        // a missing permission must fall back, not crash the app.
        try {
            m.createGroup(ch, config, listener)
        } catch (_: SecurityException) {
            reply(null)
        }
    }

    /**
     * Tells [onStopped] when Android removes the group (Wi-Fi turned off, or
     * the chip needed its radio): Receive must stop showing it as on.
     */
    private fun watch() {
        if (watcher != null) return
        val r = object : BroadcastReceiver() {
            override fun onReceive(c: Context, intent: Intent) {
                if (isInitialStickyBroadcast || !active) return
                val info = if (Build.VERSION.SDK_INT >= 33) {
                    intent.getParcelableExtra(WifiP2pManager.EXTRA_WIFI_P2P_INFO, WifiP2pInfo::class.java)
                } else {
                    @Suppress("DEPRECATION")
                    intent.getParcelableExtra(WifiP2pManager.EXTRA_WIFI_P2P_INFO)
                }
                if (info == null || info.groupFormed) return
                // Make sure: some phones send this while the group stays up.
                val m = manager ?: return
                val ch = channel ?: return
                try {
                    m.requestGroupInfo(ch) { g ->
                        if (g == null && active) {
                            active = false
                            current = null
                            unwatch()
                            onStopped()
                        }
                    }
                } catch (_: SecurityException) {
                }
            }
        }
        val filter = IntentFilter(WifiP2pManager.WIFI_P2P_CONNECTION_CHANGED_ACTION)
        try {
            if (Build.VERSION.SDK_INT >= 33) {
                ctx.registerReceiver(r, filter, Context.RECEIVER_EXPORTED)
            } else {
                ctx.registerReceiver(r, filter)
            }
            watcher = r
        } catch (_: Exception) {
        }
    }

    private fun unwatch() {
        val r = watcher ?: return
        watcher = null
        try {
            ctx.unregisterReceiver(r)
        } catch (_: Exception) {
        }
    }

    fun stop() {
        unwatch()
        current = null
        if (!active) return
        active = false
        val ch = channel ?: return
        manager?.removeGroup(ch, null)
    }

    private fun random(n: Int): String {
        val chars = "abcdefghjkmnpqrstuvwxyz23456789"
        val r = SecureRandom()
        return (1..n).map { chars[r.nextInt(chars.length)] }.joinToString("")
    }
}

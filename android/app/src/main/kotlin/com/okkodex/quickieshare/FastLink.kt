package com.okkodex.quickieshare

import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.net.wifi.WifiManager
import android.net.wifi.p2p.WifiP2pConfig
import android.net.wifi.p2p.WifiP2pManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import java.security.SecureRandom

/**
 * High-speed mode: the direct link as a Wi-Fi Direct group on 5 GHz instead
 * of the 2.4 GHz local-only hotspot. Other phones (and iPhones) join it like
 * any Wi-Fi network with its name and password, so nothing changes for them.
 * Xender's "High-speed Mode" works the same way.
 */
class FastLink(private val ctx: Context) {
    private val manager = ctx.getSystemService(Context.WIFI_P2P_SERVICE) as WifiP2pManager?
    private val main = Handler(Looper.getMainLooper())
    private var channel: WifiP2pManager.Channel? = null
    private var active = false

    /** Android 10+ (group name and band can be set), Wi-Fi Direct and 5 GHz. */
    fun supported(): Boolean {
        if (Build.VERSION.SDK_INT < 29 || manager == null) return false
        if (!ctx.packageManager.hasSystemFeature(PackageManager.FEATURE_WIFI_DIRECT)) return false
        val wifi = ctx.applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
        return wifi.is5GHzBandSupported
    }

    /** Starts the group; [done] gets its name and password, or null to fall back. */
    @SuppressLint("MissingPermission")
    fun start(done: (Map<String, String?>?) -> Unit) {
        val m = manager
        if (!supported() || m == null) return done(null)
        val ch = channel ?: m.initialize(ctx, Looper.getMainLooper(), null).also { channel = it }
        val name = "DIRECT-Qk-" + random(6)
        val pass = random(12)
        val config = WifiP2pConfig.Builder()
            .setNetworkName(name)
            .setPassphrase(pass)
            .setGroupOperatingBand(WifiP2pConfig.GROUP_OWNER_BAND_5GHZ)
            .build()
        var replied = false
        fun reply(v: Map<String, String?>?) {
            if (!replied) {
                replied = true
                done(v)
            }
        }
        // A group left over from before blocks a new one.
        m.removeGroup(ch, object : WifiP2pManager.ActionListener {
            override fun onSuccess() = create(m, ch, config, name, pass, ::reply)
            override fun onFailure(reason: Int) = create(m, ch, config, name, pass, ::reply)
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
        reply: (Map<String, String?>?) -> Unit,
    ) {
        m.createGroup(ch, config, object : WifiP2pManager.ActionListener {
            override fun onSuccess() {
                active = true
                // The group needs a moment before it reports its details.
                fun ask(tries: Int) {
                    m.requestGroupInfo(ch) { g ->
                        when {
                            g != null -> reply(mapOf("ssid" to g.networkName, "passphrase" to g.passphrase, "security" to "wpa2", "band" to "5ghz"))
                            tries > 0 -> main.postDelayed({ ask(tries - 1) }, 400)
                            else -> reply(mapOf("ssid" to name, "passphrase" to pass, "security" to "wpa2", "band" to "5ghz"))
                        }
                    }
                }
                ask(8)
            }

            override fun onFailure(reason: Int) = reply(null)
        })
    }

    fun stop() {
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

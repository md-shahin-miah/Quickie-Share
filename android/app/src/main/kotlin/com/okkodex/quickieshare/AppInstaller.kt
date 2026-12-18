package com.okkodex.quickieshare

import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageInstaller
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import java.io.File

/**
 * Installs an app the user received: one APK, or a split app's base.apk and
 * split_*.apk files together in one PackageInstaller session. Android always
 * shows its own confirmation; nothing installs without the user's tap.
 *
 * Results: "installed", "cancelled", "needs_permission" (the user was sent to
 * "Install unknown apps" for Quickie and should tap Install again), or
 * "failed:<reason>".
 */
class AppInstaller(private val activity: Activity) {

    private val ctx: Context = activity.applicationContext
    private val main = Handler(Looper.getMainLooper())
    private val pending = HashMap<Int, (String) -> Unit>()
    private var receiver: BroadcastReceiver? = null

    companion object {
        private const val ACTION = "com.okkodex.quickieshare.INSTALL_STATUS"
    }

    fun canInstall(): Boolean =
        Build.VERSION.SDK_INT < 26 || ctx.packageManager.canRequestPackageInstalls()

    fun openInstallSettings() {
        val intent = if (Build.VERSION.SDK_INT >= 26) {
            Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:${ctx.packageName}"))
        } else {
            Intent(Settings.ACTION_SECURITY_SETTINGS)
        }
        activity.startActivity(intent)
    }

    fun install(paths: List<String>, done: (String) -> Unit) {
        if (!canInstall()) {
            openInstallSettings()
            return done("needs_permission")
        }
        val files = paths.map(::File).filter { it.isFile && it.name.endsWith(".apk", ignoreCase = true) }
        if (files.isEmpty()) return done("failed:No app file found")
        ensureReceiver()
        Thread {
            val installer = ctx.packageManager.packageInstaller
            var sessionId = -1
            try {
                val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
                if (Build.VERSION.SDK_INT >= 31) {
                    params.setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_REQUIRED)
                }
                params.setSize(files.sumOf { it.length() })
                sessionId = installer.createSession(params)
                installer.openSession(sessionId).use { session ->
                    for (f in files) {
                        f.inputStream().use { input ->
                            session.openWrite(f.name, 0, f.length()).use { out ->
                                input.copyTo(out, 1 shl 20)
                                session.fsync(out)
                            }
                        }
                    }
                    val intent = Intent(ACTION).setPackage(ctx.packageName).putExtra("session", sessionId)
                    var flags = PendingIntent.FLAG_UPDATE_CURRENT
                    if (Build.VERSION.SDK_INT >= 31) flags = flags or PendingIntent.FLAG_MUTABLE
                    val pi = PendingIntent.getBroadcast(ctx, sessionId, intent, flags)
                    main.post { pending[sessionId] = done }
                    session.commit(pi.intentSender)
                }
            } catch (e: Exception) {
                if (sessionId >= 0) runCatching { installer.abandonSession(sessionId) }
                main.post {
                    pending.remove(sessionId)
                    done("failed:${e.message ?: e.javaClass.simpleName}")
                }
            }
        }.start()
    }

    private fun ensureReceiver() {
        if (receiver != null) return
        val r = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                val id = intent.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, intent.getIntExtra("session", -1))
                when (val status = intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)) {
                    PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                        @Suppress("DEPRECATION")
                        val confirm = if (Build.VERSION.SDK_INT >= 33) {
                            intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
                        } else {
                            intent.getParcelableExtra(Intent.EXTRA_INTENT)
                        }
                        if (confirm != null) {
                            confirm.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            activity.startActivity(confirm)
                        }
                    }
                    PackageInstaller.STATUS_SUCCESS -> pending.remove(id)?.invoke("installed")
                    PackageInstaller.STATUS_FAILURE_ABORTED -> pending.remove(id)?.invoke("cancelled")
                    else -> {
                        val msg = intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE) ?: "status $status"
                        pending.remove(id)?.invoke("failed:$msg")
                    }
                }
            }
        }
        val filter = IntentFilter(ACTION)
        if (Build.VERSION.SDK_INT >= 33) {
            ctx.registerReceiver(r, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            ctx.registerReceiver(r, filter)
        }
        receiver = r
    }

    fun dispose() {
        receiver?.let { runCatching { ctx.unregisterReceiver(it) } }
        receiver = null
        pending.clear()
    }
}

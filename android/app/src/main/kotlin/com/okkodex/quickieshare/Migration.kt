package com.okkodex.quickieshare

import android.content.ActivityNotFoundException
import android.content.ContentUris
import android.content.Context
import android.os.Build
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.net.Uri
import android.provider.ContactsContract
import android.provider.MediaStore
import java.io.ByteArrayOutputStream
import java.io.File

/**
 * Phone Clone and Send helpers: media totals, contacts as a vCard, and
 * installed apps (Phone Clone reinstalls apps from the Play Store on the new
 * phone; the Send screen's Apps tab sends an app's APK files).
 */
object Migration {

    fun mediaStats(ctx: Context): Map<String, Map<String, Long>> {
        fun stat(uri: Uri): Map<String, Long> {
            var count = 0L
            var bytes = 0L
            try {
                ctx.contentResolver.query(uri, arrayOf(MediaStore.MediaColumns.SIZE), null, null, null)?.use { c ->
                    while (c.moveToNext()) {
                        count++
                        if (!c.isNull(0)) bytes += c.getLong(0)
                    }
                }
            } catch (_: SecurityException) {
            }
            return mapOf("count" to count, "bytes" to bytes)
        }
        return mapOf(
            "images" to stat(MediaStore.Images.Media.EXTERNAL_CONTENT_URI),
            "video" to stat(MediaStore.Video.Media.EXTERNAL_CONTENT_URI),
            "audio" to stat(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI),
        )
    }

    /**
     * Every photo, video or song as a content URI, with its path relative to
     * shared storage (e.g. "DCIM/Camera/IMG_1.jpg") so albums keep their
     * folders on the new phone.
     */
    fun mediaFiles(ctx: Context, kind: String): List<Map<String, Any?>> {
        val base = when (kind) {
            "images" -> MediaStore.Images.Media.EXTERNAL_CONTENT_URI
            "video" -> MediaStore.Video.Media.EXTERNAL_CONTENT_URI
            else -> MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
        }
        val q = Build.VERSION.SDK_INT >= 29
        val projection = mutableListOf(
            MediaStore.MediaColumns._ID,
            MediaStore.MediaColumns.DISPLAY_NAME,
            MediaStore.MediaColumns.SIZE,
            MediaStore.MediaColumns.DATE_MODIFIED,
        )
        if (q) projection.add(MediaStore.MediaColumns.RELATIVE_PATH)
        val out = ArrayList<Map<String, Any?>>()
        try {
            ctx.contentResolver.query(base, projection.toTypedArray(), null, null, null)?.use { c ->
                while (c.moveToNext()) {
                    val name = c.getString(1) ?: continue
                    val rel = if (q) c.getString(4)?.trimEnd('/') else null
                    out.add(
                        mapOf(
                            "uri" to ContentUris.withAppendedId(base, c.getLong(0)).toString(),
                            "name" to name,
                            "size" to (if (c.isNull(2)) 0L else c.getLong(2)),
                            "modified" to (if (c.isNull(3)) 0L else c.getLong(3) * 1000),
                            "rel" to (if (rel.isNullOrEmpty()) null else "$rel/$name"),
                        ),
                    )
                }
            }
        } catch (_: SecurityException) {
        }
        return out
    }

    fun contactCount(ctx: Context): Int = try {
        ctx.contentResolver.query(
            ContactsContract.Contacts.CONTENT_URI,
            arrayOf(ContactsContract.Contacts._ID),
            null,
            null,
            null,
        )?.use { it.count } ?: 0
    } catch (_: SecurityException) {
        -1
    }

    /**
     * Writes contacts into one .vcf file in the cache; returns its path and count.
     * [keys] limits it to those lookup keys (the Send screen's Contacts tab);
     * null exports every contact (Phone Clone).
     */
    fun exportContacts(ctx: Context, keys: List<String>? = null): Map<String, Any> {
        val wanted = keys?.toHashSet()
        val dir = File(ctx.cacheDir, "contacts").apply { mkdirs() }
        val out = if (wanted == null) {
            File(ctx.cacheDir, "Contacts.vcf")
        } else {
            File(dir, if (wanted.size == 1) "Contact.vcf" else "Contacts (${wanted.size}).vcf")
        }
        dir.listFiles()?.forEach { if (it != out) it.delete() }
        var count = 0
        out.outputStream().use { sink ->
            ctx.contentResolver.query(
                ContactsContract.Contacts.CONTENT_URI,
                arrayOf(ContactsContract.Contacts.LOOKUP_KEY),
                null,
                null,
                null,
            )?.use { c ->
                while (c.moveToNext()) {
                    val key = c.getString(0) ?: continue
                    if (wanted != null && key !in wanted) continue
                    val uri = Uri.withAppendedPath(ContactsContract.Contacts.CONTENT_VCARD_URI, key)
                    try {
                        ctx.contentResolver.openInputStream(uri)?.use { it.copyTo(sink) }
                        count++
                    } catch (_: Exception) {
                    }
                }
            }
        }
        return mapOf("path" to out.absolutePath, "count" to count)
    }

    /** Apps the user installed (launchable, not system), as package + label. */
    fun installedApps(ctx: Context): List<Map<String, String>> {
        val pm = ctx.packageManager
        val launcher = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        @Suppress("DEPRECATION")
        val activities = pm.queryIntentActivities(launcher, 0)
        val seen = HashSet<String>()
        val out = ArrayList<Map<String, String>>()
        for (ri in activities) {
            val ai = ri.activityInfo?.applicationInfo ?: continue
            val pkg = ai.packageName
            if (pkg == ctx.packageName || !seen.add(pkg)) continue
            val system = ai.flags and ApplicationInfo.FLAG_SYSTEM != 0
            val updatedSystem = ai.flags and ApplicationInfo.FLAG_UPDATED_SYSTEM_APP != 0
            if (system && !updatedSystem) continue
            out.add(mapOf("package" to pkg, "label" to ai.loadLabel(pm).toString()))
        }
        return out.sortedBy { it["label"]?.lowercase() }
    }

    /** Contacts for the Send screen: lookup key, name and first phone number, by name. */
    fun contactList(ctx: Context): List<Map<String, String?>> {
        val phones = HashMap<String, String>()
        ctx.contentResolver.query(
            ContactsContract.CommonDataKinds.Phone.CONTENT_URI,
            arrayOf(
                ContactsContract.CommonDataKinds.Phone.LOOKUP_KEY,
                ContactsContract.CommonDataKinds.Phone.NUMBER,
            ),
            null,
            null,
            null,
        )?.use { c ->
            while (c.moveToNext()) {
                val key = c.getString(0) ?: continue
                if (!phones.containsKey(key)) phones[key] = c.getString(1) ?: ""
            }
        }
        val out = ArrayList<Map<String, String?>>()
        ctx.contentResolver.query(
            ContactsContract.Contacts.CONTENT_URI,
            arrayOf(ContactsContract.Contacts.LOOKUP_KEY, ContactsContract.Contacts.DISPLAY_NAME_PRIMARY),
            null,
            null,
            ContactsContract.Contacts.DISPLAY_NAME_PRIMARY + " COLLATE LOCALIZED ASC",
        )?.use { c ->
            while (c.moveToNext()) {
                val key = c.getString(0) ?: continue
                out.add(mapOf("key" to key, "name" to (c.getString(1) ?: ""), "phone" to phones[key]))
            }
        }
        return out
    }

    /**
     * Apps the user installed, with their install files, for the Send screen's
     * Apps tab. Apps from Play are often split into several APKs; all of them
     * are listed so the whole app can be sent.
     */
    fun appPackages(ctx: Context): List<Map<String, Any?>> {
        val pm = ctx.packageManager
        val out = ArrayList<Map<String, Any?>>()
        for (app in installedApps(ctx)) {
            val pkg = app["package"] ?: continue
            try {
                @Suppress("DEPRECATION")
                val info = pm.getPackageInfo(pkg, 0)
                val ai = info.applicationInfo ?: continue
                val apks = ArrayList<String>()
                ai.sourceDir?.let { apks.add(it) }
                ai.splitSourceDirs?.let { apks.addAll(it) }
                if (apks.isEmpty()) continue
                out.add(
                    mapOf(
                        "package" to pkg,
                        "label" to app["label"],
                        "version" to info.versionName,
                        "apks" to apks,
                        "size" to apks.sumOf { File(it).length() },
                    ),
                )
            } catch (_: Exception) {
            }
        }
        return out
    }

    /** The app's launcher icon as a [px]-square PNG. */
    fun appIcon(ctx: Context, pkg: String, px: Int): ByteArray? = try {
        val d = ctx.packageManager.getApplicationIcon(pkg)
        val bmp = Bitmap.createBitmap(px, px, Bitmap.Config.ARGB_8888)
        d.setBounds(0, 0, px, px)
        d.draw(Canvas(bmp))
        ByteArrayOutputStream().use { s ->
            bmp.compress(Bitmap.CompressFormat.PNG, 100, s)
            bmp.recycle()
            s.toByteArray()
        }
    } catch (_: Exception) {
        null
    }

    fun openPlayStore(ctx: Context, pkg: String) {
        val market = Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$pkg"))
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        try {
            ctx.startActivity(market)
        } catch (_: ActivityNotFoundException) {
            ctx.startActivity(
                Intent(Intent.ACTION_VIEW, Uri.parse("https://play.google.com/store/apps/details?id=$pkg"))
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
        }
    }

    fun isInstalled(ctx: Context, pkg: String): Boolean = try {
        @Suppress("DEPRECATION")
        ctx.packageManager.getPackageInfo(pkg, 0)
        true
    } catch (_: Exception) {
        false
    }
}

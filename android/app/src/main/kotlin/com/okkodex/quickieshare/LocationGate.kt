package com.okkodex.quickieshare

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.LocationManager
import android.os.Build
import android.provider.Settings

/**
 * Android 12 and older tie two Wi-Fi and Bluetooth features to location:
 *  - Android 8 to 12 open a local-only hotspot only while the phone's
 *    Location switch is on (the call fails with "Location mode is not
 *    enabled" otherwise).
 *  - Android 11 and older let apps scan for Bluetooth LE only with location
 *    access and Location on.
 * Android 13+ needs neither: Quickie uses "Nearby devices" there. No location
 * is ever read.
 */
object LocationGate {
    /** Whether this Android version needs location for a direct link at all. */
    val neededForHotspot: Boolean get() = Build.VERSION.SDK_INT in 26..32

    fun isOn(ctx: Context): Boolean {
        val lm = ctx.getSystemService(Context.LOCATION_SERVICE) as LocationManager? ?: return false
        return if (Build.VERSION.SDK_INT >= 28) {
            lm.isLocationEnabled
        } else {
            @Suppress("DEPRECATION")
            Settings.Secure.getInt(ctx.contentResolver, Settings.Secure.LOCATION_MODE, Settings.Secure.LOCATION_MODE_OFF) !=
                Settings.Secure.LOCATION_MODE_OFF
        }
    }

    /** Fine location from Android 10 (Bluetooth scans need it there), coarse before. */
    fun permitted(ctx: Context): Boolean {
        val fine = ctx.checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        if (Build.VERSION.SDK_INT >= 29) return fine
        return fine || ctx.checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
    }
}

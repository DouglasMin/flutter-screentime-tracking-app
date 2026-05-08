package com.brainrot.brainrot.usage

import android.app.AppOpsManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Process
import android.provider.Settings

/**
 * Native bridge for the special PACKAGE_USAGE_STATS permission.
 *
 * Phase 8 ships permission detection + Settings deep-link only.
 * Phase 9 adds the actual UsageStatsManager queries.
 *
 * Reference:
 *   https://developer.android.com/reference/android/Manifest.permission#PACKAGE_USAGE_STATS
 *   https://developer.android.com/reference/android/provider/Settings#ACTION_USAGE_ACCESS_SETTINGS
 */
object UsageStatsBridge {

    fun hasPermission(ctx: Context): Boolean {
        val appOps = ctx.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                ctx.packageName,
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                ctx.packageName,
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    fun openSettings(ctx: Context) {
        ctx.startActivity(
            Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        )
    }
}

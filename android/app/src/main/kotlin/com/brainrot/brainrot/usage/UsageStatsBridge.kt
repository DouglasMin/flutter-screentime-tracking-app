package com.brainrot.brainrot.usage

import android.app.AppOpsManager
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Process
import android.provider.Settings
import java.util.Calendar

/**
 * Native bridge for the special PACKAGE_USAGE_STATS permission and the
 * UsageStatsManager queries that power the daily brainrot computation.
 *
 * Reference:
 *   https://developer.android.com/reference/android/Manifest.permission#PACKAGE_USAGE_STATS
 *   https://developer.android.com/reference/android/app/usage/UsageStatsManager#queryAndAggregateUsageStats(long,%20long)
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

    /**
     * Returns today's per-app foreground time (since local midnight) as a
     * list of maps:
     *   `[{ "bundleId": String, "name": String, "minutes": Int }, ...]`
     *
     * Sorted by minutes descending; apps with zero foreground time are
     * dropped. Caller is responsible for [hasPermission] — without it the
     * returned list will be empty (the system returns no entries).
     */
    fun queryToday(ctx: Context): List<Map<String, Any>> {
        val midnight = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }.timeInMillis
        val now = System.currentTimeMillis()

        val usm = ctx.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val stats = usm.queryAndAggregateUsageStats(midnight, now)
        val pm = ctx.packageManager

        return stats.values
            .filter { it.totalTimeInForeground > 0 }
            .map { stat ->
                val displayName = runCatching {
                    pm.getApplicationLabel(pm.getApplicationInfo(stat.packageName, 0)).toString()
                }.getOrDefault(stat.packageName)

                mapOf(
                    "bundleId" to stat.packageName,
                    "name" to displayName,
                    "minutes" to (stat.totalTimeInForeground / 60_000L).toInt(),
                )
            }
            .sortedByDescending { it["minutes"] as Int }
    }
}

package com.brainrot.brainrot.usage

import android.content.Context
import androidx.glance.appwidget.GlanceAppWidgetManager
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters
import com.brainrot.brainrot.widget.BrainrotGlanceWidget
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

/**
 * Periodic + on-demand sync that snapshots today's per-app foreground time
 * to a JSON file consumed by the Glance widget. Phase 9.3 — keeps the widget
 * fresh while the app is closed.
 *
 * Output file: `<filesDir>/today_usage.json` with shape
 * ```
 * {
 *   "asOfMillis": Long,
 *   "totalMinutes": Int,
 *   "level": "sharp"|"healthy"|"neutral"|"rotting"|"cooked",
 *   "apps": [{ "bundleId": String, "name": String, "minutes": Int }, ...]
 * }
 * ```
 *
 * If the user has not granted PACKAGE_USAGE_STATS, [UsageStatsBridge.queryToday]
 * returns an empty list — the worker still writes the file (with 0 total /
 * empty apps) so the widget can show a clean "no data yet" state instead of
 * stale mock.
 *
 * Reference: https://developer.android.com/develop/background-work/background-tasks/persistent
 */
class BrainrotSyncWorker(
    context: Context,
    params: WorkerParameters,
) : CoroutineWorker(context, params) {

    override suspend fun doWork(): Result {
        val ctx = applicationContext
        val apps = UsageStatsBridge.queryToday(ctx)
        val totalMinutes = apps.sumOf { (it["minutes"] as? Int) ?: 0 }

        val payload = JSONObject().apply {
            put("asOfMillis", System.currentTimeMillis())
            put("totalMinutes", totalMinutes)
            put("level", levelFor(totalMinutes))
            put(
                "apps",
                JSONArray().apply {
                    apps.forEach { put(JSONObject(it)) }
                },
            )
        }

        File(ctx.filesDir, OUTPUT_FILE).writeText(payload.toString())

        // Refresh any installed widget surfaces with the new payload.
        GlanceAppWidgetManager(ctx)
            .getGlanceIds(BrainrotGlanceWidget::class.java)
            .forEach { id -> BrainrotGlanceWidget().update(ctx, id) }

        return Result.success()
    }

    private fun levelFor(totalMinutes: Int): String = when {
        totalMinutes < HEALTHY_AT_MIN -> "sharp"
        totalMinutes < NEUTRAL_AT_MIN -> "healthy"
        totalMinutes < ROTTING_AT_MIN -> "neutral"
        totalMinutes < COOKED_AT_MIN -> "rotting"
        else -> "cooked"
    }

    companion object {
        const val OUTPUT_FILE: String = "today_usage.json"

        // Keep these aligned with `BrainrotCalculator.defaultScale` in Dart.
        // A future iteration can read the user's tuned thresholds from
        // SharedPreferences / a shared file written by the Settings page.
        private const val HEALTHY_AT_MIN = 60
        private const val NEUTRAL_AT_MIN = 180
        private const val ROTTING_AT_MIN = 300
        private const val COOKED_AT_MIN = 480
    }
}

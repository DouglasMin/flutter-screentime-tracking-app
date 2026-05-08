package com.brainrot.brainrot

import android.os.Bundle
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import com.brainrot.brainrot.usage.BrainrotSyncWorker
import com.brainrot.brainrot.usage.UsageStatsBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.TimeUnit

class MainActivity : FlutterActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        scheduleUsageSync()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, USAGE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasPermission" -> result.success(UsageStatsBridge.hasPermission(this))
                    "openSettings" -> {
                        UsageStatsBridge.openSettings(this)
                        result.success(null)
                    }
                    "queryToday" -> result.success(UsageStatsBridge.queryToday(this))
                    else -> result.notImplemented()
                }
            }
    }

    private fun scheduleUsageSync() {
        val wm = WorkManager.getInstance(applicationContext)

        // Immediate one-shot — refreshes the widget JSON as soon as the user
        // opens the app, so they don't have to wait for the next periodic tick.
        wm.enqueueUniqueWork(
            UNIQUE_NOW,
            ExistingWorkPolicy.REPLACE,
            OneTimeWorkRequestBuilder<BrainrotSyncWorker>().build(),
        )

        // Periodic — minimum interval enforced by WorkManager is 15 minutes.
        // 30 minutes balances widget freshness with battery impact and matches
        // the cadence iOS WidgetKit timelines target.
        wm.enqueueUniquePeriodicWork(
            UNIQUE_PERIODIC,
            ExistingPeriodicWorkPolicy.KEEP,
            PeriodicWorkRequestBuilder<BrainrotSyncWorker>(30, TimeUnit.MINUTES).build(),
        )
    }

    private companion object {
        const val USAGE_CHANNEL = "brainrot/usage_stats"
        const val UNIQUE_NOW = "brainrot.sync.now"
        const val UNIQUE_PERIODIC = "brainrot.sync.periodic"
    }
}

package com.brainrot.brainrot

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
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

    /** Holds the Flutter callback while the system permission dialog is up. */
    private var pendingNotificationResult: MethodChannel.Result? = null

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

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, NOTIF_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "requestPermission" -> requestNotificationPermission(result)
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * Android-side `POST_NOTIFICATIONS` runtime permission flow.
     *
     * - Android 12 and below: no runtime permission exists, treat as granted.
     * - Android 13+ already granted: return true without showing the dialog.
     * - Android 13+ not granted: request via `ActivityCompat.requestPermissions`;
     *   the system shows its sheet and the result arrives in
     *   [onRequestPermissionsResult], which forwards to [pendingNotificationResult].
     *
     * Reference:
     *   https://developer.android.com/develop/ui/views/notifications/notification-permission
     */
    private fun requestNotificationPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success(true)
            return
        }

        val perm = Manifest.permission.POST_NOTIFICATIONS
        if (ContextCompat.checkSelfPermission(this, perm) == PackageManager.PERMISSION_GRANTED) {
            result.success(true)
            return
        }

        if (pendingNotificationResult != null) {
            result.error(
                "ALREADY_PENDING",
                "A previous notification permission request is still in flight",
                null,
            )
            return
        }

        pendingNotificationResult = result
        ActivityCompat.requestPermissions(this, arrayOf(perm), NOTIF_REQUEST_CODE)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == NOTIF_REQUEST_CODE) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingNotificationResult?.success(granted)
            pendingNotificationResult = null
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
        const val NOTIF_CHANNEL = "com.brainrot/notifications"
        const val UNIQUE_NOW = "brainrot.sync.now"
        const val UNIQUE_PERIODIC = "brainrot.sync.periodic"
        const val NOTIF_REQUEST_CODE = 1001
    }
}

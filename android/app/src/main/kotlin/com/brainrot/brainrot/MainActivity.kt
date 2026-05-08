package com.brainrot.brainrot

import com.brainrot.brainrot.usage.UsageStatsBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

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

    private companion object {
        const val USAGE_CHANNEL = "brainrot/usage_stats"
    }
}

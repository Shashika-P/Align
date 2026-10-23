package com.align.align

import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * One channel, one method: open the system's own Do Not Disturb settings.
 *
 * Align holds no notification-policy permission and never silences anything
 * itself. It opens the place where the person can, which is the only version
 * of this feature that does not need a permission the app has no business
 * holding.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "align/focus")
            .setMethodCallHandler { call, result ->
                if (call.method == "openDoNotDisturb") {
                    startActivity(Intent(Settings.ACTION_ZEN_MODE_PRIORITY_SETTINGS))
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }
}

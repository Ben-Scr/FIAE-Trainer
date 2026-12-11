package de.fiaetrainer.fiae_trainer

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Gegenstück zu lib/services/home_widget_service.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "update" -> {
                        StreakWidgetProvider.store(
                            this,
                            call.argument<String>("forecast") ?: "{}",
                            call.argument<String>("fallback") ?: "{}",
                        )
                        StreakWidgetProvider.refreshAll(this)
                        result.success(null)
                    }
                    "canPin" -> result.success(canPinWidget())
                    "pin" -> {
                        if (canPinWidget()) {
                            AppWidgetManager.getInstance(this).requestPinAppWidget(
                                ComponentName(this, StreakWidgetProvider::class.java),
                                null,
                                null,
                            )
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun canPinWidget(): Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            AppWidgetManager.getInstance(this).isRequestPinAppWidgetSupported

    private companion object {
        const val WIDGET_CHANNEL = "de.fiaetrainer.fiae_trainer/widget"
    }
}

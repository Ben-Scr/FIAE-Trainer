package de.fiaetrainer.fiae_trainer

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import org.json.JSONException
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Homescreen-Widget mit Streak und fälligen Fragen.
 *
 * Das Widget rechnet nicht selbst. Die App legt bei jeder Änderung eine
 * Vorschau für die nächsten Tage ab (siehe home_widget_service.dart), aus
 * der hier der Eintrag für heute gelesen wird. So stimmt die Anzeige auch,
 * wenn die App ein paar Tage nicht geöffnet wurde.
 */
class StreakWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) manager.updateAppWidget(id, render(context))
    }

    companion object {
        private const val PREFS = "streak_widget"
        private const val KEY_FORECAST = "forecast"
        private const val KEY_FALLBACK = "fallback"

        fun store(context: Context, forecast: String, fallback: String) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                .putString(KEY_FORECAST, forecast)
                .putString(KEY_FALLBACK, fallback)
                .apply()
        }

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, StreakWidgetProvider::class.java),
            )
            for (id in ids) manager.updateAppWidget(id, render(context))
        }

        /** Der Eintrag für heute, sonst der Rückfall, sonst nichts. */
        private fun today(context: Context): JSONObject? {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val key = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
            return try {
                JSONObject(prefs.getString(KEY_FORECAST, "{}") ?: "{}").optJSONObject(key)
                    ?: prefs.getString(KEY_FALLBACK, null)?.let { JSONObject(it) }
            } catch (_: JSONException) {
                null
            }
        }

        private fun render(context: Context): RemoteViews {
            val views = RemoteViews(context.packageName, R.layout.widget_streak)
            val day = today(context)
            val streak = day?.optInt("streak", 0) ?: 0
            views.setTextViewText(R.id.widget_streak, streak.toString())
            views.setTextViewText(
                R.id.widget_streak_label,
                day?.optString("streakLabel")?.takeIf { it.isNotEmpty() }
                    ?: context.getString(R.string.widget_streak_label),
            )
            views.setTextViewText(
                R.id.widget_due,
                day?.optString("due")?.takeIf { it.isNotEmpty() }
                    ?: context.getString(R.string.widget_open_app),
            )
            views.setImageViewResource(
                R.id.widget_flame,
                if (day?.optBoolean("goal", false) == true) {
                    R.drawable.widget_flame
                } else {
                    R.drawable.widget_flame_idle
                },
            )
            // Ein Tipp öffnet die App.
            context.packageManager.getLaunchIntentForPackage(context.packageName)?.let {
                it.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                views.setOnClickPendingIntent(
                    R.id.widget_root,
                    PendingIntent.getActivity(
                        context,
                        0,
                        it,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                    ),
                )
            }
            return views
        }
    }
}

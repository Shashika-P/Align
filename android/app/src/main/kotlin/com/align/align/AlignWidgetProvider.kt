package com.align.align

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import android.content.SharedPreferences

/**
 * The home-screen widget.
 *
 * One line and a tap. The line is the last thing the person wrote at the end
 * of a block; the tap opens Quick Ready, which is seventy-five seconds and then
 * they are working.
 *
 * There is deliberately no timer, no block count and no streak on it. A widget
 * with a number on it can make somebody feel behind while they are looking at
 * their photos.
 */
class AlignWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.align_widget).apply {

                val line = widgetData.getString("align_widget_line", null)
                val label = widgetData.getString("align_widget_label", null)

                setTextViewText(
                    R.id.widget_label,
                    label ?: context.getString(R.string.widget_default_label)
                )
                setTextViewText(
                    R.id.widget_line,
                    line ?: context.getString(R.string.widget_default_line)
                )

                // Tapping anywhere opens the app straight into Quick Ready.
                val intent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    android.net.Uri.parse("alignwidget://quick")
                )
                setOnClickPendingIntent(R.id.widget_root, intent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}

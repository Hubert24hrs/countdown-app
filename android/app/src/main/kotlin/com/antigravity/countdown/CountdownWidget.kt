package com.antigravity.countdown

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class CountdownWidget : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.widget_layout).apply {
                val title = widgetData.getString("widget_title", "No Events")
                val countdown = widgetData.getString("widget_countdown", "--")
                val date = widgetData.getString("widget_date", "")

                setTextViewText(R.id.widget_title, title)
                setTextViewText(R.id.widget_countdown, countdown)
                setTextViewText(R.id.widget_date, date)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}

package com.fitboubaker.gym

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/** iOS-style rounded widget: revenue + member stats + expiring names. */
class FitWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { id ->
            val v = RemoteViews(context.packageName, R.layout.fit_widget)
            v.setTextViewText(R.id.w_revenue, widgetData.getString("revenue", "0 DA"))
            v.setTextViewText(R.id.w_today, widgetData.getString("todayRevenue", "0 DA"))
            v.setTextViewText(R.id.w_names, widgetData.getString("expiringNames", ""))
            v.setTextViewText(R.id.w_active, widgetData.getInt("active", 0).toString())
            v.setTextViewText(R.id.w_expiring, widgetData.getInt("expiring", 0).toString())
            v.setTextViewText(R.id.w_expired, widgetData.getInt("expired", 0).toString())
            v.setTextViewText(R.id.w_attendance, widgetData.getInt("attendance", 0).toString())
            appWidgetManager.updateAppWidget(id, v)
        }
    }
}

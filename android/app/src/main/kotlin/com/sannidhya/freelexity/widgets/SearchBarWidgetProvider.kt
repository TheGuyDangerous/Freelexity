package com.sannidhya.freelexity.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import com.sannidhya.freelexity.R
import es.antonborri.home_widget.HomeWidgetProvider

/** The search bar widget: tapping it opens search with the field focused, the mic starts voice. */
class SearchBarWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val views = RemoteViews(context.packageName, R.layout.widget_search_bar).apply {
            setOnClickPendingIntent(
                R.id.widget_search_bar,
                QuickActionUris.launch(context, QuickActionUris.SEARCH),
            )
            setOnClickPendingIntent(
                R.id.widget_search_voice,
                QuickActionUris.launch(context, QuickActionUris.VOICE),
            )
        }
        appWidgetManager.updateAppWidget(appWidgetIds, views)
    }
}

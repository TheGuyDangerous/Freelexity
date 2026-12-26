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
        val look = WidgetLook(context, widgetData)
        val hint = look.text(WidgetLook.TEXT_SEARCH_HINT, R.string.widget_search_hint)
        val views = RemoteViews(context.packageName, R.layout.widget_search_bar).apply {
            setOnClickPendingIntent(
                R.id.widget_search_bar,
                QuickActionUris.launch(context, QuickActionUris.SEARCH),
            )
            setOnClickPendingIntent(
                R.id.widget_search_voice,
                QuickActionUris.launch(context, QuickActionUris.VOICE),
            )
            // The app's language and theme (see WidgetLook).
            setTextViewText(R.id.widget_search_hint, hint)
            setContentDescription(R.id.widget_search_bar, hint)
            setContentDescription(
                R.id.widget_search_voice,
                look.text(WidgetLook.TEXT_VOICE, R.string.widget_action_voice),
            )
            look.background(
                this,
                R.id.widget_search_bar,
                R.drawable.widget_search_bar_background_light,
                R.drawable.widget_search_bar_background_dark,
            )
            look.background(
                this,
                R.id.widget_search_voice,
                R.drawable.widget_voice_background_light,
                R.drawable.widget_voice_background_dark,
            )
            look.icon(this, R.id.widget_search_voice)
            look.icon(this, R.id.widget_search_logo)
            look.hintText(this, R.id.widget_search_hint)
        }
        appWidgetManager.updateAppWidget(appWidgetIds, views)
    }
}

package com.sannidhya.freelexity.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import android.widget.RemoteViews
import com.sannidhya.freelexity.R
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider

class QuickActionsWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (appWidgetId in appWidgetIds) {
            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            appWidgetManager.updateAppWidget(
                appWidgetId,
                buildViews(context, options, widgetData),
            )
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        appWidgetManager.updateAppWidget(
            appWidgetId,
            buildViews(context, newOptions, HomeWidgetPlugin.getData(context)),
        )
    }

    private fun buildViews(
        context: Context,
        options: Bundle?,
        widgetData: SharedPreferences,
    ): RemoteViews {
        val heightDp = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT) ?: 0
        val layout =
            if (heightDp >= GRID_MIN_HEIGHT_DP) {
                R.layout.widget_quick_actions_grid
            } else {
                R.layout.widget_quick_actions
            }
        val look = WidgetLook(context, widgetData)
        return RemoteViews(context.packageName, layout).apply {
            for ((viewId, uri) in ACTIONS) {
                setOnClickPendingIntent(viewId, QuickActionUris.launch(context, uri))
            }
            look.background(
                this,
                R.id.widget_quick_actions,
                R.drawable.widget_background_light,
                R.drawable.widget_background_dark,
            )
            for ((viewId, text) in LABELS) {
                val (key, fallback) = text
                setContentDescription(viewId, look.text(key, fallback))
                look.background(
                    this,
                    viewId,
                    R.drawable.widget_action_background_light,
                    R.drawable.widget_action_background_dark,
                )
                look.icon(this, viewId)
            }
        }
    }

    private companion object {
        const val GRID_MIN_HEIGHT_DP = 140

        val ACTIONS =
            listOf(
                R.id.widget_action_camera to QuickActionUris.CAMERA,
                R.id.widget_action_gallery to QuickActionUris.GALLERY,
                R.id.widget_action_voice to QuickActionUris.VOICE,
                R.id.widget_action_text to QuickActionUris.SEARCH,
            )

        val LABELS =
            listOf(
                R.id.widget_action_camera to
                    (WidgetLook.TEXT_CAMERA to R.string.widget_action_camera),
                R.id.widget_action_gallery to
                    (WidgetLook.TEXT_GALLERY to R.string.widget_action_gallery),
                R.id.widget_action_voice to
                    (WidgetLook.TEXT_VOICE to R.string.widget_action_voice),
                R.id.widget_action_text to (WidgetLook.TEXT_TEXT to R.string.widget_action_text),
            )
    }
}

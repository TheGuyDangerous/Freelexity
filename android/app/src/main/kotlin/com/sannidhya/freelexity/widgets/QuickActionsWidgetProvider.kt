package com.sannidhya.freelexity.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import android.widget.RemoteViews
import com.sannidhya.freelexity.R
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * The quick actions widget: camera, gallery, voice and text buttons.
 *
 * It shows a row at one cell high and a 2 x 2 grid once the widget is resized taller.
 */
class QuickActionsWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (appWidgetId in appWidgetIds) {
            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            appWidgetManager.updateAppWidget(appWidgetId, buildViews(context, options))
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        appWidgetManager.updateAppWidget(appWidgetId, buildViews(context, newOptions))
    }

    private fun buildViews(context: Context, options: Bundle?): RemoteViews {
        // In portrait the widget is minWidth wide and maxHeight tall.
        val heightDp = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT) ?: 0
        val layout =
            if (heightDp >= GRID_MIN_HEIGHT_DP) {
                R.layout.widget_quick_actions_grid
            } else {
                R.layout.widget_quick_actions
            }
        return RemoteViews(context.packageName, layout).apply {
            for ((viewId, uri) in ACTIONS) {
                setOnClickPendingIntent(viewId, QuickActionUris.launch(context, uri))
            }
        }
    }

    private companion object {
        /** About two launcher rows: from here on a grid fits better than one row. */
        const val GRID_MIN_HEIGHT_DP = 140

        val ACTIONS =
            listOf(
                R.id.widget_action_camera to QuickActionUris.CAMERA,
                R.id.widget_action_gallery to QuickActionUris.GALLERY,
                R.id.widget_action_voice to QuickActionUris.VOICE,
                R.id.widget_action_text to QuickActionUris.SEARCH,
            )
    }
}

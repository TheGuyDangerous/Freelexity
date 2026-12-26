package com.sannidhya.freelexity.widgets

import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.widget.RemoteViews

class WidgetLook(private val context: Context, private val data: SharedPreferences) {
    private val saved = data.contains(DARK)
    private val dark = data.getString(DARK, null) == "true"

    fun text(key: String, fallback: Int): String =
        data.getString(key, null)?.takeIf { it.isNotBlank() } ?: context.getString(fallback)

    fun background(
        views: RemoteViews,
        viewId: Int,
        lightRes: Int,
        darkRes: Int,
    ) {
        if (!saved) return
        views.setInt(viewId, "setBackgroundResource", if (dark) darkRes else lightRes)
    }

    fun icon(views: RemoteViews, viewId: Int) {
        color(ON_SURFACE)?.let { views.setInt(viewId, "setColorFilter", it) }
    }

    fun hintText(views: RemoteViews, viewId: Int) {
        color(ON_SURFACE_VARIANT)?.let { views.setTextColor(viewId, it) }
    }

    private fun color(key: String): Int? {
        if (!saved) return null
        val value = data.getString(key, null) ?: return null
        return try {
            Color.parseColor(value)
        } catch (e: IllegalArgumentException) {
            null
        }
    }

    companion object {
        const val DARK = "widget_dark"
        const val ON_SURFACE = "widget_on_surface"
        const val ON_SURFACE_VARIANT = "widget_on_surface_variant"
        const val TEXT_SEARCH_HINT = "widget_text_search_hint"
        const val TEXT_CAMERA = "widget_text_camera"
        const val TEXT_GALLERY = "widget_text_gallery"
        const val TEXT_VOICE = "widget_text_voice"
        const val TEXT_TEXT = "widget_text_text"
    }
}

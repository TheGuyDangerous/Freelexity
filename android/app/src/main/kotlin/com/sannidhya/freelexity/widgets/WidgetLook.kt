package com.sannidhya.freelexity.widgets

import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.widget.RemoteViews

/**
 * The app's theme and language for the home screen widgets, as
 * lib/services/quick_actions/home_widget_sync.dart saves them in home_widget's preferences.
 *
 * Until the app has saved them (it has not run since the update), the layouts' own resources
 * stay: the phone's dark mode and language. Afterwards the widgets use the dark or light
 * drawables for the theme picked in the app, its scheme for icons and text, and the texts in
 * the language picked in the app. Only methods every Android version can call on a widget are
 * used: setBackgroundResource, setColorFilter and setTextColor.
 */
class WidgetLook(private val context: Context, private val data: SharedPreferences) {
    private val saved = data.contains(DARK)
    private val dark = data.getString(DARK, null) == "true"

    /** The saved text for [key], or the [fallback] resource in the phone's language. */
    fun text(key: String, fallback: Int): String =
        data.getString(key, null)?.takeIf { it.isNotBlank() } ?: context.getString(fallback)

    /** Gives [viewId] the [darkRes] or [lightRes] background, for the app's theme. */
    fun background(
        views: RemoteViews,
        viewId: Int,
        lightRes: Int,
        darkRes: Int,
    ) {
        if (!saved) return
        views.setInt(viewId, "setBackgroundResource", if (dark) darkRes else lightRes)
    }

    /** Colors the image of [viewId] with the app's onSurface color. */
    fun icon(views: RemoteViews, viewId: Int) {
        color(ON_SURFACE)?.let { views.setInt(viewId, "setColorFilter", it) }
    }

    /** Colors the text of [viewId] with the app's onSurfaceVariant color. */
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
        // The keys of HomeWidgetLook in Dart.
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

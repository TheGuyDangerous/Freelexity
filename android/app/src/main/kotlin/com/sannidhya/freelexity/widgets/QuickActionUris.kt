package com.sannidhya.freelexity.widgets

import android.app.PendingIntent
import android.content.Context
import android.net.Uri
import com.sannidhya.freelexity.MainActivity
import es.antonborri.home_widget.HomeWidgetLaunchIntent

/**
 * The URIs the home screen widgets open the app with.
 *
 * The Flutter side reads them with QuickActionRouter
 * (lib/services/quick_actions/quick_action_router.dart), so keep both lists in step.
 */
object QuickActionUris {
    const val SEARCH = "freelexity://search?focus=1"
    const val VOICE = "freelexity://voice"
    const val CAMERA = "freelexity://camera"
    const val GALLERY = "freelexity://gallery"

    /**
     * Opens the app with [uri]. home_widget hands the URI to Flutter, both when the tap starts
     * the app and when it is already running.
     */
    fun launch(context: Context, uri: String): PendingIntent =
        HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse(uri))
}

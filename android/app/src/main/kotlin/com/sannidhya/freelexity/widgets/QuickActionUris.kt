package com.sannidhya.freelexity.widgets

import android.app.ActivityOptions
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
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
     *
     * This is HomeWidgetLaunchIntent.getActivity plus CLEAR_TOP and SINGLE_TOP. Without them a
     * tap while the app's task shows another screen on top of MainActivity, such as a source
     * open in a Custom Tab or the camera, would start a second copy of the app on top of it.
     * With them that screen is closed and the running MainActivity (singleTop) gets the URI.
     */
    fun launch(context: Context, uri: String): PendingIntent {
        val intent =
            Intent(context, MainActivity::class.java).apply {
                action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION
                data = Uri.parse(uri)
                flags = Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            }
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            return PendingIntent.getActivity(context, 0, intent, flags)
        }
        // The same background activity start options as HomeWidgetLaunchIntent.
        val options = ActivityOptions.makeBasic()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.VANILLA_ICE_CREAM) {
            options.setPendingIntentCreatorBackgroundActivityStartMode(
                ActivityOptions.MODE_BACKGROUND_ACTIVITY_START_ALLOWED,
            )
        } else {
            options.setPendingIntentBackgroundActivityStartMode(
                ActivityOptions.MODE_BACKGROUND_ACTIVITY_START_ALLOWED,
            )
        }
        return PendingIntent.getActivity(context, 0, intent, flags, options.toBundle())
    }
}

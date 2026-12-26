package com.sannidhya.freelexity

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.os.SystemClock
import android.provider.Settings
import android.util.Log
import com.bbflight.background_downloader.BDPlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterActivityLaunchConfigs.BackgroundMode
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class AssistantActivity : FlutterActivity() {
    private var channel: MethodChannel? = null

    private var startedAt = 0L

    override fun onCreate(savedInstanceState: Bundle?) {
        startedAt = SystemClock.elapsedRealtime()
        super.onCreate(savedInstanceState)
    }

    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        val shownAfter = SystemClock.elapsedRealtime() - startedAt
        Log.i(TAG, "Voice overlay drawn $shownAfter ms after it was started")
        reportFullyDrawn()
    }

    override fun getDartEntrypointFunctionName(): String = "assistantMain"

    override fun getInitialRoute(): String = routeFor(intent)

    override fun getBackgroundMode(): BackgroundMode = BackgroundMode.transparent

    override fun shouldHandleDeeplinking(): Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.remove(BDPlugin::class.java)
        DeviceConditionsChannel.register(flutterEngine, this)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).also {
            it.setMethodCallHandler { call, result ->
                when (call.method) {
                    "finish" -> {
                        finish()
                        result.success(null)
                    }
                    "openAppSettings" -> {
                        openAppSettings()
                        result.success(null)
                    }
                    "openApp" -> {
                        openApp()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel?.setMethodCallHandler(null)
        channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        channel?.invokeMethod("relaunch", routeFor(intent))
    }

    private fun openAppSettings() {
        startActivity(
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", packageName, null),
            ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        )
    }

    private fun openApp() {
        packageManager.getLaunchIntentForPackage(packageName)?.let { launch ->
            startActivity(launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        }
        finish()
    }

    companion object {
        private const val TAG = "FreelexityAssistant"

        const val CHANNEL = "com.sannidhya.freelexity/assistant"

        fun routeFor(intent: Intent?): String {
            val source = when (intent?.action) {
                Intent.ACTION_ASSIST -> "assist"
                Intent.ACTION_VOICE_COMMAND -> "voice_command"
                else -> "unknown"
            }
            val keyboard =
                intent?.getBooleanExtra(Intent.EXTRA_ASSIST_INPUT_HINT_KEYBOARD, false) == true
            return "/assistant?source=$source" + if (keyboard) "&input=keyboard" else ""
        }
    }
}

package com.sannidhya.freelexity

import android.app.role.RoleManager
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Intent
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The voice assistant page in Settings (lib/services/voice_assistant/assistant_setup.dart).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ASSISTANT_SETUP_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isDefaultAssistant" -> result.success(isDefaultAssistant())
                    "openAssistantSettings" -> result.success(openAssistantSettings())
                    else -> result.notImplemented()
                }
            }
    }

    /** Whether the user picked Freelexity as the digital assistant app. */
    private fun isDefaultAssistant(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val roles = getSystemService(RoleManager::class.java) ?: return false
            return roles.isRoleAvailable(RoleManager.ROLE_ASSISTANT) &&
                roles.isRoleHeld(RoleManager.ROLE_ASSISTANT)
        }
        // Before Android 10 the choice is the "assistant" secure setting.
        val assistant = Settings.Secure.getString(contentResolver, "assistant") ?: return false
        return ComponentName.unflattenFromString(assistant)?.packageName == packageName
    }

    /**
     * Opens the screen where the digital assistant app is picked. Phones name it differently,
     * so this falls back to the default apps list and then to the settings app.
     */
    private fun openAssistantSettings(): Boolean {
        val screens =
            listOf(
                Settings.ACTION_VOICE_INPUT_SETTINGS,
                Settings.ACTION_MANAGE_DEFAULT_APPS_SETTINGS,
                Settings.ACTION_SETTINGS,
            )
        for (action in screens) {
            try {
                startActivity(Intent(action).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                return true
            } catch (e: ActivityNotFoundException) {
                // Try the next one.
            }
        }
        return false
    }

    companion object {
        /** Must match AssistantSetup.channelName in Dart. */
        const val ASSISTANT_SETUP_CHANNEL = "com.sannidhya.freelexity/assistant_setup"
    }
}

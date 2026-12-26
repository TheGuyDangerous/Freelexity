package com.sannidhya.freelexity

import android.app.LocaleManager
import android.app.role.RoleManager
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Intent
import android.os.Build
import android.os.LocaleList
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        DeviceConditionsChannel.register(flutterEngine, this)
        // The voice assistant page in Settings (lib/services/voice_assistant/assistant_setup.dart).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ASSISTANT_SETUP_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isDefaultAssistant" -> result.success(isDefaultAssistant())
                    "openAssistantSettings" -> result.success(openAssistantSettings())
                    else -> result.notImplemented()
                }
            }
        // The app's language in Android's settings (lib/l10n/android_app_locale.dart).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, APP_LOCALE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getApplicationLocale" -> result.success(applicationLocale())
                    "setApplicationLocale" -> {
                        setApplicationLocale(call.arguments as String?)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /** The language picked for the app in Android 13+ settings, or null to follow the phone. */
    private fun applicationLocale(): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return null
        val locales = getSystemService(LocaleManager::class.java)?.applicationLocales
        if (locales == null || locales.isEmpty) return null
        return locales.get(0).toLanguageTag()
    }

    /** Sets the app's language in Android 13+ settings; null follows the phone again. */
    private fun setApplicationLocale(languageTag: String?) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return
        val manager = getSystemService(LocaleManager::class.java) ?: return
        manager.applicationLocales =
            if (languageTag.isNullOrEmpty()) {
                LocaleList.getEmptyLocaleList()
            } else {
                LocaleList.forLanguageTags(languageTag)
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

        /** Must match AndroidAppLocale.channelName in Dart. */
        const val APP_LOCALE_CHANNEL = "com.sannidhya.freelexity/app_locale"
    }
}

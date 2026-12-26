package com.sannidhya.freelexity

import android.app.LocaleManager
import android.app.role.RoleManager
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Intent
import android.os.Build
import android.os.LocaleList
import android.provider.Settings
import com.bbflight.background_downloader.BDPlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        BDPlugin.firstBackgroundChannel = null
        super.configureFlutterEngine(flutterEngine)
        DeviceConditionsChannel.register(flutterEngine, this)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ASSISTANT_SETUP_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isDefaultAssistant" -> result.success(isDefaultAssistant())
                    "openAssistantSettings" -> result.success(openAssistantSettings())
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, APP_LOCALE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getApplicationLocale" -> result.success(applicationLocale())
                    "setApplicationLocale" ->
                        result.success(setApplicationLocale(call.arguments as String?))
                    else -> result.notImplemented()
                }
            }
    }

    private fun applicationLocale(): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return null
        val locales = getSystemService(LocaleManager::class.java)?.applicationLocales
        if (locales == null || locales.isEmpty) return null
        return locales.get(0).toLanguageTag()
    }

    private fun setApplicationLocale(languageTag: String?): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return false
        val manager = getSystemService(LocaleManager::class.java) ?: return false
        manager.applicationLocales =
            if (languageTag.isNullOrEmpty()) {
                LocaleList.getEmptyLocaleList()
            } else {
                LocaleList.forLanguageTags(languageTag)
            }
        return true
    }

    private fun isDefaultAssistant(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val roles = getSystemService(RoleManager::class.java) ?: return false
            return roles.isRoleAvailable(RoleManager.ROLE_ASSISTANT) &&
                roles.isRoleHeld(RoleManager.ROLE_ASSISTANT)
        }
        val assistant = Settings.Secure.getString(contentResolver, "assistant") ?: return false
        return ComponentName.unflattenFromString(assistant)?.packageName == packageName
    }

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
            } catch (e: ActivityNotFoundException) {}
        }
        return false
    }

    companion object {
        const val ASSISTANT_SETUP_CHANNEL = "com.sannidhya.freelexity/assistant_setup"

        const val APP_LOCALE_CHANNEL = "com.sannidhya.freelexity/app_locale"
    }
}

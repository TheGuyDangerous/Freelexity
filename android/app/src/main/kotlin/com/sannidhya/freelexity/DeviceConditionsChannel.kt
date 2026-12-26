package com.sannidhya.freelexity

import android.content.Context
import android.os.Build
import android.os.PowerManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

object DeviceConditionsChannel {
    const val NAME = "com.sannidhya.freelexity/device"

    fun register(flutterEngine: FlutterEngine, context: Context) {
        val appContext = context.applicationContext
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, NAME).setMethodCallHandler {
            call,
            result ->
            when (call.method) {
                "conditions" -> result.success(conditions(appContext))
                else -> result.notImplemented()
            }
        }
    }

    private fun conditions(context: Context): Map<String, Any> {
        val power = context.getSystemService(Context.POWER_SERVICE) as PowerManager?
        val thermal =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) power?.currentThermalStatus ?: 0
            else 0
        return mapOf(
            "thermal" to thermal,
            "batterySaver" to (power?.isPowerSaveMode == true),
        )
    }
}

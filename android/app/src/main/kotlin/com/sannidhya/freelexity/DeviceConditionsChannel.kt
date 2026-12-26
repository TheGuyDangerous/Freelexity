package com.sannidhya.freelexity

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Build
import android.os.PowerManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * The phone's temperature and battery for on-device models
 * (lib/services/llm/on_device/device_conditions.dart). Both activities register it, since the
 * assistant overlay summarizes in its own Flutter engine.
 */
object DeviceConditionsChannel {
    /** Must match DeviceConditionsReader.channelName in Dart. */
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
        // THERMAL_STATUS_NONE (0) to THERMAL_STATUS_SHUTDOWN (6), as the Dart enum.
        val thermal =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) power?.currentThermalStatus ?: 0
            else 0
        val battery = context.getSystemService(Context.BATTERY_SERVICE) as BatteryManager?
        val level = battery?.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY) ?: -1
        val status =
            context
                .registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
                ?.getIntExtra(BatteryManager.EXTRA_STATUS, -1) ?: -1
        val charging =
            status == BatteryManager.BATTERY_STATUS_CHARGING ||
                status == BatteryManager.BATTERY_STATUS_FULL
        return mapOf(
            "thermal" to thermal,
            "batterySaver" to (power?.isPowerSaveMode == true),
            "batteryLevel" to level,
            "charging" to charging,
        )
    }
}

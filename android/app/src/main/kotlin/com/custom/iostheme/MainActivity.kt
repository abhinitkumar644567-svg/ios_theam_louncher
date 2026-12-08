package com.custom.iostheme

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.custom.iostheme/device_control"
    private lateinit var controlBridge: SystemControlBridge

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        controlBridge = SystemControlBridge(this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getBrightness" -> {
                    result.success(controlBridge.getScreenBrightness())
                }
                "setBrightness" -> {
                    val value = call.argument<Double>("value") ?: 0.5
                    val success = controlBridge.setScreenBrightness(value.toFloat())
                    result.success(success)
                }
                "getVolume" -> {
                    result.success(controlBridge.getMediaVolume())
                }
                "setVolume" -> {
                    val value = call.argument<Double>("value") ?: 0.5
                    controlBridge.setMediaVolume(value.toFloat())
                    result.success(true)
                }
                "toggleFlashlight" -> {
                    val state = call.argument<Boolean>("state") ?: false
                    result.success(controlBridge.toggleFlashlight(state))
                }
                "openWifiPanel" -> {
                    controlBridge.openWifiSettings()
                    result.success(true)
                }
                "openBluetoothSettings" -> {
                    controlBridge.openBluetoothSettings()
                    result.success(true)
                }
                "getBatteryLevel" -> {
                    result.success(controlBridge.getBatteryLevel())
                }
                "startOverlayService" -> {
                    startControlCenterOverlay()
                    result.success(true)
                }
                "requestWriteSettings" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.System.canWrite(this)) {
                        val intent = Intent(Settings.ACTION_MANAGE_WRITE_SETTINGS)
                        intent.data = Uri.parse("package:$packageName")
                        startActivity(intent)
                    }
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun startControlCenterOverlay() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && Settings.canDrawOverlays(this)) {
            val intent = Intent(this, OverlayService::class.java)
            startService(intent)
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val intent = Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName"))
            startActivity(intent)
        }
    }

    // होम स्क्रीन पर Back बटन दबाने से ऐप बंद न हो
    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        // Do nothing on home screen
    }
}

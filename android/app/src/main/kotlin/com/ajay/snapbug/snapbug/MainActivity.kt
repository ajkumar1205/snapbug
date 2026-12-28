package com.ajay.snapbug.snapbug

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private var eventSink: EventChannel.EventSink? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        extractCaptureFromIntent(intent, emitOnly = false)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        extractCaptureFromIntent(intent, emitOnly = true)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getStatus" -> result.success(buildStatusMap())
                    "requestOverlayPermission" -> {
                        val intent = Intent(
                            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                            Uri.parse("package:$packageName"),
                        ).apply { flags = Intent.FLAG_ACTIVITY_NEW_TASK }
                        startActivity(intent)
                        result.success(true)
                    }
                    "openAccessibilitySettings" -> {
                        val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK
                        }
                        startActivity(intent)
                        result.success(true)
                    }
                    "openAppInfo" -> {
                        val intent = Intent(
                            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                            Uri.parse("package:$packageName"),
                        ).apply { flags = Intent.FLAG_ACTIVITY_NEW_TASK }
                        startActivity(intent)
                        result.success(true)
                    }
                    "requestIgnoreBatteryOptimization" -> {
                        try {
                            val intent = Intent(
                                Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                                Uri.parse("package:$packageName"),
                            ).apply { flags = Intent.FLAG_ACTIVITY_NEW_TASK }
                            startActivity(intent)
                        } catch (_: Throwable) {
                            val fallback = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).apply {
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK
                            }
                            startActivity(fallback)
                        }
                        result.success(true)
                    }
                    "startBall" -> {
                        if (!Settings.canDrawOverlays(this)) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        val serviceIntent = Intent(this, AssistiveBallService::class.java)
                        ContextCompat.startForegroundService(this, serviceIntent)
                        result.success(true)
                    }
                    "stopBall" -> {
                        val serviceIntent = Intent(this, AssistiveBallService::class.java)
                        stopService(serviceIntent)
                        result.success(true)
                    }
                    "getPendingCapture" -> {
                        val pending = CaptureStore.consumePendingCapture()
                        result.success(pending?.toMap())
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    CaptureStore.setEventListener { payload ->
                        eventSink?.success(payload)
                    }
                }

                override fun onCancel(arguments: Any?) {
                    CaptureStore.setEventListener(null)
                    eventSink = null
                }
            })
    }

    override fun onDestroy() {
        CaptureStore.setEventListener(null)
        eventSink = null
        super.onDestroy()
    }

    private fun extractCaptureFromIntent(intent: Intent?, emitOnly: Boolean) {
        if (intent == null) return
        val path = intent.getStringExtra(CaptureStore.EXTRA_CAPTURE_PATH) ?: return
        val pkg = intent.getStringExtra(CaptureStore.EXTRA_PACKAGE_NAME) ?: ""
        val capturedAt = intent.getLongExtra(CaptureStore.EXTRA_CAPTURED_AT, System.currentTimeMillis())

        intent.removeExtra(CaptureStore.EXTRA_CAPTURE_PATH)
        intent.removeExtra(CaptureStore.EXTRA_PACKAGE_NAME)
        intent.removeExtra(CaptureStore.EXTRA_CAPTURED_AT)

        if (!emitOnly) {
            // Cold start: Flutter will consume via getPendingCapture after mounting.
            val pending = CaptureStore.consumePendingCapture()
            if (pending == null || pending.imagePath != path) {
                CaptureStore.publishCapture(PendingCapture(path, pkg, capturedAt))
            } else {
                // Re-publish so cold-start consume sees it.
                CaptureStore.publishCapture(pending)
            }
        }
        // On warm start, AssistiveBallService already published via CaptureStore.publishCapture(...)
    }

    private fun buildStatusMap(): Map<String, Any> {
        val overlayGranted = Settings.canDrawOverlays(this)
        val accessibilityEnabled = SnapBugAccessibilityService.isConnected()
        val micGranted = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.RECORD_AUDIO,
        ) == PackageManager.PERMISSION_GRANTED
        val notificationsGranted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.POST_NOTIFICATIONS,
            ) == PackageManager.PERMISSION_GRANTED
        } else {
            true
        }
        val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        val batteryIgnored = powerManager.isIgnoringBatteryOptimizations(packageName)

        return mapOf(
            "overlayGranted" to overlayGranted,
            "accessibilityEnabled" to accessibilityEnabled,
            "micGranted" to micGranted,
            "notificationsGranted" to notificationsGranted,
            "batteryOptimizationIgnored" to batteryIgnored,
            "ballRunning" to CaptureStore.isBallRunning,
            "sdkInt" to Build.VERSION.SDK_INT,
            "deviceModel" to "${Build.MANUFACTURER} ${Build.MODEL}".trim(),
            "osVersion" to "Android ${Build.VERSION.RELEASE}",
        )
    }

    companion object {
        private const val METHOD_CHANNEL = "com.ajay.snapbug/assistive"
        private const val EVENT_CHANNEL = "com.ajay.snapbug/events"
    }
}

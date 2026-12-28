package com.ajay.snapbug.snapbug

import android.accessibilityservice.AccessibilityService
import android.graphics.Bitmap
import android.os.Build
import android.view.Display
import android.view.accessibility.AccessibilityEvent
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.Executors

class SnapBugAccessibilityService : AccessibilityService() {

    private val ioExecutor = Executors.newSingleThreadExecutor()

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        if (event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return
        val pkg = event.packageName?.toString() ?: return
        if (pkg.isBlank()) return
        if (pkg == applicationContext.packageName) return
        if (pkg == "com.android.systemui" || pkg == "android") return
        CaptureStore.lastForegroundPackage = pkg
    }

    override fun onInterrupt() {
        // No-op
    }

    override fun onDestroy() {
        if (instance === this) {
            instance = null
        }
        ioExecutor.shutdown()
        super.onDestroy()
    }

    fun captureScreen(onResult: (filePath: String?, packageName: String, error: String?) -> Unit) {
        val detectedPackage = CaptureStore.lastForegroundPackage
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            onResult(null, detectedPackage, "Instant screenshot capture requires Android 11 (API 30) or higher.")
            return
        }

        try {
            takeScreenshot(
                Display.DEFAULT_DISPLAY,
                mainExecutor,
                object : TakeScreenshotCallback {
                    override fun onSuccess(screenshot: ScreenshotResult) {
                        val hardwareBuffer = screenshot.hardwareBuffer
                        val colorSpace = screenshot.colorSpace
                        ioExecutor.execute {
                            var wrappedBitmap: Bitmap? = null
                            var softwareBitmap: Bitmap? = null
                            try {
                                wrappedBitmap = Bitmap.wrapHardwareBuffer(hardwareBuffer, colorSpace)
                                if (wrappedBitmap == null) {
                                    mainExecutor.execute {
                                        onResult(null, detectedPackage, "Unable to decode captured screen buffer.")
                                    }
                                    return@execute
                                }
                                softwareBitmap = wrappedBitmap.copy(Bitmap.Config.ARGB_8888, false)
                                val capturesDir = File(cacheDir, "captures").apply { mkdirs() }
                                val outFile = File(capturesDir, "capture_${System.currentTimeMillis()}.png")
                                FileOutputStream(outFile).use { stream ->
                                    softwareBitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
                                }
                                mainExecutor.execute {
                                    onResult(outFile.absolutePath, detectedPackage, null)
                                }
                            } catch (e: Throwable) {
                                mainExecutor.execute {
                                    onResult(null, detectedPackage, e.message ?: "Failed to save screenshot.")
                                }
                            } finally {
                                softwareBitmap?.recycle()
                                wrappedBitmap?.recycle()
                                hardwareBuffer.close()
                            }
                        }
                    }

                    override fun onFailure(errorCode: Int) {
                        val message = when (errorCode) {
                            ERROR_TAKE_SCREENSHOT_INTERNAL_ERROR ->
                                "System screenshot error. The current screen may be protected (FLAG_SECURE)."
                            ERROR_TAKE_SCREENSHOT_NO_ACCESSIBILITY_ACCESS ->
                                "Accessibility screenshot permission is not active. Please re-enable SnapBug Capture Service."
                            ERROR_TAKE_SCREENSHOT_INTERVAL_TIME_SHORT ->
                                "Capture requested too quickly. Please wait a moment and try again."
                            ERROR_TAKE_SCREENSHOT_INVALID_DISPLAY ->
                                "Invalid display target for screenshot."
                            ERROR_TAKE_SCREENSHOT_INVALID_WINDOW ->
                                "Cannot capture the current window."
                            else -> "Screenshot failed (code $errorCode). Screen may block captures."
                        }
                        onResult(null, detectedPackage, message)
                    }
                },
            )
        } catch (e: SecurityException) {
            onResult(null, detectedPackage, "Permission denied while taking screenshot. Please re-enable Accessibility Service.")
        } catch (e: Throwable) {
            onResult(null, detectedPackage, e.message ?: "Unexpected capture failure.")
        }
    }

    companion object {
        @Volatile
        var instance: SnapBugAccessibilityService? = null
            private set

        fun isConnected(): Boolean = instance != null
    }
}

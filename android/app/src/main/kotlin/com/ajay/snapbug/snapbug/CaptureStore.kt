package com.ajay.snapbug.snapbug

import android.os.Handler
import android.os.Looper

data class PendingCapture(
    val imagePath: String,
    val packageName: String,
    val capturedAtMillis: Long,
) {
    fun toMap(): Map<String, Any> = mapOf(
        "imagePath" to imagePath,
        "packageName" to packageName,
        "capturedAtMillis" to capturedAtMillis,
    )
}

object CaptureStore {
    const val EXTRA_CAPTURE_PATH = "extra_capture_path"
    const val EXTRA_PACKAGE_NAME = "extra_package_name"
    const val EXTRA_CAPTURED_AT = "extra_captured_at"

    private val mainHandler = Handler(Looper.getMainLooper())

    @Volatile
    var lastForegroundPackage: String = ""

    @Volatile
    var isBallRunning: Boolean = false
        private set

    @Volatile
    private var pendingCapture: PendingCapture? = null

    private var eventListener: ((Map<String, Any>) -> Unit)? = null

    fun setEventListener(listener: ((Map<String, Any>) -> Unit)?) {
        eventListener = listener
    }

    fun updateBallRunning(running: Boolean) {
        isBallRunning = running
        emitEvent(
            mapOf(
                "type" to "ballState",
                "ballRunning" to running,
            )
        )
    }

    fun publishCapture(capture: PendingCapture) {
        pendingCapture = capture
        emitEvent(
            mapOf(
                "type" to "capture",
                "imagePath" to capture.imagePath,
                "packageName" to capture.packageName,
                "capturedAtMillis" to capture.capturedAtMillis,
            )
        )
    }

    fun consumePendingCapture(): PendingCapture? {
        val current = pendingCapture
        pendingCapture = null
        return current
    }

    fun clearPendingCapture() {
        pendingCapture = null
    }

    private fun emitEvent(payload: Map<String, Any>) {
        mainHandler.post {
            eventListener?.invoke(payload)
        }
    }
}

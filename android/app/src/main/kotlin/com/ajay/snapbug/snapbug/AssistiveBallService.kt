package com.ajay.snapbug.snapbug

import android.animation.ValueAnimator
import android.annotation.SuppressLint
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.Settings
import android.util.DisplayMetrics
import android.util.TypedValue
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.view.WindowManager
import android.view.animation.DecelerateInterpolator
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.Toast
import androidx.core.app.NotificationCompat
import kotlin.math.abs

class AssistiveBallService : Service() {

    private lateinit var windowManager: WindowManager
    private lateinit var prefs: SharedPreferences
    private val mainHandler = Handler(Looper.getMainLooper())

    private var ballView: FrameLayout? = null
    private var ballParams: WindowManager.LayoutParams? = null
    private var menuView: LinearLayout? = null
    private var menuParams: WindowManager.LayoutParams? = null
    private var isMenuOpen = false
    private var isCapturing = false

    private val ballSizePx: Int by lazy { dp(56) }
    private val edgeMarginPx: Int by lazy { dp(10) }

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        createNotificationChannel()
        startForegroundCompat()
        if (!Settings.canDrawOverlays(this)) {
            Toast.makeText(this, "Enable 'Display over other apps' for SnapBug first.", Toast.LENGTH_LONG).show()
            stopSelf()
            return
        }
        setupBallView()
        CaptureStore.updateBallRunning(true)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> {
                stopSelf()
                return START_NOT_STICKY
            }
            ACTION_CAPTURE -> {
                performCaptureFlow()
            }
        }
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        mainHandler.removeCallbacksAndMessages(null)
        removeMenuView()
        removeBallView()
        CaptureStore.updateBallRunning(false)
        super.onDestroy()
    }

    private fun startForegroundCompat() {
        val notification = buildNotification()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun createNotificationChannel() {
        val channel = NotificationChannel(
            CHANNEL_ID,
            "SnapBug Assistive Ball",
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = "Keeps the floating QA capture button active over other apps."
            setShowBadge(false)
        }
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.createNotificationChannel(channel)
    }

    private fun buildNotification(): Notification {
        val openIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        val openPending = PendingIntent.getActivity(
            this,
            0,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val captureIntent = Intent(this, AssistiveBallService::class.java).apply {
            action = ACTION_CAPTURE
        }
        val capturePending = PendingIntent.getService(
            this,
            1,
            captureIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val stopIntent = Intent(this, AssistiveBallService::class.java).apply {
            action = ACTION_STOP
        }
        val stopPending = PendingIntent.getService(
            this,
            2,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_snapbug_ball)
            .setContentTitle("SnapBug assistive ball active")
            .setContentText("Tap the floating ball or Capture to document an issue")
            .setOngoing(true)
            .setSilent(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setContentIntent(openPending)
            .addAction(R.drawable.ic_capture, "Capture", capturePending)
            .addAction(R.drawable.ic_close, "Stop", stopPending)
            .build()
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun setupBallView() {
        val (screenW, screenH) = getScreenSize()
        val dockRight = prefs.getBoolean(KEY_DOCK_RIGHT, true)
        val savedY = prefs.getInt(KEY_POS_Y, screenH / 3).coerceIn(dp(80), (screenH - ballSizePx - dp(80)).coerceAtLeast(dp(80)))
        val startX = if (dockRight) screenW - ballSizePx - edgeMarginPx else edgeMarginPx

        val outerBg = GradientDrawable().apply {
            shape = GradientDrawable.OVAL
            setColor(Color.parseColor("#E6141824"))
            setStroke(dp(2), Color.parseColor("#FFFFB020"))
        }

        val innerDot = FrameLayout(this).apply {
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.parseColor("#33FFB020"))
            }
            val icon = ImageView(this@AssistiveBallService).apply {
                setImageResource(R.drawable.ic_snapbug_ball)
                setColorFilter(Color.parseColor("#FFFFB020"))
                setPadding(dp(11), dp(11), dp(11), dp(11))
            }
            addView(
                icon,
                FrameLayout.LayoutParams(
                    FrameLayout.LayoutParams.MATCH_PARENT,
                    FrameLayout.LayoutParams.MATCH_PARENT,
                ),
            )
        }

        val container = FrameLayout(this).apply {
            background = outerBg
            elevation = dp(8).toFloat()
            alpha = IDLE_ALPHA
            val pad = dp(4)
            setPadding(pad, pad, pad, pad)
            addView(
                innerDot,
                FrameLayout.LayoutParams(
                    FrameLayout.LayoutParams.MATCH_PARENT,
                    FrameLayout.LayoutParams.MATCH_PARENT,
                ),
            )
        }

        val params = WindowManager.LayoutParams(
            ballSizePx,
            ballSizePx,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            x = startX
            y = savedY
        }

        val touchSlop = ViewConfiguration.get(this).scaledTouchSlop
        var initialX = 0
        var initialY = 0
        var initialTouchX = 0f
        var initialTouchY = 0f
        var isDragging = false

        container.setOnTouchListener { _, event ->
            when (event.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    container.alpha = 1f
                    initialX = params.x
                    initialY = params.y
                    initialTouchX = event.rawX
                    initialTouchY = event.rawY
                    isDragging = false
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    val dx = (event.rawX - initialTouchX).toInt()
                    val dy = (event.rawY - initialTouchY).toInt()
                    if (!isDragging && (abs(dx) > touchSlop || abs(dy) > touchSlop)) {
                        isDragging = true
                        if (isMenuOpen) closeMenu()
                    }
                    if (isDragging) {
                        val (w, h) = getScreenSize()
                        params.x = (initialX + dx).coerceIn(0, (w - ballSizePx).coerceAtLeast(0))
                        params.y = (initialY + dy).coerceIn(dp(24), (h - ballSizePx - dp(24)).coerceAtLeast(dp(24)))
                        safeUpdateLayout(container, params)
                    }
                    true
                }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                    if (isDragging) {
                        snapToNearestEdge(container, params)
                        scheduleIdleDim()
                    } else {
                        performHaptic()
                        toggleMenu()
                    }
                    true
                }
                else -> false
            }
        }

        try {
            windowManager.addView(container, params)
            ballView = container
            ballParams = params
        } catch (e: Throwable) {
            Toast.makeText(this, "Could not show floating ball: ${e.message}", Toast.LENGTH_LONG).show()
            stopSelf()
        }
    }

    private fun toggleMenu() {
        if (isMenuOpen) {
            closeMenu()
        } else {
            openMenu()
        }
    }

    private fun openMenu() {
        val anchorParams = ballParams ?: return
        val ball = ballView ?: return
        ball.alpha = 1f
        removeMenuView()

        val (screenW, screenH) = getScreenSize()
        val isOnRight = (anchorParams.x + ballSizePx / 2) > (screenW / 2)

        val pill = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(8), dp(6), dp(8), dp(6))
            elevation = dp(10).toFloat()
            background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = dp(28).toFloat()
                setColor(Color.parseColor("#F2141824"))
                setStroke(dp(1), Color.parseColor("#44FFFFFF"))
            }
        }

        val captureBtn = createActionChip(
            iconRes = R.drawable.ic_capture,
            tintHex = "#FF11131A",
            bgHex = "#FFFFB020",
        ) {
            performHaptic()
            performCaptureFlow()
        }

        val homeBtn = createActionChip(
            iconRes = R.drawable.ic_home,
            tintHex = "#FFFFFFFF",
            bgHex = "#FF2A3142",
        ) {
            performHaptic()
            closeMenu()
            openMainApp()
        }

        val closeBtn = createActionChip(
            iconRes = R.drawable.ic_close,
            tintHex = "#FFFF6B6B",
            bgHex = "#FF2A3142",
        ) {
            performHaptic()
            stopSelf()
        }

        pill.addView(captureBtn, chipParams(endMarginDp = 6))
        pill.addView(homeBtn, chipParams(endMarginDp = 6))
        pill.addView(closeBtn, chipParams(endMarginDp = 0))

        val estimatedMenuWidth = dp(164)
        val menuHeight = dp(52)
        val targetX = if (isOnRight) {
            (anchorParams.x - estimatedMenuWidth - dp(8)).coerceAtLeast(edgeMarginPx)
        } else {
            (anchorParams.x + ballSizePx + dp(8)).coerceAtMost((screenW - estimatedMenuWidth - edgeMarginPx).coerceAtLeast(edgeMarginPx))
        }
        val targetY = (anchorParams.y + (ballSizePx - menuHeight) / 2)
            .coerceIn(dp(24), (screenH - menuHeight - dp(24)).coerceAtLeast(dp(24)))

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            x = targetX
            y = targetY
        }

        try {
            windowManager.addView(pill, params)
            menuView = pill
            menuParams = params
            isMenuOpen = true
        } catch (_: Throwable) {
            // Ignore transient attach errors
        }
    }

    private fun closeMenu() {
        removeMenuView()
        isMenuOpen = false
        scheduleIdleDim()
    }

    private fun createActionChip(iconRes: Int, tintHex: String, bgHex: String, onClick: () -> Unit): ImageView {
        return ImageView(this).apply {
            setImageResource(iconRes)
            setColorFilter(Color.parseColor(tintHex))
            setPadding(dp(10), dp(10), dp(10), dp(10))
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.parseColor(bgHex))
            }
            setOnClickListener { onClick() }
        }
    }

    private fun chipParams(endMarginDp: Int): LinearLayout.LayoutParams {
        return LinearLayout.LayoutParams(dp(40), dp(40)).apply {
            marginEnd = dp(endMarginDp)
        }
    }

    private fun performCaptureFlow() {
        if (isCapturing) return
        closeMenu()

        val accessibility = SnapBugAccessibilityService.instance
        if (accessibility == null) {
            Toast.makeText(
                this,
                "Enable 'SnapBug Capture Service' in Accessibility Settings first.",
                Toast.LENGTH_LONG,
            ).show()
            val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK
            }
            startActivity(intent)
            return
        }

        isCapturing = true
        ballView?.visibility = View.INVISIBLE

        mainHandler.postDelayed({
            accessibility.captureScreen { filePath, packageName, error ->
                isCapturing = false
                ballView?.visibility = View.VISIBLE
                scheduleIdleDim()

                if (filePath != null) {
                    val now = System.currentTimeMillis()
                    val capture = PendingCapture(
                        imagePath = filePath,
                        packageName = packageName,
                        capturedAtMillis = now,
                    )
                    CaptureStore.publishCapture(capture)
                    openMainApp(capture)
                } else {
                    Toast.makeText(
                        this,
                        error ?: "Unable to capture this screen.",
                        Toast.LENGTH_LONG,
                    ).show()
                }
            }
        }, 180L)
    }

    private fun openMainApp(capture: PendingCapture? = null) {
        val intent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_SINGLE_TOP or
                Intent.FLAG_ACTIVITY_CLEAR_TOP
            if (capture != null) {
                putExtra(CaptureStore.EXTRA_CAPTURE_PATH, capture.imagePath)
                putExtra(CaptureStore.EXTRA_PACKAGE_NAME, capture.packageName)
                putExtra(CaptureStore.EXTRA_CAPTURED_AT, capture.capturedAtMillis)
            }
        }
        startActivity(intent)
    }

    private fun snapToNearestEdge(view: View, params: WindowManager.LayoutParams) {
        val (screenW, _) = getScreenSize()
        val dockRight = (params.x + ballSizePx / 2) > (screenW / 2)
        val endX = if (dockRight) screenW - ballSizePx - edgeMarginPx else edgeMarginPx

        prefs.edit()
            .putBoolean(KEY_DOCK_RIGHT, dockRight)
            .putInt(KEY_POS_Y, params.y)
            .apply()

        val animator = ValueAnimator.ofInt(params.x, endX).apply {
            duration = 180L
            interpolator = DecelerateInterpolator()
            addUpdateListener { anim ->
                params.x = anim.animatedValue as Int
                safeUpdateLayout(view, params)
            }
        }
        animator.start()
    }

    private fun scheduleIdleDim() {
        mainHandler.removeCallbacks(dimRunnable)
        if (!isMenuOpen) {
            mainHandler.postDelayed(dimRunnable, 2200L)
        }
    }

    private val dimRunnable = Runnable {
        if (!isMenuOpen) {
            ballView?.animate()?.alpha(IDLE_ALPHA)?.setDuration(250L)?.start()
        }
    }

    private fun safeUpdateLayout(view: View, params: WindowManager.LayoutParams) {
        try {
            if (view.isAttachedToWindow) {
                windowManager.updateViewLayout(view, params)
            }
        } catch (_: Throwable) {
            // Ignore race if view was detached
        }
    }

    private fun removeBallView() {
        ballView?.let { view ->
            try {
                windowManager.removeView(view)
            } catch (_: Throwable) {
                // Ignore if already removed
            }
        }
        ballView = null
        ballParams = null
    }

    private fun removeMenuView() {
        menuView?.let { view ->
            try {
                windowManager.removeView(view)
            } catch (_: Throwable) {
                // Ignore if already removed
            }
        }
        menuView = null
        menuParams = null
    }

    private fun getScreenSize(): Pair<Int, Int> {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val bounds = windowManager.currentWindowMetrics.bounds
            Pair(bounds.width(), bounds.height())
        } else {
            val metrics = DisplayMetrics()
            @Suppress("DEPRECATION")
            windowManager.defaultDisplay.getMetrics(metrics)
            Pair(metrics.widthPixels, metrics.heightPixels)
        }
    }

    private fun performHaptic() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val vm = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
                vm.defaultVibrator.vibrate(VibrationEffect.createOneShot(18, VibrationEffect.DEFAULT_AMPLITUDE))
            } else {
                @Suppress("DEPRECATION")
                val v = getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
                v.vibrate(VibrationEffect.createOneShot(18, VibrationEffect.DEFAULT_AMPLITUDE))
            }
        } catch (_: Throwable) {
            // Optional haptic
        }
    }

    private fun dp(value: Int): Int {
        return TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP,
            value.toFloat(),
            resources.displayMetrics,
        ).toInt()
    }

    companion object {
        const val CHANNEL_ID = "snapbug_assistive_ball"
        const val NOTIFICATION_ID = 4107
        const val ACTION_STOP = "com.ajay.snapbug.action.STOP"
        const val ACTION_CAPTURE = "com.ajay.snapbug.action.CAPTURE"

        private const val PREFS_NAME = "snapbug_ball_prefs"
        private const val KEY_DOCK_RIGHT = "dock_right"
        private const val KEY_POS_Y = "pos_y"
        private const val IDLE_ALPHA = 0.72f
    }
}

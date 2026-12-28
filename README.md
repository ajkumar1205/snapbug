# SnapBug — Assistive QA Bug Collector (Android)

SnapBug is an Android-only Flutter utility with a native Kotlin floating assistive ball designed for mobile app testing. Instead of manually taking screenshots, sharing them, and writing descriptions later, tap the floating ball over **any app** to instantly capture the screen, highlight bugs, record a voice note, and save it into an app-specific collection.

## Features

- **Floating Assistive Ball** (`SYSTEM_ALERT_WINDOW` + `specialUse` Foreground Service): Draggable over other apps, snaps to screen edges, expands into **Capture**, **Open App**, and **Close** actions.
- **Instant Screen Capture** (`AccessibilityService.takeScreenshot()` on Android 11+ / API 30+): One-tap screenshot capture without repeated `MediaProjection` permission popups, plus automatic foreground app package detection.
- **Highlight & Annotation Canvas**: Freehand pen, translucent highlighter, rectangle box, oval/circle, arrow, color swatches, stroke width picker, undo/redo/clear. Saves both `raw.png` and `annotated.png`.
- **Voice Note Recording**: Record M4A/AAC voice descriptions directly in the save sheet with live timer and built-in playback.
- **Collections per App**: Organize captures into collections (auto-matched by detected package name or created on the fly), filter by severity, search, and edit/replace voice notes.
- **AI-Agent-Ready ZIP Export**: Exports a clean `.zip` containing:
  - `README_FOR_AI.md` — structured Markdown report
  - `issues.json` — machine-readable manifest
  - `issues/<num>_<id>/annotated.png`
  - `issues/<num>_<id>/raw.png`
  - `issues/<num>_<id>/voice_note.m4a` (when attached)

## First-Time Android Setup

1. Install the APK (`snapbug-v0.1.0.apk`).
2. Open **SnapBug** → tap **Setup & Permissions**:
   - Enable **Display over other apps**
   - Enable **SnapBug Capture Service** in Accessibility Settings  
     *(Android 13+ sideload tip: if the toggle is grayed out, tap **App Info** → top-right **⋮** → **Allow restricted settings**, then return to Accessibility Settings.)*
   - Grant **Microphone** (for voice notes) and **Notifications** (for the persistent Capture/Stop controls).
   - *(Optional)* Disable Battery Optimization so Android does not kill the floating ball.
3. Tap **Start Ball** and switch to any app you want to test.

## Limitations

- Android 11 (API 30+) required for instant capture (older versions can still import screenshots manually).
- Screens with `FLAG_SECURE` (e.g., banking apps, DRM video) block screenshots at the OS level.
- Built for personal/sideloaded QA testing (Google Play prohibits `AccessibilityService` screenshot capture for non-accessibility apps).

## Build

```bash
flutter pub get
flutter build apk --release --build-name=0.1.0 --build-number=1
```

## Architecture

Feature-based Clean Architecture / MVVM in `lib/features/{assistive,capture,collections}` with `flutter_bloc`, `get_it`, `flutter_screenutil`, `sqflite`, and a thin Kotlin platform bridge in `android/app/src/main/kotlin/com/ajay/snapbug/snapbug/`.

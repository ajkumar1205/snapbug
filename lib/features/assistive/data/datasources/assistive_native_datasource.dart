import 'package:permission_handler/permission_handler.dart';
import 'package:snapbug/core/platform/assistive_bridge.dart';

class AssistiveNativeDataSource {
  Future<Map<String, dynamic>> getStatus() => AssistiveBridge.getStatus();

  Future<void> requestOverlayPermission() =>
      AssistiveBridge.requestOverlayPermission();

  Future<void> openAccessibilitySettings() =>
      AssistiveBridge.openAccessibilitySettings();

  Future<void> openAppInfo() => AssistiveBridge.openAppInfo();

  Future<void> requestIgnoreBatteryOptimization() =>
      AssistiveBridge.requestIgnoreBatteryOptimization();

  Future<void> requestMicrophonePermission() async {
    await Permission.microphone.request();
  }

  Future<void> requestNotificationPermission() async {
    await Permission.notification.request();
  }

  Future<bool> startBall() => AssistiveBridge.startBall();

  Future<void> stopBall() => AssistiveBridge.stopBall();

  Future<Map<String, dynamic>?> getPendingCapture() =>
      AssistiveBridge.getPendingCapture();

  Stream<Map<String, dynamic>> get events => AssistiveBridge.events;
}

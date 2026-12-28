import 'package:snapbug/features/assistive/domain/models/assistive_status.dart';

abstract class AssistiveRepository {
  Future<AssistiveStatus> getStatus();
  Future<void> requestOverlayPermission();
  Future<void> openAccessibilitySettings();
  Future<void> openAppInfo();
  Future<void> requestIgnoreBatteryOptimization();
  Future<void> requestMicrophonePermission();
  Future<void> requestNotificationPermission();
  Future<bool> startBall();
  Future<void> stopBall();
  Future<CapturedScreenEvent?> consumePendingCapture();
  Stream<Map<String, dynamic>> get nativeEvents;
}

import 'package:flutter/services.dart';

class AssistiveBridge {
  AssistiveBridge._();

  static const MethodChannel _method = MethodChannel('com.ajay.snapbug/assistive');
  static const EventChannel _events = EventChannel('com.ajay.snapbug/events');

  static Stream<Map<String, dynamic>>? _eventStream;

  static Stream<Map<String, dynamic>> get events {
    _eventStream ??= _events.receiveBroadcastStream().map((event) {
      if (event is Map) {
        return event.map((k, v) => MapEntry(k.toString(), v));
      }
      return <String, dynamic>{};
    });
    return _eventStream!;
  }

  static Future<Map<String, dynamic>> getStatus() async {
    final result = await _method.invokeMapMethod<String, dynamic>('getStatus');
    return result ?? <String, dynamic>{};
  }

  static Future<void> requestOverlayPermission() async {
    await _method.invokeMethod('requestOverlayPermission');
  }

  static Future<void> openAccessibilitySettings() async {
    await _method.invokeMethod('openAccessibilitySettings');
  }

  static Future<void> openAppInfo() async {
    await _method.invokeMethod('openAppInfo');
  }

  static Future<void> requestIgnoreBatteryOptimization() async {
    await _method.invokeMethod('requestIgnoreBatteryOptimization');
  }

  static Future<bool> startBall() async {
    final ok = await _method.invokeMethod<bool>('startBall');
    return ok ?? false;
  }

  static Future<void> stopBall() async {
    await _method.invokeMethod('stopBall');
  }

  static Future<Map<String, dynamic>?> getPendingCapture() async {
    final result = await _method.invokeMapMethod<String, dynamic>('getPendingCapture');
    return result;
  }
}

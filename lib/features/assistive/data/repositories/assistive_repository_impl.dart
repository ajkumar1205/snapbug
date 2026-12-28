import 'package:snapbug/features/assistive/data/datasources/assistive_native_datasource.dart';
import 'package:snapbug/features/assistive/domain/models/assistive_status.dart';
import 'package:snapbug/features/assistive/domain/repositories/assistive_repository.dart';

class AssistiveRepositoryImpl implements AssistiveRepository {
  AssistiveRepositoryImpl(this._dataSource);

  final AssistiveNativeDataSource _dataSource;

  @override
  Future<AssistiveStatus> getStatus() async {
    final map = await _dataSource.getStatus();
    return AssistiveStatus.fromMap(map);
  }

  @override
  Future<void> requestOverlayPermission() =>
      _dataSource.requestOverlayPermission();

  @override
  Future<void> openAccessibilitySettings() =>
      _dataSource.openAccessibilitySettings();

  @override
  Future<void> openAppInfo() => _dataSource.openAppInfo();

  @override
  Future<void> requestIgnoreBatteryOptimization() =>
      _dataSource.requestIgnoreBatteryOptimization();

  @override
  Future<void> requestMicrophonePermission() =>
      _dataSource.requestMicrophonePermission();

  @override
  Future<void> requestNotificationPermission() =>
      _dataSource.requestNotificationPermission();

  @override
  Future<bool> startBall() => _dataSource.startBall();

  @override
  Future<void> stopBall() => _dataSource.stopBall();

  @override
  Future<CapturedScreenEvent?> consumePendingCapture() async {
    final map = await _dataSource.getPendingCapture();
    if (map == null || (map['imagePath'] as String? ?? '').isEmpty) {
      return null;
    }
    return CapturedScreenEvent.fromMap(map);
  }

  @override
  Stream<Map<String, dynamic>> get nativeEvents => _dataSource.events;
}

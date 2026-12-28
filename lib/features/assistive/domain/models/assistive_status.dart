import 'package:equatable/equatable.dart';

class AssistiveStatus extends Equatable {
  const AssistiveStatus({
    this.overlayGranted = false,
    this.accessibilityEnabled = false,
    this.micGranted = false,
    this.notificationsGranted = false,
    this.batteryOptimizationIgnored = false,
    this.ballRunning = false,
    this.sdkInt = 30,
    this.deviceModel = '',
    this.osVersion = '',
  });

  final bool overlayGranted;
  final bool accessibilityEnabled;
  final bool micGranted;
  final bool notificationsGranted;
  final bool batteryOptimizationIgnored;
  final bool ballRunning;
  final int sdkInt;
  final String deviceModel;
  final String osVersion;

  bool get supportsInstantCapture => sdkInt >= 30;

  bool get coreReady =>
      overlayGranted && accessibilityEnabled && supportsInstantCapture;

  String get deviceSummary {
    if (deviceModel.isEmpty && osVersion.isEmpty) return '';
    if (osVersion.isEmpty) return deviceModel;
    if (deviceModel.isEmpty) return osVersion;
    return '$deviceModel · $osVersion (API $sdkInt)';
  }

  factory AssistiveStatus.fromMap(Map<String, dynamic> map) {
    return AssistiveStatus(
      overlayGranted: map['overlayGranted'] as bool? ?? false,
      accessibilityEnabled: map['accessibilityEnabled'] as bool? ?? false,
      micGranted: map['micGranted'] as bool? ?? false,
      notificationsGranted: map['notificationsGranted'] as bool? ?? false,
      batteryOptimizationIgnored:
          map['batteryOptimizationIgnored'] as bool? ?? false,
      ballRunning: map['ballRunning'] as bool? ?? false,
      sdkInt: (map['sdkInt'] as num?)?.toInt() ?? 30,
      deviceModel: map['deviceModel'] as String? ?? '',
      osVersion: map['osVersion'] as String? ?? '',
    );
  }

  AssistiveStatus copyWith({
    bool? overlayGranted,
    bool? accessibilityEnabled,
    bool? micGranted,
    bool? notificationsGranted,
    bool? batteryOptimizationIgnored,
    bool? ballRunning,
    int? sdkInt,
    String? deviceModel,
    String? osVersion,
  }) {
    return AssistiveStatus(
      overlayGranted: overlayGranted ?? this.overlayGranted,
      accessibilityEnabled: accessibilityEnabled ?? this.accessibilityEnabled,
      micGranted: micGranted ?? this.micGranted,
      notificationsGranted: notificationsGranted ?? this.notificationsGranted,
      batteryOptimizationIgnored:
          batteryOptimizationIgnored ?? this.batteryOptimizationIgnored,
      ballRunning: ballRunning ?? this.ballRunning,
      sdkInt: sdkInt ?? this.sdkInt,
      deviceModel: deviceModel ?? this.deviceModel,
      osVersion: osVersion ?? this.osVersion,
    );
  }

  @override
  List<Object?> get props => [
        overlayGranted,
        accessibilityEnabled,
        micGranted,
        notificationsGranted,
        batteryOptimizationIgnored,
        ballRunning,
        sdkInt,
        deviceModel,
        osVersion,
      ];
}

class CapturedScreenEvent extends Equatable {
  const CapturedScreenEvent({
    required this.imagePath,
    required this.packageName,
    required this.capturedAtMillis,
  });

  final String imagePath;
  final String packageName;
  final int capturedAtMillis;

  factory CapturedScreenEvent.fromMap(Map<String, dynamic> map) {
    return CapturedScreenEvent(
      imagePath: map['imagePath'] as String? ?? '',
      packageName: map['packageName'] as String? ?? '',
      capturedAtMillis: (map['capturedAtMillis'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  List<Object?> get props => [imagePath, packageName, capturedAtMillis];
}

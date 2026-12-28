import 'package:equatable/equatable.dart';
import 'package:snapbug/features/collections/domain/models/issue_severity.dart';

class BugIssue extends Equatable {
  const BugIssue({
    required this.id,
    required this.collectionId,
    this.title = '',
    this.note = '',
    this.severity = IssueSeverity.medium,
    this.appPackage = '',
    required this.rawImagePath,
    required this.annotatedImagePath,
    this.audioPath,
    this.audioDurationMs = 0,
    this.deviceInfo = '',
    required this.createdAt,
  });

  final String id;
  final String collectionId;
  final String title;
  final String note;
  final IssueSeverity severity;
  final String appPackage;
  final String rawImagePath;
  final String annotatedImagePath;
  final String? audioPath;
  final int audioDurationMs;
  final String deviceInfo;
  final int createdAt;

  bool get hasAudio => audioPath != null && audioPath!.isNotEmpty;

  String get displayTitle {
    if (title.trim().isNotEmpty) return title.trim();
    if (appPackage.trim().isNotEmpty) return 'Issue in $appPackage';
    return 'Captured Issue';
  }

  Map<String, dynamic> toDbMap() => {
        'id': id,
        'collection_id': collectionId,
        'title': title,
        'note': note,
        'severity': severity.name,
        'app_package': appPackage,
        'raw_image_path': rawImagePath,
        'annotated_image_path': annotatedImagePath,
        'audio_path': audioPath,
        'audio_duration_ms': audioDurationMs,
        'device_info': deviceInfo,
        'created_at': createdAt,
      };

  factory BugIssue.fromDbMap(Map<String, dynamic> map) {
    return BugIssue(
      id: map['id'] as String,
      collectionId: map['collection_id'] as String,
      title: map['title'] as String? ?? '',
      note: map['note'] as String? ?? '',
      severity: IssueSeverity.fromString(map['severity'] as String? ?? 'medium'),
      appPackage: map['app_package'] as String? ?? '',
      rawImagePath: map['raw_image_path'] as String,
      annotatedImagePath: map['annotated_image_path'] as String,
      audioPath: map['audio_path'] as String?,
      audioDurationMs: (map['audio_duration_ms'] as num?)?.toInt() ?? 0,
      deviceInfo: map['device_info'] as String? ?? '',
      createdAt: (map['created_at'] as num).toInt(),
    );
  }

  BugIssue copyWith({
    String? id,
    String? collectionId,
    String? title,
    String? note,
    IssueSeverity? severity,
    String? appPackage,
    String? rawImagePath,
    String? annotatedImagePath,
    String? audioPath,
    bool clearAudio = false,
    int? audioDurationMs,
    String? deviceInfo,
    int? createdAt,
  }) {
    return BugIssue(
      id: id ?? this.id,
      collectionId: collectionId ?? this.collectionId,
      title: title ?? this.title,
      note: note ?? this.note,
      severity: severity ?? this.severity,
      appPackage: appPackage ?? this.appPackage,
      rawImagePath: rawImagePath ?? this.rawImagePath,
      annotatedImagePath: annotatedImagePath ?? this.annotatedImagePath,
      audioPath: clearAudio ? null : (audioPath ?? this.audioPath),
      audioDurationMs: clearAudio ? 0 : (audioDurationMs ?? this.audioDurationMs),
      deviceInfo: deviceInfo ?? this.deviceInfo,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        collectionId,
        title,
        note,
        severity,
        appPackage,
        rawImagePath,
        annotatedImagePath,
        audioPath,
        audioDurationMs,
        deviceInfo,
        createdAt,
      ];
}

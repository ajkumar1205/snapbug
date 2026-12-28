import 'package:equatable/equatable.dart';

class BugCollection extends Equatable {
  const BugCollection({
    required this.id,
    required this.name,
    this.packageName = '',
    this.description = '',
    required this.colorValue,
    required this.createdAt,
    required this.updatedAt,
    this.issueCount = 0,
    this.audioCount = 0,
  });

  final String id;
  final String name;
  final String packageName;
  final String description;
  final int colorValue;
  final int createdAt;
  final int updatedAt;
  final int issueCount;
  final int audioCount;

  Map<String, dynamic> toDbMap() => {
        'id': id,
        'name': name,
        'package_name': packageName,
        'description': description,
        'color_value': colorValue,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory BugCollection.fromDbMap(Map<String, dynamic> map) {
    return BugCollection(
      id: map['id'] as String,
      name: map['name'] as String,
      packageName: map['package_name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      colorValue: (map['color_value'] as num).toInt(),
      createdAt: (map['created_at'] as num).toInt(),
      updatedAt: (map['updated_at'] as num).toInt(),
      issueCount: (map['issue_count'] as num?)?.toInt() ?? 0,
      audioCount: (map['audio_count'] as num?)?.toInt() ?? 0,
    );
  }

  BugCollection copyWith({
    String? id,
    String? name,
    String? packageName,
    String? description,
    int? colorValue,
    int? createdAt,
    int? updatedAt,
    int? issueCount,
    int? audioCount,
  }) {
    return BugCollection(
      id: id ?? this.id,
      name: name ?? this.name,
      packageName: packageName ?? this.packageName,
      description: description ?? this.description,
      colorValue: colorValue ?? this.colorValue,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      issueCount: issueCount ?? this.issueCount,
      audioCount: audioCount ?? this.audioCount,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        packageName,
        description,
        colorValue,
        createdAt,
        updatedAt,
        issueCount,
        audioCount,
      ];
}

import 'package:flutter_test/flutter_test.dart';
import 'package:snapbug/features/collections/domain/models/bug_issue.dart';
import 'package:snapbug/features/collections/domain/models/issue_severity.dart';

void main() {
  test('BugIssue serializes and restores properly', () {
    final issue = BugIssue(
      id: 'issue-1',
      collectionId: 'col-1',
      title: 'Button overlaps header',
      note: 'Happens on scroll',
      severity: IssueSeverity.high,
      appPackage: 'com.example.demo',
      rawImagePath: '/tmp/raw.png',
      annotatedImagePath: '/tmp/annotated.png',
      audioPath: '/tmp/voice.m4a',
      audioDurationMs: 4200,
      deviceInfo: 'Pixel 8 · Android 15 (API 35)',
      createdAt: 1700000000000,
    );

    final restored = BugIssue.fromDbMap(issue.toDbMap());
    expect(restored, issue);
    expect(restored.hasAudio, isTrue);
    expect(restored.displayTitle, 'Button overlaps header');
  });
}

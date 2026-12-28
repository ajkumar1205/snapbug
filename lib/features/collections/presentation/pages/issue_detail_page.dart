import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:snapbug/core/constants/app_colors.dart';
import 'package:snapbug/core/constants/app_strings.dart';
import 'package:snapbug/core/di/service_locator.dart';
import 'package:snapbug/core/utils/file_utils.dart';
import 'package:snapbug/core/utils/format_utils.dart';
import 'package:snapbug/core/widgets/severity_badge.dart';
import 'package:snapbug/features/capture/presentation/widgets/voice_note_recorder.dart';
import 'package:snapbug/features/collections/domain/models/bug_issue.dart';
import 'package:snapbug/features/collections/domain/models/issue_severity.dart';
import 'package:snapbug/features/collections/domain/repositories/collections_repository.dart';
import 'package:snapbug/features/collections/presentation/bloc/collections_cubit.dart';
import 'package:snapbug/features/collections/presentation/widgets/audio_player_bar.dart';

class IssueDetailPage extends StatefulWidget {
  const IssueDetailPage({super.key, required this.issue});

  final BugIssue issue;

  @override
  State<IssueDetailPage> createState() => _IssueDetailPageState();
}

class _IssueDetailPageState extends State<IssueDetailPage> {
  late BugIssue _issue;
  bool _showAnnotated = true;
  bool _editing = false;
  late TextEditingController _titleCtrl;
  late TextEditingController _noteCtrl;
  late IssueSeverity _severity;
  VoiceNoteResult? _pendingAudio;
  bool _audioCleared = false;

  @override
  void initState() {
    super.initState();
    _issue = widget.issue;
    _titleCtrl = TextEditingController(text: _issue.title);
    _noteCtrl = TextEditingController(text: _issue.note);
    _severity = _issue.severity;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveEdits() async {
    String? audioPath = _issue.audioPath;
    int audioDurationMs = _issue.audioDurationMs;

    if (_audioCleared) {
      await FileUtils.safeDeleteFile(_issue.audioPath);
      audioPath = null;
      audioDurationMs = 0;
    } else if (_pendingAudio != null && _pendingAudio!.path != _issue.audioPath) {
      final dir = await FileUtils.issueDir(_issue.id);
      final ext = p.extension(_pendingAudio!.path).isNotEmpty
          ? p.extension(_pendingAudio!.path)
          : '.m4a';
      final dest = p.join(dir.path, 'voice_note$ext');
      await File(_pendingAudio!.path).copy(dest);
      await FileUtils.safeDeleteFile(_pendingAudio!.path);
      audioPath = dest;
      audioDurationMs = _pendingAudio!.durationMs;
    }

    final updated = _issue.copyWith(
      title: _titleCtrl.text.trim(),
      note: _noteCtrl.text.trim(),
      severity: _severity,
      audioPath: audioPath,
      clearAudio: audioPath == null,
      audioDurationMs: audioDurationMs,
    );

    await sl<CollectionsRepository>().updateIssue(updated);
    if (!mounted) return;
    setState(() {
      _issue = updated;
      _editing = false;
      _pendingAudio = null;
      _audioCleared = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Issue updated')),
    );
  }

  Future<void> _shareIssueFiles() async {
    final files = <XFile>[
      if (File(_issue.annotatedImagePath).existsSync())
        XFile(_issue.annotatedImagePath),
      if (_issue.hasAudio && File(_issue.audioPath!).existsSync())
        XFile(_issue.audioPath!),
    ];
    if (files.isEmpty) return;

    final summary = StringBuffer()
      ..writeln('${_issue.displayTitle} [${_issue.severity.label}]')
      ..writeln('App: ${_issue.appPackage.isEmpty ? 'unknown' : _issue.appPackage}')
      ..writeln('Time: ${FormatUtils.formatIso(_issue.createdAt)}');
    if (_issue.note.trim().isNotEmpty) {
      summary.writeln('\n${_issue.note.trim()}');
    }

    await SharePlus.instance.share(
      ShareParams(
        files: files,
        text: summary.toString(),
      ),
    );
  }

  Future<void> _deleteIssue() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(AppStrings.deleteIssue),
        content: const Text(AppStrings.deleteIssueConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accentCoral,
              foregroundColor: Colors.white,
            ),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await sl<CollectionsRepository>().deleteIssue(_issue);
      if (!mounted) return;
      await context.read<CollectionsCubit>().loadCollections();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imgPath =
        _showAnnotated ? _issue.annotatedImagePath : _issue.rawImagePath;
    final imgFile = File(imgPath);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _issue.displayTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Share',
            onPressed: _shareIssueFiles,
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            tooltip: _editing ? AppStrings.cancel : AppStrings.edit,
            onPressed: () => setState(() => _editing = !_editing),
            icon: Icon(_editing ? Icons.close_rounded : Icons.edit_outlined),
          ),
          IconButton(
            tooltip: AppStrings.delete,
            onPressed: _deleteIssue,
            icon: const Icon(
              Icons.delete_outline,
              color: AppColors.accentCoral,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: true,
                icon: Icon(Icons.brush_outlined),
                label: Text(AppStrings.annotatedView),
              ),
              ButtonSegment(
                value: false,
                icon: Icon(Icons.image_outlined),
                label: Text(AppStrings.rawView),
              ),
            ],
            selected: {_showAnnotated},
            onSelectionChanged: (s) =>
                setState(() => _showAnnotated = s.first),
          ),
          SizedBox(height: 12.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(18.r),
            child: Container(
              height: 410.h,
              color: Colors.black,
              child: imgFile.existsSync()
                  ? InteractiveViewer(
                      minScale: 1,
                      maxScale: 4,
                      child: Image.file(imgFile, fit: BoxFit.contain),
                    )
                  : const Center(
                      child: Icon(Icons.broken_image_outlined, size: 48),
                    ),
            ),
          ),
          SizedBox(height: 16.h),
          if (_editing) ...[
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: AppStrings.issueTitleLabel,
              ),
            ),
            SizedBox(height: 10.h),
            TextField(
              controller: _noteCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: AppStrings.issueNoteLabel,
              ),
            ),
            SizedBox(height: 12.h),
            Wrap(
              spacing: 8.w,
              children: IssueSeverity.values.map((sev) {
                final active = _severity == sev;
                return ChoiceChip(
                  label: Text(sev.label),
                  selected: active,
                  selectedColor: sev.color.withValues(alpha: 0.22),
                  onSelected: (_) => setState(() => _severity = sev),
                );
              }).toList(),
            ),
            SizedBox(height: 14.h),
            VoiceNoteRecorder(
              initialAudioPath: _issue.audioPath,
              initialDurationMs: _issue.audioDurationMs,
              onChanged: (res) {
                _pendingAudio = res;
                _audioCleared = res == null;
              },
            ),
            SizedBox(height: 16.h),
            FilledButton.icon(
              onPressed: _saveEdits,
              icon: const Icon(Icons.check_rounded),
              label: const Text(AppStrings.updateIssue),
              style: FilledButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 13.h),
              ),
            ),
          ] else ...[
            Row(
              children: [
                SeverityBadge(severity: _issue.severity),
                const Spacer(),
                Text(
                  FormatUtils.formatTimestamp(_issue.createdAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Text(
              _issue.displayTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (_issue.appPackage.isNotEmpty) ...[
              SizedBox(height: 4.h),
              Text(
                _issue.appPackage,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontFamily: 'monospace',
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (_issue.deviceInfo.isNotEmpty) ...[
              SizedBox(height: 2.h),
              Text(
                _issue.deviceInfo,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (_issue.hasAudio && File(_issue.audioPath!).existsSync()) ...[
              SizedBox(height: 16.h),
              Text(
                AppStrings.voiceNoteTitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8.h),
              AudioPlayerBar(
                audioPath: _issue.audioPath!,
                initialDurationMs: _issue.audioDurationMs,
              ),
            ],
            if (_issue.note.trim().isNotEmpty) ...[
              SizedBox(height: 16.h),
              Text(
                'Notes',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 6.h),
              Container(
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: theme.colorScheme.outline),
                ),
                child: Text(
                  _issue.note.trim(),
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:snapbug/core/constants/app_strings.dart';
import 'package:snapbug/features/capture/presentation/widgets/voice_note_recorder.dart';
import 'package:snapbug/features/collections/domain/models/bug_collection.dart';
import 'package:snapbug/features/collections/domain/models/issue_severity.dart';
import 'package:snapbug/features/collections/presentation/bloc/collections_cubit.dart';
import 'package:snapbug/features/collections/presentation/bloc/collections_state.dart';
import 'package:snapbug/features/collections/presentation/widgets/collection_form_dialog.dart';

class SaveIssuePayload {
  const SaveIssuePayload({
    required this.collection,
    required this.title,
    required this.note,
    required this.severity,
    this.voiceNote,
  });

  final BugCollection collection;
  final String title;
  final String note;
  final IssueSeverity severity;
  final VoiceNoteResult? voiceNote;
}

class SaveIssueSheet extends StatefulWidget {
  const SaveIssueSheet({
    super.key,
    required this.detectedPackage,
    this.initialAudioPath,
    this.initialAudioDurationMs = 0,
  });

  final String detectedPackage;
  final String? initialAudioPath;
  final int initialAudioDurationMs;

  static Future<SaveIssuePayload?> show(
    BuildContext context, {
    required String detectedPackage,
    String? initialAudioPath,
    int initialAudioDurationMs = 0,
  }) {
    final collectionsCubit = context.read<CollectionsCubit>();
    return showModalBottomSheet<SaveIssuePayload>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: collectionsCubit,
        child: SaveIssueSheet(
          detectedPackage: detectedPackage,
          initialAudioPath: initialAudioPath,
          initialAudioDurationMs: initialAudioDurationMs,
        ),
      ),
    );
  }

  @override
  State<SaveIssueSheet> createState() => _SaveIssueSheetState();
}

class _SaveIssueSheetState extends State<SaveIssueSheet> {
  final _titleCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String? _selectedCollectionId;
  IssueSeverity _severity = IssueSeverity.medium;
  VoiceNoteResult? _voiceNote;

  @override
  void initState() {
    super.initState();
    if (widget.initialAudioPath != null) {
      _voiceNote = VoiceNoteResult(
        path: widget.initialAudioPath!,
        durationMs: widget.initialAudioDurationMs,
      );
    }
    final state = context.read<CollectionsCubit>().state;
    final matched = state.findByPackage(widget.detectedPackage);
    _selectedCollectionId = matched?.id ??
        (state.collections.isNotEmpty ? state.collections.first.id : null);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _createNewCollection() async {
    final form = await CollectionFormDialog.show(
      context,
      suggestedPackageName: widget.detectedPackage,
    );
    if (form == null || !mounted) return;
    final created = await context.read<CollectionsCubit>().createCollection(
          name: form.name,
          packageName: form.packageName,
          description: form.description,
          colorValue: form.colorValue,
        );
    setState(() => _selectedCollectionId = created.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, bottomInset + 20.h),
      child: SingleChildScrollView(
        child: BlocBuilder<CollectionsCubit, CollectionsState>(
          builder: (context, colState) {
            final collections = colState.collections;
            BugCollection? selectedCol;
            for (final c in collections) {
              if (c.id == _selectedCollectionId) {
                selectedCol = c;
                break;
              }
            }
            if (selectedCol == null && collections.isNotEmpty) {
              selectedCol = collections.first;
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      AppStrings.saveIssue,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    if (widget.detectedPackage.isNotEmpty)
                      Flexible(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Text(
                            widget.detectedPackage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              fontFamily: 'monospace',
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 14.h),
                Text(
                  AppStrings.selectCollectionLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    ...collections.map((col) {
                      final active = selectedCol?.id == col.id;
                      final colColor = Color(col.colorValue);
                      return ChoiceChip(
                        label: Text(col.name),
                        selected: active,
                        onSelected: (_) =>
                            setState(() => _selectedCollectionId = col.id),
                        avatar: CircleAvatar(
                          backgroundColor: colColor,
                          radius: 6.r,
                        ),
                      );
                    }),
                    ActionChip(
                      avatar: Icon(Icons.add_rounded, size: 16.r),
                      label: const Text(AppStrings.newCollection),
                      onPressed: _createNewCollection,
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                VoiceNoteRecorder(
                  initialAudioPath: _voiceNote?.path,
                  initialDurationMs: _voiceNote?.durationMs ?? 0,
                  onChanged: (res) => _voiceNote = res,
                ),
                SizedBox(height: 14.h),
                Text(
                  AppStrings.severityLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 8.w,
                  children: IssueSeverity.values.map((sev) {
                    final active = _severity == sev;
                    return ChoiceChip(
                      label: Text(sev.label),
                      selected: active,
                      selectedColor: sev.color.withValues(alpha: 0.22),
                      labelStyle: TextStyle(
                        color: active ? sev.color : theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(
                        color: active ? sev.color : theme.colorScheme.outline,
                      ),
                      onSelected: (_) => setState(() => _severity = sev),
                    );
                  }).toList(),
                ),
                SizedBox(height: 14.h),
                TextField(
                  controller: _titleCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: AppStrings.issueTitleLabel,
                    hintText: AppStrings.issueTitleHint,
                  ),
                ),
                SizedBox(height: 10.h),
                TextField(
                  controller: _noteCtrl,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: AppStrings.issueNoteLabel,
                    hintText: AppStrings.issueNoteHint,
                  ),
                ),
                SizedBox(height: 18.h),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      if (selectedCol == null) {
                        await _createNewCollection();
                        return;
                      }
                      Navigator.of(context).pop(
                        SaveIssuePayload(
                          collection: selectedCol,
                          title: _titleCtrl.text.trim(),
                          note: _noteCtrl.text.trim(),
                          severity: _severity,
                          voiceNote: _voiceNote,
                        ),
                      );
                    },
                    icon: Icon(Icons.check_rounded, size: 20.r),
                    label: Text(
                      selectedCol == null
                          ? 'Create Collection to Save'
                          : 'Save to ${selectedCol.name}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.sp,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 13.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

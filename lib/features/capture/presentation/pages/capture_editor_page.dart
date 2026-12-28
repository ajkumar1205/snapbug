import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path/path.dart' as p;
import 'package:snapbug/core/constants/app_colors.dart';
import 'package:snapbug/core/constants/app_strings.dart';
import 'package:snapbug/core/di/service_locator.dart';
import 'package:snapbug/core/utils/file_utils.dart';
import 'package:snapbug/features/assistive/presentation/bloc/assistive_cubit.dart';
import 'package:snapbug/features/capture/domain/models/annotation_stroke.dart';
import 'package:snapbug/features/capture/presentation/widgets/annotation_canvas.dart';
import 'package:snapbug/features/capture/presentation/widgets/annotation_toolbar.dart';
import 'package:snapbug/features/capture/presentation/widgets/save_issue_sheet.dart';
import 'package:snapbug/features/collections/domain/models/bug_issue.dart';
import 'package:snapbug/features/collections/domain/repositories/collections_repository.dart';
import 'package:snapbug/features/collections/presentation/bloc/collections_cubit.dart';
import 'package:uuid/uuid.dart';

class CaptureEditorPage extends StatefulWidget {
  const CaptureEditorPage({
    super.key,
    required this.rawImagePath,
    this.detectedPackage = '',
    this.capturedAtMillis,
  });

  final String rawImagePath;
  final String detectedPackage;
  final int? capturedAtMillis;

  @override
  State<CaptureEditorPage> createState() => _CaptureEditorPageState();
}

class _CaptureEditorPageState extends State<CaptureEditorPage> {
  final GlobalKey _repaintKey = GlobalKey();
  final List<AnnotationStroke> _strokes = [];
  final List<AnnotationStroke> _redoStack = [];
  AnnotationStroke? _activeStroke;

  AnnotationTool _tool = AnnotationTool.rect;
  Color _color = AppColors.annotationPalette.first;
  double _strokeWidth = 6.0;
  double _imageAspectRatio = 9 / 19.5;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _resolveImageRatio();
  }

  Future<void> _resolveImageRatio() async {
    try {
      final bytes = await File(widget.rawImagePath).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final ratio = frame.image.width / frame.image.height;
      frame.image.dispose();
      if (mounted && ratio.isFinite && ratio > 0) {
        setState(() => _imageAspectRatio = ratio);
      }
    } catch (_) {
      // Keep default portrait aspect ratio
    }
  }

  void _onStrokeStart(Offset point) {
    setState(() {
      _activeStroke = AnnotationStroke(
        tool: _tool,
        color: _color,
        strokeWidth: _strokeWidth,
        points: [point, point],
      );
    });
  }

  void _onStrokeUpdate(Offset point) {
    final current = _activeStroke;
    if (current == null) return;
    setState(() {
      if (current.tool == AnnotationTool.pen ||
          current.tool == AnnotationTool.highlighter) {
        _activeStroke = current.copyWithPoints([...current.points, point]);
      } else {
        _activeStroke = current.copyWithPoints([current.start, point]);
      }
    });
  }

  void _onStrokeEnd() {
    final finished = _activeStroke;
    if (finished == null) return;
    setState(() {
      _strokes.add(finished);
      _redoStack.clear();
      _activeStroke = null;
    });
  }

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() => _redoStack.add(_strokes.removeLast()));
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    setState(() => _strokes.add(_redoStack.removeLast()));
  }

  void _clear() {
    if (_strokes.isEmpty) return;
    setState(() {
      _redoStack.addAll(_strokes.reversed);
      _strokes.clear();
    });
  }

  Future<void> _onSavePressed() async {
    if (_saving) return;
    final payload = await SaveIssueSheet.show(
      context,
      detectedPackage: widget.detectedPackage,
    );
    if (payload == null || !mounted) return;

    setState(() => _saving = true);
    try {
      final issueId = const Uuid().v4();
      final issueDir = await FileUtils.issueDir(issueId);

      // Copy raw screenshot permanently
      final rawDest = p.join(issueDir.path, 'raw.png');
      await File(widget.rawImagePath).copy(rawDest);

      // Render annotated image from RepaintBoundary
      final boundary = _repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      final annotatedDest = p.join(issueDir.path, 'annotated.png');
      if (boundary != null) {
        final ui.Image img = await boundary.toImage(pixelRatio: 2.0);
        final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
        img.dispose();
        if (byteData != null) {
          await File(annotatedDest)
              .writeAsBytes(byteData.buffer.asUint8List());
        } else {
          await File(rawDest).copy(annotatedDest);
        }
      } else {
        await File(rawDest).copy(annotatedDest);
      }

      // Copy voice note if recorded
      String? audioDest;
      int audioDurationMs = 0;
      if (payload.voiceNote != null) {
        final srcFile = File(payload.voiceNote!.path);
        if (await srcFile.exists()) {
          final ext = p.extension(srcFile.path).isNotEmpty
              ? p.extension(srcFile.path)
              : '.m4a';
          audioDest = p.join(issueDir.path, 'voice_note$ext');
          await srcFile.copy(audioDest);
          audioDurationMs = payload.voiceNote!.durationMs;
          await FileUtils.safeDeleteFile(srcFile.path);
        }
      }

      if (!mounted) return;
      final deviceInfo = context.read<AssistiveCubit>().state.status.deviceSummary;
      final issue = BugIssue(
        id: issueId,
        collectionId: payload.collection.id,
        title: payload.title,
        note: payload.note,
        severity: payload.severity,
        appPackage: widget.detectedPackage,
        rawImagePath: rawDest,
        annotatedImagePath: annotatedDest,
        audioPath: audioDest,
        audioDurationMs: audioDurationMs,
        deviceInfo: deviceInfo,
        createdAt: widget.capturedAtMillis ?? DateTime.now().millisecondsSinceEpoch,
      );

      await sl<CollectionsRepository>().createIssue(issue);
      if (!mounted) return;
      await context.read<CollectionsCubit>().loadCollections();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppStrings.savedToCollection}: ${payload.collection.name}',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save issue: $e'),
          backgroundColor: AppColors.accentCoral,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<bool> _confirmDiscard() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(AppStrings.discardCaptureTitle),
        content: const Text(AppStrings.discardCaptureMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.keepEditing),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accentCoral,
              foregroundColor: Colors.white,
            ),
            child: const Text(AppStrings.discard),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          Navigator.of(context).pop(false);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () async {
              if (await _confirmDiscard() && context.mounted) {
                Navigator.of(context).pop(false);
              }
            },
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Highlight Issue',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
              ),
              if (widget.detectedPackage.isNotEmpty)
                Text(
                  widget.detectedPackage,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    color: Colors.white60,
                    fontFamily: 'monospace',
                  ),
                ),
            ],
          ),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 10.w),
              child: FilledButton.icon(
                onPressed: _saving ? null : _onSavePressed,
                icon: _saving
                    ? SizedBox(
                        width: 14.r,
                        height: 14.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black87,
                        ),
                      )
                    : Icon(Icons.save_alt_rounded, size: 18.r),
                label: Text(
                  AppStrings.next,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5.sp),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(10.r),
                  child: AnnotationCanvas(
                    repaintKey: _repaintKey,
                    imagePath: widget.rawImagePath,
                    imageAspectRatio: _imageAspectRatio,
                    strokes: _strokes,
                    activeStroke: _activeStroke,
                    onStrokeStart: _onStrokeStart,
                    onStrokeUpdate: _onStrokeUpdate,
                    onStrokeEnd: _onStrokeEnd,
                  ),
                ),
              ),
              AnnotationToolbar(
                selectedTool: _tool,
                selectedColor: _color,
                strokeWidth: _strokeWidth,
                canUndo: _strokes.isNotEmpty,
                canRedo: _redoStack.isNotEmpty,
                canClear: _strokes.isNotEmpty,
                onToolChanged: (t) => setState(() => _tool = t),
                onColorChanged: (c) => setState(() => _color = c),
                onStrokeWidthChanged: (w) => setState(() => _strokeWidth = w),
                onUndo: _undo,
                onRedo: _redo,
                onClear: _clear,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

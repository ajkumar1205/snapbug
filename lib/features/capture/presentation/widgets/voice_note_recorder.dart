import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:snapbug/core/constants/app_colors.dart';
import 'package:snapbug/core/constants/app_strings.dart';
import 'package:snapbug/core/utils/file_utils.dart';
import 'package:snapbug/core/utils/format_utils.dart';
import 'package:snapbug/features/collections/presentation/widgets/audio_player_bar.dart';

class VoiceNoteResult {
  const VoiceNoteResult({required this.path, required this.durationMs});

  final String path;
  final int durationMs;
}

class VoiceNoteRecorder extends StatefulWidget {
  const VoiceNoteRecorder({
    super.key,
    required this.initialAudioPath,
    required this.initialDurationMs,
    required this.onChanged,
  });

  final String? initialAudioPath;
  final int initialDurationMs;
  final ValueChanged<VoiceNoteResult?> onChanged;

  @override
  State<VoiceNoteRecorder> createState() => _VoiceNoteRecorderState();
}

class _VoiceNoteRecorderState extends State<VoiceNoteRecorder> {
  final AudioRecorder _recorder = AudioRecorder();
  Timer? _timer;
  bool _isRecording = false;
  int _elapsedMs = 0;
  String? _audioPath;
  int _durationMs = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _audioPath = widget.initialAudioPath;
    _durationMs = widget.initialDurationMs;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    setState(() => _error = null);
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      setState(() => _error = 'Microphone permission denied.');
      return;
    }

    try {
      final tempDir = await getTemporaryDirectory();
      final outPath = p.join(
        tempDir.path,
        'voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
      );
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 96000,
          sampleRate: 44100,
        ),
        path: outPath,
      );
      _elapsedMs = 0;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (mounted) {
          setState(() => _elapsedMs += 250);
        }
      });
      setState(() => _isRecording = true);
    } catch (e) {
      setState(() => _error = 'Could not start recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    _timer?.cancel();
    try {
      final path = await _recorder.stop();
      if (path != null && path.isNotEmpty) {
        if (_audioPath != null && _audioPath != path) {
          await FileUtils.safeDeleteFile(_audioPath);
        }
        setState(() {
          _isRecording = false;
          _audioPath = path;
          _durationMs = _elapsedMs < 250 ? 250 : _elapsedMs;
        });
        widget.onChanged(
          VoiceNoteResult(path: path, durationMs: _durationMs),
        );
      } else {
        setState(() => _isRecording = false);
      }
    } catch (e) {
      setState(() {
        _isRecording = false;
        _error = 'Recording error: $e';
      });
    }
  }

  Future<void> _deleteAudio() async {
    await FileUtils.safeDeleteFile(_audioPath);
    setState(() {
      _audioPath = null;
      _durationMs = 0;
      _elapsedMs = 0;
    });
    widget.onChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.mic_rounded,
              size: 16.r,
              color: theme.colorScheme.secondary,
            ),
            SizedBox(width: 6.w),
            Text(
              AppStrings.voiceNoteTitle,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        if (_isRecording)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: AppColors.accentCoral.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: AppColors.accentCoral.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 10.r,
                  height: 10.r,
                  decoration: const BoxDecoration(
                    color: AppColors.accentCoral,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 10.w),
                Text(
                  'Recording · ${FormatUtils.formatDurationMs(_elapsedMs)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentCoral,
                    fontSize: 13.5.sp,
                  ),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _stopRecording,
                  icon: Icon(Icons.stop_rounded, size: 18.r),
                  label: const Text('Stop'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accentCoral,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          )
        else if (_audioPath != null)
          AudioPlayerBar(
            audioPath: _audioPath!,
            initialDurationMs: _durationMs,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: AppStrings.reRecord,
                  onPressed: _startRecording,
                  icon: Icon(Icons.refresh_rounded, size: 20.r),
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  tooltip: AppStrings.delete,
                  onPressed: _deleteAudio,
                  icon: Icon(
                    Icons.delete_outline,
                    size: 20.r,
                    color: AppColors.accentCoral,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          )
        else
          InkWell(
            onTap: _startRecording,
            borderRadius: BorderRadius.circular(14.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: theme.colorScheme.secondary.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34.r,
                    height: 34.r,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.mic_none_rounded,
                      size: 18.r,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    AppStrings.recordVoiceNote,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (_error != null) ...[
          SizedBox(height: 6.h),
          Text(
            _error!,
            style: TextStyle(color: AppColors.accentCoral, fontSize: 12.sp),
          ),
        ],
      ],
    );
  }
}

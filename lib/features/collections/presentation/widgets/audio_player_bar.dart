import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:snapbug/core/utils/format_utils.dart';

class AudioPlayerBar extends StatefulWidget {
  const AudioPlayerBar({
    super.key,
    required this.audioPath,
    this.initialDurationMs = 0,
    this.trailing,
  });

  final String audioPath;
  final int initialDurationMs;
  final Widget? trailing;

  @override
  State<AudioPlayerBar> createState() => _AudioPlayerBarState();
}

class _AudioPlayerBarState extends State<AudioPlayerBar> {
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration>? _durSub;

  PlayerState _playerState = PlayerState.stopped;
  Duration _position = Duration.zero;
  late Duration _duration;

  @override
  void initState() {
    super.initState();
    _duration = Duration(milliseconds: widget.initialDurationMs);
    _stateSub = _player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _playerState = s);
    });
    _posSub = _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _durSub = _player.onDurationChanged.listen((d) {
      if (mounted && d.inMilliseconds > 0) setState(() => _duration = d);
    });
  }

  @override
  void didUpdateWidget(covariant AudioPlayerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.audioPath != widget.audioPath) {
      _player.stop();
      _position = Duration.zero;
      _duration = Duration(milliseconds: widget.initialDurationMs);
    }
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playerState == PlayerState.playing) {
      await _player.pause();
    } else if (_playerState == PlayerState.paused) {
      await _player.resume();
    } else {
      await _player.play(DeviceFileSource(widget.audioPath));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPlaying = _playerState == PlayerState.playing;
    final maxMs = _duration.inMilliseconds.toDouble().clamp(1.0, double.infinity);
    final valMs = _position.inMilliseconds.toDouble().clamp(0.0, maxMs);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: theme.colorScheme.secondary.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          IconButton.filled(
            onPressed: _toggle,
            icon: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 20.r,
            ),
            style: IconButton.styleFrom(
              backgroundColor: theme.colorScheme.secondary,
              foregroundColor: theme.colorScheme.onSecondary,
              minimumSize: Size(36.r, 36.r),
              padding: EdgeInsets.zero,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3.h,
                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6.r),
                    overlayShape: RoundSliderOverlayShape(overlayRadius: 12.r),
                    activeTrackColor: theme.colorScheme.secondary,
                    thumbColor: theme.colorScheme.secondary,
                    inactiveTrackColor:
                        theme.colorScheme.secondary.withValues(alpha: 0.25),
                  ),
                  child: Slider(
                    value: valMs,
                    min: 0,
                    max: maxMs,
                    onChanged: (value) async {
                      await _player.seek(Duration(milliseconds: value.toInt()));
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        FormatUtils.formatDuration(_position),
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        FormatUtils.formatDuration(_duration),
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (widget.trailing != null) ...[
            SizedBox(width: 4.w),
            widget.trailing!,
          ],
        ],
      ),
    );
  }
}

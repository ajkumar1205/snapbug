import 'package:intl/intl.dart';

class FormatUtils {
  FormatUtils._();

  static final DateFormat _shortDateTime = DateFormat('MMM d, h:mm a');
  static final DateFormat _fileStamp = DateFormat('yyyyMMdd_HHmmss');

  static String formatTimestamp(int millis) {
    final dt = DateTime.fromMillisecondsSinceEpoch(millis);
    return _shortDateTime.format(dt);
  }

  static String formatIso(int millis) {
    return DateTime.fromMillisecondsSinceEpoch(millis).toIso8601String();
  }

  static String formatFileTimestamp(DateTime dt) {
    return _fileStamp.format(dt);
  }

  static String formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  static String formatDurationMs(int ms) {
    return formatDuration(Duration(milliseconds: ms));
  }
}

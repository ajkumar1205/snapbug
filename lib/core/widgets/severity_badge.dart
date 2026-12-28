import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:snapbug/features/collections/domain/models/issue_severity.dart';

class SeverityBadge extends StatelessWidget {
  const SeverityBadge({super.key, required this.severity, this.compact = false});

  final IssueSeverity severity;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = severity.color;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8.w : 10.w,
        vertical: compact ? 3.h : 4.h,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 6.r : 7.r,
            height: compact ? 6.r : 7.r,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 5.w),
          Text(
            severity.label,
            style: TextStyle(
              color: color,
              fontSize: compact ? 10.5.sp : 11.5.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

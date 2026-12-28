import 'package:flutter/material.dart';
import 'package:snapbug/core/constants/app_colors.dart';

enum IssueSeverity {
  low,
  medium,
  high,
  critical;

  String get label {
    switch (this) {
      case IssueSeverity.low:
        return 'Low';
      case IssueSeverity.medium:
        return 'Medium';
      case IssueSeverity.high:
        return 'High';
      case IssueSeverity.critical:
        return 'Critical';
    }
  }

  Color get color {
    switch (this) {
      case IssueSeverity.low:
        return AppColors.severityLow;
      case IssueSeverity.medium:
        return AppColors.severityMedium;
      case IssueSeverity.high:
        return AppColors.severityHigh;
      case IssueSeverity.critical:
        return AppColors.severityCritical;
    }
  }

  static IssueSeverity fromString(String value) {
    switch (value.toLowerCase()) {
      case 'low':
        return IssueSeverity.low;
      case 'high':
        return IssueSeverity.high;
      case 'critical':
        return IssueSeverity.critical;
      default:
        return IssueSeverity.medium;
    }
  }
}

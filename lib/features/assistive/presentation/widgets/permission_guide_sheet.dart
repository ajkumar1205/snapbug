import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:snapbug/core/constants/app_colors.dart';
import 'package:snapbug/core/constants/app_strings.dart';
import 'package:snapbug/features/assistive/presentation/bloc/assistive_cubit.dart';
import 'package:snapbug/features/assistive/presentation/bloc/assistive_state.dart';

class PermissionGuideSheet extends StatelessWidget {
  const PermissionGuideSheet({super.key});

  static Future<void> show(BuildContext context) {
    final cubit = context.read<AssistiveCubit>();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const PermissionGuideSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<AssistiveCubit, AssistiveState>(
      builder: (context, state) {
        final s = state.status;
        final cubit = context.read<AssistiveCubit>();
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 20.h),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.setupPermissions,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (s.deviceSummary.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      s.deviceSummary,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (!s.supportsInstantCapture) ...[
                    SizedBox(height: 12.h),
                    Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: AppColors.accentCoral.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: AppColors.accentCoral.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.accentCoral,
                            size: 20.r,
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Text(
                              AppStrings.androidVersionWarning,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.accentCoral,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: 16.h),
                  _PermissionTile(
                    icon: Icons.bubble_chart_rounded,
                    title: AppStrings.permOverlayTitle,
                    description: AppStrings.permOverlayDesc,
                    granted: s.overlayGranted,
                    onTap: cubit.requestOverlay,
                  ),
                  SizedBox(height: 10.h),
                  _PermissionTile(
                    icon: Icons.screenshot_rounded,
                    title: AppStrings.permAccessibilityTitle,
                    description: AppStrings.permAccessibilityDesc,
                    granted: s.accessibilityEnabled,
                    onTap: cubit.openAccessibility,
                    extraFooter: !s.accessibilityEnabled
                        ? Container(
                            margin: EdgeInsets.only(top: 10.h),
                            padding: EdgeInsets.all(10.r),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.permRestrictedTip,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurface,
                                    height: 1.35,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                TextButton.icon(
                                  onPressed: cubit.openAppInfo,
                                  icon: Icon(Icons.settings_outlined, size: 16.r),
                                  label: const Text(AppStrings.openAppInfo),
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 4.h,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : null,
                  ),
                  SizedBox(height: 10.h),
                  _PermissionTile(
                    icon: Icons.mic_rounded,
                    title: AppStrings.permMicTitle,
                    description: AppStrings.permMicDesc,
                    granted: s.micGranted,
                    onTap: cubit.requestMic,
                  ),
                  SizedBox(height: 10.h),
                  _PermissionTile(
                    icon: Icons.notifications_active_outlined,
                    title: AppStrings.permNotificationsTitle,
                    description: AppStrings.permNotificationsDesc,
                    granted: s.notificationsGranted,
                    onTap: cubit.requestNotifications,
                  ),
                  SizedBox(height: 10.h),
                  _PermissionTile(
                    icon: Icons.battery_saver_rounded,
                    title: AppStrings.permBatteryTitle,
                    description: AppStrings.permBatteryDesc,
                    granted: s.batteryOptimizationIgnored,
                    onTap: cubit.requestBatteryOptimization,
                  ),
                  SizedBox(height: 16.h),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 13.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      child: const Text(AppStrings.done),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.granted,
    required this.onTap,
    this.extraFooter,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool granted;
  final VoidCallback onTap;
  final Widget? extraFooter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = granted ? AppColors.accentLime : theme.colorScheme.primary;
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: granted
              ? AppColors.accentLime.withValues(alpha: 0.35)
              : theme.colorScheme.outline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, size: 20.r, color: accent),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              granted
                  ? Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentLime.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_rounded,
                            size: 14.r,
                            color: AppColors.accentLime,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            AppStrings.statusGranted,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accentLime,
                            ),
                          ),
                        ],
                      ),
                    )
                  : FilledButton.tonal(
                      onPressed: onTap,
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        AppStrings.statusRequired,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
            ],
          ),
          if (extraFooter != null) extraFooter!,
        ],
      ),
    );
  }
}

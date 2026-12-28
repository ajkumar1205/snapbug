import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:snapbug/core/constants/app_colors.dart';
import 'package:snapbug/core/constants/app_strings.dart';
import 'package:snapbug/core/widgets/status_chip.dart';
import 'package:snapbug/features/assistive/presentation/bloc/assistive_cubit.dart';
import 'package:snapbug/features/assistive/presentation/bloc/assistive_state.dart';
import 'package:snapbug/features/assistive/presentation/widgets/permission_guide_sheet.dart';

class AssistiveControlCard extends StatelessWidget {
  const AssistiveControlCard({super.key, required this.onImportScreenshot});

  final VoidCallback onImportScreenshot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<AssistiveCubit, AssistiveState>(
      builder: (context, state) {
        final s = state.status;
        final isRunning = s.ballRunning;
        final cubit = context.read<AssistiveCubit>();

        return Container(
          padding: EdgeInsets.all(18.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22.r),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isRunning
                  ? [
                      theme.colorScheme.primary.withValues(alpha: 0.22),
                      theme.colorScheme.surface,
                    ]
                  : [
                      theme.colorScheme.surface,
                      theme.colorScheme.surface,
                    ],
            ),
            border: Border.all(
              color: isRunning
                  ? theme.colorScheme.primary.withValues(alpha: 0.55)
                  : theme.colorScheme.outline,
              width: isRunning ? 1.4 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48.r,
                    height: 48.r,
                    decoration: BoxDecoration(
                      color: isRunning
                          ? theme.colorScheme.primary
                          : theme.colorScheme.primary.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      boxShadow: isRunning
                          ? [
                              BoxShadow(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.35),
                                blurRadius: 16,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                    child: Icon(
                      Icons.bug_report_rounded,
                      size: 26.r,
                      color: isRunning
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.primary,
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              AppStrings.assistiveBallTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Container(
                              width: 8.r,
                              height: 8.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isRunning
                                    ? AppColors.accentLime
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          isRunning
                              ? AppStrings.ballActive
                              : (s.coreReady
                                  ? AppStrings.allReadyMessage
                                  : AppStrings.missingPermissionsMessage),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  StatusChip(
                    icon: Icons.layers_rounded,
                    label: 'Overlay',
                    active: s.overlayGranted,
                    onTap: () => PermissionGuideSheet.show(context),
                  ),
                  StatusChip(
                    icon: Icons.screenshot_rounded,
                    label: 'Capture',
                    active: s.accessibilityEnabled,
                    onTap: () => PermissionGuideSheet.show(context),
                  ),
                  StatusChip(
                    icon: Icons.mic_rounded,
                    label: 'Mic',
                    active: s.micGranted,
                    onTap: () => PermissionGuideSheet.show(context),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        if (!s.overlayGranted || !s.accessibilityEnabled) {
                          if (!isRunning) {
                            await PermissionGuideSheet.show(context);
                            return;
                          }
                        }
                        await cubit.toggleBall();
                      },
                      icon: Icon(
                        isRunning
                            ? Icons.stop_circle_outlined
                            : Icons.play_arrow_rounded,
                        size: 20.r,
                      ),
                      label: Text(
                        isRunning ? AppStrings.stopBall : AppStrings.startBall,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.sp,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: isRunning
                            ? AppColors.accentCoral
                            : theme.colorScheme.primary,
                        foregroundColor: isRunning
                            ? Colors.white
                            : theme.colorScheme.onPrimary,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  IconButton.filledTonal(
                    tooltip: AppStrings.setupPermissions,
                    onPressed: () => PermissionGuideSheet.show(context),
                    icon: Icon(Icons.tune_rounded, size: 20.r),
                    style: IconButton.styleFrom(
                      minimumSize: Size(46.r, 46.r),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  IconButton.filledTonal(
                    tooltip: AppStrings.importScreenshot,
                    onPressed: onImportScreenshot,
                    icon: Icon(Icons.add_photo_alternate_outlined, size: 20.r),
                    style: IconButton.styleFrom(
                      minimumSize: Size(46.r, 46.r),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

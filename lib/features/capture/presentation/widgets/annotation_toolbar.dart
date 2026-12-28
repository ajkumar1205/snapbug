import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:snapbug/core/constants/app_colors.dart';
import 'package:snapbug/features/capture/domain/models/annotation_stroke.dart';

class AnnotationToolbar extends StatelessWidget {
  const AnnotationToolbar({
    super.key,
    required this.selectedTool,
    required this.selectedColor,
    required this.strokeWidth,
    required this.canUndo,
    required this.canRedo,
    required this.canClear,
    required this.onToolChanged,
    required this.onColorChanged,
    required this.onStrokeWidthChanged,
    required this.onUndo,
    required this.onRedo,
    required this.onClear,
  });

  final AnnotationTool selectedTool;
  final Color selectedColor;
  final double strokeWidth;
  final bool canUndo;
  final bool canRedo;
  final bool canClear;
  final ValueChanged<AnnotationTool> onToolChanged;
  final ValueChanged<Color> onColorChanged;
  final ValueChanged<double> onStrokeWidthChanged;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 10.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.96),
        border: Border(top: BorderSide(color: theme.colorScheme.outline)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ToolButton(
                icon: Icons.edit_rounded,
                tooltip: 'Pen',
                selected: selectedTool == AnnotationTool.pen,
                onTap: () => onToolChanged(AnnotationTool.pen),
              ),
              _ToolButton(
                icon: Icons.border_color_rounded,
                tooltip: 'Highlight',
                selected: selectedTool == AnnotationTool.highlighter,
                onTap: () => onToolChanged(AnnotationTool.highlighter),
              ),
              _ToolButton(
                icon: Icons.crop_square_rounded,
                tooltip: 'Box',
                selected: selectedTool == AnnotationTool.rect,
                onTap: () => onToolChanged(AnnotationTool.rect),
              ),
              _ToolButton(
                icon: Icons.circle_outlined,
                tooltip: 'Circle',
                selected: selectedTool == AnnotationTool.oval,
                onTap: () => onToolChanged(AnnotationTool.oval),
              ),
              _ToolButton(
                icon: Icons.north_east_rounded,
                tooltip: 'Arrow',
                selected: selectedTool == AnnotationTool.arrow,
                onTap: () => onToolChanged(AnnotationTool.arrow),
              ),
              Container(
                width: 1,
                height: 24.h,
                color: theme.colorScheme.outline,
              ),
              IconButton(
                onPressed: canUndo ? onUndo : null,
                icon: Icon(Icons.undo_rounded, size: 20.r),
                visualDensity: VisualDensity.compact,
                tooltip: 'Undo',
              ),
              IconButton(
                onPressed: canRedo ? onRedo : null,
                icon: Icon(Icons.redo_rounded, size: 20.r),
                visualDensity: VisualDensity.compact,
                tooltip: 'Redo',
              ),
              IconButton(
                onPressed: canClear ? onClear : null,
                icon: Icon(Icons.delete_sweep_outlined, size: 20.r),
                visualDensity: VisualDensity.compact,
                tooltip: 'Clear',
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: AppColors.annotationPalette.map((color) {
                    final active = selectedColor.toARGB32() == color.toARGB32();
                    return GestureDetector(
                      onTap: () => onColorChanged(color),
                      child: Container(
                        width: 28.r,
                        height: 28.r,
                        margin: EdgeInsets.only(right: 10.w),
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: active
                                ? theme.colorScheme.primary
                                : Colors.black26,
                            width: active ? 2.5 : 1,
                          ),
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.45),
                                    blurRadius: 8,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              _StrokeChip(
                size: 4.0,
                dotRadius: 4.r,
                active: strokeWidth <= 4.5,
                onTap: () => onStrokeWidthChanged(4.0),
              ),
              SizedBox(width: 6.w),
              _StrokeChip(
                size: 7.0,
                dotRadius: 6.5.r,
                active: strokeWidth > 4.5 && strokeWidth <= 8.5,
                onTap: () => onStrokeWidthChanged(7.0),
              ),
              SizedBox(width: 6.w),
              _StrokeChip(
                size: 11.0,
                dotRadius: 9.r,
                active: strokeWidth > 8.5,
                onTap: () => onStrokeWidthChanged(11.0),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          width: 38.r,
          height: 38.r,
          decoration: BoxDecoration(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(
            icon,
            size: 19.r,
            color: selected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _StrokeChip extends StatelessWidget {
  const _StrokeChip({
    required this.size,
    required this.dotRadius,
    required this.active,
    required this.onTap,
  });

  final double size;
  final double dotRadius;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30.r,
        height: 30.r,
        decoration: BoxDecoration(
          color: active
              ? theme.colorScheme.primary.withValues(alpha: 0.18)
              : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: active ? theme.colorScheme.primary : Colors.transparent,
          ),
        ),
        child: Center(
          child: Container(
            width: dotRadius,
            height: dotRadius,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

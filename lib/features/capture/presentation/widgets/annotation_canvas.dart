import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:snapbug/features/capture/domain/models/annotation_stroke.dart';

class AnnotationCanvas extends StatelessWidget {
  const AnnotationCanvas({
    super.key,
    required this.repaintKey,
    required this.imagePath,
    required this.imageAspectRatio,
    required this.strokes,
    required this.activeStroke,
    required this.onStrokeStart,
    required this.onStrokeUpdate,
    required this.onStrokeEnd,
  });

  final GlobalKey repaintKey;
  final String imagePath;
  final double imageAspectRatio;
  final List<AnnotationStroke> strokes;
  final AnnotationStroke? activeStroke;
  final ValueChanged<Offset> onStrokeStart;
  final ValueChanged<Offset> onStrokeUpdate;
  final VoidCallback onStrokeEnd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: imageAspectRatio,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return RepaintBoundary(
              key: repaintKey,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (d) => onStrokeStart(_clamp(d.localPosition, constraints)),
                onPanUpdate: (d) => onStrokeUpdate(_clamp(d.localPosition, constraints)),
                onPanEnd: (_) => onStrokeEnd(),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      File(imagePath),
                      fit: BoxFit.fill,
                      gaplessPlayback: true,
                    ),
                    CustomPaint(
                      painter: _AnnotationPainter(
                        strokes: strokes,
                        activeStroke: activeStroke,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Offset _clamp(Offset pos, BoxConstraints c) {
    return Offset(
      pos.dx.clamp(0.0, c.maxWidth),
      pos.dy.clamp(0.0, c.maxHeight),
    );
  }
}

class _AnnotationPainter extends CustomPainter {
  _AnnotationPainter({
    required this.strokes,
    required this.activeStroke,
  });

  final List<AnnotationStroke> strokes;
  final AnnotationStroke? activeStroke;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      _drawStroke(canvas, stroke);
    }
    if (activeStroke != null) {
      _drawStroke(canvas, activeStroke!);
    }
  }

  void _drawStroke(Canvas canvas, AnnotationStroke stroke) {
    if (stroke.points.isEmpty) return;

    final paint = Paint()
      ..color = stroke.tool == AnnotationTool.highlighter
          ? stroke.color.withValues(alpha: 0.38)
          : stroke.color
      ..strokeWidth = stroke.tool == AnnotationTool.highlighter
          ? stroke.strokeWidth * 3.4
          : stroke.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    switch (stroke.tool) {
      case AnnotationTool.pen:
      case AnnotationTool.highlighter:
        if (stroke.points.length == 1) {
          canvas.drawCircle(
            stroke.points.first,
            paint.strokeWidth / 2,
            paint..style = PaintingStyle.fill,
          );
          return;
        }
        final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);
        for (var i = 1; i < stroke.points.length; i++) {
          final p = stroke.points[i];
          path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path, paint);
      case AnnotationTool.rect:
        final rect = Rect.fromPoints(stroke.start, stroke.end);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          paint,
        );
      case AnnotationTool.oval:
        final rect = Rect.fromPoints(stroke.start, stroke.end);
        canvas.drawOval(rect, paint);
      case AnnotationTool.arrow:
        _drawArrow(canvas, stroke.start, stroke.end, paint);
    }
  }

  void _drawArrow(Canvas canvas, Offset start, Offset end, Paint paint) {
    canvas.drawLine(start, end, paint);
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final distance = math.sqrt(dx * dx + dy * dy);
    if (distance < 6) return;

    final angle = math.atan2(dy, dx);
    final headLength = (paint.strokeWidth * 4.2).clamp(14.0, 28.0);
    const headAngle = math.pi / 6;

    final p1 = Offset(
      end.dx - headLength * math.cos(angle - headAngle),
      end.dy - headLength * math.sin(angle - headAngle),
    );
    final p2 = Offset(
      end.dx - headLength * math.cos(angle + headAngle),
      end.dy - headLength * math.sin(angle + headAngle),
    );

    final path = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(end.dx, end.dy)
      ..lineTo(p2.dx, p2.dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _AnnotationPainter oldDelegate) {
    return true;
  }
}

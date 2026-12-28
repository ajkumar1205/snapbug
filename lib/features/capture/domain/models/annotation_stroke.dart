import 'package:flutter/material.dart';

enum AnnotationTool {
  pen,
  highlighter,
  rect,
  oval,
  arrow,
}

class AnnotationStroke {
  AnnotationStroke({
    required this.tool,
    required this.color,
    required this.strokeWidth,
    required this.points,
  });

  final AnnotationTool tool;
  final Color color;
  final double strokeWidth;
  final List<Offset> points;

  Offset get start => points.first;
  Offset get end => points.last;

  AnnotationStroke copyWithPoints(List<Offset> newPoints) {
    return AnnotationStroke(
      tool: tool,
      color: color,
      strokeWidth: strokeWidth,
      points: newPoints,
    );
  }
}

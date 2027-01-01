import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'geometry.dart';

/// Default palette used when a caller does not supply colors.
const List<Color> kDefaultRadialColors = <Color>[
  Color(0xFF1F6F8B),
  Color(0xFF99A66B),
  Color(0xFFE07A5F),
  Color(0xFF3D5A80),
  Color(0xFFC9A227),
  Color(0xFF6D597A),
  Color(0xFF2A9D8F),
  Color(0xFFBC6C25),
];

/// Paints a circle, equal sectors, and colored dots on a polar grid.
class RadialPainter extends CustomPainter {
  RadialPainter({
    required List<double> values,
    required List<Color> colors,
    required List<double> angles,
    this.angleOffset = 0,
    this.sectorCount = 0,
    this.ringColor = const Color(0xFF334155),
    this.sectorColor = const Color(0xFF94A3B8),
  })  : values = List<double>.unmodifiable(List<double>.from(values)),
        colors = List<Color>.unmodifiable(List<Color>.from(colors)),
        angles = List<double>.unmodifiable(List<double>.from(angles));

  /// Copied sample magnitudes. Higher values draw larger dots.
  final List<double> values;

  /// Copied sample colors.
  final List<Color> colors;

  /// Copied sample angles in degrees. `0°` is at the top; clockwise is positive.
  final List<double> angles;

  /// Extra clockwise rotation applied to sectors and dots.
  final double angleOffset;

  /// Number of equal sectors. Zero draws only the outer circle.
  final int sectorCount;

  /// Stroke color of the outer circle.
  final Color ringColor;

  /// Stroke color of sector rays.
  final Color sectorColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (!_usableSize(size)) {
      return;
    }

    late final Offset center;
    late final double radius;
    try {
      center = chartCenter(size);
      radius = math.min(
        chartRadius(size),
        math.min(size.width, size.height) / 2,
      );
    } on ArgumentError {
      return;
    }

    if (radius <= 0) {
      return;
    }

    final ringPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, radius * 0.03)
      ..isAntiAlias = true;
    canvas.drawCircle(center, radius, ringPaint);

    final sectors = sectorCount < 0 ? 0 : sectorCount;
    if (sectors > 0) {
      final sectorPaint = Paint()
        ..color = sectorColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, radius * 0.015)
        ..isAntiAlias = true;
      final step = 360.0 / sectors;
      for (var i = 0; i < sectors; i++) {
        final degrees = _safeDegrees(i * step + _safeOffset());
        if (degrees == null) {
          continue;
        }
        final outer = pointFromDegrees(
          center: center,
          radius: radius,
          degrees: degrees,
        );
        canvas.drawLine(center, outer, sectorPaint);
      }
    }

    final count =
        math.min(values.length, math.min(colors.length, angles.length));
    if (count == 0) {
      return;
    }

    var maxValue = 0.0;
    for (var i = 0; i < count; i++) {
      final value = values[i];
      if (value.isFinite && value > maxValue) {
        maxValue = value;
      }
    }

    for (var i = 0; i < count; i++) {
      final degrees = _safeDegrees(angles[i] + _safeOffset());
      if (degrees == null) {
        continue;
      }
      final value = values[i];
      final magnitude = (!value.isFinite || maxValue <= 0)
          ? 0.55
          : (0.28 + 0.62 * (value.abs() / maxValue)).clamp(0.2, 0.92);
      final dotCenter = pointFromDegrees(
        center: center,
        radius: radius * magnitude,
        degrees: degrees,
      );
      final dotRadius = math.max(2.0, radius * 0.06);
      canvas.drawCircle(
        dotCenter,
        dotRadius,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.fill
          ..isAntiAlias = true,
      );
    }
  }

  @override
  bool shouldRepaint(covariant RadialPainter oldDelegate) {
    return angleOffset != oldDelegate.angleOffset ||
        sectorCount != oldDelegate.sectorCount ||
        ringColor != oldDelegate.ringColor ||
        sectorColor != oldDelegate.sectorColor ||
        !listEquals(values, oldDelegate.values) ||
        !listEquals(colors, oldDelegate.colors) ||
        !listEquals(angles, oldDelegate.angles);
  }

  double _safeOffset() => angleOffset.isFinite ? angleOffset : 0;

  double? _safeDegrees(double degrees) {
    if (!degrees.isFinite) {
      return null;
    }
    return normalizeDegrees(degrees);
  }

  bool _usableSize(Size size) {
    return size.width.isFinite &&
        size.height.isFinite &&
        size.width > 0 &&
        size.height > 0;
  }
}

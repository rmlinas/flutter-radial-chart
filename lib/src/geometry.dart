import 'dart:math' as math;
import 'dart:ui';

/// Rejects NaN, infinity, and optionally negative values.
double requireFiniteNumber(
  double value,
  String name, {
  bool allowNegative = true,
}) {
  if (!value.isFinite) {
    throw ArgumentError.value(value, name, 'must be a finite number');
  }
  if (!allowNegative && value < 0) {
    throw ArgumentError.value(value, name, 'must not be negative');
  }
  return value;
}

/// Wraps [degrees] into the half-open range `[0, 360)`.
double normalizeDegrees(double degrees) {
  requireFiniteNumber(degrees, 'degrees');
  var normalized = degrees % 360.0;
  if (normalized < 0) {
    normalized += 360.0;
  }
  if (normalized >= 360.0) {
    normalized = 0.0;
  }
  return normalized;
}

/// Center of a rectangular drawing area.
Offset chartCenter(Size size) {
  requireFiniteNumber(size.width, 'width', allowNegative: false);
  requireFiniteNumber(size.height, 'height', allowNegative: false);
  return Offset(size.width / 2, size.height / 2);
}

/// Radius used for polar placement.
///
/// When [radius] is omitted, the largest circle that fits in [size] is used.
double chartRadius(Size size, {double? radius}) {
  requireFiniteNumber(size.width, 'width', allowNegative: false);
  requireFiniteNumber(size.height, 'height', allowNegative: false);
  if (radius != null) {
    return requireFiniteNumber(radius, 'radius', allowNegative: false);
  }
  return math.min(size.width, size.height) / 2;
}

/// Cartesian point for a polar angle.
///
/// `0°` is at the top of the chart. Positive angles increase clockwise.
Offset pointFromDegrees({
  required Offset center,
  required double radius,
  required double degrees,
}) {
  requireFiniteNumber(center.dx, 'center.dx');
  requireFiniteNumber(center.dy, 'center.dy');
  requireFiniteNumber(radius, 'radius', allowNegative: false);
  final theta = normalizeDegrees(degrees) * math.pi / 180.0;
  return Offset(
    center.dx + radius * math.sin(theta),
    center.dy - radius * math.cos(theta),
  );
}

import 'dart:ui';

import 'package:flutter_radial_chart/src/geometry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const area = Size(200, 100);

  test('center of a 200x100 area is (100, 50)', () {
    expect(chartCenter(area), const Offset(100, 50));
  });

  test('explicit radius 40 is kept for a 200x100 area', () {
    expect(chartRadius(area, radius: 40), 40);
  });

  test('0 degrees is at the top and 90 degrees is to the right', () {
    final center = chartCenter(area);
    final top = pointFromDegrees(center: center, radius: 40, degrees: 0);
    final right = pointFromDegrees(center: center, radius: 40, degrees: 90);
    expect(top.dx, closeTo(100, 1e-6));
    expect(top.dy, closeTo(10, 1e-6));
    expect(right.dx, closeTo(140, 1e-6));
    expect(right.dy, closeTo(50, 1e-6));
  });

  test('-90 degrees matches 270 degrees within 1e-6', () {
    final center = chartCenter(area);
    final negative = pointFromDegrees(center: center, radius: 40, degrees: -90);
    final wrapped = pointFromDegrees(center: center, radius: 40, degrees: 270);
    expect(negative.dx, closeTo(wrapped.dx, 1e-6));
    expect(negative.dy, closeTo(wrapped.dy, 1e-6));
    expect(normalizeDegrees(-90), closeTo(normalizeDegrees(270), 1e-6));
  });

  test('angles outside one turn are normalized', () {
    expect(normalizeDegrees(360), 0);
    expect(normalizeDegrees(450), closeTo(90, 1e-6));
    expect(normalizeDegrees(-450), closeTo(270, 1e-6));
  });

  test('0, 360, and -360 degrees land on the same point', () {
    final center = chartCenter(area);
    final zero = pointFromDegrees(center: center, radius: 40, degrees: 0);
    final fullTurn = pointFromDegrees(center: center, radius: 40, degrees: 360);
    final negativeTurn =
        pointFromDegrees(center: center, radius: 40, degrees: -360);
    expect(fullTurn.dx, closeTo(zero.dx, 1e-6));
    expect(fullTurn.dy, closeTo(zero.dy, 1e-6));
    expect(negativeTurn.dx, closeTo(zero.dx, 1e-6));
    expect(negativeTurn.dy, closeTo(zero.dy, 1e-6));
    expect(zero.dx.isFinite && zero.dy.isFinite, isTrue);
  });

  test('angle offset rotates a 0 degree point onto 90 degrees', () {
    final center = chartCenter(area);
    final offsetPoint =
        pointFromDegrees(center: center, radius: 40, degrees: 0 + 90);
    final right = pointFromDegrees(center: center, radius: 40, degrees: 90);
    expect(offsetPoint.dx, closeTo(right.dx, 1e-6));
    expect(offsetPoint.dy, closeTo(right.dy, 1e-6));
    final wrappedOffset =
        pointFromDegrees(center: center, radius: 40, degrees: 360 + 90);
    expect(wrappedOffset.dx, closeTo(right.dx, 1e-6));
    expect(wrappedOffset.dy, closeTo(right.dy, 1e-6));
  });

  test('very small finite area still yields finite center and radius', () {
    const tiny = Size(1, 1);
    final center = chartCenter(tiny);
    final radius = chartRadius(tiny);
    expect(center.dx.isFinite && center.dy.isFinite, isTrue);
    expect(radius.isFinite, isTrue);
    expect(radius, closeTo(0.5, 1e-6));
    final point = pointFromDegrees(center: center, radius: radius, degrees: 360);
    expect(point.dx.isFinite && point.dy.isFinite, isTrue);
  });

  test('negative radius is rejected', () {
    expect(
      () => pointFromDegrees(
        center: const Offset(100, 50),
        radius: -1,
        degrees: 0,
      ),
      throwsArgumentError,
    );
    expect(() => chartRadius(area, radius: -8), throwsArgumentError);
  });

  test('NaN and infinity are rejected', () {
    const nan = double.nan;
    const inf = double.infinity;
    expect(() => normalizeDegrees(nan), throwsArgumentError);
    expect(() => normalizeDegrees(inf), throwsArgumentError);
    expect(
      () => pointFromDegrees(
        center: const Offset(100, 50),
        radius: nan,
        degrees: 0,
      ),
      throwsArgumentError,
    );
    expect(
      () => pointFromDegrees(
        center: const Offset(inf, 50),
        radius: 40,
        degrees: 0,
      ),
      throwsArgumentError,
    );
    expect(() => chartCenter(const Size(inf, 100)), throwsArgumentError);
    expect(() => chartRadius(area, radius: inf), throwsArgumentError);
  });
}

import 'dart:ui';

import 'package:flutter_radial_chart/src/radial_painter.dart';
import 'package:flutter_test/flutter_test.dart';

RadialPainter _painter({
  List<double>? values,
  List<Color>? colors,
  List<double>? angles,
  double angleOffset = 0,
  int sectorCount = 4,
}) {
  return RadialPainter(
    values: values ?? const <double>[1, 2, 3],
    colors: colors ??
        const <Color>[
          Color(0xFF1F6F8B),
          Color(0xFF99A66B),
          Color(0xFFE07A5F),
        ],
    angles: angles ?? const <double>[0, 120, 240],
    angleOffset: angleOffset,
    sectorCount: sectorCount,
  );
}

void _paint(RadialPainter painter, Size size) {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  painter.paint(canvas, size);
  recorder.endRecording();
}

void main() {
  test('empty and tiny areas do not throw', () {
    final painter =
        _painter(values: const [], colors: const [], angles: const []);
    expect(() => _paint(painter, Size.zero), returnsNormally);
    expect(() => _paint(painter, const Size(1, 1)), returnsNormally);
    expect(() => _paint(_painter(), const Size(2, 1)), returnsNormally);
    expect(() => _paint(_painter(), const Size(200, 100)), returnsNormally);
  });

  test('input lists are copied into immutable lists', () {
    final values = <double>[4, 5];
    final colors = <Color>[const Color(0xFF111111), const Color(0xFF222222)];
    final angles = <double>[10, 20];
    final painter = RadialPainter(
      values: values,
      colors: colors,
      angles: angles,
    );
    values[0] = 99;
    colors[0] = const Color(0xFFFFFFFF);
    angles[0] = 180;
    expect(painter.values, <double>[4, 5]);
    expect(painter.colors.first, const Color(0xFF111111));
    expect(painter.angles, <double>[10, 20]);
    expect(() => painter.values[0] = 1, throwsUnsupportedError);
  });

  test('equivalent data does not repaint', () {
    final first = _painter();
    final second = _painter(
      values: <double>[1, 2, 3],
      colors: <Color>[
        const Color(0xFF1F6F8B),
        const Color(0xFF99A66B),
        const Color(0xFFE07A5F),
      ],
      angles: <double>[0, 120, 240],
    );
    expect(first.shouldRepaint(second), isFalse);
  });

  test('changing a color or an angle does repaint', () {
    final baseline = _painter();
    final recolored = _painter(
      colors: const <Color>[
        Color(0xFF000000),
        Color(0xFF99A66B),
        Color(0xFFE07A5F),
      ],
    );
    final rotated = _painter(angles: const <double>[15, 120, 240]);
    final offset = _painter(angleOffset: 12);
    final resized = _painter(values: const <double>[1, 2, 9]);
    expect(baseline.shouldRepaint(recolored), isTrue);
    expect(baseline.shouldRepaint(rotated), isTrue);
    expect(baseline.shouldRepaint(offset), isTrue);
    expect(baseline.shouldRepaint(resized), isTrue);
  });

  test('full-turn angles and offset paint a tiny area without throwing', () {
    final painter = _painter(
      angles: const <double>[0, 360, -360],
      angleOffset: 90,
    );
    expect(() => _paint(painter, const Size(1, 1)), returnsNormally);
    expect(() => _paint(painter, const Size(0.5, 0.5)), returnsNormally);
    expect(() => _paint(painter, Size.zero), returnsNormally);
  });

  test('shrinking the paint area does not throw or produce NaN sizes', () {
    final painter = _painter(angleOffset: -360);
    for (final size in <Size>[
      const Size(200, 100),
      const Size(20, 20),
      const Size(3, 8),
      const Size(1, 1),
    ]) {
      expect(size.width.isFinite && size.height.isFinite, isTrue);
      expect(() => _paint(painter, size), returnsNormally);
    }
  });
}

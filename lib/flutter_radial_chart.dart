/// A static radial chart with user-supplied labels.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'src/geometry.dart';
import 'src/radial_painter.dart';

export 'src/geometry.dart';
export 'src/radial_painter.dart';

/// Width below which labels move to a legend under the chart.
const double kRadialChartLegendBreakpoint = 360;

/// Maximum width of a label placed around the chart.
const double kRadialChartLabelMaxWidth = 96;

/// Static radial chart with equal sectors, colored points, and labels.
class RadialChart extends StatelessWidget {
  /// Creates a radial chart.
  ///
  /// [angles] and [labels] must have the same length. Optional [values] and
  /// [colors] must match that length when they are provided.
  RadialChart({
    super.key,
    required this.sectorCount,
    required List<double> angles,
    required List<String> labels,
    required this.semanticDescription,
    List<double>? values,
    List<Color>? colors,
    this.angleOffset = 0,
  })  : angles = List<double>.unmodifiable(List<double>.from(angles)),
        labels = List<String>.unmodifiable(List<String>.from(labels)),
        values = List<double>.unmodifiable(
          List<double>.from(values ?? List<double>.filled(angles.length, 1)),
        ),
        colors = List<Color>.unmodifiable(
          List<Color>.from(
            colors ??
                List<Color>.generate(
                  angles.length,
                  (index) =>
                      kDefaultRadialColors[index % kDefaultRadialColors.length],
                ),
          ),
        ) {
    if (this.labels.length != this.angles.length) {
      throw ArgumentError('angles and labels must have the same length');
    }
    if (this.values.length != this.angles.length) {
      throw ArgumentError('values must match the number of angles');
    }
    if (this.colors.length != this.angles.length) {
      throw ArgumentError('colors must match the number of angles');
    }
  }

  /// Number of equal sectors drawn on the ring.
  final int sectorCount;

  /// Polar angles in degrees. `0°` is at the top; clockwise is positive.
  final List<double> angles;

  /// User-facing names for each point.
  final List<String> labels;

  /// Optional magnitudes. Larger values sit farther from the center.
  final List<double> values;

  /// Point colors. A default palette is used when this is omitted.
  final List<Color> colors;

  /// Screen-reader summary of the chart as a whole.
  final String semanticDescription;

  /// Extra clockwise rotation applied to sectors and points.
  final double angleOffset;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 320.0;
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final around = _tryAroundLabels(
          width: width,
          angles: angles,
          labels: labels,
          angleOffset: angleOffset,
          textScale: textScale,
        );
        final useLegend = width < kRadialChartLegendBreakpoint ||
            textScale > 1.35 ||
            around == null;

        final chart = _ChartCanvas(
          sectorCount: sectorCount,
          angles: angles,
          values: values,
          colors: colors,
          angleOffset: angleOffset,
          labels: labels,
          aroundLabels: useLegend ? null : around,
        );

        final body = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            chart,
            if (useLegend) _Legend(labels: labels, colors: colors),
          ],
        );

        final content = constraints.maxHeight.isFinite
            ? SingleChildScrollView(child: body)
            : body;

        return Semantics(
          container: true,
          explicitChildNodes: true,
          label: semanticDescription,
          child: content,
        );
      },
    );
  }
}

class _AroundLabel {
  const _AroundLabel({
    required this.rect,
    required this.label,
  });

  final Rect rect;
  final String label;
}

class _AroundLayout {
  const _AroundLayout({
    required this.canvasSize,
    required this.paintSize,
    required this.labels,
  });

  final Size canvasSize;
  final double paintSize;
  final List<_AroundLabel> labels;
}

_AroundLayout? _tryAroundLabels({
  required double width,
  required List<double> angles,
  required List<String> labels,
  required double angleOffset,
  required double textScale,
}) {
  if (labels.isEmpty) {
    final side = math.max(48.0, width);
    return _AroundLayout(
      canvasSize: Size(width, side),
      paintSize: math.max(8.0, side - 24),
      labels: const <_AroundLabel>[],
    );
  }

  final labelWidth = math.min(
    kRadialChartLabelMaxWidth,
    math.max(48.0, width * 0.22),
  );
  final labelHeight = 36.0 * textScale;
  // Reserve a full label box plus a gap so side labels stay inside the canvas.
  final pad = math.max(labelWidth, labelHeight) + 10;
  final canvasHeight = math.max(48.0, width);
  final paintSize = math.max(8.0, math.min(width, canvasHeight) - pad * 2);
  if (paintSize < 48) {
    return null;
  }

  final center = Offset(width / 2, canvasHeight / 2);
  final ringRadius = paintSize / 2;
  final placed = <_AroundLabel>[];

  for (var i = 0; i < labels.length; i++) {
    final degrees = (angles[i].isFinite ? angles[i] : 0.0) +
        (angleOffset.isFinite ? angleOffset : 0.0);
    if (!degrees.isFinite) {
      return null;
    }
    final theta = normalizeDegrees(degrees) * math.pi / 180.0;
    final outward = Offset(math.sin(theta), -math.cos(theta));
    final halfExtent = (labelWidth / 2) * outward.dx.abs() +
        (labelHeight / 2) * outward.dy.abs();
    final labelCenter = pointFromDegrees(
      center: center,
      radius: ringRadius + 8 + halfExtent,
      degrees: degrees,
    );
    var left = labelCenter.dx - labelWidth / 2;
    var top = labelCenter.dy - labelHeight / 2;
    if (left < 0 ||
        top < 0 ||
        left + labelWidth > width ||
        top + labelHeight > canvasHeight) {
      return null;
    }
    final rect = Rect.fromLTWH(left, top, labelWidth, labelHeight);
    if (_rectHitsCircle(rect, center, ringRadius + 2)) {
      return null;
    }
    for (final other in placed) {
      if (rect.inflate(2).overlaps(other.rect)) {
        return null;
      }
    }
    placed.add(_AroundLabel(rect: rect, label: labels[i]));
  }

  return _AroundLayout(
    canvasSize: Size(width, canvasHeight),
    paintSize: paintSize,
    labels: placed,
  );
}

bool _rectHitsCircle(Rect rect, Offset center, double radius) {
  final nearestX = center.dx.clamp(rect.left, rect.right);
  final nearestY = center.dy.clamp(rect.top, rect.bottom);
  final dx = nearestX - center.dx;
  final dy = nearestY - center.dy;
  return dx * dx + dy * dy < radius * radius;
}

class _ChartCanvas extends StatelessWidget {
  const _ChartCanvas({
    required this.sectorCount,
    required this.angles,
    required this.values,
    required this.colors,
    required this.angleOffset,
    required this.labels,
    required this.aroundLabels,
  });

  final int sectorCount;
  final List<double> angles;
  final List<double> values;
  final List<Color> colors;
  final double angleOffset;
  final List<String> labels;
  final _AroundLayout? aroundLabels;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 320.0;
        final layout = aroundLabels;
        final canvasHeight = layout?.canvasSize.height ?? math.max(48.0, width);
        final paintSize = layout?.paintSize ?? math.max(8.0, canvasHeight - 24);

        return SizedBox(
          width: width,
          height: canvasHeight,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: (width - paintSize) / 2,
                top: (canvasHeight - paintSize) / 2,
                width: paintSize,
                height: paintSize,
                child: CustomPaint(
                  painter: RadialPainter(
                    values: values,
                    colors: colors,
                    angles: angles,
                    angleOffset: angleOffset,
                    sectorCount: sectorCount,
                  ),
                ),
              ),
              if (layout != null)
                for (final item in layout.labels)
                  Positioned(
                    left: item.rect.left,
                    top: item.rect.top,
                    width: item.rect.width,
                    height: item.rect.height,
                    child: Semantics(
                      label: item.label,
                      child: ExcludeSemantics(
                        child: Text(
                          item.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12, height: 1.1),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.labels, required this.colors});

  final List<String> labels;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < labels.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colors[i],
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      labels[i],
                      semanticsLabel: labels[i],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

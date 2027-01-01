import 'package:flutter/widgets.dart';
import 'package:flutter_radial_chart/flutter_radial_chart.dart';
import 'package:flutter_test/flutter_test.dart';

const _longLabels = <String>[
  'Early neighborhood walk with a thermos of tea',
  'Focused writing block beside the south window',
  'Shared lunch and a short stretch break',
  'Errands across town with two canvas bags',
  'Evening reading in the armchair by the lamp',
];

const _angles = <double>[20, 80, 150, 220, 300];

const _overlappingAngles = <double>[8, 16, 24, 32, 40];

Widget _app({
  required double width,
  required double textScale,
  required List<String> labels,
  List<double> angles = _angles,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: Size(width, 900),
      textScaler: TextScaler.linear(textScale),
    ),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: width,
          child: RadialChart(
            sectorCount: 6,
            angles: angles,
            labels: labels,
            semanticDescription: 'Fictional daily activity chart',
          ),
        ),
      ),
    ),
  );
}

Future<void> _expectReachableLabels(
  WidgetTester tester,
  List<String> labels,
) async {
  final semantics = tester.ensureSemantics();
  expect(
    find.bySemanticsLabel('Fictional daily activity chart'),
    findsOneWidget,
  );
  for (final label in labels) {
    expect(find.bySemanticsLabel(label), findsWidgets);
  }
  semantics.dispose();
}

void main() {
  testWidgets('240 px width with long names does not overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(240, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _app(width: 240, textScale: 1, labels: _longLabels),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(_longLabels.first), findsOneWidget);
    await _expectReachableLabels(tester, _longLabels);
  });

  testWidgets('600 px width with short names keeps labels reachable',
      (tester) async {
    const shortLabels = <String>['Rest', 'Work', 'Walk', 'Cook', 'Read'];
    await tester.binding.setSurfaceSize(const Size(600, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _app(width: 600, textScale: 1, labels: shortLabels),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _expectReachableLabels(tester, shortLabels);
  });

  testWidgets('600 px width with long names does not overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _app(width: 600, textScale: 1, labels: _longLabels),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _expectReachableLabels(tester, _longLabels);
  });

  testWidgets('enlarged text at 240 px keeps every label reachable',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(240, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _app(width: 240, textScale: 1.8, labels: _longLabels),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _expectReachableLabels(tester, _longLabels);
  });

  testWidgets('enlarged text at 600 px keeps every label reachable',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _app(width: 600, textScale: 1.8, labels: _longLabels),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _expectReachableLabels(tester, _longLabels);
  });

  testWidgets('359 px width lists short labels in a legend', (tester) async {
    await _pumpChart(
      tester,
      width: 359,
      labels: _shortLabels,
    );
    expect(tester.takeException(), isNull);
    expect(_allLabelsSitBelowChart(tester, _shortLabels), isTrue);
    await _expectReachableLabels(tester, _shortLabels);
  });

  testWidgets('360 px width places fitting short labels around the chart',
      (tester) async {
    await _pumpChart(
      tester,
      width: 360,
      labels: _shortLabels,
    );
    expect(tester.takeException(), isNull);
    expect(_allLabelsSitBelowChart(tester, _shortLabels), isFalse);
    expect(_someLabelOverlapsChartBand(tester, _shortLabels), isTrue);
    await _expectReachableLabels(tester, _shortLabels);
  });

  testWidgets('361 px width places fitting short labels around the chart',
      (tester) async {
    await _pumpChart(
      tester,
      width: 361,
      labels: _shortLabels,
    );
    expect(tester.takeException(), isNull);
    expect(_allLabelsSitBelowChart(tester, _shortLabels), isFalse);
    expect(_someLabelOverlapsChartBand(tester, _shortLabels), isTrue);
    await _expectReachableLabels(tester, _shortLabels);
  });

  testWidgets('359 px width lists overlapping long labels in a legend',
      (tester) async {
    await _pumpChart(
      tester,
      width: 359,
      labels: _longLabels,
      angles: _overlappingAngles,
    );
    expect(tester.takeException(), isNull);
    expect(_allLabelsSitBelowChart(tester, _longLabels), isTrue);
    await _expectReachableLabels(tester, _longLabels);
  });

  testWidgets('360 px width moves overlapping long labels into a legend',
      (tester) async {
    await _pumpChart(
      tester,
      width: 360,
      labels: _longLabels,
      angles: _overlappingAngles,
    );
    expect(tester.takeException(), isNull);
    expect(_allLabelsSitBelowChart(tester, _longLabels), isTrue);
    await _expectReachableLabels(tester, _longLabels);
  });

  testWidgets('361 px width moves overlapping long labels into a legend',
      (tester) async {
    await _pumpChart(
      tester,
      width: 361,
      labels: _longLabels,
      angles: _overlappingAngles,
    );
    expect(tester.takeException(), isNull);
    expect(_allLabelsSitBelowChart(tester, _longLabels), isTrue);
    await _expectReachableLabels(tester, _longLabels);
  });

  testWidgets('legend mode updates when width crosses 360 px', (tester) async {
    await tester.binding.setSurfaceSize(const Size(361, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const _WidthHost(initialWidth: 361, labels: _shortLabels),
    );
    await tester.pumpAndSettle();
    expect(_allLabelsSitBelowChart(tester, _shortLabels), isFalse);

    await tester.binding.setSurfaceSize(const Size(359, 900));
    tester.state<_WidthHostState>(find.byType(_WidthHost)).setWidth(359);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_allLabelsSitBelowChart(tester, _shortLabels), isTrue);

    await tester.binding.setSurfaceSize(const Size(361, 900));
    tester.state<_WidthHostState>(find.byType(_WidthHost)).setWidth(361);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_allLabelsSitBelowChart(tester, _shortLabels), isFalse);
    await _expectReachableLabels(tester, _shortLabels);
  });
}

const _shortLabels = <String>['Rest', 'Work', 'Walk', 'Cook', 'Read'];

Future<void> _pumpChart(
  WidgetTester tester, {
  required double width,
  required List<String> labels,
  List<double> angles = _angles,
}) async {
  await tester.binding.setSurfaceSize(Size(width, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    _app(width: width, textScale: 1, labels: labels, angles: angles),
  );
  await tester.pumpAndSettle();
}

Finder _chartPaint() {
  return find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is RadialPainter,
  );
}

bool _allLabelsSitBelowChart(WidgetTester tester, List<String> labels) {
  final paint = tester.getRect(_chartPaint());
  return labels.every((label) {
    final rect = tester.getRect(find.text(label));
    return rect.top >= paint.bottom - 0.5;
  });
}

bool _someLabelOverlapsChartBand(WidgetTester tester, List<String> labels) {
  final paint = tester.getRect(_chartPaint());
  return labels.any((label) {
    final rect = tester.getRect(find.text(label));
    return rect.bottom > paint.top && rect.top < paint.bottom;
  });
}

class _WidthHost extends StatefulWidget {
  const _WidthHost({
    required this.initialWidth,
    required this.labels,
  });

  final double initialWidth;
  final List<String> labels;

  @override
  State<_WidthHost> createState() => _WidthHostState();
}

class _WidthHostState extends State<_WidthHost> {
  late double width = widget.initialWidth;

  void setWidth(double value) {
    setState(() => width = value);
  }

  @override
  Widget build(BuildContext context) {
    return _app(width: width, textScale: 1, labels: widget.labels);
  }
}

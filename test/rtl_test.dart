import 'package:flutter/rendering.dart';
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

const _shortLabels = <String>['Rest', 'Work', 'Walk', 'Cook', 'Read'];
const _angles = <double>[20, 80, 150, 220, 300];
const _description = 'Fictional daily activity chart';

Widget _app({
  required double width,
  required double textScale,
  required List<String> labels,
  TextDirection textDirection = TextDirection.ltr,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: Size(width, 1200),
      textScaler: TextScaler.linear(textScale),
    ),
    child: Directionality(
      textDirection: textDirection,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: width,
          child: RadialChart(
            sectorCount: 6,
            angles: _angles,
            labels: labels,
            semanticDescription: _description,
          ),
        ),
      ),
    ),
  );
}

Finder _chartPaint() {
  return find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is RadialPainter,
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  required double textScale,
  required List<String> labels,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  await tester.binding.setSurfaceSize(Size(width, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    _app(
      width: width,
      textScale: textScale,
      labels: labels,
      textDirection: textDirection,
    ),
  );
  await tester.pumpAndSettle();
}

void _expectNoOverflow(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}

Future<void> _expectUniqueSemantics(
  WidgetTester tester,
  List<String> labels,
) async {
  final handle = tester.ensureSemantics();
  expect(find.bySemanticsLabel(_description), findsOneWidget);
  for (final label in labels) {
    expect(find.bySemanticsLabel(label), findsOneWidget);
  }
  handle.dispose();
}

void _expectClockwiseLabelOrder(WidgetTester tester) {
  final paint = tester.getRect(_chartPaint());
  final rest = tester.getCenter(find.text('Rest'));
  final work = tester.getCenter(find.text('Work'));
  // 20° sits above and to the right of center; 80° sits farther right.
  expect(rest.dx, greaterThan(paint.center.dx));
  expect(rest.dy, lessThan(paint.center.dy));
  expect(work.dx, greaterThan(rest.dx));
}

void main() {
  testWidgets('RTL at 240 px with long labels does not overflow',
      (tester) async {
    await _pump(
      tester,
      width: 240,
      textScale: 1,
      labels: _longLabels,
      textDirection: TextDirection.rtl,
    );
    _expectNoOverflow(tester);
    await _expectUniqueSemantics(tester, _longLabels);
  });

  testWidgets('RTL at 600 px with long labels does not overflow',
      (tester) async {
    await _pump(
      tester,
      width: 600,
      textScale: 1,
      labels: _longLabels,
      textDirection: TextDirection.rtl,
    );
    _expectNoOverflow(tester);
    await _expectUniqueSemantics(tester, _longLabels);
  });

  testWidgets('200 percent text at 240 px keeps long labels reachable',
      (tester) async {
    await _pump(
      tester,
      width: 240,
      textScale: 2,
      labels: _longLabels,
    );
    _expectNoOverflow(tester);
    await _expectUniqueSemantics(tester, _longLabels);
  });

  testWidgets('200 percent text at 600 px keeps long labels reachable',
      (tester) async {
    await _pump(
      tester,
      width: 600,
      textScale: 2,
      labels: _longLabels,
    );
    _expectNoOverflow(tester);
    await _expectUniqueSemantics(tester, _longLabels);
  });

  testWidgets('RTL with 200 percent text at 240 px does not overflow',
      (tester) async {
    await _pump(
      tester,
      width: 240,
      textScale: 2,
      labels: _longLabels,
      textDirection: TextDirection.rtl,
    );
    _expectNoOverflow(tester);
    await _expectUniqueSemantics(tester, _longLabels);
  });

  testWidgets('RTL with 200 percent text at 600 px does not overflow',
      (tester) async {
    await _pump(
      tester,
      width: 600,
      textScale: 2,
      labels: _longLabels,
      textDirection: TextDirection.rtl,
    );
    _expectNoOverflow(tester);
    await _expectUniqueSemantics(tester, _longLabels);
  });

  testWidgets('RTL keeps clockwise label placement at 600 px', (tester) async {
    await _pump(
      tester,
      width: 600,
      textScale: 1,
      labels: _shortLabels,
      textDirection: TextDirection.ltr,
    );
    _expectNoOverflow(tester);
    _expectClockwiseLabelOrder(tester);
    final ltrRest = tester.getCenter(find.text('Rest'));
    final ltrWork = tester.getCenter(find.text('Work'));

    await _pump(
      tester,
      width: 600,
      textScale: 1,
      labels: _shortLabels,
      textDirection: TextDirection.rtl,
    );
    _expectNoOverflow(tester);
    _expectClockwiseLabelOrder(tester);
    expect(tester.getCenter(find.text('Rest')), ltrRest);
    expect(tester.getCenter(find.text('Work')), ltrWork);
    await _expectUniqueSemantics(tester, _shortLabels);
  });

  testWidgets('RTL legend text stays aligned to the reading start',
      (tester) async {
    await _pump(
      tester,
      width: 240,
      textScale: 1,
      labels: _longLabels,
      textDirection: TextDirection.rtl,
    );
    _expectNoOverflow(tester);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text(_longLabels.first),
        matching: find.byType(RichText),
      ),
    );
    expect(paragraph.textAlign, TextAlign.start);
    expect(paragraph.textDirection, TextDirection.rtl);
  });
}

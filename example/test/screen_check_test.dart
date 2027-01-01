import 'package:flutter/widgets.dart';
import 'package:flutter_radial_chart_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpAt(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const DailyActivitiesApp());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('example fits a 240 px wide screen', (tester) async {
    await _pumpAt(tester, const Size(240, 720));
    expect(tester.takeException(), isNull);
    expect(find.text('Fictional daily activities'), findsOneWidget);
    expect(
      find.text('Narrow width: labels are listed under the chart.'),
      findsOneWidget,
    );
    final semantics = tester.ensureSemantics();
    expect(
      find.bySemanticsLabel(
        'Fictional daily activity chart with nine labeled blocks',
      ),
      findsOneWidget,
    );
    for (final activity in kFictionalDay) {
      expect(find.bySemanticsLabel(activity.label), findsOneWidget);
    }
    semantics.dispose();
  });

  testWidgets('example fits a 600 px wide screen', (tester) async {
    await _pumpAt(tester, const Size(600, 900));
    expect(tester.takeException(), isNull);
    expect(find.text('Fictional daily activities'), findsOneWidget);
    expect(
      find.text(
        'Wider width: labels stay readable around the ring or in a legend.',
      ),
      findsOneWidget,
    );
    final semantics = tester.ensureSemantics();
    expect(
      find.bySemanticsLabel(
        'Fictional daily activity chart with nine labeled blocks',
      ),
      findsOneWidget,
    );
    for (final activity in kFictionalDay) {
      expect(find.bySemanticsLabel(activity.label), findsOneWidget);
    }
    semantics.dispose();
  });
}

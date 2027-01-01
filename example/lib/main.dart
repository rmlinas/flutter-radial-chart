import 'package:flutter/widgets.dart';
import 'package:flutter_radial_chart/flutter_radial_chart.dart';

void main() {
  runApp(const DailyActivitiesApp());
}

/// Fictional weekday schedule used only by this demo.
class DailyActivity {
  const DailyActivity({
    required this.hour,
    required this.label,
    required this.durationHours,
  });

  final double hour;
  final String label;
  final double durationHours;

  double get angleDegrees => (hour / 24.0) * 360.0;
}

const List<DailyActivity> kFictionalDay = <DailyActivity>[
  DailyActivity(hour: 0.0, label: 'Sleep', durationHours: 7.0),
  DailyActivity(hour: 7.0, label: 'Breakfast', durationHours: 0.5),
  DailyActivity(hour: 8.0, label: 'Commute by bicycle', durationHours: 0.5),
  DailyActivity(hour: 9.0, label: 'Focused writing', durationHours: 3.0),
  DailyActivity(hour: 12.5, label: 'Lunch walk', durationHours: 1.0),
  DailyActivity(hour: 14.0, label: 'Studio sketching', durationHours: 2.0),
  DailyActivity(hour: 17.0, label: 'Grocery stop', durationHours: 0.75),
  DailyActivity(hour: 19.0, label: 'Cooking', durationHours: 1.0),
  DailyActivity(hour: 21.0, label: 'Reading', durationHours: 1.5),
];

class DailyActivitiesApp extends StatelessWidget {
  const DailyActivitiesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: const Color(0xFFF8FAFC),
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return const DefaultTextStyle(
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 14,
            height: 1.3,
          ),
          child: DailyActivitiesPage(),
        );
      },
    );
  }
}

class DailyActivitiesPage extends StatelessWidget {
  const DailyActivitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFF8FAFC),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Fictional daily activities',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    width < 360
                        ? 'Narrow width: labels are listed under the chart.'
                        : 'Wider width: labels stay readable around the ring or in a legend.',
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: RadialChart(
                      sectorCount: 8,
                      angles: kFictionalDay
                          .map((activity) => activity.angleDegrees)
                          .toList(growable: false),
                      labels: kFictionalDay
                          .map((activity) => activity.label)
                          .toList(growable: false),
                      values: kFictionalDay
                          .map((activity) => activity.durationHours)
                          .toList(growable: false),
                      semanticDescription:
                          'Fictional daily activity chart with nine labeled blocks',
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

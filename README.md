# Flutter Radial Chart

Draw a static radial chart with equal sectors, colored points, and
user-supplied labels. The package has no image, font, or network assets.

`0°` is at the top of the chart. Positive angles increase clockwise.

## Screenshot

![Flutter Radial Chart example with fictional daily activities around the ring](docs/screenshots/flutter-radial-chart.png)

Captured from the example app.

## Install

Add a local path dependency named `flutter_radial_chart` in your Flutter app.

```yaml
dependencies:
  flutter_radial_chart:
    path: ../flutter-radial-chart
```

## Usage

```dart
RadialChart(
  sectorCount: 6,
  angles: const [15, 75, 140, 210, 280, 330],
  labels: const [
    'Rest',
    'Breakfast',
    'Focused work',
    'Lunch walk',
    'Cooking',
    'Reading',
  ],
  semanticDescription: 'Fictional day of activities',
)
```

The example app is in `example/lib/main.dart`. It shows a fictional daily
schedule and does not load external assets.

## Layout and accessibility

Labels around the ring are width-limited. When the chart is narrower than
360 logical pixels, when text is enlarged, or when the labels would collide
with the ring or each other, the same labels appear in a legend under the
chart. Every label remains available to a screen reader.
Pass a meaningful `semanticDescription` for the chart as a whole.

Angles, values, and colors are copied into immutable lists. Empty data and
very small drawing areas are ignored without throwing.

## Verify

From the package root:

```sh
flutter pub get
flutter analyze
flutter test
(cd example && flutter pub get && flutter analyze && flutter test && flutter build web)
```

The example uses only local demo data and the bundled Flutter web icons. To
keep CanvasKit and fallback fonts inside the build output, run
`flutter build web --no-web-resources-cdn` from `example/`. The example test
pumps the demo at 240 px and 600 px widths.

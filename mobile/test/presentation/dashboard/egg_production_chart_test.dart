import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/domain/date_ranges.dart';
import 'package:mobile/presentation/dashboard/egg_production_chart.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:syncfusion_flutter_charts/src/charts/axis/category_axis.dart';

import '../../support/pump_app.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('bn');
  });

  testWidgets('plots a repeated day number on its own slot', (tester) async {
    await _pumpChart(
      tester,
      period: PeriodKind.month,
      grain: SeriesGrain.day,
      points: const [
        EggChartPoint('2026-11-03', 100, 0),
        EggChartPoint('2026-11-04', 100, 1),
        EggChartPoint('2026-12-03', 100, 12),
        EggChartPoint('2026-12-04', 100, 4),
      ],
    );

    final axis = _xAxis(tester);
    expect(axis.arrangeByIndex, isTrue);
    expect(_visibleX(tester), ['3', '3']);
  });

  testWidgets('day and week label every date once', (tester) async {
    await _pumpChart(
      tester,
      period: PeriodKind.day,
      grain: SeriesGrain.day,
      points: const [EggChartPoint('2026-12-03', 12, 4)],
    );
    expect(_visibleX(tester), ['3 Dec']);

    await _pumpChart(
      tester,
      period: PeriodKind.week,
      grain: SeriesGrain.day,
      points: const [
        EggChartPoint('2025-12-29', 1, 0),
        EggChartPoint('2025-12-30', 1, 0),
        EggChartPoint('2025-12-31', 1, 0),
        EggChartPoint('2026-01-01', 1, 1),
        EggChartPoint('2026-01-02', 1, 1),
        EggChartPoint('2026-01-03', 1, 1),
        EggChartPoint('2026-01-04', 1, 1),
      ],
    );
    expect(_visibleX(tester), [
      '29 Dec',
      '30 Dec',
      '31 Dec',
      '1 Jan',
      '2 Jan',
      '3 Jan',
      '4 Jan',
    ]);
  });

  testWidgets('a rolling year labels every other month and the year change', (
    tester,
  ) async {
    final points = [
      const EggChartPoint('2025-12-01', 75, 3),
      for (var month = 1; month <= 12; month++)
        EggChartPoint(
          '2026-${month.toString().padLeft(2, '0')}-01',
          75,
          month.toDouble(),
        ),
    ];
    await _pumpChart(
      tester,
      period: PeriodKind.year,
      grain: SeriesGrain.month,
      points: points,
    );

    expect(_visibleX(tester), [
      'Dec\n25',
      'Feb\n26',
      'Apr',
      'Jun',
      'Aug',
      'Oct',
      'Dec',
    ]);
    final chart = _chart(tester);
    final y = chart.primaryYAxis! as NumericAxis;
    expect(y.minimum, 0);
    expect(y.maximum, 85);
    expect(chart.series.length, 2);
  });

  testWidgets('a short year labels every month, including January', (
    tester,
  ) async {
    await _pumpChart(
      tester,
      period: PeriodKind.year,
      grain: SeriesGrain.month,
      points: const [
        EggChartPoint('2025-12-01', 20, 0),
        EggChartPoint('2026-01-01', 20, 1),
        EggChartPoint('2026-02-01', 20, 2),
      ],
    );

    expect(_visibleX(tester), ['Dec\n25', 'Jan\n26', 'Feb']);
    expect(_xAxis(tester).interval, 1);
    expect(_xAxis(tester).labelPlacement, LabelPlacement.onTicks);
  });

  testWidgets('custom ranges follow the grain', (tester) async {
    await _pumpChart(
      tester,
      period: null,
      grain: SeriesGrain.month,
      points: const [
        EggChartPoint('2026-03-01', 10, 1),
        EggChartPoint('2026-04-01', 10, 2),
      ],
    );
    expect(_visibleX(tester), ['Mar\n26', 'Apr']);

    await _pumpChart(
      tester,
      period: null,
      grain: SeriesGrain.day,
      points: const [
        EggChartPoint('2026-12-02', 10, 1),
        EggChartPoint('2026-12-03', 10, 2),
      ],
    );
    expect(_visibleX(tester), ['2 Dec', '3 Dec']);

    await _pumpChart(
      tester,
      period: null,
      grain: SeriesGrain.week,
      points: const [EggChartPoint('2026-12-07', 10, 1)],
    );
    expect(_visibleX(tester), ['7 Dec']);
  });

  testWidgets('Bengali year ticks are not the English month names', (
    tester,
  ) async {
    await _pumpChart(
      tester,
      period: PeriodKind.year,
      grain: SeriesGrain.month,
      locale: const Locale('bn'),
      points: const [
        EggChartPoint('2025-12-01', 20, 0),
        EggChartPoint('2026-01-01', 20, 1),
      ],
    );
    final labels = _visibleX(tester);
    expect(labels, hasLength(2));
    expect(labels.first, isNot('Dec\n25'));
    expect(labels.first, contains('\n25'));
    expect(labels.last, isNot('Jan\n26'));
    expect(labels.last, contains('\n26'));
  });

  testWidgets('empty, flat, and zero series stay on an integer axis', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      const EggProductionChart(
        title: 'Egg production',
        semanticsLabel: 'Egg production chart',
        quantityLabel: 'Quantity',
        eggsLabel: 'Eggs',
        emptyMessage: 'No data in this period.',
        period: PeriodKind.year,
        grain: SeriesGrain.month,
        points: [],
      ),
    );
    expect(find.text('No data in this period.'), findsOneWidget);
    expect(find.byType(SfCartesianChart), findsNothing);

    await _pumpChart(
      tester,
      period: PeriodKind.week,
      grain: SeriesGrain.day,
      points: const [
        EggChartPoint('2026-12-02', 100, 100),
        EggChartPoint('2026-12-03', 100, 100),
      ],
    );
    final flat = _chart(tester).primaryYAxis! as NumericAxis;
    expect(flat.minimum, 90);
    expect(flat.maximum, 110);
    expect(flat.interval, 10);

    await _pumpChart(
      tester,
      period: PeriodKind.week,
      grain: SeriesGrain.day,
      points: const [EggChartPoint('2026-12-03', 0, 0)],
    );
    final zeros = _chart(tester).primaryYAxis! as NumericAxis;
    expect(zeros.minimum, 0);
    expect(zeros.maximum, 10);
    expect(zeros.interval, 10);
  });
}

Future<void> _pumpChart(
  WidgetTester tester, {
  required PeriodKind? period,
  required SeriesGrain grain,
  required List<EggChartPoint> points,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(900, 500);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await pumpLocalized(
    tester,
    EggProductionChart(
      title: 'Egg production',
      semanticsLabel: 'Egg production chart',
      quantityLabel: 'Quantity',
      eggsLabel: 'Eggs',
      emptyMessage: 'No data in this period.',
      period: period,
      grain: grain,
      points: points,
    ),
    locale: locale,
  );
}

SfCartesianChart _chart(WidgetTester tester) {
  return tester.widget<SfCartesianChart>(find.byType(SfCartesianChart));
}

RenderCategoryAxis _xAxis(WidgetTester tester) {
  return tester.renderObject<RenderCategoryAxis>(find.byType(CategoryAxis));
}

List<String> _visibleX(WidgetTester tester) {
  return [
    for (final label in _xAxis(tester).visibleLabels)
      if (label.isVisible) label.renderText,
  ];
}

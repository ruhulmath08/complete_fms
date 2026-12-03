import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/domain/date_ranges.dart';
import 'package:mobile/presentation/dashboard/egg_production_chart.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../support/pump_app.dart';

void main() {
  testWidgets('plots a repeated day number on its own slot', (tester) async {
    await pumpLocalized(
      tester,
      const EggProductionChart(
        title: 'Egg production',
        semanticsLabel: 'Egg production chart',
        quantityLabel: 'Quantity',
        eggsLabel: 'Eggs',
        emptyMessage: 'No data in this period.',
        period: PeriodKind.month,
        grain: SeriesGrain.day,
        points: [
          EggChartPoint('2026-11-03', 100, 0),
          EggChartPoint('2026-12-03', 100, 12),
        ],
      ),
    );

    final chart = tester.widget<SfCartesianChart>(
      find.byType(SfCartesianChart),
    );
    expect((chart.primaryXAxis! as CategoryAxis).arrangeByIndex, isTrue);
  });
}

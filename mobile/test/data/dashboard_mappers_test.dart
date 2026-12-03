import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/mappers/dashboard/dashboard_mappers.dart';
import 'package:mobile/domain/entities/dashboard/dashboard_series_key_entity.dart';
import 'package:mobile/domain/entities/dashboard/egg_graph_point_entity.dart';

void main() {
  test('maps egg counts separately from the other series', () {
    final data = mapDashboardAggregates({
      'from': '2026-11-09',
      'to': '2026-11-13',
      'grain': 'day',
      'timezone': 'Asia/Dhaka',
      'series': {
        'egg_production': [
          {'date': '2026-11-09', 'hen_count': 100, 'egg_count': 10},
        ],
        'milk': [
          {'bucket_start': '2026-11-09', 'value': '5.5'},
        ],
        'cow_production': <dynamic>[],
        'expenses_cost': [
          {'bucket_start': '2026-11-09', 'value': '40.00'},
        ],
        'income': [
          {'bucket_start': '2026-11-09', 'value': '100.00'},
        ],
      },
    });

    expect(data.from, '2026-11-09');
    expect(data.timezone, 'Asia/Dhaka');
    expect(data.series.keys.length, DashboardSeriesKeyEntity.values.length);
    expect(data.eggProduction.single, isA<EggGraphPointEntity>());
    expect(data.eggProduction.single.date, '2026-11-09');
    expect(data.eggProduction.single.henCount, 100);
    expect(data.eggProduction.single.eggCount, 10);
    expect(data.pointsFor(DashboardSeriesKeyEntity.milk).single.value, '5.5');
    expect(data.pointsFor(DashboardSeriesKeyEntity.cowProduction), isEmpty);
    expect(data.series.containsKey(DashboardSeriesKeyEntity.milk), isTrue);
  });

  test('missing series default to empty lists', () {
    final data = mapDashboardAggregates({
      'to': '2026-11-13',
      'grain': 'day',
      'timezone': 'Asia/Dhaka',
      'series': <String, dynamic>{},
    });
    expect(data.pointsFor(DashboardSeriesKeyEntity.income), isEmpty);
    expect(data.eggProduction, isEmpty);
  });
}

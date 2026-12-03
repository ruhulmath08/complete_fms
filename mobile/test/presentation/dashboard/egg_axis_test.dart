import 'package:intl/date_symbol_data_local.dart';
import 'package:mobile/domain/date_ranges.dart';
import 'package:mobile/presentation/dashboard/egg_axis.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('bn');
  });

  test('pads the shared axis by 10 and floors the minimum at 0', () {
    final flat = eggYAxis([100, 100]);
    expect(flat.min, 90);
    expect(flat.max, 110);
    expect(flat.interval, 10);

    final mixed = eggYAxis([20, 100]);
    expect(mixed.min, 10);
    expect(mixed.max, 110);
    expect(eggYAxis([4, 8]).min, 0);
    final zeros = eggYAxis([0, 0]);
    expect(zeros.min, 0);
    expect(zeros.max, 10);
    expect(zeros.interval, 10);
    for (final axis in [
      flat,
      mixed,
      zeros,
      eggYAxis([100]),
    ]) {
      expect(axis.min % 1, 0);
      expect(axis.max % 1, 0);
      expect(axis.interval % 1, 0);
    }
  });

  test('labels day, month, and year buckets as specified', () {
    expect(eggAxisMode(PeriodKind.week, SeriesGrain.day), EggAxisMode.calendar);
    expect(
      eggAxisMode(PeriodKind.month, SeriesGrain.day),
      EggAxisMode.dayOfMonth,
    );
    expect(
      eggAxisMode(PeriodKind.year, SeriesGrain.month),
      EggAxisMode.monthName,
    );
    expect(eggAxisMode(null, SeriesGrain.month), EggAxisMode.monthName);
    expect(eggXAxisLabel('2026-12-02', EggAxisMode.calendar), '2 Dec');
    expect(eggXAxisLabel('2026-03-01', EggAxisMode.monthName), 'March');
    expect(eggXAxisLabel('2026-03-05', EggAxisMode.dayOfMonth), '5');
    expect(eggXInterval(EggAxisMode.dayOfMonth), 2);
    expect(eggXInterval(EggAxisMode.calendar), isNull);
    expect(
      eggXAxisLabel('2026-12-02', EggAxisMode.calendar, languageCode: 'bn'),
      isNot('2 Dec'),
    );
    expect(
      eggXAxisLabel('2026-03-01', EggAxisMode.monthName, languageCode: 'bn'),
      isNot('March'),
    );
  });
}

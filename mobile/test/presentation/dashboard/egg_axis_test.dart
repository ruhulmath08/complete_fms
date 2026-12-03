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
    final withZero = eggYAxis([0, 100]);
    expect(withZero.min, 0);
    expect(withZero.max, 110);
    expect(eggYAxis([100]).min, 90);
    expect(eggYAxis([100]).max, 110);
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
    expect(eggXAxisLabel('2026-03-01', EggAxisMode.monthName), 'Mar');
    expect(eggXAxisLabel('2026-03-05', EggAxisMode.dayOfMonth), '5');
    expect(eggXInterval(EggAxisMode.dayOfMonth), 2);
    expect(eggXInterval(EggAxisMode.monthName, bucketCount: 13), 2);
    expect(eggXInterval(EggAxisMode.monthName, bucketCount: 3), 1);
    expect(eggXInterval(EggAxisMode.calendar, bucketCount: 7), 1);
    expect(eggXInterval(EggAxisMode.calendar, bucketCount: 31), 2);
    expect(eggAxisMode(null, SeriesGrain.day), EggAxisMode.calendar);
    expect(eggAxisMode(null, SeriesGrain.week), EggAxisMode.calendar);
    expect(eggXAxisLabel('not-a-date', EggAxisMode.calendar), 'not-a-date');
    expect(
      eggXAxisLabel('not-a-date', EggAxisMode.calendar, languageCode: 'bn'),
      'not-a-date',
    );
    final year = [
      for (var month = 3; month <= 12; month++)
        '2025-${month.toString().padLeft(2, '0')}-01',
      for (var month = 1; month <= 11; month++)
        '2026-${month.toString().padLeft(2, '0')}-01',
    ];
    expect(eggMonthTickLabel(year, 0, interval: 2), 'Mar\n25');
    expect(eggMonthTickLabel(year, 2, interval: 2), 'May');
    expect(eggMonthTickLabel(year, 10, interval: 2), 'Jan\n26');
    expect(eggMonthTickLabel(year, 12, interval: 2), 'Mar');
    // January is hidden by the every-other step, so February carries 26.
    final rollingYear = [
      for (var month = 12; month <= 12; month++) '2025-12-01',
      for (var month = 1; month <= 12; month++)
        '2026-${month.toString().padLeft(2, '0')}-01',
    ];
    expect(eggMonthTickLabel(rollingYear, 0, interval: 2), 'Dec\n25');
    expect(eggMonthTickLabel(rollingYear, 2, interval: 2), 'Feb\n26');
    expect(eggMonthTickLabel(rollingYear, 12, interval: 2), 'Dec');
    expect(eggMonthTickLabel(rollingYear, 1, interval: 1), 'Jan\n26');
    expect(
      eggAxisTickText(
        '3, 3',
        mode: EggAxisMode.dayOfMonth,
        index: 0,
        buckets: rollingYear,
      ),
      '3',
    );
    expect(
      eggAxisTickText(
        '2 Dec, 2 Dec',
        mode: EggAxisMode.calendar,
        index: 0,
        buckets: rollingYear,
      ),
      '2 Dec',
    );
    expect(
      eggMonthTickLabel(rollingYear, 0, interval: 2, languageCode: 'bn'),
      isNot('Dec\n25'),
    );
    expect(
      eggAxisTickText(
        'Mar, Mar',
        mode: EggAxisMode.calendar,
        index: 0,
        buckets: year,
      ),
      'Mar',
    );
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

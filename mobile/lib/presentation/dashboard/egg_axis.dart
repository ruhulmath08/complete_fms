import 'package:intl/intl.dart';
import 'package:mobile/domain/date_ranges.dart';

const shortMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

enum EggAxisMode { calendar, dayOfMonth, monthName }

class EggYAxis {
  const EggYAxis({
    required this.min,
    required this.max,
    required this.interval,
  });

  final double min;
  final double max;
  final double interval;
}

EggAxisMode eggAxisMode(PeriodKind? period, SeriesGrain grain) {
  if (period == PeriodKind.year ||
      (period == null && grain == SeriesGrain.month)) {
    return EggAxisMode.monthName;
  }
  if (period == PeriodKind.month) return EggAxisMode.dayOfMonth;
  return EggAxisMode.calendar;
}

String eggXAxisLabel(
  String iso,
  EggAxisMode mode, {
  String languageCode = 'en',
}) {
  final date = _bucketDate(iso);
  if (date == null) return iso;
  if (languageCode == 'bn') {
    return switch (mode) {
      EggAxisMode.monthName => DateFormat.MMM('bn').format(date),
      EggAxisMode.dayOfMonth => DateFormat.d('bn').format(date),
      EggAxisMode.calendar => DateFormat('d MMM', 'bn').format(date),
    };
  }
  return switch (mode) {
    EggAxisMode.monthName => shortMonths[date.month - 1],
    EggAxisMode.dayOfMonth => '${date.day}',
    EggAxisMode.calendar => '${date.day} ${shortMonths[date.month - 1]}',
  };
}

DateTime? _bucketDate(String iso) {
  final parts = iso.split('-');
  final year = int.tryParse(parts.isNotEmpty ? parts[0] : '');
  final month = int.tryParse(parts.length > 1 ? parts[1] : '');
  final day = int.tryParse(parts.length > 2 ? parts[2] : '') ?? 1;
  if (year == null || month == null || month < 1 || month > 12) return null;
  return DateTime(year, month, day == 0 ? 1 : day);
}

String _shortMonth(DateTime date, String languageCode) {
  if (languageCode == 'bn') return DateFormat.MMM('bn').format(date);
  return shortMonths[date.month - 1];
}

/// Year-view tick: a short month, with a two-digit year under the first
/// visible month and under the first visible month of each new year.
String eggMonthTickLabel(
  List<String> buckets,
  int index, {
  num interval = 2,
  String languageCode = 'en',
}) {
  if (index < 0 || index >= buckets.length) return '';
  final current = _bucketDate(buckets[index]);
  if (current == null) return buckets[index];
  final month = _shortMonth(current, languageCode);
  final step = interval < 1 ? 1 : interval.round();
  final previousIndex = index - step;
  final previous = previousIndex >= 0 && previousIndex < buckets.length
      ? _bucketDate(buckets[previousIndex])
      : null;
  if (previous != null && previous.year == current.year) return month;
  final year = (current.year % 100).toString().padLeft(2, '0');
  return '$month\n$year';
}

/// Syncfusion joins both series into one tick, so "Mar, Mar" becomes "Mar".
/// Year view then uses the short month, with the year on the next line.
String eggAxisTickText(
  String joined, {
  required EggAxisMode mode,
  required int index,
  required List<String> buckets,
  num interval = 1,
  String languageCode = 'en',
}) {
  if (mode == EggAxisMode.monthName) {
    return eggMonthTickLabel(
      buckets,
      index,
      interval: interval,
      languageCode: languageCode,
    );
  }
  final parts = joined.split(', ');
  if (parts.length > 1 && parts.every((part) => part == parts.first)) {
    return parts.first;
  }
  return joined;
}

/// How often a bucket is labeled.
///
/// Month view always keeps every other day. A long year matches the sample
/// and labels every other month; a short month range still labels each month.
/// Day and week label every date, and a longer custom day range thins out.
double eggXInterval(EggAxisMode mode, {int bucketCount = 0}) {
  final dense = bucketCount > 8;
  return switch (mode) {
    EggAxisMode.dayOfMonth => 2,
    EggAxisMode.monthName => dense ? 2 : 1,
    EggAxisMode.calendar => dense ? 2 : 1,
  };
}

double _niceStep(double span) {
  final rough = span / 5;
  final magnitude = _pow10(rough);
  final residual = rough / magnitude;
  final nice = residual >= 5
      ? 10
      : residual >= 2
      ? 5
      : residual >= 1
      ? 2
      : 1;
  return nice * magnitude;
}

double _pow10(double value) {
  var magnitude = 1.0;
  while (magnitude * 10 <= value) {
    magnitude *= 10;
  }
  while (magnitude > value && magnitude > 1) {
    magnitude /= 10;
  }
  return magnitude;
}

/// Shared Quantity axis: smallest plotted value − 10, floored at 0, up to largest + 10.
EggYAxis eggYAxis(List<double> values) {
  if (values.isEmpty) {
    return const EggYAxis(min: 0, max: 10, interval: 10);
  }
  final smallest = values.reduce((a, b) => a < b ? a : b);
  final largest = values.reduce((a, b) => a > b ? a : b);
  final min = (smallest.truncate() - 10).clamp(0, double.infinity).toDouble();
  final max = largest.truncate() + 10.0;
  final span = max - min == 0 ? 10.0 : max - min;
  final raw = span <= 40 ? 10.0 : _niceStep(span);
  final interval = raw.round().clamp(1, 1 << 30).toDouble();
  return EggYAxis(min: min, max: max, interval: interval);
}

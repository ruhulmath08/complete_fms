import 'package:intl/intl.dart';
import 'package:mobile/domain/date_ranges.dart';

const yearMonths = [
  'Jan',
  'Feb',
  'March',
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
  final parts = iso.split('-');
  final month = int.tryParse(parts.length > 1 ? parts[1] : '') ?? 1;
  final day = int.tryParse(parts.length > 2 ? parts[2] : '') ?? 0;
  if (languageCode == 'bn') {
    final date = DateTime(int.parse(parts[0]), month, day);
    return switch (mode) {
      EggAxisMode.monthName => DateFormat.MMMM('bn').format(date),
      EggAxisMode.dayOfMonth => DateFormat.d('bn').format(date),
      EggAxisMode.calendar => DateFormat('d MMM', 'bn').format(date),
    };
  }
  return switch (mode) {
    EggAxisMode.monthName => yearMonths[month - 1],
    EggAxisMode.dayOfMonth => '$day',
    EggAxisMode.calendar => '$day ${shortMonths[month - 1]}',
  };
}

/// Month view labels every other day. Other modes label every bucket.
double? eggXInterval(EggAxisMode mode) =>
    mode == EggAxisMode.dayOfMonth ? 2 : null;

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

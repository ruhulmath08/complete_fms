import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/domain/date_ranges.dart';
import 'package:mobile/presentation/dashboard/egg_axis.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class EggChartPoint {
  const EggChartPoint(this.bucket, this.quantity, this.eggs);

  final String bucket;
  final double quantity;
  final double eggs;
}

/// Egg production graph: green quantity area and red eggs line on one axis.
class EggProductionChart extends StatelessWidget {
  const EggProductionChart({
    super.key,
    required this.title,
    required this.semanticsLabel,
    required this.quantityLabel,
    required this.eggsLabel,
    required this.emptyMessage,
    required this.period,
    required this.grain,
    required this.points,
  });

  final String title;
  final String semanticsLabel;
  final String quantityLabel;
  final String eggsLabel;
  final String emptyMessage;
  final PeriodKind? period;
  final SeriesGrain grain;
  final List<EggChartPoint> points;

  static const _green = Color(0xFF3C9A45);
  static const _red = Color(0xFFD15B5B);

  @override
  Widget build(BuildContext context) {
    final mode = eggAxisMode(period, grain);
    final languageCode = Localizations.localeOf(context).languageCode;
    final axis = eggYAxis([
      for (final point in points) ...[point.quantity, point.eggs],
    ]);
    return Semantics(
      label: semanticsLabel,
      container: true,
      image: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (points.isEmpty)
            Text(emptyMessage)
          else
            SizedBox(
              height: 260,
              child: SfCartesianChart(
                margin: EdgeInsets.zero,
                legend: const Legend(
                  isVisible: true,
                  position: LegendPosition.bottom,
                ),
                primaryXAxis: CategoryAxis(
                  // A rolling month or year repeats labels such as "3" and "Mar".
                  // Without this, both buckets share the first matching label.
                  // Two series still make Syncfusion join those labels ("Mar, Mar").
                  arrangeByIndex: true,
                  labelPlacement: mode == EggAxisMode.monthName
                      ? LabelPlacement.onTicks
                      : LabelPlacement.betweenTicks,
                  interval: eggXInterval(mode, bucketCount: points.length),
                  labelIntersectAction: mode == EggAxisMode.monthName
                      ? AxisLabelIntersectAction.none
                      : AxisLabelIntersectAction.hide,
                  axisLabelFormatter: (details) => ChartAxisLabel(
                    eggAxisTickText(
                      details.text,
                      mode: mode,
                      index: details.value.round(),
                      buckets: [for (final point in points) point.bucket],
                      interval: details.axis.visibleInterval,
                      languageCode: languageCode,
                    ),
                    details.textStyle,
                  ),
                  majorGridLines: const MajorGridLines(dashArray: [3, 4]),
                ),
                primaryYAxis: NumericAxis(
                  minimum: axis.min,
                  maximum: axis.max,
                  interval: axis.interval,
                  numberFormat: NumberFormat('0'),
                  //title: AxisTitle(text: quantityLabel),
                  majorGridLines: const MajorGridLines(dashArray: [3, 4]),
                ),
                series: <CartesianSeries<EggChartPoint, String>>[
                  AreaSeries<EggChartPoint, String>(
                    dataSource: points,
                    xValueMapper: (point, _) => eggXAxisLabel(
                      point.bucket,
                      mode,
                      languageCode: languageCode,
                    ),
                    yValueMapper: (point, _) => point.quantity,
                    name: quantityLabel,
                    color: _green.withValues(alpha: 0.35),
                    borderColor: _green,
                    borderWidth: 2,
                    markerSettings: const MarkerSettings(isVisible: true),
                  ),
                  LineSeries<EggChartPoint, String>(
                    dataSource: points,
                    xValueMapper: (point, _) => eggXAxisLabel(
                      point.bucket,
                      mode,
                      languageCode: languageCode,
                    ),
                    yValueMapper: (point, _) => point.eggs,
                    name: eggsLabel,
                    color: _red,
                    width: 2,
                    markerSettings: const MarkerSettings(isVisible: true),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

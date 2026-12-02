import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/domain/date_ranges.dart';
import 'package:mobile/domain/entities/dashboard/dashboard_series_key_entity.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/theme/app_theme.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/dashboard/bloc/dashboard_bloc.dart';
import 'package:mobile/presentation/dashboard/egg_production_chart.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';
import 'package:mobile/presentation/shared/widgets/language_selector.dart';
import 'package:mobile/presentation/shared/widgets/series_chart.dart';

/// Post-login landing page: six aggregate charts over a selectable period.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final range = periodRange(PeriodKind.week);
    return BlocProvider(
      create: (_) => getIt<DashboardBloc>()
        ..add(
          DashboardRequested(
            from: range.from,
            to: range.to,
            grain: range.grain.apiValue,
            requestId: 1,
          ),
        ),
      child: _DashboardView(initialRange: range),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView({required this.initialRange});

  final PeriodRange initialRange;

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  PeriodKind? _period = PeriodKind.week;
  late PeriodRange _range;
  final _from = TextEditingController();
  final _to = TextEditingController();

  @override
  void initState() {
    super.initState();
    _range = widget.initialRange;
    _from.text = _range.from;
    _to.text = _range.to;
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  void _request(PeriodRange range) {
    final bloc = context.read<DashboardBloc>();
    bloc.add(
      DashboardRequested(
        from: range.from,
        to: range.to,
        grain: range.grain.apiValue,
        requestId: bloc.state.requestId + 1,
      ),
    );
  }

  void _applyPeriod(PeriodKind period) {
    final range = periodRange(period);
    setState(() {
      _period = period;
      _range = range;
      _from.text = range.from;
      _to.text = range.to;
    });
    _request(range);
  }

  void _applyCustom() {
    final normalized = normalizeRange(_from.text.trim(), _to.text.trim());
    final range = PeriodRange(
      from: normalized.from,
      to: normalized.to,
      grain: grainForRange(normalized.from, normalized.to),
    );
    setState(() {
      _period = null;
      _range = range;
      _from.text = range.from;
      _to.text = range.to;
    });
    _request(range);
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final today = DateTime.now();
    final lastDate = DateTime(today.year, today.month, today.day);
    var initial = DateTime.tryParse(controller.text.trim()) ?? lastDate;
    if (initial.isAfter(lastDate)) initial = lastDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: lastDate,
    );
    if (picked == null) return;
    setState(() => controller.text = toIsoDate(picked));
  }

  String _periodLabel(AppLocalizations l10n, PeriodKind period) =>
      switch (period) {
        PeriodKind.day => l10n.periodDay,
        PeriodKind.week => l10n.periodWeek,
        PeriodKind.month => l10n.periodMonth,
        PeriodKind.year => l10n.periodYear,
      };

  ({String title, String semantics, Color color}) _chartMeta(
    AppLocalizations l10n,
    AppTokens tokens,
    DashboardSeriesKeyEntity key,
  ) => switch (key) {
    DashboardSeriesKeyEntity.eggProduction => (
      title: l10n.chartEggProduction,
      semantics: l10n.chartEggProductionSemantics,
      color: tokens.accent,
    ),
    DashboardSeriesKeyEntity.henHeadcount => (
      title: l10n.chartQuantity,
      semantics: l10n.chartEggProductionSemantics,
      color: const Color(0xFF3C9A45),
    ),
    DashboardSeriesKeyEntity.milk => (
      title: l10n.chartMilk,
      semantics: l10n.chartMilkSemantics,
      color: const Color(0xFF3B6EA5),
    ),
    DashboardSeriesKeyEntity.cowProduction => (
      title: l10n.chartCowProduction,
      semantics: l10n.chartCowProductionSemantics,
      color: tokens.primary,
    ),
    DashboardSeriesKeyEntity.expensesCost => (
      title: l10n.chartExpensesCost,
      semantics: l10n.chartExpensesCostSemantics,
      color: tokens.danger,
    ),
    DashboardSeriesKeyEntity.income => (
      title: l10n.chartIncome,
      semantics: l10n.chartIncomeSemantics,
      color: const Color(0xFF1F7A5A),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = AppTokens.of(context);
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        final data = state.data;
        return RefreshIndicator(
          onRefresh: () {
            final bloc = context.read<DashboardBloc>();
            final requestId = bloc.state.requestId + 1;
            bloc.add(
              DashboardRequested(
                from: _range.from,
                to: _range.to,
                grain: _range.grain.apiValue,
                requestId: requestId,
              ),
            );
            return bloc.stream.firstWhere(
              (next) => next.requestId >= requestId && !next.loading,
            );
          },
          child: ListView(
            padding: EdgeInsets.all(tokens.space4),
            children: [
              Text(
                l10n.dashboardTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              SizedBox(height: tokens.space1),
              Text(
                data != null && data.timezone.isNotEmpty
                    ? '${l10n.dashboardSubtitle} (${data.timezone})'
                    : l10n.dashboardSubtitle,
                style: TextStyle(color: tokens.muted),
              ),
              SizedBox(height: tokens.space3),
              Wrap(
                spacing: tokens.space2,
                children: [
                  for (final period in PeriodKind.values)
                    ChoiceChip(
                      key: ValueKey('period-${period.name}'),
                      label: Text(_periodLabel(l10n, period)),
                      selected: _period == period,
                      onSelected: (_) => _applyPeriod(period),
                    ),
                ],
              ),
              SizedBox(height: tokens.space3),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('dashboard-from'),
                      controller: _from,
                      readOnly: true,
                      onTap: () => _pickDate(_from),
                      decoration: InputDecoration(
                        labelText: l10n.dashboardFrom,
                        suffixIcon: const Icon(Icons.calendar_today_outlined),
                      ),
                    ),
                  ),
                  SizedBox(width: tokens.space3),
                  Expanded(
                    child: TextField(
                      key: const ValueKey('dashboard-to'),
                      controller: _to,
                      readOnly: true,
                      onTap: () => _pickDate(_to),
                      decoration: InputDecoration(
                        labelText: l10n.dashboardTo,
                        suffixIcon: const Icon(Icons.calendar_today_outlined),
                      ),
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const ValueKey('dashboard-apply'),
                  onPressed: _applyCustom,
                  child: Text(l10n.applyDateRange),
                ),
              ),
              if (state.errorMessage.isNotEmpty)
                ErrorView(message: state.errorMessage),
              if (state.loading && data == null)
                const Padding(padding: EdgeInsets.all(24), child: LoadingView())
              else if (data != null)
                for (final key in DashboardSeriesKeyEntity.values)
                  if (key != DashboardSeriesKeyEntity.henHeadcount) ...[
                    if (key == DashboardSeriesKeyEntity.eggProduction)
                      EggProductionChart(
                        title: l10n.chartEggProduction,
                        semanticsLabel: l10n.chartEggProductionSemantics,
                        quantityLabel: l10n.chartQuantity,
                        eggsLabel: l10n.chartEggs,
                        emptyMessage: l10n.dashboardChartEmpty,
                        period: _period,
                        grain: _range.grain,
                        points: [
                          for (
                            var i = 0;
                            i < data.pointsFor(key).length &&
                                i <
                                    data
                                        .pointsFor(
                                          DashboardSeriesKeyEntity.henHeadcount,
                                        )
                                        .length;
                            i++
                          )
                            EggChartPoint(
                              data.pointsFor(key)[i].bucketStart,
                              toChartNumber(
                                data
                                    .pointsFor(
                                      DashboardSeriesKeyEntity.henHeadcount,
                                    )[i]
                                    .value,
                              ),
                              toChartNumber(data.pointsFor(key)[i].value),
                            ),
                        ],
                      )
                    else
                      Builder(
                        builder: (context) {
                          final meta = _chartMeta(l10n, tokens, key);
                          return SeriesChart(
                            title: meta.title,
                            semanticsLabel: meta.semantics,
                            emptyMessage: l10n.dashboardChartEmpty,
                            series: [
                              ChartSeries(
                                key: key.apiKey,
                                label: meta.title,
                                color: meta.color,
                                points: [
                                  for (final point in data.pointsFor(key))
                                    ChartPoint(
                                      point.bucketStart,
                                      toChartNumber(point.value),
                                    ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    SizedBox(height: tokens.space4),
                  ],
              const Divider(height: 32),
              const LanguageSelector(),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/infrastructure/theme/app_theme.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/ledger/list/bloc/ledger_list_bloc.dart';
import 'package:mobile/presentation/ledger/widgets/ledger_entry_form_fields.dart';
import 'package:mobile/presentation/ledger/widgets/ledger_series_chart.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';
import 'package:mobile/presentation/shared/widgets/entity_list_card.dart';
import 'package:mobile/presentation/shared/widgets/form_field_column.dart';

String _isoDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

({String from, String to}) _monthBounds() {
  final now = DateTime.now();
  final from = DateTime(now.year, now.month, 1);
  final to = DateTime(now.year, now.month + 1, 0);
  return (from: _isoDate(from), to: _isoDate(to));
}

class LedgerListPage extends StatelessWidget {
  const LedgerListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bounds = _monthBounds();
    return BlocProvider(
      create: (_) => getIt<LedgerListBloc>()
        ..add(
          LedgerListRequested(
            includeArchived: false,
            from: bounds.from,
            to: bounds.to,
            requestId: 1,
          ),
        ),
      child: _LedgerListView(initialFrom: bounds.from, initialTo: bounds.to),
    );
  }
}

class _LedgerListView extends StatefulWidget {
  const _LedgerListView({required this.initialFrom, required this.initialTo});

  final String initialFrom;
  final String initialTo;

  @override
  State<_LedgerListView> createState() => _LedgerListViewState();
}

class _LedgerListViewState extends State<_LedgerListView> {
  late final TextEditingController _from;
  late final TextEditingController _to;

  @override
  void initState() {
    super.initState();
    _from = TextEditingController(text: widget.initialFrom);
    _to = TextEditingController(text: widget.initialTo);
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  void _reload(BuildContext context, {required bool includeArchived}) {
    final bloc = context.read<LedgerListBloc>();
    bloc.add(
      LedgerListRequested(
        includeArchived: includeArchived,
        from: _from.text.trim(),
        to: _to.text.trim(),
        requestId: bloc.state.requestId + 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = AppTokens.of(context);
    return BlocBuilder<LedgerListBloc, LedgerListState>(
      builder: (context, state) {
        final totals = state.totals;
        final series = state.series;
        return RefreshIndicator(
          onRefresh: () {
            final bloc = context.read<LedgerListBloc>();
            final requestId = bloc.state.requestId + 1;
            bloc.add(
              LedgerListRequested(
                includeArchived: bloc.state.includeArchived,
                from: _from.text.trim(),
                to: _to.text.trim(),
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.ledgerTitle,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  FilledButton(
                    onPressed: () async {
                      await context.push(AppRoutes.ledgerNew);
                      if (!context.mounted) return;
                      _reload(context, includeArchived: state.includeArchived);
                    },
                    child: Text(l10n.addLedgerEntry),
                  ),
                ],
              ),
              SizedBox(height: tokens.space2),
              Text(
                l10n.ledgerCropGuidance,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              FormFieldColumn(
                children: [
                  TextField(
                    controller: _from,
                    decoration: InputDecoration(labelText: l10n.dateFrom),
                  ),
                  TextField(
                    controller: _to,
                    decoration: InputDecoration(labelText: l10n.dateTo),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () =>
                      _reload(context, includeArchived: state.includeArchived),
                  child: Text(l10n.applyDateRange),
                ),
              ),
              if (series != null) ...[
                LedgerSeriesChart(series: series),
                SizedBox(height: tokens.space3),
              ],
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.includeArchived),
                value: state.includeArchived,
                onChanged: (value) => _reload(context, includeArchived: value),
              ),
              if (totals != null) ...[
                Text('${l10n.totalIncome}: ${totals.totalIncome}'),
                Text('${l10n.totalExpenses}: ${totals.totalExpenses}'),
                Text('${l10n.net}: ${totals.net}'),
                SizedBox(height: tokens.space2),
              ],
              if (state.errorMessage.isNotEmpty)
                ErrorView(message: state.errorMessage),
              if (state.loading)
                const Padding(padding: EdgeInsets.all(24), child: LoadingView())
              else if (state.items.isEmpty)
                Padding(
                  padding: EdgeInsets.all(tokens.space4),
                  child: Center(child: Text(l10n.noLedgerEntries)),
                )
              else
                for (final entry in state.items) ...[
                  EntityListCard(
                    title:
                        '${ledgerEntryTypeLabel(l10n, entry.entryType)} · ${entry.amount}',
                    subtitle:
                        '${entry.occurredAt} · ${ledgerCategoryLabel(l10n, entry.category)}'
                        '${entry.isArchived ? ' · ${l10n.archived}' : ''}',
                    onTap: () async {
                      await context.push(AppRoutes.ledgerEntry(entry.id));
                      if (!context.mounted) return;
                      _reload(context, includeArchived: state.includeArchived);
                    },
                  ),
                  SizedBox(height: tokens.space2),
                ],
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/infrastructure/theme/app_theme.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/inventory/list/bloc/inventory_list_bloc.dart';
import 'package:mobile/presentation/inventory/list/widgets/fertilizer_stock_table.dart';
import 'package:mobile/presentation/inventory/widgets/inventory_item_form_fields.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';
import 'package:mobile/presentation/shared/widgets/entity_list_card.dart';

class InventoryListPage extends StatelessWidget {
  const InventoryListPage({super.key});

  static const _pageSize = 10;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<InventoryListBloc>()
        ..add(
          const InventoryListRequested(includeArchived: false, requestId: 1),
        )
        ..add(
          const FertilizerStockRequested(
            offset: 0,
            pageSize: _pageSize,
            requestId: 1,
          ),
        ),
      child: const _InventoryListView(),
    );
  }
}

class _InventoryListView extends StatelessWidget {
  const _InventoryListView();

  void _reloadItems(BuildContext context, {required bool includeArchived}) {
    final bloc = context.read<InventoryListBloc>();
    bloc.add(
      InventoryListRequested(
        includeArchived: includeArchived,
        requestId: bloc.state.listRequestId + 1,
      ),
    );
  }

  Future<void> _refreshAll(BuildContext context) async {
    final bloc = context.read<InventoryListBloc>();
    final listId = bloc.state.listRequestId + 1;
    final stockId = bloc.state.fertilizerRequestId + 1;
    bloc
      ..add(
        InventoryListRequested(
          includeArchived: bloc.state.includeArchived,
          requestId: listId,
        ),
      )
      ..add(
        FertilizerStockRequested(
          offset: bloc.state.fertilizerOffset,
          pageSize: InventoryListPage._pageSize,
          requestId: stockId,
        ),
      );
    await bloc.stream.firstWhere(
      (next) =>
          next.listRequestId >= listId &&
          !next.loading &&
          next.fertilizerRequestId >= stockId &&
          !next.fertilizerLoading,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = AppTokens.of(context);
    return BlocBuilder<InventoryListBloc, InventoryListState>(
      builder: (context, state) {
        return RefreshIndicator(
          onRefresh: () => _refreshAll(context),
          child: ListView(
            padding: EdgeInsets.all(tokens.space4),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.inventoryTitle,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  FilledButton(
                    onPressed: () async {
                      await context.push(AppRoutes.inventoryNew);
                      if (!context.mounted) return;
                      _refreshAll(context);
                    },
                    child: Text(l10n.addInventoryItem),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.includeArchived),
                value: state.includeArchived,
                onChanged: (value) =>
                    _reloadItems(context, includeArchived: value),
              ),
              if (state.errorMessage.isNotEmpty)
                ErrorView(message: state.errorMessage),
              if (state.loading)
                const Padding(padding: EdgeInsets.all(24), child: LoadingView())
              else if (state.items.isEmpty)
                Padding(
                  padding: EdgeInsets.all(tokens.space4),
                  child: Center(child: Text(l10n.noInventoryItems)),
                )
              else
                for (final item in state.items) ...[
                  EntityListCard(
                    title: item.name,
                    subtitle:
                        '${inventoryCategoryLabel(l10n, item.category)} · '
                        '${item.quantity} ${item.unit}'
                        '${item.isArchived ? ' · ${l10n.archived}' : ''}',
                    onTap: () async {
                      await context.push(AppRoutes.inventoryItem(item.id));
                      if (!context.mounted) return;
                      _refreshAll(context);
                    },
                  ),
                  SizedBox(height: tokens.space2),
                ],
              const Divider(height: 32),
              FertilizerStockTable(
                pageSize: InventoryListPage._pageSize,
                rows: state.fertilizerRows,
                loading: state.fertilizerLoading,
                errorMessage: state.fertilizerError,
                offset: state.fertilizerOffset,
                total: state.fertilizerTotal,
                onOffsetChanged: (next) {
                  context.read<InventoryListBloc>().add(
                    FertilizerStockRequested(
                      offset: next,
                      pageSize: InventoryListPage._pageSize,
                      requestId: state.fertilizerRequestId + 1,
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

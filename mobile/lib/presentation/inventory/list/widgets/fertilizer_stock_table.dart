import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/domain/entities/inventory/stock_change_type_entity.dart';
import 'package:mobile/domain/entities/inventory/stock_update_list_item_entity.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/infrastructure/theme/app_theme.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';
import 'package:mobile/presentation/shared/widgets/offset_pagination_controls.dart';

/// Read-only fertilizer stock history (all fertilizer items), paginated.
class FertilizerStockTable extends StatelessWidget {
  const FertilizerStockTable({
    super.key,
    this.pageSize = 10,
    required this.rows,
    required this.loading,
    required this.errorMessage,
    required this.offset,
    required this.total,
    required this.onOffsetChanged,
  });

  final int pageSize;
  final List<StockUpdateListItemEntity> rows;
  final bool loading;
  final String errorMessage;
  final int offset;
  final int total;
  final ValueChanged<int> onOffsetChanged;

  String _summary(AppLocalizations l10n) {
    final page = (offset ~/ pageSize) + 1;
    final totalPages = (total / pageSize).ceil().clamp(1, 1 << 30);
    return l10n.paginationSummary(page, totalPages, total);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = AppTokens.of(context);
    final error = errorMessage.isEmpty ? null : errorMessage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.fertilizerStockHistory,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        SizedBox(height: tokens.space2),
        if (error != null) ErrorView(message: error),
        if (loading)
          const Padding(padding: EdgeInsets.all(16), child: LoadingView())
        else if (rows.isEmpty && error == null)
          Text(l10n.noFertilizerStockUpdates)
        else if (rows.isNotEmpty) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(label: Text(l10n.rowNumber)),
                DataColumn(label: Text(l10n.dateLabel)),
                DataColumn(label: Text(l10n.itemLabel)),
                DataColumn(label: Text(l10n.stockChangeType)),
                DataColumn(label: Text(l10n.quantity)),
                DataColumn(label: Text(l10n.reason)),
              ],
              rows: [
                for (var i = 0; i < rows.length; i++)
                  DataRow(
                    cells: [
                      DataCell(Text('${offset + i + 1}')),
                      DataCell(Text(rows[i].occurredAt)),
                      DataCell(
                        InkWell(
                          onTap: () => context.push(
                            AppRoutes.inventoryItem(rows[i].inventoryItemId),
                          ),
                          child: Text(
                            rows[i].itemName,
                            style: TextStyle(
                              color: tokens.primary,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          rows[i].changeType == StockChangeTypeEntity.add
                              ? l10n.stockAdd
                              : l10n.stockUse,
                        ),
                      ),
                      DataCell(
                        Text('${rows[i].quantityChange} ${rows[i].itemUnit}'),
                      ),
                      DataCell(Text(rows[i].reason ?? '—')),
                    ],
                  ),
              ],
            ),
          ),
          OffsetPaginationControls(
            total: total,
            limit: pageSize,
            offset: offset,
            onOffsetChanged: onOffsetChanged,
            semanticsLabel: l10n.fertilizerStockHistory,
            summaryText: _summary(l10n),
            previousLabel: l10n.paginationPrevious,
            nextLabel: l10n.paginationNext,
          ),
        ],
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mobile/domain/use_cases/inventory/add_stock_update_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/archive_inventory_item_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/get_inventory_item_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/list_stock_updates_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/update_inventory_item_use_case.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/shared/widgets/form_field_column.dart';
import 'package:mobile/presentation/inventory/widgets/inventory_item_form_fields.dart';
import 'package:mobile/domain/entities/inventory/inventory_category_entity.dart';
import 'package:mobile/domain/entities/inventory/inventory_item_entity.dart';
import 'package:mobile/domain/entities/inventory/stock_change_type_entity.dart';
import 'package:mobile/domain/entities/inventory/stock_update_entity.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';

String _todayDate() {
  final now = DateTime.now();
  final m = now.month.toString().padLeft(2, '0');
  final d = now.day.toString().padLeft(2, '0');
  return '${now.year}-$m-$d';
}

class InventoryDetailPage extends StatefulWidget {
  const InventoryDetailPage({super.key, required this.itemId});

  final String itemId;

  @override
  State<InventoryDetailPage> createState() => _InventoryDetailPageState();
}

class _InventoryDetailPageState extends State<InventoryDetailPage> {
  InventoryItemEntity? _item;
  List<StockUpdateEntity> _updates = const [];
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;
  String? _error;

  final _name = TextEditingController();
  final _quantity = TextEditingController();
  final _unit = TextEditingController();
  final _pricePerUnit = TextEditingController();
  final _note = TextEditingController();
  InventoryCategoryEntity _category = InventoryCategoryEntity.feed;

  final _occurredAt = TextEditingController(text: _todayDate());
  final _quantityChange = TextEditingController();
  final _reason = TextEditingController();
  StockChangeTypeEntity _changeType = StockChangeTypeEntity.add;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _quantity,
      _unit,
      _pricePerUnit,
      _note,
      _occurredAt,
      _quantityChange,
      _reason,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _hydrate(InventoryItemEntity item) {
    _name.text = item.name;
    _quantity.text = item.quantity;
    _unit.text = item.unit;
    _pricePerUnit.text = item.pricePerUnit;
    _note.text = item.note ?? '';
    _category = item.category;
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final itemResult = await getIt<GetInventoryItemUseCase>()(widget.itemId);
    if (!mounted) return;
    final item = await itemResult.when(
      success: (value) async => value,
      failure: (failure) async {
        setState(() {
          _error = failure.message;
          _loading = false;
        });
        return null;
      },
    );
    if (item == null || !mounted) return;
    final updatesResult = await getIt<ListStockUpdatesUseCase>()(widget.itemId);
    if (!mounted) return;
    updatesResult.when(
      success: (updates) {
        _hydrate(item);
        setState(() {
          _item = item;
          _updates = updates.items;
          _loading = false;
        });
      },
      failure: (failure) {
        setState(() {
          _error = failure.message;
          _loading = false;
        });
      },
    );
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final result = await getIt<UpdateInventoryItemUseCase>()(
      widget.itemId,
      buildInventoryItemUpdateParams(
        name: _name,
        unit: _unit,
        pricePerUnit: _pricePerUnit,
        note: _note,
        category: _category,
      ),
    );
    if (!mounted) return;
    await result.when(
      success: (_) async {
        setState(() => _editing = false);
        await _load();
      },
      failure: (failure) async {
        setState(() => _error = failure.message);
      },
    );
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _archive() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.archiveInventoryItem),
        content: Text(l10n.archiveInventoryItemConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.archiveInventoryItem),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final result = await getIt<ArchiveInventoryItemUseCase>()(widget.itemId);
    if (!mounted) return;
    await result.when(
      success: (_) async => _load(),
      failure: (failure) async {
        setState(() => _error = failure.message);
      },
    );
  }

  Future<void> _addStock() async {
    setState(() => _error = null);
    final result = await getIt<AddStockUpdateUseCase>()(
      itemId: widget.itemId,
      occurredAt: _occurredAt.text.trim(),
      changeType: _changeType,
      quantityChange: _quantityChange.text.trim(),
      reason: _reason.text.trim().isEmpty ? null : _reason.text.trim(),
    );
    if (!mounted) return;
    await result.when(
      success: (_) async {
        _quantityChange.clear();
        _reason.clear();
        await _load();
      },
      failure: (failure) async {
        setState(() => _error = failure.message);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loading) return const LoadingView();
    final item = _item;
    if (item == null) {
      return Center(child: Text(_error ?? l10n.genericError));
    }
    final canWrite = !item.isArchived;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(item.name, style: Theme.of(context).textTheme.headlineSmall),
        Text(
          '${inventoryCategoryLabel(l10n, item.category)} · '
          '${item.quantity} ${item.unit}'
          '${item.isArchived ? ' · ${l10n.archived}' : ''}',
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (canWrite)
          Row(
            children: [
              TextButton(
                onPressed: () => setState(() => _editing = !_editing),
                child: Text(_editing ? l10n.cancel : l10n.edit),
              ),
              TextButton(
                onPressed: _archive,
                child: Text(l10n.archiveInventoryItem),
              ),
            ],
          ),
        if (_editing && canWrite) ...[
          InventoryItemFormFields(
            includeQuantity: false,
            name: _name,
            quantity: _quantity,
            unit: _unit,
            pricePerUnit: _pricePerUnit,
            note: _note,
            category: _category,
            onCategoryChanged: (v) => setState(() => _category = v),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? l10n.saving : l10n.save),
          ),
        ] else ...[
          ListTile(
            title: Text(l10n.inventoryCategory),
            subtitle: Text(inventoryCategoryLabel(l10n, item.category)),
          ),
          ListTile(
            title: Text(l10n.quantity),
            subtitle: Text('${item.quantity} ${item.unit}'),
          ),
          ListTile(
            title: Text(l10n.pricePerUnit),
            subtitle: Text(item.pricePerUnit),
          ),
          ListTile(
            title: Text(l10n.totalPrice),
            subtitle: Text(item.totalPrice),
          ),
          ListTile(title: Text(l10n.note), subtitle: Text(item.note ?? '—')),
        ],
        const Divider(height: 32),
        Text(l10n.stockUpdates, style: Theme.of(context).textTheme.titleLarge),
        ..._updates.map(
          (row) => ListTile(
            title: Text('${row.changeType.name}: ${row.quantityChange}'),
            subtitle: Text(row.occurredAt),
          ),
        ),
        if (_updates.isEmpty) Text(l10n.noStockUpdates),
        if (canWrite) ...[
          FormFieldColumn(
            children: [
              TextField(
                controller: _occurredAt,
                decoration: InputDecoration(labelText: l10n.occurredAtHint),
              ),
              DropdownButtonFormField<StockChangeTypeEntity>(
                // ignore: deprecated_member_use
                value: _changeType,
                decoration: InputDecoration(labelText: l10n.stockChangeType),
                items: [
                  DropdownMenuItem(
                    value: StockChangeTypeEntity.add,
                    child: Text(l10n.stockAdd),
                  ),
                  DropdownMenuItem(
                    value: StockChangeTypeEntity.use,
                    child: Text(l10n.stockUse),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _changeType = v);
                },
              ),
              TextField(
                controller: _quantityChange,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.quantityChange),
              ),
              TextField(
                controller: _reason,
                decoration: InputDecoration(labelText: l10n.reason),
              ),
            ],
          ),
          const SizedBox(height: FormFieldColumn.gap),
          FilledButton(onPressed: _addStock, child: Text(l10n.addStockUpdate)),
        ] else
          Text(l10n.inventoryArchivedReadOnly),
      ],
    );
  }
}

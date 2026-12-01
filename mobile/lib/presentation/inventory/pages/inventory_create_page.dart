import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:mobile/domain/use_cases/inventory/create_inventory_item_use_case.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/inventory/widgets/inventory_item_form_fields.dart';
import 'package:mobile/domain/entities/inventory/inventory_category_entity.dart';

class InventoryCreatePage extends StatefulWidget {
  const InventoryCreatePage({super.key});

  @override
  State<InventoryCreatePage> createState() => _InventoryCreatePageState();
}

class _InventoryCreatePageState extends State<InventoryCreatePage> {
  final _name = TextEditingController();
  final _quantity = TextEditingController(text: '0');
  final _unit = TextEditingController(text: 'kg');
  final _pricePerUnit = TextEditingController(text: '0');
  final _note = TextEditingController();
  InventoryCategoryEntity _category = InventoryCategoryEntity.feed;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _unit.dispose();
    _pricePerUnit.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final result = await getIt<CreateInventoryItemUseCase>()(
      buildInventoryItemCreateParams(
        name: _name,
        quantity: _quantity,
        unit: _unit,
        pricePerUnit: _pricePerUnit,
        note: _note,
        category: _category,
      ),
    );
    if (!mounted) return;
    result.when(
      success: (item) => context.go(AppRoutes.inventoryItem(item.id)),
      failure: (failure) => setState(() => _error = failure.message),
    );
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.addInventoryItem,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: 12),
        InventoryItemFormFields(
          includeQuantity: true,
          name: _name,
          quantity: _quantity,
          unit: _unit,
          pricePerUnit: _pricePerUnit,
          note: _note,
          category: _category,
          onCategoryChanged: (v) => setState(() => _category = v),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? l10n.saving : l10n.createInventoryItem),
        ),
      ],
    );
  }
}

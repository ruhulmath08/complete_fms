import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/domain/entities/inventory/inventory_category_entity.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/inventory/create/bloc/inventory_create_bloc.dart';
import 'package:mobile/presentation/inventory/widgets/inventory_item_form_fields.dart';

class InventoryCreatePage extends StatelessWidget {
  const InventoryCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<InventoryCreateBloc>(),
      child: const _InventoryCreateView(),
    );
  }
}

class _InventoryCreateView extends StatefulWidget {
  const _InventoryCreateView();

  @override
  State<_InventoryCreateView> createState() => _InventoryCreateViewState();
}

class _InventoryCreateViewState extends State<_InventoryCreateView> {
  final _name = TextEditingController();
  final _quantity = TextEditingController(text: '0');
  final _unit = TextEditingController(text: 'kg');
  final _pricePerUnit = TextEditingController(text: '0');
  final _note = TextEditingController();
  InventoryCategoryEntity _category = InventoryCategoryEntity.feed;

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _unit.dispose();
    _pricePerUnit.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<InventoryCreateBloc, InventoryCreateState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == InventoryCreateStatus.success &&
            state.itemId != null) {
          context.go(AppRoutes.inventoryItem(state.itemId!));
        }
      },
      builder: (context, state) {
        final saving = state.status == InventoryCreateStatus.submitting;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.addInventoryItem,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (state.errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  state.errorMessage,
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
              onCategoryChanged: (value) => setState(() => _category = value),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: saving
                  ? null
                  : () => context.read<InventoryCreateBloc>().add(
                      InventoryCreateSubmitted(
                        buildInventoryItemCreateParams(
                          name: _name,
                          quantity: _quantity,
                          unit: _unit,
                          pricePerUnit: _pricePerUnit,
                          note: _note,
                          category: _category,
                        ),
                      ),
                    ),
              child: Text(saving ? l10n.saving : l10n.createInventoryItem),
            ),
          ],
        );
      },
    );
  }
}

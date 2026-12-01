import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/domain/entities/common/acquisition_source_entity.dart';
import 'package:mobile/domain/entities/poultry/poultry_type_entity.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/poultry/create/bloc/poultry_create_bloc.dart';
import 'package:mobile/presentation/poultry/widgets/poultry_group_form_fields.dart';

class PoultryCreatePage extends StatelessWidget {
  const PoultryCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PoultryCreateBloc>(),
      child: const _PoultryCreateView(),
    );
  }
}

class _PoultryCreateView extends StatefulWidget {
  const _PoultryCreateView();

  @override
  State<_PoultryCreateView> createState() => _PoultryCreateViewState();
}

class _PoultryCreateViewState extends State<_PoultryCreateView> {
  final _name = TextEditingController();
  final _birdCount = TextEditingController(text: '0');
  final _dateAcquired = TextEditingController();
  final _purchaseDate = TextEditingController();
  final _purchasePrice = TextEditingController();
  final _notes = TextEditingController();

  PoultryTypeEntity _poultryType = PoultryTypeEntity.layer;
  AcquisitionSourceEntity _acquiredBy = AcquisitionSourceEntity.bornOnFarm;

  @override
  void dispose() {
    _name.dispose();
    _birdCount.dispose();
    _dateAcquired.dispose();
    _purchaseDate.dispose();
    _purchasePrice.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    context.read<PoultryCreateBloc>().add(
      PoultryCreateSubmitted(
        buildPoultryGroupWriteParams(
          name: _name,
          birdCount: _birdCount,
          dateAcquired: _dateAcquired,
          purchaseDate: _purchaseDate,
          purchasePrice: _purchasePrice,
          notes: _notes,
          poultryType: _poultryType,
          acquiredBy: _acquiredBy,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<PoultryCreateBloc, PoultryCreateState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == PoultryCreateStatus.success &&
            state.groupId != null) {
          context.go(AppRoutes.poultryGroup(state.groupId!));
        }
      },
      builder: (context, state) {
        final saving = state.status == PoultryCreateStatus.submitting;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.addPoultryGroup,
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
            PoultryGroupFormFields(
              name: _name,
              birdCount: _birdCount,
              dateAcquired: _dateAcquired,
              purchaseDate: _purchaseDate,
              purchasePrice: _purchasePrice,
              notes: _notes,
              poultryType: _poultryType,
              acquiredBy: _acquiredBy,
              onPoultryTypeChanged: (v) => setState(() => _poultryType = v),
              onAcquiredByChanged: (v) => setState(() => _acquiredBy = v),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: saving ? null : _save,
              child: Text(saving ? l10n.saving : l10n.createPoultryGroup),
            ),
          ],
        );
      },
    );
  }
}

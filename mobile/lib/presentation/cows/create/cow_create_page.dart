import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/domain/entities/common/acquisition_source_entity.dart';
import 'package:mobile/domain/entities/cow/cow_gender_entity.dart';
import 'package:mobile/domain/entities/cow/cow_purpose_entity.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/infrastructure/theme/app_theme.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/cows/create/bloc/cow_create_bloc.dart';
import 'package:mobile/presentation/cows/widgets/cow_form_fields.dart';
import 'package:mobile/presentation/cows/widgets/cow_image_panel.dart';

class CowCreatePage extends StatelessWidget {
  const CowCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CowCreateBloc>(),
      child: const _CowCreateView(),
    );
  }
}

class _CowCreateView extends StatefulWidget {
  const _CowCreateView();

  @override
  State<_CowCreateView> createState() => _CowCreateViewState();
}

class _CowCreateViewState extends State<_CowCreateView> {
  final _name = TextEditingController();
  final _breed = TextEditingController();
  final _dateOfBirth = TextEditingController();
  final _color = TextEditingController();
  final _weight = TextEditingController();
  final _age = TextEditingController();
  final _purchaseDate = TextEditingController();
  final _purchasePrice = TextEditingController();
  final _notes = TextEditingController();

  CowPurposeEntity _purpose = CowPurposeEntity.milk;
  CowGenderEntity _gender = CowGenderEntity.female;
  AcquisitionSourceEntity _acquiredBy = AcquisitionSourceEntity.bornOnFarm;
  String? _imagePath;
  String? _formError;

  @override
  void dispose() {
    _name.dispose();
    _breed.dispose();
    _dateOfBirth.dispose();
    _color.dispose();
    _weight.dispose();
    _age.dispose();
    _purchaseDate.dispose();
    _purchasePrice.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    final params = buildCowWriteParams(
      name: _name,
      breed: _breed,
      dateOfBirth: _dateOfBirth,
      color: _color,
      weight: _weight,
      age: _age,
      purchaseDate: _purchaseDate,
      purchasePrice: _purchasePrice,
      notes: _notes,
      purpose: _purpose,
      gender: _gender,
      acquiredBy: _acquiredBy,
    );
    if (params == null) {
      setState(() => _formError = l10n.nameBreedRequired);
      return;
    }
    setState(() => _formError = null);
    context.read<CowCreateBloc>().add(
      CowCreateSubmitted(params: params, imagePath: _imagePath),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = AppTokens.of(context);
    return BlocConsumer<CowCreateBloc, CowCreateState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == CowCreateStatus.success && state.cowId != null) {
          context.go(AppRoutes.cow(state.cowId!));
        }
      },
      builder: (context, state) {
        final saving = state.status == CowCreateStatus.submitting;
        final error =
            _formError ??
            (state.errorMessage.isEmpty ? null : state.errorMessage);
        return ListView(
          padding: EdgeInsets.all(tokens.space4),
          children: [
            Text(l10n.addCow, style: Theme.of(context).textTheme.headlineSmall),
            if (error != null)
              Padding(
                padding: EdgeInsets.only(top: tokens.space2),
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            SizedBox(height: tokens.space3),
            CowImagePanel(
              localPath: _imagePath,
              onLocalPathChanged: (path) => setState(() => _imagePath = path),
            ),
            SizedBox(height: tokens.space3),
            CowFormFields(
              isCreate: true,
              name: _name,
              breed: _breed,
              dateOfBirth: _dateOfBirth,
              color: _color,
              weight: _weight,
              age: _age,
              purchaseDate: _purchaseDate,
              purchasePrice: _purchasePrice,
              notes: _notes,
              purpose: _purpose,
              gender: _gender,
              acquiredBy: _acquiredBy,
              onPurposeChanged: (v) => setState(() => _purpose = v),
              onGenderChanged: (v) => setState(() => _gender = v),
              onAcquiredByChanged: (v) => setState(() => _acquiredBy = v),
            ),
            SizedBox(height: tokens.space4),
            FilledButton(
              onPressed: saving ? null : _save,
              child: Text(saving ? l10n.saving : l10n.createCow),
            ),
          ],
        );
      },
    );
  }
}

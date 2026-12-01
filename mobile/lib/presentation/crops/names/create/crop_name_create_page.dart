import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/crops/names/create/bloc/crop_name_create_bloc.dart';
import 'package:mobile/presentation/crops/widgets/crop_name_form_fields.dart';

class CropNameCreatePage extends StatelessWidget {
  const CropNameCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CropNameCreateBloc>(),
      child: const _CropNameCreateView(),
    );
  }
}

class _CropNameCreateView extends StatefulWidget {
  const _CropNameCreateView();

  @override
  State<_CropNameCreateView> createState() => _CropNameCreateViewState();
}

class _CropNameCreateViewState extends State<_CropNameCreateView> {
  final _name = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    context.read<CropNameCreateBloc>().add(
      CropNameCreateSubmitted(
        buildCropNameWriteParams(name: _name, notes: _notes),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<CropNameCreateBloc, CropNameCreateState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == CropNameCreateStatus.success &&
            state.cropNameId != null) {
          context.go(AppRoutes.cropName(state.cropNameId!));
        }
      },
      builder: (context, state) {
        final saving = state.status == CropNameCreateStatus.submitting;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.addCropName,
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
            CropNameFormFields(name: _name, notes: _notes),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: saving ? null : _save,
              child: Text(saving ? l10n.saving : l10n.createCropName),
            ),
          ],
        );
      },
    );
  }
}

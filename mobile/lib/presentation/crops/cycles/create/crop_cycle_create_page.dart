import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/crops/cycles/create/bloc/crop_cycle_create_bloc.dart';
import 'package:mobile/presentation/crops/widgets/crop_cycle_form_fields.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';

String _todayDate() {
  final now = DateTime.now();
  final m = now.month.toString().padLeft(2, '0');
  final d = now.day.toString().padLeft(2, '0');
  return '${now.year}-$m-$d';
}

class CropCycleCreatePage extends StatelessWidget {
  const CropCycleCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<CropCycleCreateBloc>()..add(const CropCycleNamesRequested()),
      child: const _CropCycleCreateView(),
    );
  }
}

class _CropCycleCreateView extends StatefulWidget {
  const _CropCycleCreateView();

  @override
  State<_CropCycleCreateView> createState() => _CropCycleCreateViewState();
}

class _CropCycleCreateViewState extends State<_CropCycleCreateView> {
  final _plantedAt = TextEditingController(text: _todayDate());
  final _expectedHarvestAt = TextEditingController();
  final _plotName = TextEditingController();
  final _area = TextEditingController();
  final _location = TextEditingController();
  final _notes = TextEditingController();
  String? _cropNameId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _selectFirst(context.read<CropCycleCreateBloc>().state);
    });
  }

  @override
  void dispose() {
    _plantedAt.dispose();
    _expectedHarvestAt.dispose();
    _plotName.dispose();
    _area.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _selectFirst(CropCycleCreateState state) {
    if (_cropNameId != null || state.names.isEmpty) return;
    setState(() => _cropNameId = state.names.first.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<CropCycleCreateBloc, CropCycleCreateState>(
      listener: (context, state) {
        if (state.status == CropCycleCreateStatus.success &&
            state.cycleId != null) {
          context.go(AppRoutes.cropCycle(state.cycleId!));
          return;
        }
        _selectFirst(state);
      },
      builder: (context, state) {
        if (state.loadingNames) return const LoadingView();
        final saving = state.status == CropCycleCreateStatus.submitting;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.addCropCycle,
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
            if (state.names.isEmpty)
              Text(l10n.noActiveCropNames)
            else ...[
              CropCycleFormFields(
                cropNames: state.names,
                cropNameId: _cropNameId,
                onCropNameChanged: (value) =>
                    setState(() => _cropNameId = value),
                plantedAt: _plantedAt,
                expectedHarvestAt: _expectedHarvestAt,
                plotName: _plotName,
                area: _area,
                location: _location,
                notes: _notes,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: saving
                    ? null
                    : () {
                        final cropNameId = _cropNameId;
                        if (cropNameId == null) return;
                        context.read<CropCycleCreateBloc>().add(
                          CropCycleCreateSubmitted(
                            buildCropCycleWriteParams(
                              cropNameId: cropNameId,
                              plantedAt: _plantedAt,
                              expectedHarvestAt: _expectedHarvestAt,
                              plotName: _plotName,
                              area: _area,
                              location: _location,
                              notes: _notes,
                            ),
                          ),
                        );
                      },
                child: Text(saving ? l10n.saving : l10n.createCropCycle),
              ),
            ],
          ],
        );
      },
    );
  }
}

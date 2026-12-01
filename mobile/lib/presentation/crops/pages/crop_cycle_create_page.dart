import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:mobile/domain/use_cases/crop/create_crop_cycle_use_case.dart';
import 'package:mobile/domain/use_cases/crop/list_crop_names_use_case.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/crops/widgets/crop_cycle_form_fields.dart';
import 'package:mobile/domain/entities/crop/crop_name_entity.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';

String _todayDate() {
  final now = DateTime.now();
  final m = now.month.toString().padLeft(2, '0');
  final d = now.day.toString().padLeft(2, '0');
  return '${now.year}-$m-$d';
}

class CropCycleCreatePage extends StatefulWidget {
  const CropCycleCreatePage({super.key});

  @override
  State<CropCycleCreatePage> createState() => _CropCycleCreatePageState();
}

class _CropCycleCreatePageState extends State<CropCycleCreatePage> {
  final _plantedAt = TextEditingController(text: _todayDate());
  final _expectedHarvestAt = TextEditingController();
  final _plotName = TextEditingController();
  final _area = TextEditingController();
  final _location = TextEditingController();
  final _notes = TextEditingController();

  List<CropNameEntity> _cropNames = const [];
  String? _cropNameId;
  bool _loadingNames = true;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadNames();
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

  Future<void> _loadNames() async {
    setState(() {
      _loadingNames = true;
      _error = null;
    });
    final result = await getIt<ListCropNamesUseCase>()(includeArchived: false);
    if (!mounted) return;
    result.when(
      success: (page) {
        setState(() {
          _cropNames = page.items;
          _cropNameId = page.items.isNotEmpty ? page.items.first.id : null;
          _loadingNames = false;
        });
      },
      failure: (failure) {
        setState(() {
          _error = failure.message;
          _loadingNames = false;
        });
      },
    );
  }

  Future<void> _save() async {
    final cropNameId = _cropNameId;
    if (cropNameId == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final result = await getIt<CreateCropCycleUseCase>()(
      buildCropCycleWriteParams(
        cropNameId: cropNameId,
        plantedAt: _plantedAt,
        expectedHarvestAt: _expectedHarvestAt,
        plotName: _plotName,
        area: _area,
        location: _location,
        notes: _notes,
      ),
    );
    if (!mounted) return;
    result.when(
      success: (cycle) => context.go(AppRoutes.cropCycle(cycle.id)),
      failure: (failure) => setState(() => _error = failure.message),
    );
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loadingNames) {
      return const LoadingView();
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.addCropCycle,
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
        if (_cropNames.isEmpty)
          Text(l10n.noActiveCropNames)
        else ...[
          CropCycleFormFields(
            cropNames: _cropNames,
            cropNameId: _cropNameId,
            onCropNameChanged: (value) => setState(() => _cropNameId = value),
            plantedAt: _plantedAt,
            expectedHarvestAt: _expectedHarvestAt,
            plotName: _plotName,
            area: _area,
            location: _location,
            notes: _notes,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? l10n.saving : l10n.createCropCycle),
          ),
        ],
      ],
    );
  }
}

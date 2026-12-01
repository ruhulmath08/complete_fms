import 'package:material_ui/material_ui.dart';
import 'package:mobile/domain/use_cases/crop/archive_crop_name_use_case.dart';
import 'package:mobile/domain/use_cases/crop/get_crop_name_use_case.dart';
import 'package:mobile/domain/use_cases/crop/update_crop_name_use_case.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/crops/widgets/crop_name_form_fields.dart';
import 'package:mobile/domain/entities/crop/crop_name_entity.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';

class CropNameDetailPage extends StatefulWidget {
  const CropNameDetailPage({super.key, required this.cropNameId});

  final String cropNameId;

  @override
  State<CropNameDetailPage> createState() => _CropNameDetailPageState();
}

class _CropNameDetailPageState extends State<CropNameDetailPage> {
  CropNameEntity? _cropName;
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;
  String? _error;

  final _name = TextEditingController();
  final _notes = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _hydrate(CropNameEntity cropName) {
    _name.text = cropName.name;
    _notes.text = cropName.notes ?? '';
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await getIt<GetCropNameUseCase>()(widget.cropNameId);
    if (!mounted) return;
    result.when(
      success: (cropName) {
        _hydrate(cropName);
        setState(() {
          _cropName = cropName;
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
    final result = await getIt<UpdateCropNameUseCase>()(
      widget.cropNameId,
      buildCropNameWriteParams(name: _name, notes: _notes),
    );
    if (!mounted) return;
    result.when(
      success: (cropName) {
        setState(() {
          _cropName = cropName;
          _editing = false;
        });
      },
      failure: (failure) => setState(() => _error = failure.message),
    );
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _archive() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.archiveCropName),
        content: Text(l10n.archiveCropNameConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.archiveCropName),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final result = await getIt<ArchiveCropNameUseCase>()(widget.cropNameId);
    if (!mounted) return;
    await result.when(
      success: (_) async => _load(),
      failure: (failure) async {
        setState(() => _error = failure.message);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loading) return const LoadingView();
    final cropName = _cropName;
    if (cropName == null) {
      return Center(child: Text(_error ?? l10n.genericError));
    }
    final canWrite = !cropName.isArchived;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(cropName.name, style: Theme.of(context).textTheme.headlineSmall),
        Text(
          cropName.isArchived
              ? '${l10n.cropNamesTitle} · ${l10n.archived}'
              : l10n.cropNamesTitle,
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
                child: Text(l10n.archiveCropName),
              ),
            ],
          )
        else
          Text(l10n.cropNameArchivedReadOnly),
        if (_editing && canWrite) ...[
          CropNameFormFields(name: _name, notes: _notes),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? l10n.saving : l10n.save),
          ),
        ] else ...[
          ListTile(
            title: Text(l10n.cropNameLabel),
            subtitle: Text(cropName.name),
          ),
          ListTile(
            title: Text(l10n.notes),
            subtitle: Text(cropName.notes ?? '—'),
          ),
        ],
      ],
    );
  }
}

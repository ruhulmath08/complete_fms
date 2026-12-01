import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/crops/names/detail/bloc/crop_name_detail_bloc.dart';
import 'package:mobile/presentation/crops/widgets/crop_name_form_fields.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';

class CropNameDetailPage extends StatelessWidget {
  const CropNameDetailPage({super.key, required this.cropNameId});

  final String cropNameId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<CropNameDetailBloc>()..add(CropNameDetailStarted(cropNameId)),
      child: _CropNameDetailView(cropNameId: cropNameId),
    );
  }
}

class _CropNameDetailView extends StatefulWidget {
  const _CropNameDetailView({required this.cropNameId});

  final String cropNameId;

  @override
  State<_CropNameDetailView> createState() => _CropNameDetailViewState();
}

class _CropNameDetailViewState extends State<_CropNameDetailView> {
  final _name = TextEditingController();
  final _notes = TextEditingController();
  bool _editing = false;
  int _seenSignal = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _consume(context.read<CropNameDetailBloc>().state);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _consume(CropNameDetailState state) {
    if (state.signalId == _seenSignal) return;
    _seenSignal = state.signalId;
    final cropName = state.cropName;
    switch (state.signal) {
      case CropNameDetailSignal.none:
        return;
      case CropNameDetailSignal.hydrate:
        if (cropName != null) {
          _name.text = cropName.name;
          _notes.text = cropName.notes ?? '';
        }
      case CropNameDetailSignal.exitEdit:
        if (cropName != null) {
          _name.text = cropName.name;
          _notes.text = cropName.notes ?? '';
        }
        _editing = false;
    }
    if (mounted) setState(() {});
  }

  Future<void> _archive(AppLocalizations l10n) async {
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
    if (ok != true || !mounted) return;
    context.read<CropNameDetailBloc>().add(
      CropNameDetailArchiveRequested(widget.cropNameId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<CropNameDetailBloc, CropNameDetailState>(
      listener: (context, state) => _consume(state),
      builder: (context, state) {
        if (state.loading) return const LoadingView();
        final cropName = state.cropName;
        if (cropName == null) {
          return Center(
            child: Text(
              state.errorMessage.isEmpty
                  ? l10n.genericError
                  : state.errorMessage,
            ),
          );
        }
        final canWrite = !cropName.isArchived;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              cropName.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              cropName.isArchived
                  ? '${l10n.cropNamesTitle} · ${l10n.archived}'
                  : l10n.cropNamesTitle,
            ),
            if (state.errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  state.errorMessage,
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
                    onPressed: () => _archive(l10n),
                    child: Text(l10n.archiveCropName),
                  ),
                ],
              )
            else
              Text(l10n.cropNameArchivedReadOnly),
            if (_editing && canWrite) ...[
              CropNameFormFields(name: _name, notes: _notes),
              FilledButton(
                onPressed: state.saving
                    ? null
                    : () => context.read<CropNameDetailBloc>().add(
                        CropNameDetailSaveRequested(
                          cropNameId: widget.cropNameId,
                          params: buildCropNameWriteParams(
                            name: _name,
                            notes: _notes,
                          ),
                        ),
                      ),
                child: Text(state.saving ? l10n.saving : l10n.save),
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
      },
    );
  }
}

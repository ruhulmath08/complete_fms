import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/theme/app_theme.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/cows/detail/bloc/cow_detail_bloc.dart';
import 'package:mobile/presentation/cows/widgets/cow_form_fields.dart';
import 'package:mobile/presentation/cows/widgets/cow_image_panel.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';
import 'package:mobile/presentation/shared/widgets/form_field_column.dart';
import 'package:mobile/presentation/shared/widgets/offset_pagination_controls.dart';
import 'package:mobile/domain/entities/common/acquisition_source_entity.dart';
import 'package:mobile/domain/entities/cow/cow_entity.dart';
import 'package:mobile/domain/entities/cow/cow_feeding_entity.dart';
import 'package:mobile/domain/entities/cow/cow_gender_entity.dart';
import 'package:mobile/domain/entities/cow/cow_purpose_entity.dart';
import 'package:mobile/domain/entities/cow/milk_production_entity.dart';

const _pageSize = 10;

String rowTotal(String quantity, String unitPrice, String? apiTotal) {
  if (apiTotal != null && apiTotal.isNotEmpty) return apiTotal;
  final qty = double.tryParse(quantity);
  final price = double.tryParse(unitPrice);
  if (qty == null || price == null) return '—';
  return (qty * price).toStringAsFixed(2);
}

String formatHistoryDate(String iso) {
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) return iso;
  final local = parsed.toLocal();
  return '${local.year}-${_two(local.month)}-${_two(local.day)} '
      '${_two(local.hour)}:${_two(local.minute)}';
}

String _two(int n) => n.toString().padLeft(2, '0');

class CowDetailPage extends StatelessWidget {
  const CowDetailPage({super.key, required this.cowId});

  final String cowId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<CowDetailBloc>()..add(CowDetailStarted(cowId: cowId)),
      child: _CowDetailView(cowId: cowId),
    );
  }
}

class _CowDetailView extends StatefulWidget {
  const _CowDetailView({required this.cowId});

  final String cowId;

  @override
  State<_CowDetailView> createState() => _CowDetailViewState();
}

class _CowDetailViewState extends State<_CowDetailView> {
  CowEntity? _cow;
  List<MilkProductionEntity> _milk = const [];
  List<CowFeedingEntity> _feedings = const [];
  int _milkOffset = 0;
  int _milkTotal = 0;
  int _feedingOffset = 0;
  int _feedingTotal = 0;
  String? _editingMilkId;
  String? _editingFeedingId;
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;
  String? _error;
  String? _formError;
  String? _imagePath;
  Uint8List? _remoteBytes;
  bool _imageLoading = false;
  bool _imageFailed = false;
  int _seenSignal = 0;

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

  final _milkProducedAt = TextEditingController();
  final _milkQty = TextEditingController();
  final _milkUnit = TextEditingController(text: 'L');
  final _milkPrice = TextEditingController(text: '0');
  final _milkNote = TextEditingController();
  final _feedFedAt = TextEditingController();
  final _feedName = TextEditingController();
  final _feedQty = TextEditingController();
  final _feedUnit = TextEditingController(text: 'kg');
  final _feedUnitCost = TextEditingController(text: '0');
  final _feedNote = TextEditingController();

  @override
  void initState() {
    super.initState();
    _resetMilkForm();
    _resetFeedingForm();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _consume(context.read<CowDetailBloc>().state);
    });
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _breed,
      _dateOfBirth,
      _color,
      _weight,
      _age,
      _purchaseDate,
      _purchasePrice,
      _notes,
      _milkProducedAt,
      _milkQty,
      _milkUnit,
      _milkPrice,
      _milkNote,
      _feedFedAt,
      _feedName,
      _feedQty,
      _feedUnit,
      _feedUnitCost,
      _feedNote,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncFields(CowDetailState state) {
    _cow = state.cow;
    _milk = state.milk;
    _feedings = state.feedings;
    _milkTotal = state.milkTotal;
    _feedingTotal = state.feedingTotal;
    _loading = state.loading;
    _saving = state.saving;
    _remoteBytes = state.imageBytes;
    _imageLoading = state.imageLoading;
    _imageFailed = state.imageFailed;
    final blocError = state.errorMessage.isEmpty ? null : state.errorMessage;
    _error = _formError ?? blocError;
  }

  void _consume(CowDetailState state) {
    if (state.signalId == _seenSignal) return;
    _seenSignal = state.signalId;
    switch (state.signal) {
      case CowDetailSignal.none:
        return;
      case CowDetailSignal.hydrate:
        final cow = state.cow;
        if (cow != null) _hydrateForm(cow);
        _imagePath = null;
      case CowDetailSignal.exitEdit:
        final cow = state.cow;
        if (cow != null) _hydrateForm(cow);
        _editing = false;
        _imagePath = null;
      case CowDetailSignal.resetMilk:
        _milkOffset = 0;
        _resetMilkForm();
      case CowDetailSignal.milkDeleted:
        if (_editingMilkId == state.affectedRowId) _resetMilkForm();
      case CowDetailSignal.resetFeeding:
        _feedingOffset = 0;
        _resetFeedingForm();
      case CowDetailSignal.feedingDeleted:
        if (_editingFeedingId == state.affectedRowId) _resetFeedingForm();
    }
    if (mounted) setState(() {});
  }

  void _hydrateForm(CowEntity cow) {
    _name.text = cow.name ?? '';
    _breed.text = cow.breed ?? '';
    _dateOfBirth.text = cow.dateOfBirth ?? '';
    _color.text = cow.color ?? '';
    _weight.text = cow.weight ?? '';
    _age.text = cow.age?.toString() ?? '';
    _purchaseDate.text = cow.purchaseDate ?? '';
    _purchasePrice.text = cow.purchasePrice ?? '';
    _notes.text = cow.notes ?? '';
    _purpose = cow.purpose;
    _gender = cow.gender;
    _acquiredBy = cow.acquiredBy;
  }

  String _cowPhotoSemantics(CowEntity cow, AppLocalizations l10n) {
    final name = cow.name;
    if (name != null && name.isNotEmpty) {
      return l10n.cowPhotoAlt(name, cow.tagNumber);
    }
    return l10n.cowPhotoAltNoName(cow.tagNumber);
  }

  void _resetMilkForm() {
    _editingMilkId = null;
    _milkProducedAt.text = DateTime.now().toUtc().toIso8601String();
    _milkQty.clear();
    _milkUnit.text = 'L';
    _milkPrice.text = '0';
    _milkNote.clear();
  }

  void _resetFeedingForm() {
    _editingFeedingId = null;
    _feedFedAt.text = DateTime.now().toUtc().toIso8601String();
    _feedName.clear();
    _feedQty.clear();
    _feedUnit.text = 'kg';
    _feedUnitCost.text = '0';
    _feedNote.clear();
  }

  void _startEditMilk(MilkProductionEntity row) {
    setState(() {
      _editingMilkId = row.id;
      _milkProducedAt.text = row.producedAt;
      _milkQty.text = row.quantity;
      _milkUnit.text = row.unit;
      _milkPrice.text = row.pricePerUnit;
      _milkNote.text = row.note ?? '';
    });
  }

  void _startEditFeeding(CowFeedingEntity row) {
    setState(() {
      _editingFeedingId = row.id;
      _feedFedAt.text = row.fedAt;
      _feedName.text = row.feedName;
      _feedQty.text = row.quantity;
      _feedUnit.text = row.unit;
      _feedUnitCost.text = row.unitCost;
      _feedNote.text = row.note ?? '';
    });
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
    context.read<CowDetailBloc>().add(
      CowDetailSaveRequested(
        cowId: widget.cowId,
        params: params,
        imagePath: _imagePath,
        milkOffset: _milkOffset,
        feedingOffset: _feedingOffset,
      ),
    );
  }

  Future<void> _archive() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.archiveCow),
        content: Text(l10n.archiveCowConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.archiveCow),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    context.read<CowDetailBloc>().add(
      CowDetailArchiveRequested(
        cowId: widget.cowId,
        milkOffset: _milkOffset,
        feedingOffset: _feedingOffset,
      ),
    );
  }

  Future<void> _loadMilk() async {
    context.read<CowDetailBloc>().add(
      CowMilkPageRequested(offset: _milkOffset),
    );
  }

  void _saveMilk() {
    setState(() => _formError = null);
    final note = _milkNote.text.trim();
    context.read<CowDetailBloc>().add(
      CowMilkSaveRequested(
        cowId: widget.cowId,
        milkId: _editingMilkId,
        producedAt: _milkProducedAt.text.trim(),
        quantity: _milkQty.text.trim(),
        unit: _milkUnit.text.trim(),
        pricePerUnit: _milkPrice.text.trim(),
        note: note.isEmpty ? null : note,
      ),
    );
  }

  Future<void> _deleteMilk(MilkProductionEntity row) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.deleteMilkConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    context.read<CowDetailBloc>().add(
      CowMilkDeleteRequested(
        cowId: widget.cowId,
        milkId: row.id,
        offset: _milkOffset,
      ),
    );
  }

  Future<void> _loadFeedings() async {
    context.read<CowDetailBloc>().add(
      CowFeedingPageRequested(cowId: widget.cowId, offset: _feedingOffset),
    );
  }

  void _saveFeeding() {
    setState(() => _formError = null);
    final note = _feedNote.text.trim();
    context.read<CowDetailBloc>().add(
      CowFeedingSaveRequested(
        cowId: widget.cowId,
        feedingId: _editingFeedingId,
        fedAt: _feedFedAt.text.trim(),
        feedName: _feedName.text.trim(),
        quantity: _feedQty.text.trim(),
        unit: _feedUnit.text.trim(),
        unitCost: _feedUnitCost.text.trim(),
        note: note.isEmpty ? null : note,
      ),
    );
  }

  Future<void> _deleteFeeding(CowFeedingEntity row) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.deleteFeedingConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    context.read<CowDetailBloc>().add(
      CowFeedingDeleteRequested(
        cowId: widget.cowId,
        feedingId: row.id,
        offset: _feedingOffset,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CowDetailBloc, CowDetailState>(
      listener: (context, state) => _consume(state),
      child: Builder(builder: _buildScreen),
    );
  }

  String _paginationSummaryText(AppLocalizations l10n, int offset, int total) {
    final page = (offset ~/ _pageSize) + 1;
    final totalPages = (total / _pageSize).ceil().clamp(1, 1 << 30);
    return l10n.paginationSummary(page, totalPages, total);
  }

  Widget _buildMilkSection(
    CowEntity cow,
    bool canWrite,
    AppLocalizations l10n,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.milkProduction,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (!cow.milkEligible)
          Text(l10n.milkNotForMeat)
        else ...[
          if (_milk.isEmpty)
            Text(l10n.noMilkEntries)
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  DataColumn(label: Text(l10n.rowNumber)),
                  DataColumn(label: Text(l10n.dateTime)),
                  DataColumn(label: Text(l10n.quantity)),
                  DataColumn(label: Text(l10n.pricePerUnit)),
                  DataColumn(label: Text(l10n.total)),
                  DataColumn(label: Text(l10n.note)),
                  if (canWrite) DataColumn(label: Text(l10n.actions)),
                ],
                rows: [
                  for (var i = 0; i < _milk.length; i++)
                    _milkRow(_milk[i], _milkOffset + i + 1, canWrite, l10n),
                ],
              ),
            ),
          OffsetPaginationControls(
            total: _milkTotal,
            limit: _pageSize,
            offset: _milkOffset,
            onOffsetChanged: (next) async {
              setState(() => _milkOffset = next);
              await _loadMilk();
            },
            semanticsLabel: l10n.milkPaginationLabel,
            summaryText: _paginationSummaryText(l10n, _milkOffset, _milkTotal),
            previousLabel: l10n.paginationPrevious,
            nextLabel: l10n.paginationNext,
          ),
          if (canWrite) ...[
            FormFieldColumn(
              children: [
                TextField(
                  controller: _milkProducedAt,
                  decoration: InputDecoration(labelText: l10n.producedAtHint),
                ),
                TextField(
                  controller: _milkQty,
                  decoration: InputDecoration(labelText: l10n.quantity),
                ),
                TextField(
                  controller: _milkUnit,
                  decoration: InputDecoration(labelText: l10n.unit),
                ),
                TextField(
                  controller: _milkPrice,
                  decoration: InputDecoration(labelText: l10n.pricePerUnit),
                ),
                TextField(
                  controller: _milkNote,
                  decoration: InputDecoration(labelText: l10n.note),
                ),
              ],
            ),
            const SizedBox(height: FormFieldColumn.gap),
            FilledButton(
              onPressed: _saveMilk,
              child: Text(
                _editingMilkId != null ? l10n.updateMilkEntry : l10n.addMilk,
              ),
            ),
            if (_editingMilkId != null)
              TextButton(
                onPressed: () => setState(_resetMilkForm),
                child: Text(l10n.cancelEdit),
              ),
          ],
        ],
      ],
    );
  }

  DataRow _milkRow(
    MilkProductionEntity row,
    int index,
    bool canWrite,
    AppLocalizations l10n,
  ) {
    return DataRow(
      cells: [
        DataCell(Text('$index')),
        DataCell(Text(formatHistoryDate(row.producedAt))),
        DataCell(Text('${row.quantity} ${row.unit}')),
        DataCell(Text(row.pricePerUnit)),
        DataCell(Text(rowTotal(row.quantity, row.pricePerUnit, row.total))),
        DataCell(Text(row.note ?? '—')),
        if (canWrite)
          DataCell(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l10n.editEntry,
                  onPressed: () => _startEditMilk(row),
                  color: AppTokens.of(context).primary,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: l10n.delete,
                  onPressed: () => _deleteMilk(row),
                  color: AppTokens.of(context).danger,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildFeedingSection(bool canWrite, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.feeding, style: Theme.of(context).textTheme.titleLarge),
        if (_feedings.isEmpty)
          Text(l10n.noFeedingEntries)
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(label: Text(l10n.rowNumber)),
                DataColumn(label: Text(l10n.dateTime)),
                DataColumn(label: Text(l10n.feedName)),
                DataColumn(label: Text(l10n.quantity)),
                DataColumn(label: Text(l10n.unitCost)),
                DataColumn(label: Text(l10n.total)),
                DataColumn(label: Text(l10n.note)),
                if (canWrite) DataColumn(label: Text(l10n.actions)),
              ],
              rows: [
                for (var i = 0; i < _feedings.length; i++)
                  _feedingRow(
                    _feedings[i],
                    _feedingOffset + i + 1,
                    canWrite,
                    l10n,
                  ),
              ],
            ),
          ),
        OffsetPaginationControls(
          total: _feedingTotal,
          limit: _pageSize,
          offset: _feedingOffset,
          onOffsetChanged: (next) async {
            setState(() => _feedingOffset = next);
            await _loadFeedings();
          },
          semanticsLabel: l10n.feedingPaginationLabel,
          summaryText: _paginationSummaryText(
            l10n,
            _feedingOffset,
            _feedingTotal,
          ),
          previousLabel: l10n.paginationPrevious,
          nextLabel: l10n.paginationNext,
        ),
        if (canWrite) ...[
          FormFieldColumn(
            children: [
              TextField(
                controller: _feedFedAt,
                decoration: InputDecoration(labelText: l10n.fedAtHint),
              ),
              TextField(
                controller: _feedName,
                decoration: InputDecoration(labelText: l10n.feedName),
              ),
              TextField(
                controller: _feedQty,
                decoration: InputDecoration(labelText: l10n.quantity),
              ),
              TextField(
                controller: _feedUnit,
                decoration: InputDecoration(labelText: l10n.unit),
              ),
              TextField(
                controller: _feedUnitCost,
                decoration: InputDecoration(labelText: l10n.unitCost),
              ),
              TextField(
                controller: _feedNote,
                decoration: InputDecoration(labelText: l10n.note),
              ),
            ],
          ),
          const SizedBox(height: FormFieldColumn.gap),
          FilledButton(
            onPressed: _saveFeeding,
            child: Text(
              _editingFeedingId != null
                  ? l10n.updateFeedingEntry
                  : l10n.addFeeding,
            ),
          ),
          if (_editingFeedingId != null)
            TextButton(
              onPressed: () => setState(_resetFeedingForm),
              child: Text(l10n.cancelEdit),
            ),
        ] else
          Text(l10n.archivedReadOnly),
      ],
    );
  }

  DataRow _feedingRow(
    CowFeedingEntity row,
    int index,
    bool canWrite,
    AppLocalizations l10n,
  ) {
    return DataRow(
      cells: [
        DataCell(Text('$index')),
        DataCell(Text(formatHistoryDate(row.fedAt))),
        DataCell(Text(row.feedName)),
        DataCell(Text('${row.quantity} ${row.unit}')),
        DataCell(Text(row.unitCost)),
        DataCell(Text(rowTotal(row.quantity, row.unitCost, row.total))),
        DataCell(Text(row.note ?? '—')),
        if (canWrite)
          DataCell(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l10n.editEntry,
                  onPressed: () => _startEditFeeding(row),
                  color: AppTokens.of(context).primary,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: l10n.delete,
                  onPressed: () => _deleteFeeding(row),
                  color: AppTokens.of(context).danger,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDetailChrome(
    CowEntity cow,
    AppLocalizations l10n,
    bool canWrite,
  ) {
    final tokens = AppTokens.of(context);
    final photoLabel = _cowPhotoSemantics(cow, l10n);
    final image = CowImagePanel(
      remoteBytes: _remoteBytes,
      loadingRemote: _imageLoading,
      remoteFailed: _imageFailed,
      localPath: _editing ? _imagePath : null,
      canPick: _editing && canWrite,
      onLocalPathChanged: (path) => setState(() => _imagePath = path),
      imageWidth: 148,
      imageHeight: 186,
      semanticsLabel: photoLabel,
    );

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(title: Text(l10n.breed), subtitle: Text(cow.breed ?? '—')),
        ListTile(title: Text(l10n.weightKg), subtitle: Text(cow.weight ?? '—')),
        ListTile(title: Text(l10n.color), subtitle: Text(cow.color ?? '—')),
        ListTile(title: Text(l10n.notes), subtitle: Text(cow.notes ?? '—')),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackNarrow = constraints.maxWidth < 520;
        if (stackNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              image,
              SizedBox(height: tokens.space3),
              info,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            image,
            SizedBox(width: tokens.space4),
            Expanded(child: info),
          ],
        );
      },
    );
  }

  Widget _buildScreen(BuildContext context) {
    _syncFields(context.watch<CowDetailBloc>().state);
    final l10n = AppLocalizations.of(context)!;
    final tokens = AppTokens.of(context);
    if (_loading) return const LoadingView();
    final cow = _cow;
    if (cow == null) {
      return Center(child: Text(_error ?? l10n.genericError));
    }
    final canWrite = !cow.isArchived;

    return ListView(
      padding: EdgeInsets.all(tokens.space4),
      children: [
        Text(
          cow.name == null || cow.name!.isEmpty
              ? cow.tagNumber
              : '${cow.tagNumber} · ${cow.name}',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text(
          '${cow.purpose.name} · ${cow.gender.name}'
          '${cow.isArchived ? ' · ${l10n.archived}' : ''}',
        ),
        SizedBox(height: tokens.space3),
        if (_error != null)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space2),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (canWrite)
          Row(
            children: [
              TextButton(
                onPressed: () => setState(() {
                  _editing = !_editing;
                  _imagePath = null;
                }),
                child: Text(_editing ? l10n.cancel : l10n.edit),
              ),
              TextButton(onPressed: _archive, child: Text(l10n.archiveCow)),
            ],
          ),
        if (_editing && canWrite) ...[
          CowFormFields(
            displayTag: cow.tagNumber,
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
          CowImagePanel(
            remoteBytes: _remoteBytes,
            loadingRemote: _imageLoading,
            remoteFailed: _imageFailed,
            localPath: _imagePath,
            canPick: true,
            onLocalPathChanged: (path) => setState(() => _imagePath = path),
            semanticsLabel: _cowPhotoSemantics(cow, l10n),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? l10n.saving : l10n.save),
          ),
        ] else
          _buildDetailChrome(cow, l10n, canWrite),
        const Divider(height: 32),
        _buildMilkSection(cow, canWrite, l10n),
        const Divider(height: 32),
        _buildFeedingSection(canWrite, l10n),
      ],
    );
  }
}

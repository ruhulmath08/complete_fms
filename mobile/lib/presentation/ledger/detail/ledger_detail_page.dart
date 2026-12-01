import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_category_entity.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_entity.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_type_entity.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/ledger/detail/bloc/ledger_detail_bloc.dart';
import 'package:mobile/presentation/ledger/widgets/ledger_entry_form_fields.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';

class LedgerDetailPage extends StatelessWidget {
  const LedgerDetailPage({super.key, required this.entryId});

  final String entryId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<LedgerDetailBloc>()..add(LedgerDetailStarted(entryId)),
      child: _LedgerDetailView(entryId: entryId),
    );
  }
}

class _LedgerDetailView extends StatefulWidget {
  const _LedgerDetailView({required this.entryId});

  final String entryId;

  @override
  State<_LedgerDetailView> createState() => _LedgerDetailViewState();
}

class _LedgerDetailViewState extends State<_LedgerDetailView> {
  LedgerEntryEntity? _entry;
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;
  String? _error;
  String _seenBlocError = '';
  int _seenSignal = 0;

  final _occurredAt = TextEditingController();
  final _amount = TextEditingController();
  final _unit = TextEditingController();
  final _note = TextEditingController();
  LedgerEntryTypeEntity _entryType = LedgerEntryTypeEntity.expense;
  LedgerEntryCategoryEntity _category = LedgerEntryCategoryEntity.other;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _consume(context.read<LedgerDetailBloc>().state);
    });
  }

  @override
  void dispose() {
    _occurredAt.dispose();
    _amount.dispose();
    _unit.dispose();
    _note.dispose();
    super.dispose();
  }

  void _syncFields(LedgerDetailState state) {
    _entry = state.entry;
    _loading = state.loading;
    _saving = state.saving;
    if (state.errorMessage != _seenBlocError) {
      _seenBlocError = state.errorMessage;
      _error = state.errorMessage.isEmpty ? null : state.errorMessage;
    }
  }

  void _consume(LedgerDetailState state) {
    if (state.signalId == _seenSignal) return;
    _seenSignal = state.signalId;
    switch (state.signal) {
      case LedgerDetailSignal.none:
        return;
      case LedgerDetailSignal.hydrate:
        final entry = state.entry;
        if (entry != null) _hydrate(entry);
      case LedgerDetailSignal.exitEdit:
        final entry = state.entry;
        if (entry != null) _hydrate(entry);
        _editing = false;
    }
    if (mounted) setState(() {});
  }

  void _hydrate(LedgerEntryEntity entry) {
    _occurredAt.text = entry.occurredAt;
    _amount.text = entry.amount;
    _unit.text = entry.unit ?? '';
    _note.text = entry.note ?? '';
    _entryType = entry.entryType;
    _category = entry.category;
  }

  Future<void> _archive(AppLocalizations l10n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.archiveLedgerEntry),
        content: Text(l10n.archiveLedgerEntryConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.archiveLedgerEntry),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    context.read<LedgerDetailBloc>().add(
      LedgerDetailArchiveRequested(widget.entryId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LedgerDetailBloc, LedgerDetailState>(
      listener: (context, state) => _consume(state),
      child: Builder(builder: _buildScreen),
    );
  }

  Widget _buildScreen(BuildContext context) {
    _syncFields(context.watch<LedgerDetailBloc>().state);
    final l10n = AppLocalizations.of(context)!;
    if (_loading) return const LoadingView();
    final entry = _entry;
    if (entry == null) {
      return Center(child: Text(_error ?? l10n.genericError));
    }
    final canWrite = !entry.isArchived;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '${ledgerEntryTypeLabel(l10n, entry.entryType)} · ${entry.amount}',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text(
          '${entry.occurredAt} · ${ledgerCategoryLabel(l10n, entry.category)}'
          '${entry.isArchived ? ' · ${l10n.archived}' : ''}',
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
        if (canWrite)
          Row(
            children: [
              OutlinedButton(
                onPressed: () => setState(() => _editing = !_editing),
                child: Text(_editing ? l10n.cancel : l10n.edit),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => _archive(l10n),
                child: Text(l10n.archiveLedgerEntry),
              ),
            ],
          )
        else
          Text(l10n.ledgerArchivedReadOnly),
        const SizedBox(height: 12),
        if (_editing && canWrite) ...[
          LedgerEntryFormFields(
            occurredAt: _occurredAt,
            amount: _amount,
            unit: _unit,
            note: _note,
            entryType: _entryType,
            category: _category,
            onEntryTypeChanged: (value) => setState(() => _entryType = value),
            onCategoryChanged: (value) => setState(() => _category = value),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _saving
                ? null
                : () => context.read<LedgerDetailBloc>().add(
                    LedgerDetailSaveRequested(
                      entryId: widget.entryId,
                      params: buildLedgerEntryWriteParams(
                        occurredAt: _occurredAt,
                        amount: _amount,
                        unit: _unit,
                        note: _note,
                        entryType: _entryType,
                        category: _category,
                      ),
                    ),
                  ),
            child: Text(_saving ? l10n.saving : l10n.save),
          ),
        ] else ...[
          Text(
            '${l10n.ledgerEntryType}: ${ledgerEntryTypeLabel(l10n, entry.entryType)}',
          ),
          Text('${l10n.amount}: ${entry.amount}'),
          Text('${l10n.totalPrice}: ${entry.totalPrice}'),
          Text('${l10n.unit}: ${entry.unit ?? '—'}'),
          Text('${l10n.note}: ${entry.note ?? '—'}'),
        ],
      ],
    );
  }
}

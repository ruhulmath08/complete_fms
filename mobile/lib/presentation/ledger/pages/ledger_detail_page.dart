import 'package:material_ui/material_ui.dart';
import 'package:mobile/domain/use_cases/ledger/archive_ledger_entry_use_case.dart';
import 'package:mobile/domain/use_cases/ledger/get_ledger_entry_use_case.dart';
import 'package:mobile/domain/use_cases/ledger/update_ledger_entry_use_case.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/ledger/widgets/ledger_entry_form_fields.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_entity.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_category_entity.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_type_entity.dart';
import 'package:mobile/presentation/shared/widgets/async_state_views.dart';

class LedgerDetailPage extends StatefulWidget {
  const LedgerDetailPage({super.key, required this.entryId});

  final String entryId;

  @override
  State<LedgerDetailPage> createState() => _LedgerDetailPageState();
}

class _LedgerDetailPageState extends State<LedgerDetailPage> {
  LedgerEntryEntity? _entry;
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;
  String? _error;

  final _occurredAt = TextEditingController();
  final _amount = TextEditingController();
  final _unit = TextEditingController();
  final _note = TextEditingController();
  LedgerEntryTypeEntity _entryType = LedgerEntryTypeEntity.expense;
  LedgerEntryCategoryEntity _category = LedgerEntryCategoryEntity.other;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _occurredAt.dispose();
    _amount.dispose();
    _unit.dispose();
    _note.dispose();
    super.dispose();
  }

  void _hydrate(LedgerEntryEntity entry) {
    _occurredAt.text = entry.occurredAt;
    _amount.text = entry.amount;
    _unit.text = entry.unit ?? '';
    _note.text = entry.note ?? '';
    _entryType = entry.entryType;
    _category = entry.category;
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await getIt<GetLedgerEntryUseCase>()(widget.entryId);
    if (!mounted) return;
    result.when(
      success: (entry) {
        _hydrate(entry);
        setState(() {
          _entry = entry;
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
    final result = await getIt<UpdateLedgerEntryUseCase>()(
      widget.entryId,
      buildLedgerEntryWriteParams(
        occurredAt: _occurredAt,
        amount: _amount,
        unit: _unit,
        note: _note,
        entryType: _entryType,
        category: _category,
      ),
    );
    if (!mounted) return;
    await result.when(
      success: (_) async {
        setState(() => _editing = false);
        await _load();
      },
      failure: (failure) async {
        setState(() => _error = failure.message);
      },
    );
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _archive() async {
    final l10n = AppLocalizations.of(context)!;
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
    if (ok != true) return;
    final result = await getIt<ArchiveLedgerEntryUseCase>()(widget.entryId);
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
                onPressed: _archive,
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
            onEntryTypeChanged: (v) => setState(() => _entryType = v),
            onCategoryChanged: (v) => setState(() => _category = v),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _saving ? null : _save,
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

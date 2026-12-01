import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_category_entity.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_type_entity.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/infrastructure/router/app_routes.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/presentation/ledger/create/bloc/ledger_create_bloc.dart';
import 'package:mobile/presentation/ledger/widgets/ledger_entry_form_fields.dart';

String _todayDate() {
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  final day = now.day.toString().padLeft(2, '0');
  return '${now.year}-$month-$day';
}

class LedgerCreatePage extends StatelessWidget {
  const LedgerCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LedgerCreateBloc>(),
      child: const _LedgerCreateView(),
    );
  }
}

class _LedgerCreateView extends StatefulWidget {
  const _LedgerCreateView();

  @override
  State<_LedgerCreateView> createState() => _LedgerCreateViewState();
}

class _LedgerCreateViewState extends State<_LedgerCreateView> {
  final _occurredAt = TextEditingController(text: _todayDate());
  final _amount = TextEditingController();
  final _unit = TextEditingController();
  final _note = TextEditingController();
  LedgerEntryTypeEntity _entryType = LedgerEntryTypeEntity.expense;
  LedgerEntryCategoryEntity _category = LedgerEntryCategoryEntity.other;

  @override
  void dispose() {
    _occurredAt.dispose();
    _amount.dispose();
    _unit.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<LedgerCreateBloc, LedgerCreateState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == LedgerCreateStatus.success &&
            state.entryId != null) {
          context.go(AppRoutes.ledgerEntry(state.entryId!));
        }
      },
      builder: (context, state) {
        final saving = state.status == LedgerCreateStatus.submitting;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.addLedgerEntry,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(l10n.ledgerCropGuidance),
            if (state.errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  state.errorMessage,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 12),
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
            const SizedBox(height: 16),
            FilledButton(
              onPressed: saving
                  ? null
                  : () => context.read<LedgerCreateBloc>().add(
                      LedgerCreateSubmitted(
                        buildLedgerEntryWriteParams(
                          occurredAt: _occurredAt,
                          amount: _amount,
                          unit: _unit,
                          note: _note,
                          entryType: _entryType,
                          category: _category,
                        ),
                      ),
                    ),
              child: Text(saving ? l10n.saving : l10n.createLedgerEntry),
            ),
          ],
        );
      },
    );
  }
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_entity.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_write_params_entity.dart';
import 'package:mobile/domain/use_cases/ledger/archive_ledger_entry_use_case.dart';
import 'package:mobile/domain/use_cases/ledger/get_ledger_entry_use_case.dart';
import 'package:mobile/domain/use_cases/ledger/update_ledger_entry_use_case.dart';

part 'ledger_detail_event.dart';

part 'ledger_detail_state.dart';

class LedgerDetailBloc extends Bloc<LedgerDetailEvent, LedgerDetailState> {
  LedgerDetailBloc({
    required this.getLedgerEntryUseCase,
    required this.updateLedgerEntryUseCase,
    required this.archiveLedgerEntryUseCase,
  }) : super(const LedgerDetailState()) {
    on<LedgerDetailStarted>(_onStarted);
    on<LedgerDetailSaveRequested>(_onSave);
    on<LedgerDetailArchiveRequested>(_onArchive);
  }

  final GetLedgerEntryUseCase getLedgerEntryUseCase;
  final UpdateLedgerEntryUseCase updateLedgerEntryUseCase;
  final ArchiveLedgerEntryUseCase archiveLedgerEntryUseCase;

  Future<void> _onStarted(
    LedgerDetailStarted event,
    Emitter<LedgerDetailState> emit,
  ) {
    return _reload(emit, event.entryId);
  }

  Future<void> _onSave(
    LedgerDetailSaveRequested event,
    Emitter<LedgerDetailState> emit,
  ) async {
    emit(state.copyWith(saving: true, clearError: true));
    final result = await updateLedgerEntryUseCase(event.entryId, event.params);
    var failed = false;
    result.when(
      success: (_) {},
      failure: (failure) {
        failed = true;
        emit(
          state.copyWith(
            saving: false,
            loading: false,
            errorMessage: failure.message,
          ),
        );
      },
    );
    if (failed) return;
    emit(
      state.copyWith(
        saving: false,
        signal: LedgerDetailSignal.exitEdit,
        signalId: state.signalId + 1,
      ),
    );
    await _reload(emit, event.entryId);
  }

  Future<void> _onArchive(
    LedgerDetailArchiveRequested event,
    Emitter<LedgerDetailState> emit,
  ) async {
    final result = await archiveLedgerEntryUseCase(event.entryId);
    var failed = false;
    result.when(
      success: (_) {},
      failure: (failure) {
        failed = true;
        emit(state.copyWith(loading: false, errorMessage: failure.message));
      },
    );
    if (failed) return;
    await _reload(emit, event.entryId);
  }

  Future<void> _reload(Emitter<LedgerDetailState> emit, String entryId) async {
    emit(state.copyWith(loading: true, clearError: true));
    final result = await getLedgerEntryUseCase(entryId);
    result.when(
      success: (entry) => emit(
        state.copyWith(
          loading: false,
          clearError: true,
          entry: entry,
          signal: LedgerDetailSignal.hydrate,
          signalId: state.signalId + 1,
        ),
      ),
      failure: (failure) =>
          emit(state.copyWith(loading: false, errorMessage: failure.message)),
    );
  }
}

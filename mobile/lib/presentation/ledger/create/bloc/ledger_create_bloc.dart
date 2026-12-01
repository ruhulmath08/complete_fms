import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_write_params_entity.dart';
import 'package:mobile/domain/use_cases/ledger/create_ledger_entry_use_case.dart';

part 'ledger_create_event.dart';

part 'ledger_create_state.dart';

class LedgerCreateBloc extends Bloc<LedgerCreateEvent, LedgerCreateState> {
  LedgerCreateBloc({required this.createLedgerEntryUseCase})
    : super(const LedgerCreateState()) {
    on<LedgerCreateSubmitted>(_onSubmitted);
  }

  final CreateLedgerEntryUseCase createLedgerEntryUseCase;

  Future<void> _onSubmitted(
    LedgerCreateSubmitted event,
    Emitter<LedgerCreateState> emit,
  ) async {
    emit(
      state.copyWith(status: LedgerCreateStatus.submitting, errorMessage: ''),
    );
    final result = await createLedgerEntryUseCase(event.params);
    result.when(
      success: (entry) => emit(
        state.copyWith(status: LedgerCreateStatus.success, entryId: entry.id),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: LedgerCreateStatus.failed,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}

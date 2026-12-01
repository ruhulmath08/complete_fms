import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/date_ranges.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_entity.dart';
import 'package:mobile/domain/entities/ledger/ledger_series_entity.dart';
import 'package:mobile/domain/entities/ledger/period_totals_entity.dart';
import 'package:mobile/domain/use_cases/ledger/get_ledger_series_use_case.dart';
import 'package:mobile/domain/use_cases/ledger/get_period_totals_use_case.dart';
import 'package:mobile/domain/use_cases/ledger/list_ledger_entries_use_case.dart';

part 'ledger_list_event.dart';

part 'ledger_list_state.dart';

class LedgerListBloc extends Bloc<LedgerListEvent, LedgerListState> {
  LedgerListBloc({
    required this.listLedgerEntriesUseCase,
    required this.getPeriodTotalsUseCase,
    required this.getLedgerSeriesUseCase,
  }) : super(const LedgerListState()) {
    on<LedgerListRequested>(_onRequested);
  }

  final ListLedgerEntriesUseCase listLedgerEntriesUseCase;
  final GetPeriodTotalsUseCase getPeriodTotalsUseCase;
  final GetLedgerSeriesUseCase getLedgerSeriesUseCase;

  Future<void> _onRequested(
    LedgerListRequested event,
    Emitter<LedgerListState> emit,
  ) async {
    emit(
      state.copyWith(
        loading: true,
        clearError: true,
        includeArchived: event.includeArchived,
        requestId: event.requestId,
      ),
    );
    final entries = await listLedgerEntriesUseCase(
      includeArchived: event.includeArchived,
      from: event.from,
      to: event.to,
    );
    List<LedgerEntryEntity>? items;
    var error = '';
    entries.when(
      success: (page) => items = page.items,
      failure: (failure) => error = failure.message,
    );
    if (items == null) {
      emit(
        state.copyWith(
          loading: false,
          errorMessage: error,
          requestId: event.requestId,
        ),
      );
      return;
    }
    final totalsResult = await getPeriodTotalsUseCase(
      from: event.from,
      to: event.to,
    );
    PeriodTotalsEntity? totals;
    totalsResult.when(
      success: (value) => totals = value,
      failure: (failure) => error = failure.message,
    );
    if (totals == null) {
      emit(
        state.copyWith(
          loading: false,
          errorMessage: error,
          requestId: event.requestId,
        ),
      );
      return;
    }
    final range = normalizeRange(event.from, event.to);
    final seriesResult = await getLedgerSeriesUseCase(
      from: range.from,
      to: range.to,
      grain: grainForRange(range.from, range.to).apiValue,
    );
    LedgerSeriesEntity? series;
    seriesResult.when(
      success: (value) => series = value,
      failure: (failure) => error = failure.message,
    );
    if (series == null) {
      emit(
        state.copyWith(
          loading: false,
          errorMessage: error,
          requestId: event.requestId,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        loading: false,
        clearError: true,
        items: items,
        totals: totals,
        series: series,
        requestId: event.requestId,
      ),
    );
  }
}

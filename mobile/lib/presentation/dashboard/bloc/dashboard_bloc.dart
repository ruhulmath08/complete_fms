import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/dashboard/dashboard_aggregates_entity.dart';
import 'package:mobile/domain/use_cases/dashboard/get_dashboard_aggregates_use_case.dart';

part 'dashboard_event.dart';

part 'dashboard_state.dart';

EventTransformer<E> _overlap<E>() {
  return (events, mapper) => events.asyncExpand(mapper);
}

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({required this.getDashboardAggregatesUseCase})
    : super(const DashboardState()) {
    on<DashboardRequested>(_onRequested, transformer: _overlap());
  }

  final GetDashboardAggregatesUseCase getDashboardAggregatesUseCase;
  int _latest = 0;

  Future<void> _onRequested(
    DashboardRequested event,
    Emitter<DashboardState> emit,
  ) async {
    final token = ++_latest;
    emit(
      state.copyWith(
        loading: true,
        clearError: true,
        requestId: event.requestId,
      ),
    );
    final result = await getDashboardAggregatesUseCase(
      from: event.from,
      to: event.to,
      grain: event.grain,
    );
    if (token != _latest) return;
    result.when(
      success: (data) => emit(
        state.copyWith(
          loading: false,
          clearError: true,
          data: data,
          requestId: event.requestId,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          loading: false,
          errorMessage: failure.message,
          requestId: event.requestId,
        ),
      ),
    );
  }
}

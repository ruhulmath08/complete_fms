import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/cow/cow_entity.dart';
import 'package:mobile/domain/use_cases/cow/list_cows_use_case.dart';

part 'cows_list_event.dart';

part 'cows_list_state.dart';

class CowsListBloc extends Bloc<CowsListEvent, CowsListState> {
  CowsListBloc({required this.listCowsUseCase}) : super(const CowsListState()) {
    on<CowsListRequested>(_onRequested);
  }

  final ListCowsUseCase listCowsUseCase;

  Future<void> _onRequested(
    CowsListRequested event,
    Emitter<CowsListState> emit,
  ) async {
    emit(
      state.copyWith(
        loading: true,
        clearError: true,
        includeArchived: event.includeArchived,
        requestId: event.requestId,
      ),
    );
    final result = await listCowsUseCase(
      includeArchived: event.includeArchived,
    );
    result.when(
      success: (page) => emit(
        state.copyWith(
          loading: false,
          cows: page.items,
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

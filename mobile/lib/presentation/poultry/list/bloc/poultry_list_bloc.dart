import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/poultry/poultry_group_entity.dart';
import 'package:mobile/domain/use_cases/poultry/list_poultry_groups_use_case.dart';

part 'poultry_list_event.dart';

part 'poultry_list_state.dart';

class PoultryListBloc extends Bloc<PoultryListEvent, PoultryListState> {
  PoultryListBloc({required this.listPoultryGroupsUseCase})
    : super(const PoultryListState()) {
    on<PoultryListRequested>(_onRequested);
  }

  final ListPoultryGroupsUseCase listPoultryGroupsUseCase;

  Future<void> _onRequested(
    PoultryListRequested event,
    Emitter<PoultryListState> emit,
  ) async {
    emit(
      state.copyWith(
        loading: true,
        clearError: true,
        includeArchived: event.includeArchived,
        requestId: event.requestId,
      ),
    );
    final result = await listPoultryGroupsUseCase(
      includeArchived: event.includeArchived,
    );
    result.when(
      success: (page) => emit(
        state.copyWith(
          loading: false,
          groups: page.items,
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

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/poultry/poultry_group_write_params_entity.dart';
import 'package:mobile/domain/use_cases/poultry/create_poultry_group_use_case.dart';

part 'poultry_create_event.dart';

part 'poultry_create_state.dart';

class PoultryCreateBloc extends Bloc<PoultryCreateEvent, PoultryCreateState> {
  PoultryCreateBloc({required this.createPoultryGroupUseCase})
    : super(const PoultryCreateState()) {
    on<PoultryCreateSubmitted>(_onSubmitted);
  }

  final CreatePoultryGroupUseCase createPoultryGroupUseCase;

  Future<void> _onSubmitted(
    PoultryCreateSubmitted event,
    Emitter<PoultryCreateState> emit,
  ) async {
    emit(
      state.copyWith(status: PoultryCreateStatus.submitting, errorMessage: ''),
    );
    final created = await createPoultryGroupUseCase(event.params);
    created.when(
      success: (group) => emit(
        state.copyWith(status: PoultryCreateStatus.success, groupId: group.id),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: PoultryCreateStatus.failed,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}

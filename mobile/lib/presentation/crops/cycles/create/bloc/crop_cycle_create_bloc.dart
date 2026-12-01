import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/crop/crop_cycle_write_params_entity.dart';
import 'package:mobile/domain/entities/crop/crop_name_entity.dart';
import 'package:mobile/domain/use_cases/crop/create_crop_cycle_use_case.dart';
import 'package:mobile/domain/use_cases/crop/list_crop_names_use_case.dart';

part 'crop_cycle_create_event.dart';

part 'crop_cycle_create_state.dart';

class CropCycleCreateBloc
    extends Bloc<CropCycleCreateEvent, CropCycleCreateState> {
  CropCycleCreateBloc({
    required this.listCropNamesUseCase,
    required this.createCropCycleUseCase,
  }) : super(const CropCycleCreateState()) {
    on<CropCycleNamesRequested>(_onNames);
    on<CropCycleCreateSubmitted>(_onSubmitted);
  }

  final ListCropNamesUseCase listCropNamesUseCase;
  final CreateCropCycleUseCase createCropCycleUseCase;

  Future<void> _onNames(
    CropCycleNamesRequested event,
    Emitter<CropCycleCreateState> emit,
  ) async {
    emit(state.copyWith(loadingNames: true, clearError: true));
    final result = await listCropNamesUseCase(includeArchived: false);
    result.when(
      success: (page) => emit(
        state.copyWith(
          loadingNames: false,
          names: page.items,
          clearError: true,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(loadingNames: false, errorMessage: failure.message),
      ),
    );
  }

  Future<void> _onSubmitted(
    CropCycleCreateSubmitted event,
    Emitter<CropCycleCreateState> emit,
  ) async {
    emit(
      state.copyWith(
        status: CropCycleCreateStatus.submitting,
        errorMessage: '',
      ),
    );
    final result = await createCropCycleUseCase(event.params);
    result.when(
      success: (cycle) => emit(
        state.copyWith(
          status: CropCycleCreateStatus.success,
          cycleId: cycle.id,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: CropCycleCreateStatus.failed,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}

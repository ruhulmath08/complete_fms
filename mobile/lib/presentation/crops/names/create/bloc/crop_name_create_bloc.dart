import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/crop/crop_name_write_params_entity.dart';
import 'package:mobile/domain/use_cases/crop/create_crop_name_use_case.dart';

part 'crop_name_create_event.dart';

part 'crop_name_create_state.dart';

class CropNameCreateBloc
    extends Bloc<CropNameCreateEvent, CropNameCreateState> {
  CropNameCreateBloc({required this.createCropNameUseCase})
    : super(const CropNameCreateState()) {
    on<CropNameCreateSubmitted>(_onSubmitted);
  }

  final CreateCropNameUseCase createCropNameUseCase;

  Future<void> _onSubmitted(
    CropNameCreateSubmitted event,
    Emitter<CropNameCreateState> emit,
  ) async {
    emit(
      state.copyWith(status: CropNameCreateStatus.submitting, errorMessage: ''),
    );
    final result = await createCropNameUseCase(event.params);
    result.when(
      success: (cropName) => emit(
        state.copyWith(
          status: CropNameCreateStatus.success,
          cropNameId: cropName.id,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: CropNameCreateStatus.failed,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}

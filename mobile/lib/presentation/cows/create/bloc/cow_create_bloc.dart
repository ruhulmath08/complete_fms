import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/cow/cow_write_params_entity.dart';
import 'package:mobile/domain/use_cases/cow/create_cow_use_case.dart';
import 'package:mobile/domain/use_cases/cow/upload_cow_image_use_case.dart';

part 'cow_create_event.dart';

part 'cow_create_state.dart';

class CowCreateBloc extends Bloc<CowCreateEvent, CowCreateState> {
  CowCreateBloc({
    required this.createCowUseCase,
    required this.uploadCowImageUseCase,
  }) : super(const CowCreateState()) {
    on<CowCreateSubmitted>(_onSubmitted);
  }

  final CreateCowUseCase createCowUseCase;
  final UploadCowImageUseCase uploadCowImageUseCase;

  Future<void> _onSubmitted(
    CowCreateSubmitted event,
    Emitter<CowCreateState> emit,
  ) async {
    emit(state.copyWith(status: CowCreateStatus.submitting, errorMessage: ''));
    final created = await createCowUseCase(event.params);
    String? destinationId;
    var error = '';
    await created.when(
      success: (cow) async {
        final imagePath = event.imagePath;
        if (imagePath == null) {
          destinationId = cow.id;
          return;
        }
        final uploaded = await uploadCowImageUseCase(cow.id, imagePath);
        uploaded.when(
          success: (withImage) => destinationId = withImage.id,
          failure: (failure) => error = failure.message,
        );
      },
      failure: (failure) async {
        error = failure.message;
      },
    );
    if (destinationId != null) {
      emit(
        state.copyWith(status: CowCreateStatus.success, cowId: destinationId),
      );
      return;
    }
    emit(state.copyWith(status: CowCreateStatus.failed, errorMessage: error));
  }
}

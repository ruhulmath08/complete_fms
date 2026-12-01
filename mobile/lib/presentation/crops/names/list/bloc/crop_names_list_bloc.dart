import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/crop/crop_name_entity.dart';
import 'package:mobile/domain/use_cases/crop/list_crop_names_use_case.dart';

part 'crop_names_list_event.dart';

part 'crop_names_list_state.dart';

class CropNamesListBloc extends Bloc<CropNamesListEvent, CropNamesListState> {
  CropNamesListBloc({required this.listCropNamesUseCase})
    : super(const CropNamesListState()) {
    on<CropNamesListRequested>(_onRequested);
  }

  final ListCropNamesUseCase listCropNamesUseCase;

  Future<void> _onRequested(
    CropNamesListRequested event,
    Emitter<CropNamesListState> emit,
  ) async {
    emit(
      state.copyWith(
        loading: true,
        clearError: true,
        includeArchived: event.includeArchived,
        requestId: event.requestId,
      ),
    );
    final result = await listCropNamesUseCase(
      includeArchived: event.includeArchived,
    );
    result.when(
      success: (page) => emit(
        state.copyWith(
          loading: false,
          names: page.items,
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

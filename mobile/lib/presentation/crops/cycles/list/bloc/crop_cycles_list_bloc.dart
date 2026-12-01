import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/crop/crop_cycle_entity.dart';
import 'package:mobile/domain/use_cases/crop/list_crop_cycles_use_case.dart';
import 'package:mobile/domain/use_cases/crop/list_crop_names_use_case.dart';

part 'crop_cycles_list_event.dart';

part 'crop_cycles_list_state.dart';

class CropCyclesListBloc
    extends Bloc<CropCyclesListEvent, CropCyclesListState> {
  CropCyclesListBloc({
    required this.listCropNamesUseCase,
    required this.listCropCyclesUseCase,
  }) : super(const CropCyclesListState()) {
    on<CropCyclesListRequested>(_onRequested);
  }

  final ListCropNamesUseCase listCropNamesUseCase;
  final ListCropCyclesUseCase listCropCyclesUseCase;

  Future<void> _onRequested(
    CropCyclesListRequested event,
    Emitter<CropCyclesListState> emit,
  ) async {
    emit(
      state.copyWith(
        loading: true,
        clearError: true,
        includeArchived: event.includeArchived,
        requestId: event.requestId,
      ),
    );
    final names = await listCropNamesUseCase(includeArchived: true);
    var failed = false;
    var error = '';
    Map<String, String>? nameById;
    names.when(
      success: (page) {
        nameById = {for (final name in page.items) name.id: name.name};
      },
      failure: (failure) {
        failed = true;
        error = failure.message;
      },
    );
    if (failed || nameById == null) {
      emit(
        state.copyWith(
          loading: false,
          errorMessage: error,
          requestId: event.requestId,
        ),
      );
      return;
    }
    final cycles = await listCropCyclesUseCase(
      includeArchived: event.includeArchived,
    );
    cycles.when(
      success: (page) => emit(
        state.copyWith(
          loading: false,
          cycles: page.items,
          nameById: nameById,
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

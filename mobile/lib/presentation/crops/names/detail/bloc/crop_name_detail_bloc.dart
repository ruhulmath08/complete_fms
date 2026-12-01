import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/crop/crop_name_entity.dart';
import 'package:mobile/domain/entities/crop/crop_name_write_params_entity.dart';
import 'package:mobile/domain/use_cases/crop/archive_crop_name_use_case.dart';
import 'package:mobile/domain/use_cases/crop/get_crop_name_use_case.dart';
import 'package:mobile/domain/use_cases/crop/update_crop_name_use_case.dart';

part 'crop_name_detail_event.dart';

part 'crop_name_detail_state.dart';

class CropNameDetailBloc
    extends Bloc<CropNameDetailEvent, CropNameDetailState> {
  CropNameDetailBloc({
    required this.getCropNameUseCase,
    required this.updateCropNameUseCase,
    required this.archiveCropNameUseCase,
  }) : super(const CropNameDetailState()) {
    on<CropNameDetailStarted>(_onStarted);
    on<CropNameDetailSaveRequested>(_onSave);
    on<CropNameDetailArchiveRequested>(_onArchive);
  }

  final GetCropNameUseCase getCropNameUseCase;
  final UpdateCropNameUseCase updateCropNameUseCase;
  final ArchiveCropNameUseCase archiveCropNameUseCase;

  Future<void> _onStarted(
    CropNameDetailStarted event,
    Emitter<CropNameDetailState> emit,
  ) {
    return _reload(
      emit,
      event.cropNameId,
      signal: CropNameDetailSignal.hydrate,
    );
  }

  Future<void> _onSave(
    CropNameDetailSaveRequested event,
    Emitter<CropNameDetailState> emit,
  ) async {
    emit(state.copyWith(saving: true, clearError: true));
    final result = await updateCropNameUseCase(event.cropNameId, event.params);
    CropNameEntity? cropName;
    var error = '';
    result.when(
      success: (value) => cropName = value,
      failure: (failure) => error = failure.message,
    );
    if (cropName == null) {
      emit(state.copyWith(saving: false, errorMessage: error));
      return;
    }
    emit(
      state.copyWith(
        saving: false,
        cropName: cropName,
        clearError: true,
        signal: CropNameDetailSignal.exitEdit,
        signalId: state.signalId + 1,
      ),
    );
  }

  Future<void> _onArchive(
    CropNameDetailArchiveRequested event,
    Emitter<CropNameDetailState> emit,
  ) async {
    final result = await archiveCropNameUseCase(event.cropNameId);
    var failed = false;
    result.when(
      success: (_) {},
      failure: (failure) {
        failed = true;
        emit(state.copyWith(errorMessage: failure.message));
      },
    );
    if (failed) return;
    await _reload(emit, event.cropNameId, signal: CropNameDetailSignal.hydrate);
  }

  Future<void> _reload(
    Emitter<CropNameDetailState> emit,
    String cropNameId, {
    required CropNameDetailSignal signal,
  }) async {
    emit(state.copyWith(loading: true, clearError: true));
    final result = await getCropNameUseCase(cropNameId);
    result.when(
      success: (cropName) => emit(
        state.copyWith(
          loading: false,
          clearError: true,
          cropName: cropName,
          signal: signal,
          signalId: state.signalId + 1,
        ),
      ),
      failure: (failure) =>
          emit(state.copyWith(loading: false, errorMessage: failure.message)),
    );
  }
}

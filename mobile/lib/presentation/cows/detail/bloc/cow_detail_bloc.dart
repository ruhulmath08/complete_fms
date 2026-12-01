import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/cow/cow_entity.dart';
import 'package:mobile/domain/entities/cow/cow_feeding_entity.dart';
import 'package:mobile/domain/entities/cow/cow_write_params_entity.dart';
import 'package:mobile/domain/entities/cow/milk_production_entity.dart';
import 'package:mobile/domain/use_cases/cow/add_cow_feeding_use_case.dart';
import 'package:mobile/domain/use_cases/cow/add_milk_production_use_case.dart';
import 'package:mobile/domain/use_cases/cow/archive_cow_use_case.dart';
import 'package:mobile/domain/use_cases/cow/delete_cow_feeding_use_case.dart';
import 'package:mobile/domain/use_cases/cow/delete_milk_production_use_case.dart';
import 'package:mobile/domain/use_cases/cow/get_cow_image_bytes_use_case.dart';
import 'package:mobile/domain/use_cases/cow/get_cow_use_case.dart';
import 'package:mobile/domain/use_cases/cow/list_cow_feedings_use_case.dart';
import 'package:mobile/domain/use_cases/cow/list_milk_productions_use_case.dart';
import 'package:mobile/domain/use_cases/cow/update_cow_feeding_use_case.dart';
import 'package:mobile/domain/use_cases/cow/update_cow_use_case.dart';
import 'package:mobile/domain/use_cases/cow/update_milk_production_use_case.dart';
import 'package:mobile/domain/use_cases/cow/upload_cow_image_use_case.dart';

part 'cow_detail_event.dart';

part 'cow_detail_state.dart';

const _pageSize = 10;

class CowDetailBloc extends Bloc<CowDetailEvent, CowDetailState> {
  CowDetailBloc({
    required this.getCowUseCase,
    required this.updateCowUseCase,
    required this.uploadCowImageUseCase,
    required this.archiveCowUseCase,
    required this.listMilkProductionsUseCase,
    required this.addMilkProductionUseCase,
    required this.updateMilkProductionUseCase,
    required this.deleteMilkProductionUseCase,
    required this.listCowFeedingsUseCase,
    required this.addCowFeedingUseCase,
    required this.updateCowFeedingUseCase,
    required this.deleteCowFeedingUseCase,
    required this.getCowImageBytesUseCase,
  }) : super(const CowDetailState()) {
    on<CowDetailStarted>(_onStarted);
    on<CowDetailSaveRequested>(_onSave);
    on<CowDetailArchiveRequested>(_onArchive);
    on<CowMilkPageRequested>(_onMilkPage);
    on<CowMilkSaveRequested>(_onMilkSave);
    on<CowMilkDeleteRequested>(_onMilkDelete);
    on<CowFeedingPageRequested>(_onFeedingPage);
    on<CowFeedingSaveRequested>(_onFeedingSave);
    on<CowFeedingDeleteRequested>(_onFeedingDelete);
  }

  final GetCowUseCase getCowUseCase;
  final UpdateCowUseCase updateCowUseCase;
  final UploadCowImageUseCase uploadCowImageUseCase;
  final ArchiveCowUseCase archiveCowUseCase;
  final ListMilkProductionsUseCase listMilkProductionsUseCase;
  final AddMilkProductionUseCase addMilkProductionUseCase;
  final UpdateMilkProductionUseCase updateMilkProductionUseCase;
  final DeleteMilkProductionUseCase deleteMilkProductionUseCase;
  final ListCowFeedingsUseCase listCowFeedingsUseCase;
  final AddCowFeedingUseCase addCowFeedingUseCase;
  final UpdateCowFeedingUseCase updateCowFeedingUseCase;
  final DeleteCowFeedingUseCase deleteCowFeedingUseCase;
  final GetCowImageBytesUseCase getCowImageBytesUseCase;

  Future<void> _onStarted(
    CowDetailStarted event,
    Emitter<CowDetailState> emit,
  ) {
    return _reload(
      emit,
      cowId: event.cowId,
      milkOffset: event.milkOffset,
      feedingOffset: event.feedingOffset,
      signal: CowDetailSignal.hydrate,
    );
  }

  Future<void> _onSave(
    CowDetailSaveRequested event,
    Emitter<CowDetailState> emit,
  ) async {
    emit(state.copyWith(saving: true, clearError: true));
    final updated = await updateCowUseCase(event.cowId, event.params);
    CowEntity? cow;
    var error = '';
    updated.when(
      success: (value) => cow = value,
      failure: (failure) => error = failure.message,
    );
    final imagePath = event.imagePath;
    if (cow != null && imagePath != null) {
      final uploaded = await uploadCowImageUseCase(event.cowId, imagePath);
      cow = null;
      uploaded.when(
        success: (value) => cow = value,
        failure: (failure) => error = failure.message,
      );
    }
    if (cow == null) {
      emit(state.copyWith(saving: false, errorMessage: error));
      return;
    }
    emit(
      state.copyWith(
        saving: false,
        cow: cow,
        signal: CowDetailSignal.exitEdit,
        signalId: state.signalId + 1,
      ),
    );
    await _reload(
      emit,
      cowId: event.cowId,
      milkOffset: event.milkOffset,
      feedingOffset: event.feedingOffset,
      signal: CowDetailSignal.hydrate,
    );
  }

  Future<void> _onArchive(
    CowDetailArchiveRequested event,
    Emitter<CowDetailState> emit,
  ) async {
    final result = await archiveCowUseCase(event.cowId);
    var failed = false;
    result.when(
      success: (_) {},
      failure: (failure) {
        failed = true;
        emit(state.copyWith(errorMessage: failure.message));
      },
    );
    if (failed) return;
    await _reload(
      emit,
      cowId: event.cowId,
      milkOffset: event.milkOffset,
      feedingOffset: event.feedingOffset,
      signal: CowDetailSignal.hydrate,
    );
  }

  Future<void> _onMilkPage(
    CowMilkPageRequested event,
    Emitter<CowDetailState> emit,
  ) {
    final cow = state.cow;
    if (cow == null) return Future.value();
    return _loadMilk(emit, cow, event.offset);
  }

  Future<void> _onMilkSave(
    CowMilkSaveRequested event,
    Emitter<CowDetailState> emit,
  ) async {
    emit(state.copyWith(clearError: true));
    final milkId = event.milkId;
    final result = milkId == null
        ? await addMilkProductionUseCase(
            cowId: event.cowId,
            producedAt: event.producedAt,
            quantity: event.quantity,
            unit: event.unit,
            pricePerUnit: event.pricePerUnit,
            note: event.note,
          )
        : await updateMilkProductionUseCase(
            cowId: event.cowId,
            milkId: milkId,
            producedAt: event.producedAt,
            quantity: event.quantity,
            unit: event.unit,
            pricePerUnit: event.pricePerUnit,
            note: event.note,
          );
    var failed = false;
    result.when(
      success: (_) {},
      failure: (failure) {
        failed = true;
        emit(state.copyWith(errorMessage: failure.message));
      },
    );
    if (failed) return;
    emit(
      state.copyWith(
        signal: CowDetailSignal.resetMilk,
        signalId: state.signalId + 1,
      ),
    );
    final cow = state.cow;
    if (cow == null) return;
    await _loadMilk(emit, cow, 0);
  }

  Future<void> _onMilkDelete(
    CowMilkDeleteRequested event,
    Emitter<CowDetailState> emit,
  ) async {
    final result = await deleteMilkProductionUseCase(event.cowId, event.milkId);
    var failed = false;
    result.when(
      success: (_) {},
      failure: (failure) {
        failed = true;
        emit(state.copyWith(errorMessage: failure.message));
      },
    );
    if (failed) return;
    emit(
      state.copyWith(
        signal: CowDetailSignal.milkDeleted,
        signalId: state.signalId + 1,
        affectedRowId: event.milkId,
      ),
    );
    final cow = state.cow;
    if (cow == null) return;
    await _loadMilk(emit, cow, event.offset);
  }

  Future<void> _onFeedingPage(
    CowFeedingPageRequested event,
    Emitter<CowDetailState> emit,
  ) {
    return _loadFeedings(emit, event.cowId, event.offset);
  }

  Future<void> _onFeedingSave(
    CowFeedingSaveRequested event,
    Emitter<CowDetailState> emit,
  ) async {
    emit(state.copyWith(clearError: true));
    final feedingId = event.feedingId;
    final result = feedingId == null
        ? await addCowFeedingUseCase(
            cowId: event.cowId,
            fedAt: event.fedAt,
            feedName: event.feedName,
            quantity: event.quantity,
            unit: event.unit,
            unitCost: event.unitCost,
            note: event.note,
          )
        : await updateCowFeedingUseCase(
            cowId: event.cowId,
            feedingId: feedingId,
            fedAt: event.fedAt,
            feedName: event.feedName,
            quantity: event.quantity,
            unit: event.unit,
            unitCost: event.unitCost,
            note: event.note,
          );
    var failed = false;
    result.when(
      success: (_) {},
      failure: (failure) {
        failed = true;
        emit(state.copyWith(errorMessage: failure.message));
      },
    );
    if (failed) return;
    emit(
      state.copyWith(
        signal: CowDetailSignal.resetFeeding,
        signalId: state.signalId + 1,
      ),
    );
    await _loadFeedings(emit, event.cowId, 0);
  }

  Future<void> _onFeedingDelete(
    CowFeedingDeleteRequested event,
    Emitter<CowDetailState> emit,
  ) async {
    final result = await deleteCowFeedingUseCase(event.cowId, event.feedingId);
    var failed = false;
    result.when(
      success: (_) {},
      failure: (failure) {
        failed = true;
        emit(state.copyWith(errorMessage: failure.message));
      },
    );
    if (failed) return;
    emit(
      state.copyWith(
        signal: CowDetailSignal.feedingDeleted,
        signalId: state.signalId + 1,
        affectedRowId: event.feedingId,
      ),
    );
    await _loadFeedings(emit, event.cowId, event.offset);
  }

  Future<void> _reload(
    Emitter<CowDetailState> emit, {
    required String cowId,
    required int milkOffset,
    required int feedingOffset,
    required CowDetailSignal signal,
  }) async {
    emit(state.copyWith(loading: true, clearError: true));
    final cowResult = await getCowUseCase(cowId);
    CowEntity? cow;
    var error = '';
    cowResult.when(
      success: (value) => cow = value,
      failure: (failure) => error = failure.message,
    );
    if (cow == null) {
      emit(state.copyWith(loading: false, errorMessage: error));
      return;
    }
    final loaded = cow!;
    emit(
      state.copyWith(
        cow: loaded,
        loading: false,
        clearError: true,
        clearImage: true,
        imageLoading: false,
        imageFailed: false,
        signal: signal,
        signalId: state.signalId + 1,
      ),
    );
    await _loadMilk(emit, loaded, milkOffset);
    await _loadFeedings(emit, cowId, feedingOffset);
    await _loadImage(emit, loaded);
  }

  Future<void> _loadMilk(
    Emitter<CowDetailState> emit,
    CowEntity cow,
    int offset,
  ) async {
    if (!cow.milkEligible) return;
    final result = await listMilkProductionsUseCase(
      cow.id,
      limit: _pageSize,
      offset: offset,
    );
    result.when(
      success: (page) =>
          emit(state.copyWith(milk: page.items, milkTotal: page.total)),
      failure: (failure) => emit(state.copyWith(errorMessage: failure.message)),
    );
  }

  Future<void> _loadFeedings(
    Emitter<CowDetailState> emit,
    String cowId,
    int offset,
  ) async {
    final result = await listCowFeedingsUseCase(
      cowId,
      limit: _pageSize,
      offset: offset,
    );
    result.when(
      success: (page) =>
          emit(state.copyWith(feedings: page.items, feedingTotal: page.total)),
      failure: (failure) => emit(state.copyWith(errorMessage: failure.message)),
    );
  }

  Future<void> _loadImage(Emitter<CowDetailState> emit, CowEntity cow) async {
    final url = cow.imageUrl;
    if (url == null || url.isEmpty) {
      emit(
        state.copyWith(
          clearImage: true,
          imageLoading: false,
          imageFailed: false,
        ),
      );
      return;
    }
    emit(
      state.copyWith(imageLoading: true, imageFailed: false, clearImage: true),
    );
    try {
      final result = await getCowImageBytesUseCase(cow.id);
      result.when(
        success: (bytes) => emit(
          state.copyWith(
            imageBytes: Uint8List.fromList(bytes),
            imageLoading: false,
            imageFailed: false,
          ),
        ),
        failure: (_) => emit(
          state.copyWith(
            clearImage: true,
            imageLoading: false,
            imageFailed: true,
          ),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          clearImage: true,
          imageLoading: false,
          imageFailed: true,
        ),
      );
    }
  }
}

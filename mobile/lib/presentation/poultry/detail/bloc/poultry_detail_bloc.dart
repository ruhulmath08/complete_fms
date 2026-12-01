import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/result.dart';
import 'package:mobile/domain/entities/poultry/egg_production_entity.dart';
import 'package:mobile/domain/entities/poultry/poultry_feeding_entity.dart';
import 'package:mobile/domain/entities/poultry/poultry_group_entity.dart';
import 'package:mobile/domain/entities/poultry/poultry_group_write_params_entity.dart';
import 'package:mobile/domain/use_cases/poultry/add_egg_production_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/add_poultry_feeding_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/archive_poultry_group_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/delete_egg_production_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/delete_poultry_feeding_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/get_poultry_group_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/list_egg_productions_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/list_poultry_feedings_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/update_egg_production_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/update_poultry_feeding_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/update_poultry_group_use_case.dart';

part 'poultry_detail_event.dart';

part 'poultry_detail_state.dart';

class PoultryDetailBloc extends Bloc<PoultryDetailEvent, PoultryDetailState> {
  PoultryDetailBloc({
    required this.getPoultryGroupUseCase,
    required this.updatePoultryGroupUseCase,
    required this.archivePoultryGroupUseCase,
    required this.listEggProductionsUseCase,
    required this.addEggProductionUseCase,
    required this.updateEggProductionUseCase,
    required this.deleteEggProductionUseCase,
    required this.listPoultryFeedingsUseCase,
    required this.addPoultryFeedingUseCase,
    required this.updatePoultryFeedingUseCase,
    required this.deletePoultryFeedingUseCase,
  }) : super(const PoultryDetailState()) {
    on<PoultryDetailStarted>(_onStarted);
    on<PoultryDetailSaveRequested>(_onSave);
    on<PoultryDetailArchiveRequested>(_onArchive);
    on<PoultryEggSaveRequested>(_onEggSave);
    on<PoultryEggDeleteRequested>(_onEggDelete);
    on<PoultryFeedingSaveRequested>(_onFeedingSave);
    on<PoultryFeedingDeleteRequested>(_onFeedingDelete);
  }

  final GetPoultryGroupUseCase getPoultryGroupUseCase;
  final UpdatePoultryGroupUseCase updatePoultryGroupUseCase;
  final ArchivePoultryGroupUseCase archivePoultryGroupUseCase;
  final ListEggProductionsUseCase listEggProductionsUseCase;
  final AddEggProductionUseCase addEggProductionUseCase;
  final UpdateEggProductionUseCase updateEggProductionUseCase;
  final DeleteEggProductionUseCase deleteEggProductionUseCase;
  final ListPoultryFeedingsUseCase listPoultryFeedingsUseCase;
  final AddPoultryFeedingUseCase addPoultryFeedingUseCase;
  final UpdatePoultryFeedingUseCase updatePoultryFeedingUseCase;
  final DeletePoultryFeedingUseCase deletePoultryFeedingUseCase;

  Future<void> _onStarted(
    PoultryDetailStarted event,
    Emitter<PoultryDetailState> emit,
  ) {
    return _reload(emit, event.groupId, signal: PoultryDetailSignal.hydrate);
  }

  Future<void> _onSave(
    PoultryDetailSaveRequested event,
    Emitter<PoultryDetailState> emit,
  ) async {
    emit(state.copyWith(saving: true, clearError: true));
    final result = await updatePoultryGroupUseCase(event.groupId, event.params);
    PoultryGroupEntity? group;
    var error = '';
    result.when(
      success: (value) => group = value,
      failure: (failure) => error = failure.message,
    );
    if (group == null) {
      emit(state.copyWith(saving: false, errorMessage: error));
      return;
    }
    emit(
      state.copyWith(
        saving: false,
        group: group,
        signal: PoultryDetailSignal.exitEdit,
        signalId: state.signalId + 1,
      ),
    );
    await _reload(emit, event.groupId, signal: PoultryDetailSignal.hydrate);
  }

  Future<void> _onArchive(
    PoultryDetailArchiveRequested event,
    Emitter<PoultryDetailState> emit,
  ) async {
    final result = await archivePoultryGroupUseCase(event.groupId);
    var failed = false;
    result.when(
      success: (_) {},
      failure: (failure) {
        failed = true;
        emit(state.copyWith(errorMessage: failure.message));
      },
    );
    if (failed) return;
    await _reload(emit, event.groupId, signal: PoultryDetailSignal.hydrate);
  }

  Future<void> _onEggSave(
    PoultryEggSaveRequested event,
    Emitter<PoultryDetailState> emit,
  ) async {
    emit(state.copyWith(clearError: true));
    final eggId = event.eggId;
    final result = eggId == null
        ? await addEggProductionUseCase(
            groupId: event.groupId,
            producedAt: event.producedAt,
            quantity: event.quantity,
            unit: event.unit,
            pricePerUnit: event.pricePerUnit,
            note: event.note,
          )
        : await updateEggProductionUseCase(
            groupId: event.groupId,
            eggId: eggId,
            producedAt: event.producedAt,
            quantity: event.quantity,
            unit: event.unit,
            pricePerUnit: event.pricePerUnit,
            note: event.note,
          );
    if (!_succeeded(emit, result)) return;
    emit(
      state.copyWith(
        signal: PoultryDetailSignal.resetEgg,
        signalId: state.signalId + 1,
      ),
    );
    await _reload(emit, event.groupId, signal: PoultryDetailSignal.hydrate);
  }

  Future<void> _onEggDelete(
    PoultryEggDeleteRequested event,
    Emitter<PoultryDetailState> emit,
  ) async {
    final result = await deleteEggProductionUseCase(event.groupId, event.eggId);
    if (!_succeeded(emit, result)) return;
    emit(
      state.copyWith(
        signal: PoultryDetailSignal.eggDeleted,
        signalId: state.signalId + 1,
        affectedRowId: event.eggId,
      ),
    );
    await _reload(emit, event.groupId, signal: PoultryDetailSignal.hydrate);
  }

  Future<void> _onFeedingSave(
    PoultryFeedingSaveRequested event,
    Emitter<PoultryDetailState> emit,
  ) async {
    emit(state.copyWith(clearError: true));
    final feedingId = event.feedingId;
    final result = feedingId == null
        ? await addPoultryFeedingUseCase(
            groupId: event.groupId,
            fedAt: event.fedAt,
            feedName: event.feedName,
            quantity: event.quantity,
            unit: event.unit,
            note: event.note,
          )
        : await updatePoultryFeedingUseCase(
            groupId: event.groupId,
            feedingId: feedingId,
            fedAt: event.fedAt,
            feedName: event.feedName,
            quantity: event.quantity,
            unit: event.unit,
            note: event.note,
          );
    if (!_succeeded(emit, result)) return;
    emit(
      state.copyWith(
        signal: PoultryDetailSignal.resetFeeding,
        signalId: state.signalId + 1,
      ),
    );
    await _reload(emit, event.groupId, signal: PoultryDetailSignal.hydrate);
  }

  Future<void> _onFeedingDelete(
    PoultryFeedingDeleteRequested event,
    Emitter<PoultryDetailState> emit,
  ) async {
    final result = await deletePoultryFeedingUseCase(
      event.groupId,
      event.feedingId,
    );
    if (!_succeeded(emit, result)) return;
    emit(
      state.copyWith(
        signal: PoultryDetailSignal.feedingDeleted,
        signalId: state.signalId + 1,
        affectedRowId: event.feedingId,
      ),
    );
    await _reload(emit, event.groupId, signal: PoultryDetailSignal.hydrate);
  }

  bool _succeeded<T>(Emitter<PoultryDetailState> emit, Result<T> result) {
    var ok = false;
    result.when(
      success: (_) => ok = true,
      failure: (failure) => emit(state.copyWith(errorMessage: failure.message)),
    );
    return ok;
  }

  Future<void> _reload(
    Emitter<PoultryDetailState> emit,
    String groupId, {
    required PoultryDetailSignal signal,
  }) async {
    emit(state.copyWith(loading: true, clearError: true));
    final groupResult = await getPoultryGroupUseCase(groupId);
    PoultryGroupEntity? group;
    var error = '';
    groupResult.when(
      success: (value) => group = value,
      failure: (failure) => error = failure.message,
    );
    if (group == null) {
      emit(state.copyWith(loading: false, errorMessage: error));
      return;
    }
    final loaded = group!;
    List<EggProductionEntity> eggs = const [];
    if (loaded.eggsEligible) {
      final eggResult = await listEggProductionsUseCase(groupId);
      var failed = false;
      eggResult.when(
        success: (page) => eggs = page.items,
        failure: (failure) {
          failed = true;
          error = failure.message;
        },
      );
      if (failed) {
        emit(state.copyWith(loading: false, errorMessage: error));
        return;
      }
    }
    final feedingResult = await listPoultryFeedingsUseCase(groupId);
    List<PoultryFeedingEntity>? feedings;
    feedingResult.when(
      success: (page) => feedings = page.items,
      failure: (failure) => error = failure.message,
    );
    if (feedings == null) {
      emit(state.copyWith(loading: false, errorMessage: error));
      return;
    }
    emit(
      state.copyWith(
        loading: false,
        clearError: true,
        group: loaded,
        eggs: eggs,
        feedings: feedings,
        signal: signal,
        signalId: state.signalId + 1,
      ),
    );
  }
}

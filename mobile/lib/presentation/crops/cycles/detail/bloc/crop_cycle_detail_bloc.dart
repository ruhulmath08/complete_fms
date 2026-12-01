import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/crop/crop_cycle_entity.dart';
import 'package:mobile/domain/entities/crop/crop_cycle_write_params_entity.dart';
import 'package:mobile/domain/entities/crop/crop_expense_entity.dart';
import 'package:mobile/domain/entities/crop/crop_name_entity.dart';
import 'package:mobile/domain/entities/crop/cycle_summary_entity.dart';
import 'package:mobile/domain/entities/crop/expense_category_entity.dart';
import 'package:mobile/domain/entities/crop/harvest_entity.dart';
import 'package:mobile/domain/result.dart';
import 'package:mobile/domain/use_cases/crop/add_crop_expense_use_case.dart';
import 'package:mobile/domain/use_cases/crop/add_harvest_use_case.dart';
import 'package:mobile/domain/use_cases/crop/archive_crop_cycle_use_case.dart';
import 'package:mobile/domain/use_cases/crop/delete_crop_expense_use_case.dart';
import 'package:mobile/domain/use_cases/crop/delete_harvest_use_case.dart';
import 'package:mobile/domain/use_cases/crop/get_crop_cycle_summary_use_case.dart';
import 'package:mobile/domain/use_cases/crop/get_crop_cycle_use_case.dart';
import 'package:mobile/domain/use_cases/crop/list_crop_expenses_use_case.dart';
import 'package:mobile/domain/use_cases/crop/list_crop_names_use_case.dart';
import 'package:mobile/domain/use_cases/crop/list_harvests_use_case.dart';
import 'package:mobile/domain/use_cases/crop/update_crop_cycle_use_case.dart';
import 'package:mobile/domain/use_cases/crop/update_crop_expense_use_case.dart';
import 'package:mobile/domain/use_cases/crop/update_harvest_use_case.dart';

part 'crop_cycle_detail_event.dart';

part 'crop_cycle_detail_state.dart';

class CropCycleDetailBloc
    extends Bloc<CropCycleDetailEvent, CropCycleDetailState> {
  CropCycleDetailBloc({
    required this.getCropCycleUseCase,
    required this.listCropNamesUseCase,
    required this.getCropCycleSummaryUseCase,
    required this.listCropExpensesUseCase,
    required this.listHarvestsUseCase,
    required this.updateCropCycleUseCase,
    required this.archiveCropCycleUseCase,
    required this.addCropExpenseUseCase,
    required this.updateCropExpenseUseCase,
    required this.deleteCropExpenseUseCase,
    required this.addHarvestUseCase,
    required this.updateHarvestUseCase,
    required this.deleteHarvestUseCase,
  }) : super(const CropCycleDetailState()) {
    on<CropCycleDetailStarted>(_onStarted);
    on<CropCycleDetailSaveRequested>(_onSave);
    on<CropCycleDetailArchiveRequested>(_onArchive);
    on<CropCycleExpenseSaveRequested>(_onSaveExpense);
    on<CropCycleExpenseDeleteRequested>(_onDeleteExpense);
    on<CropCycleHarvestSaveRequested>(_onSaveHarvest);
    on<CropCycleHarvestDeleteRequested>(_onDeleteHarvest);
  }

  final GetCropCycleUseCase getCropCycleUseCase;
  final ListCropNamesUseCase listCropNamesUseCase;
  final GetCropCycleSummaryUseCase getCropCycleSummaryUseCase;
  final ListCropExpensesUseCase listCropExpensesUseCase;
  final ListHarvestsUseCase listHarvestsUseCase;
  final UpdateCropCycleUseCase updateCropCycleUseCase;
  final ArchiveCropCycleUseCase archiveCropCycleUseCase;
  final AddCropExpenseUseCase addCropExpenseUseCase;
  final UpdateCropExpenseUseCase updateCropExpenseUseCase;
  final DeleteCropExpenseUseCase deleteCropExpenseUseCase;
  final AddHarvestUseCase addHarvestUseCase;
  final UpdateHarvestUseCase updateHarvestUseCase;
  final DeleteHarvestUseCase deleteHarvestUseCase;

  Future<void> _onStarted(
    CropCycleDetailStarted event,
    Emitter<CropCycleDetailState> emit,
  ) {
    return _reload(emit, event.cycleId);
  }

  Future<void> _onSave(
    CropCycleDetailSaveRequested event,
    Emitter<CropCycleDetailState> emit,
  ) async {
    if (event.params.cropNameId.isEmpty) return;
    emit(state.copyWith(saving: true, clearError: true));
    final result = await updateCropCycleUseCase(event.cycleId, event.params);
    if (_failed(result, emit)) return;
    emit(
      state.copyWith(
        saving: false,
        signal: CropCycleDetailSignal.exitEdit,
        signalId: state.signalId + 1,
      ),
    );
    await _reload(emit, event.cycleId);
  }

  Future<void> _onArchive(
    CropCycleDetailArchiveRequested event,
    Emitter<CropCycleDetailState> emit,
  ) async {
    final result = await archiveCropCycleUseCase(event.cycleId);
    if (_failed(result, emit)) return;
    await _reload(emit, event.cycleId);
  }

  Future<void> _onSaveExpense(
    CropCycleExpenseSaveRequested event,
    Emitter<CropCycleDetailState> emit,
  ) async {
    emit(state.copyWith(clearError: true));
    final result = event.expenseId == null
        ? await addCropExpenseUseCase(
            cycleId: event.cycleId,
            spentAt: event.spentAt,
            category: event.category,
            amount: event.amount,
            note: event.note,
          )
        : await updateCropExpenseUseCase(
            cycleId: event.cycleId,
            expenseId: event.expenseId!,
            spentAt: event.spentAt,
            category: event.category,
            amount: event.amount,
            note: event.note,
          );
    if (_failed(result, emit)) return;
    emit(
      state.copyWith(
        signal: CropCycleDetailSignal.resetExpense,
        signalId: state.signalId + 1,
      ),
    );
    await _reload(emit, event.cycleId);
  }

  Future<void> _onDeleteExpense(
    CropCycleExpenseDeleteRequested event,
    Emitter<CropCycleDetailState> emit,
  ) async {
    final result = await deleteCropExpenseUseCase(
      event.cycleId,
      event.expenseId,
    );
    if (_failed(result, emit)) return;
    emit(
      state.copyWith(
        signal: CropCycleDetailSignal.expenseDeleted,
        signalId: state.signalId + 1,
        affectedRowId: event.expenseId,
      ),
    );
    await _reload(emit, event.cycleId);
  }

  Future<void> _onSaveHarvest(
    CropCycleHarvestSaveRequested event,
    Emitter<CropCycleDetailState> emit,
  ) async {
    emit(state.copyWith(clearError: true));
    final result = event.harvestId == null
        ? await addHarvestUseCase(
            cycleId: event.cycleId,
            harvestedAt: event.harvestedAt,
            quantity: event.quantity,
            unit: event.unit,
            saleAmount: event.saleAmount,
            note: event.note,
          )
        : await updateHarvestUseCase(
            cycleId: event.cycleId,
            harvestId: event.harvestId!,
            harvestedAt: event.harvestedAt,
            quantity: event.quantity,
            unit: event.unit,
            saleAmount: event.saleAmount,
            note: event.note,
          );
    if (_failed(result, emit)) return;
    emit(
      state.copyWith(
        signal: CropCycleDetailSignal.resetHarvest,
        signalId: state.signalId + 1,
      ),
    );
    await _reload(emit, event.cycleId);
  }

  Future<void> _onDeleteHarvest(
    CropCycleHarvestDeleteRequested event,
    Emitter<CropCycleDetailState> emit,
  ) async {
    final result = await deleteHarvestUseCase(event.cycleId, event.harvestId);
    if (_failed(result, emit)) return;
    emit(
      state.copyWith(
        signal: CropCycleDetailSignal.harvestDeleted,
        signalId: state.signalId + 1,
        affectedRowId: event.harvestId,
      ),
    );
    await _reload(emit, event.cycleId);
  }

  bool _failed<T>(Result<T> result, Emitter<CropCycleDetailState> emit) {
    var failed = false;
    result.when(
      success: (_) {},
      failure: (failure) {
        failed = true;
        emit(
          state.copyWith(
            loading: false,
            saving: false,
            errorMessage: failure.message,
          ),
        );
      },
    );
    return failed;
  }

  Future<void> _reload(
    Emitter<CropCycleDetailState> emit,
    String cycleId,
  ) async {
    emit(state.copyWith(loading: true, clearError: true));
    final cycleResult = await getCropCycleUseCase(cycleId);
    CropCycleEntity? cycle;
    var error = '';
    cycleResult.when(
      success: (value) => cycle = value,
      failure: (failure) => error = failure.message,
    );
    if (cycle == null) {
      emit(state.copyWith(loading: false, errorMessage: error));
      return;
    }
    final namesResult = await listCropNamesUseCase(includeArchived: true);
    List<CropNameEntity>? names;
    namesResult.when(
      success: (page) => names = page.items,
      failure: (failure) => error = failure.message,
    );
    if (names == null) {
      emit(state.copyWith(loading: false, errorMessage: error));
      return;
    }
    final summaryResult = await getCropCycleSummaryUseCase(cycleId);
    CycleSummaryEntity? summary;
    summaryResult.when(
      success: (value) => summary = value,
      failure: (failure) => error = failure.message,
    );
    if (summary == null) {
      emit(state.copyWith(loading: false, errorMessage: error));
      return;
    }
    final expensesResult = await listCropExpensesUseCase(cycleId);
    List<CropExpenseEntity>? expenses;
    expensesResult.when(
      success: (page) => expenses = page.items,
      failure: (failure) => error = failure.message,
    );
    if (expenses == null) {
      emit(state.copyWith(loading: false, errorMessage: error));
      return;
    }
    final harvestsResult = await listHarvestsUseCase(cycleId);
    List<HarvestEntity>? harvests;
    harvestsResult.when(
      success: (page) => harvests = page.items,
      failure: (failure) => error = failure.message,
    );
    if (harvests == null) {
      emit(state.copyWith(loading: false, errorMessage: error));
      return;
    }
    final loadedCycle = cycle!;
    final loadedNames = names!;
    final active = loadedNames.where((name) => !name.isArchived).toList();
    final editNames = active.isNotEmpty
        ? active
        : loadedNames
              .where((name) => name.id == loadedCycle.cropNameId)
              .toList();
    String? cropLabel;
    for (final name in loadedNames) {
      if (name.id == loadedCycle.cropNameId) {
        cropLabel = name.name;
        break;
      }
    }
    emit(
      state.copyWith(
        loading: false,
        clearError: true,
        cycle: loadedCycle,
        summary: summary,
        expenses: expenses,
        harvests: harvests,
        cropNames: editNames,
        cropLabel: cropLabel,
        clearCropLabel: cropLabel == null,
        signal: CropCycleDetailSignal.hydrate,
        signalId: state.signalId + 1,
      ),
    );
  }
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/inventory/inventory_item_entity.dart';
import 'package:mobile/domain/entities/inventory/inventory_item_update_params_entity.dart';
import 'package:mobile/domain/entities/inventory/stock_change_type_entity.dart';
import 'package:mobile/domain/entities/inventory/stock_update_entity.dart';
import 'package:mobile/domain/result.dart';
import 'package:mobile/domain/use_cases/inventory/add_stock_update_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/archive_inventory_item_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/get_inventory_item_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/list_stock_updates_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/update_inventory_item_use_case.dart';

part 'inventory_detail_event.dart';

part 'inventory_detail_state.dart';

class InventoryDetailBloc
    extends Bloc<InventoryDetailEvent, InventoryDetailState> {
  InventoryDetailBloc({
    required this.getInventoryItemUseCase,
    required this.listStockUpdatesUseCase,
    required this.updateInventoryItemUseCase,
    required this.archiveInventoryItemUseCase,
    required this.addStockUpdateUseCase,
  }) : super(const InventoryDetailState()) {
    on<InventoryDetailStarted>(_onStarted);
    on<InventoryDetailSaveRequested>(_onSave);
    on<InventoryDetailArchiveRequested>(_onArchive);
    on<InventoryStockAddRequested>(_onAddStock);
  }

  final GetInventoryItemUseCase getInventoryItemUseCase;
  final ListStockUpdatesUseCase listStockUpdatesUseCase;
  final UpdateInventoryItemUseCase updateInventoryItemUseCase;
  final ArchiveInventoryItemUseCase archiveInventoryItemUseCase;
  final AddStockUpdateUseCase addStockUpdateUseCase;

  Future<void> _onStarted(
    InventoryDetailStarted event,
    Emitter<InventoryDetailState> emit,
  ) {
    return _reload(emit, event.itemId);
  }

  Future<void> _onSave(
    InventoryDetailSaveRequested event,
    Emitter<InventoryDetailState> emit,
  ) async {
    emit(state.copyWith(saving: true, clearError: true));
    final result = await updateInventoryItemUseCase(event.itemId, event.params);
    if (_failed(result, emit)) return;
    emit(
      state.copyWith(
        saving: false,
        signal: InventoryDetailSignal.exitEdit,
        signalId: state.signalId + 1,
      ),
    );
    await _reload(emit, event.itemId);
  }

  Future<void> _onArchive(
    InventoryDetailArchiveRequested event,
    Emitter<InventoryDetailState> emit,
  ) async {
    final result = await archiveInventoryItemUseCase(event.itemId);
    if (_failed(result, emit)) return;
    await _reload(emit, event.itemId);
  }

  Future<void> _onAddStock(
    InventoryStockAddRequested event,
    Emitter<InventoryDetailState> emit,
  ) async {
    emit(state.copyWith(clearError: true));
    final result = await addStockUpdateUseCase(
      itemId: event.itemId,
      occurredAt: event.occurredAt,
      changeType: event.changeType,
      quantityChange: event.quantityChange,
      reason: event.reason,
    );
    if (_failed(result, emit)) return;
    emit(
      state.copyWith(
        signal: InventoryDetailSignal.resetStock,
        signalId: state.signalId + 1,
      ),
    );
    await _reload(emit, event.itemId);
  }

  bool _failed<T>(Result<T> result, Emitter<InventoryDetailState> emit) {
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
    Emitter<InventoryDetailState> emit,
    String itemId,
  ) async {
    emit(state.copyWith(loading: true, clearError: true));
    final itemResult = await getInventoryItemUseCase(itemId);
    InventoryItemEntity? item;
    var error = '';
    itemResult.when(
      success: (value) => item = value,
      failure: (failure) => error = failure.message,
    );
    if (item == null) {
      emit(state.copyWith(loading: false, errorMessage: error));
      return;
    }
    final updatesResult = await listStockUpdatesUseCase(itemId);
    List<StockUpdateEntity>? updates;
    updatesResult.when(
      success: (page) => updates = page.items,
      failure: (failure) => error = failure.message,
    );
    if (updates == null) {
      emit(state.copyWith(loading: false, errorMessage: error));
      return;
    }
    emit(
      state.copyWith(
        loading: false,
        clearError: true,
        item: item,
        updates: updates,
        signal: InventoryDetailSignal.hydrate,
        signalId: state.signalId + 1,
      ),
    );
  }
}

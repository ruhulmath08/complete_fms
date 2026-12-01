import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/inventory/inventory_item_entity.dart';
import 'package:mobile/domain/entities/inventory/stock_update_list_item_entity.dart';
import 'package:mobile/domain/use_cases/inventory/list_fertilizer_stock_updates_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/list_inventory_items_use_case.dart';

part 'inventory_list_event.dart';

part 'inventory_list_state.dart';

class InventoryListBloc extends Bloc<InventoryListEvent, InventoryListState> {
  InventoryListBloc({
    required this.listInventoryItemsUseCase,
    required this.listFertilizerStockUpdatesUseCase,
  }) : super(const InventoryListState()) {
    on<InventoryListRequested>(_onItems);
    on<FertilizerStockRequested>(_onFertilizer);
  }

  final ListInventoryItemsUseCase listInventoryItemsUseCase;
  final ListFertilizerStockUpdatesUseCase listFertilizerStockUpdatesUseCase;

  Future<void> _onItems(
    InventoryListRequested event,
    Emitter<InventoryListState> emit,
  ) async {
    emit(
      state.copyWith(
        loading: true,
        clearError: true,
        includeArchived: event.includeArchived,
        listRequestId: event.requestId,
      ),
    );
    final result = await listInventoryItemsUseCase(
      includeArchived: event.includeArchived,
    );
    result.when(
      success: (page) => emit(
        state.copyWith(
          loading: false,
          items: page.items,
          listRequestId: event.requestId,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          loading: false,
          errorMessage: failure.message,
          listRequestId: event.requestId,
        ),
      ),
    );
  }

  Future<void> _onFertilizer(
    FertilizerStockRequested event,
    Emitter<InventoryListState> emit,
  ) async {
    emit(
      state.copyWith(
        fertilizerLoading: true,
        clearFertilizerError: true,
        fertilizerOffset: event.offset,
        fertilizerRequestId: event.requestId,
      ),
    );
    final result = await listFertilizerStockUpdatesUseCase(
      limit: event.pageSize,
      offset: event.offset,
    );
    result.when(
      success: (page) => emit(
        state.copyWith(
          fertilizerLoading: false,
          fertilizerRows: page.items,
          fertilizerTotal: page.total,
          fertilizerOffset: event.offset,
          fertilizerRequestId: event.requestId,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          fertilizerLoading: false,
          fertilizerError: failure.message,
          fertilizerRequestId: event.requestId,
        ),
      ),
    );
  }
}

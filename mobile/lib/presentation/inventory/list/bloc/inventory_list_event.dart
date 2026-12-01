part of 'inventory_list_bloc.dart';

sealed class InventoryListEvent {
  const InventoryListEvent();
}

final class InventoryListRequested extends InventoryListEvent {
  const InventoryListRequested({
    required this.includeArchived,
    required this.requestId,
  });

  final bool includeArchived;
  final int requestId;
}

final class FertilizerStockRequested extends InventoryListEvent {
  const FertilizerStockRequested({
    required this.offset,
    required this.pageSize,
    required this.requestId,
  });

  final int offset;
  final int pageSize;
  final int requestId;
}

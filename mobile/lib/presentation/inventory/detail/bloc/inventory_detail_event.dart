part of 'inventory_detail_bloc.dart';

sealed class InventoryDetailEvent {
  const InventoryDetailEvent();
}

final class InventoryDetailStarted extends InventoryDetailEvent {
  const InventoryDetailStarted(this.itemId);

  final String itemId;
}

final class InventoryDetailSaveRequested extends InventoryDetailEvent {
  const InventoryDetailSaveRequested({
    required this.itemId,
    required this.params,
  });

  final String itemId;
  final InventoryItemUpdateParamsEntity params;
}

final class InventoryDetailArchiveRequested extends InventoryDetailEvent {
  const InventoryDetailArchiveRequested(this.itemId);

  final String itemId;
}

final class InventoryStockAddRequested extends InventoryDetailEvent {
  const InventoryStockAddRequested({
    required this.itemId,
    required this.occurredAt,
    required this.changeType,
    required this.quantityChange,
    this.reason,
  });

  final String itemId;
  final String occurredAt;
  final StockChangeTypeEntity changeType;
  final String quantityChange;
  final String? reason;
}

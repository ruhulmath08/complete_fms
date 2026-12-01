part of 'inventory_create_bloc.dart';

sealed class InventoryCreateEvent {
  const InventoryCreateEvent();
}

final class InventoryCreateSubmitted extends InventoryCreateEvent {
  const InventoryCreateSubmitted(this.params);

  final InventoryItemCreateParamsEntity params;
}

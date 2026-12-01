part of 'inventory_create_bloc.dart';

enum InventoryCreateStatus { initial, submitting, failed, success }

class InventoryCreateState extends Equatable {
  const InventoryCreateState({
    this.status = InventoryCreateStatus.initial,
    this.errorMessage = '',
    this.itemId,
  });

  final InventoryCreateStatus status;
  final String errorMessage;
  final String? itemId;

  @override
  List<Object?> get props => [status, errorMessage, itemId];

  InventoryCreateState copyWith({
    InventoryCreateStatus? status,
    String? errorMessage,
    String? itemId,
  }) {
    return InventoryCreateState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      itemId: itemId ?? this.itemId,
    );
  }
}

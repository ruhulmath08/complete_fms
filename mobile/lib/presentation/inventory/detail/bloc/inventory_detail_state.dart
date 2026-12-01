part of 'inventory_detail_bloc.dart';

enum InventoryDetailSignal { none, hydrate, exitEdit, resetStock }

class InventoryDetailState extends Equatable {
  const InventoryDetailState({
    this.loading = true,
    this.saving = false,
    this.errorMessage = '',
    this.item,
    this.updates = const [],
    this.signal = InventoryDetailSignal.none,
    this.signalId = 0,
  });

  final bool loading;
  final bool saving;
  final String errorMessage;
  final InventoryItemEntity? item;
  final List<StockUpdateEntity> updates;
  final InventoryDetailSignal signal;
  final int signalId;

  @override
  List<Object?> get props => [
    loading,
    saving,
    errorMessage,
    item,
    updates,
    signal,
    signalId,
  ];

  InventoryDetailState copyWith({
    bool? loading,
    bool? saving,
    String? errorMessage,
    bool clearError = false,
    InventoryItemEntity? item,
    List<StockUpdateEntity>? updates,
    InventoryDetailSignal? signal,
    int? signalId,
  }) {
    return InventoryDetailState(
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      item: item ?? this.item,
      updates: updates ?? this.updates,
      signal: signal ?? this.signal,
      signalId: signalId ?? this.signalId,
    );
  }
}

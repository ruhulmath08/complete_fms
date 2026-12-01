part of 'inventory_list_bloc.dart';

class InventoryListState extends Equatable {
  const InventoryListState({
    this.loading = true,
    this.includeArchived = false,
    this.errorMessage = '',
    this.items = const [],
    this.listRequestId = 0,
    this.fertilizerLoading = true,
    this.fertilizerError = '',
    this.fertilizerRows = const [],
    this.fertilizerTotal = 0,
    this.fertilizerOffset = 0,
    this.fertilizerRequestId = 0,
  });

  final bool loading;
  final bool includeArchived;
  final String errorMessage;
  final List<InventoryItemEntity> items;
  final int listRequestId;
  final bool fertilizerLoading;
  final String fertilizerError;
  final List<StockUpdateListItemEntity> fertilizerRows;
  final int fertilizerTotal;
  final int fertilizerOffset;
  final int fertilizerRequestId;

  @override
  List<Object?> get props => [
    loading,
    includeArchived,
    errorMessage,
    items,
    listRequestId,
    fertilizerLoading,
    fertilizerError,
    fertilizerRows,
    fertilizerTotal,
    fertilizerOffset,
    fertilizerRequestId,
  ];

  InventoryListState copyWith({
    bool? loading,
    bool? includeArchived,
    String? errorMessage,
    bool clearError = false,
    List<InventoryItemEntity>? items,
    int? listRequestId,
    bool? fertilizerLoading,
    String? fertilizerError,
    bool clearFertilizerError = false,
    List<StockUpdateListItemEntity>? fertilizerRows,
    int? fertilizerTotal,
    int? fertilizerOffset,
    int? fertilizerRequestId,
  }) {
    return InventoryListState(
      loading: loading ?? this.loading,
      includeArchived: includeArchived ?? this.includeArchived,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      items: items ?? this.items,
      listRequestId: listRequestId ?? this.listRequestId,
      fertilizerLoading: fertilizerLoading ?? this.fertilizerLoading,
      fertilizerError: clearFertilizerError
          ? ''
          : (fertilizerError ?? this.fertilizerError),
      fertilizerRows: fertilizerRows ?? this.fertilizerRows,
      fertilizerTotal: fertilizerTotal ?? this.fertilizerTotal,
      fertilizerOffset: fertilizerOffset ?? this.fertilizerOffset,
      fertilizerRequestId: fertilizerRequestId ?? this.fertilizerRequestId,
    );
  }
}

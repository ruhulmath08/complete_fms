part of 'ledger_list_bloc.dart';

class LedgerListState extends Equatable {
  const LedgerListState({
    this.loading = true,
    this.includeArchived = false,
    this.errorMessage = '',
    this.items = const [],
    this.totals,
    this.series,
    this.requestId = 0,
  });

  final bool loading;
  final bool includeArchived;
  final String errorMessage;
  final List<LedgerEntryEntity> items;
  final PeriodTotalsEntity? totals;
  final LedgerSeriesEntity? series;
  final int requestId;

  @override
  List<Object?> get props => [
    loading,
    includeArchived,
    errorMessage,
    items,
    totals,
    series,
    requestId,
  ];

  LedgerListState copyWith({
    bool? loading,
    bool? includeArchived,
    String? errorMessage,
    bool clearError = false,
    List<LedgerEntryEntity>? items,
    PeriodTotalsEntity? totals,
    LedgerSeriesEntity? series,
    int? requestId,
  }) {
    return LedgerListState(
      loading: loading ?? this.loading,
      includeArchived: includeArchived ?? this.includeArchived,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      items: items ?? this.items,
      totals: totals ?? this.totals,
      series: series ?? this.series,
      requestId: requestId ?? this.requestId,
    );
  }
}

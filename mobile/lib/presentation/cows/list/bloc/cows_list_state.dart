part of 'cows_list_bloc.dart';

class CowsListState extends Equatable {
  const CowsListState({
    this.loading = true,
    this.includeArchived = false,
    this.errorMessage = '',
    this.cows = const [],
    this.requestId = 0,
  });

  final bool loading;
  final bool includeArchived;
  final String errorMessage;
  final List<CowEntity> cows;
  final int requestId;

  @override
  List<Object?> get props => [
    loading,
    includeArchived,
    errorMessage,
    cows,
    requestId,
  ];

  CowsListState copyWith({
    bool? loading,
    bool? includeArchived,
    String? errorMessage,
    bool clearError = false,
    List<CowEntity>? cows,
    int? requestId,
  }) {
    return CowsListState(
      loading: loading ?? this.loading,
      includeArchived: includeArchived ?? this.includeArchived,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      cows: cows ?? this.cows,
      requestId: requestId ?? this.requestId,
    );
  }
}

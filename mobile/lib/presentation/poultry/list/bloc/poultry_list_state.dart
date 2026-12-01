part of 'poultry_list_bloc.dart';

class PoultryListState extends Equatable {
  const PoultryListState({
    this.loading = true,
    this.includeArchived = false,
    this.errorMessage = '',
    this.groups = const [],
    this.requestId = 0,
  });

  final bool loading;
  final bool includeArchived;
  final String errorMessage;
  final List<PoultryGroupEntity> groups;
  final int requestId;

  @override
  List<Object?> get props => [
    loading,
    includeArchived,
    errorMessage,
    groups,
    requestId,
  ];

  PoultryListState copyWith({
    bool? loading,
    bool? includeArchived,
    String? errorMessage,
    bool clearError = false,
    List<PoultryGroupEntity>? groups,
    int? requestId,
  }) {
    return PoultryListState(
      loading: loading ?? this.loading,
      includeArchived: includeArchived ?? this.includeArchived,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      groups: groups ?? this.groups,
      requestId: requestId ?? this.requestId,
    );
  }
}

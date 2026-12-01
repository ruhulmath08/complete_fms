part of 'crop_names_list_bloc.dart';

class CropNamesListState extends Equatable {
  const CropNamesListState({
    this.loading = true,
    this.includeArchived = false,
    this.errorMessage = '',
    this.names = const [],
    this.requestId = 0,
  });

  final bool loading;
  final bool includeArchived;
  final String errorMessage;
  final List<CropNameEntity> names;
  final int requestId;

  @override
  List<Object?> get props => [
    loading,
    includeArchived,
    errorMessage,
    names,
    requestId,
  ];

  CropNamesListState copyWith({
    bool? loading,
    bool? includeArchived,
    String? errorMessage,
    bool clearError = false,
    List<CropNameEntity>? names,
    int? requestId,
  }) {
    return CropNamesListState(
      loading: loading ?? this.loading,
      includeArchived: includeArchived ?? this.includeArchived,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      names: names ?? this.names,
      requestId: requestId ?? this.requestId,
    );
  }
}

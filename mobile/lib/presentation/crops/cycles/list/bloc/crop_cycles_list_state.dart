part of 'crop_cycles_list_bloc.dart';

class CropCyclesListState extends Equatable {
  const CropCyclesListState({
    this.loading = true,
    this.includeArchived = false,
    this.errorMessage = '',
    this.cycles = const [],
    this.nameById = const {},
    this.requestId = 0,
  });

  final bool loading;
  final bool includeArchived;
  final String errorMessage;
  final List<CropCycleEntity> cycles;
  final Map<String, String> nameById;
  final int requestId;

  @override
  List<Object?> get props => [
    loading,
    includeArchived,
    errorMessage,
    cycles,
    nameById,
    requestId,
  ];

  CropCyclesListState copyWith({
    bool? loading,
    bool? includeArchived,
    String? errorMessage,
    bool clearError = false,
    List<CropCycleEntity>? cycles,
    Map<String, String>? nameById,
    int? requestId,
  }) {
    return CropCyclesListState(
      loading: loading ?? this.loading,
      includeArchived: includeArchived ?? this.includeArchived,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      cycles: cycles ?? this.cycles,
      nameById: nameById ?? this.nameById,
      requestId: requestId ?? this.requestId,
    );
  }
}

part of 'crop_cycle_create_bloc.dart';

enum CropCycleCreateStatus { initial, submitting, failed, success }

class CropCycleCreateState extends Equatable {
  const CropCycleCreateState({
    this.loadingNames = true,
    this.status = CropCycleCreateStatus.initial,
    this.errorMessage = '',
    this.names = const [],
    this.cycleId,
    this.revision = 0,
  });

  final bool loadingNames;
  final CropCycleCreateStatus status;
  final String errorMessage;
  final List<CropNameEntity> names;
  final String? cycleId;
  final int revision;

  @override
  List<Object?> get props => [
    loadingNames,
    status,
    errorMessage,
    names,
    cycleId,
    revision,
  ];

  CropCycleCreateState copyWith({
    bool? loadingNames,
    CropCycleCreateStatus? status,
    String? errorMessage,
    bool clearError = false,
    List<CropNameEntity>? names,
    String? cycleId,
  }) {
    return CropCycleCreateState(
      loadingNames: loadingNames ?? this.loadingNames,
      status: status ?? this.status,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      names: names ?? this.names,
      cycleId: cycleId ?? this.cycleId,
      revision: revision + 1,
    );
  }
}

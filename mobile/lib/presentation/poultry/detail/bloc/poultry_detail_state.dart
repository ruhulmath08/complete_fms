part of 'poultry_detail_bloc.dart';

enum PoultryDetailSignal {
  none,
  hydrate,
  exitEdit,
  resetEgg,
  eggDeleted,
  resetFeeding,
  feedingDeleted,
}

class PoultryDetailState extends Equatable {
  const PoultryDetailState({
    this.loading = true,
    this.saving = false,
    this.errorMessage = '',
    this.group,
    this.eggs = const [],
    this.feedings = const [],
    this.signal = PoultryDetailSignal.none,
    this.signalId = 0,
    this.affectedRowId,
  });

  final bool loading;
  final bool saving;
  final String errorMessage;
  final PoultryGroupEntity? group;
  final List<EggProductionEntity> eggs;
  final List<PoultryFeedingEntity> feedings;
  final PoultryDetailSignal signal;
  final int signalId;
  final String? affectedRowId;

  @override
  List<Object?> get props => [
    loading,
    saving,
    errorMessage,
    group,
    eggs,
    feedings,
    signal,
    signalId,
    affectedRowId,
  ];

  PoultryDetailState copyWith({
    bool? loading,
    bool? saving,
    String? errorMessage,
    bool clearError = false,
    PoultryGroupEntity? group,
    List<EggProductionEntity>? eggs,
    List<PoultryFeedingEntity>? feedings,
    PoultryDetailSignal? signal,
    int? signalId,
    String? affectedRowId,
  }) {
    return PoultryDetailState(
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      group: group ?? this.group,
      eggs: eggs ?? this.eggs,
      feedings: feedings ?? this.feedings,
      signal: signal ?? this.signal,
      signalId: signalId ?? this.signalId,
      affectedRowId: affectedRowId ?? this.affectedRowId,
    );
  }
}

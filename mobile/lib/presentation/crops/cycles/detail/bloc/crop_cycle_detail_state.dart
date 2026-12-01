part of 'crop_cycle_detail_bloc.dart';

enum CropCycleDetailSignal {
  none,
  hydrate,
  exitEdit,
  resetExpense,
  expenseDeleted,
  resetHarvest,
  harvestDeleted,
}

class CropCycleDetailState extends Equatable {
  const CropCycleDetailState({
    this.loading = true,
    this.saving = false,
    this.errorMessage = '',
    this.cycle,
    this.summary,
    this.expenses = const [],
    this.harvests = const [],
    this.cropNames = const [],
    this.cropLabel,
    this.signal = CropCycleDetailSignal.none,
    this.signalId = 0,
    this.affectedRowId,
  });

  final bool loading;
  final bool saving;
  final String errorMessage;
  final CropCycleEntity? cycle;
  final CycleSummaryEntity? summary;
  final List<CropExpenseEntity> expenses;
  final List<HarvestEntity> harvests;
  final List<CropNameEntity> cropNames;
  final String? cropLabel;
  final CropCycleDetailSignal signal;
  final int signalId;
  final String? affectedRowId;

  @override
  List<Object?> get props => [
    loading,
    saving,
    errorMessage,
    cycle,
    summary,
    expenses,
    harvests,
    cropNames,
    cropLabel,
    signal,
    signalId,
    affectedRowId,
  ];

  CropCycleDetailState copyWith({
    bool? loading,
    bool? saving,
    String? errorMessage,
    bool clearError = false,
    CropCycleEntity? cycle,
    CycleSummaryEntity? summary,
    List<CropExpenseEntity>? expenses,
    List<HarvestEntity>? harvests,
    List<CropNameEntity>? cropNames,
    String? cropLabel,
    bool clearCropLabel = false,
    CropCycleDetailSignal? signal,
    int? signalId,
    String? affectedRowId,
  }) {
    return CropCycleDetailState(
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      cycle: cycle ?? this.cycle,
      summary: summary ?? this.summary,
      expenses: expenses ?? this.expenses,
      harvests: harvests ?? this.harvests,
      cropNames: cropNames ?? this.cropNames,
      cropLabel: clearCropLabel ? null : (cropLabel ?? this.cropLabel),
      signal: signal ?? this.signal,
      signalId: signalId ?? this.signalId,
      affectedRowId: affectedRowId ?? this.affectedRowId,
    );
  }
}

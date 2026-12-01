part of 'cow_detail_bloc.dart';

enum CowDetailSignal {
  none,
  hydrate,
  exitEdit,
  resetMilk,
  milkDeleted,
  resetFeeding,
  feedingDeleted,
}

class CowDetailState extends Equatable {
  const CowDetailState({
    this.loading = true,
    this.saving = false,
    this.errorMessage = '',
    this.cow,
    this.milk = const [],
    this.milkTotal = 0,
    this.feedings = const [],
    this.feedingTotal = 0,
    this.imageBytes,
    this.imageLoading = false,
    this.imageFailed = false,
    this.signal = CowDetailSignal.none,
    this.signalId = 0,
    this.affectedRowId,
  });

  final bool loading;
  final bool saving;
  final String errorMessage;
  final CowEntity? cow;
  final List<MilkProductionEntity> milk;
  final int milkTotal;
  final List<CowFeedingEntity> feedings;
  final int feedingTotal;
  final Uint8List? imageBytes;
  final bool imageLoading;
  final bool imageFailed;
  final CowDetailSignal signal;
  final int signalId;
  final String? affectedRowId;

  @override
  List<Object?> get props => [
    loading,
    saving,
    errorMessage,
    cow,
    milk,
    milkTotal,
    feedings,
    feedingTotal,
    imageBytes,
    imageLoading,
    imageFailed,
    signal,
    signalId,
    affectedRowId,
  ];

  CowDetailState copyWith({
    bool? loading,
    bool? saving,
    String? errorMessage,
    bool clearError = false,
    CowEntity? cow,
    List<MilkProductionEntity>? milk,
    int? milkTotal,
    List<CowFeedingEntity>? feedings,
    int? feedingTotal,
    Uint8List? imageBytes,
    bool clearImage = false,
    bool? imageLoading,
    bool? imageFailed,
    CowDetailSignal? signal,
    int? signalId,
    String? affectedRowId,
    bool clearAffectedRow = false,
  }) {
    return CowDetailState(
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      cow: cow ?? this.cow,
      milk: milk ?? this.milk,
      milkTotal: milkTotal ?? this.milkTotal,
      feedings: feedings ?? this.feedings,
      feedingTotal: feedingTotal ?? this.feedingTotal,
      imageBytes: clearImage ? null : (imageBytes ?? this.imageBytes),
      imageLoading: imageLoading ?? this.imageLoading,
      imageFailed: imageFailed ?? this.imageFailed,
      signal: signal ?? this.signal,
      signalId: signalId ?? this.signalId,
      affectedRowId: clearAffectedRow
          ? null
          : (affectedRowId ?? this.affectedRowId),
    );
  }
}

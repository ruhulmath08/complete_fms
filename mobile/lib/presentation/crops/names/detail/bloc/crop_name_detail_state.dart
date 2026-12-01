part of 'crop_name_detail_bloc.dart';

enum CropNameDetailSignal { none, hydrate, exitEdit }

class CropNameDetailState extends Equatable {
  const CropNameDetailState({
    this.loading = true,
    this.saving = false,
    this.errorMessage = '',
    this.cropName,
    this.signal = CropNameDetailSignal.none,
    this.signalId = 0,
  });

  final bool loading;
  final bool saving;
  final String errorMessage;
  final CropNameEntity? cropName;
  final CropNameDetailSignal signal;
  final int signalId;

  @override
  List<Object?> get props => [
    loading,
    saving,
    errorMessage,
    cropName,
    signal,
    signalId,
  ];

  CropNameDetailState copyWith({
    bool? loading,
    bool? saving,
    String? errorMessage,
    bool clearError = false,
    CropNameEntity? cropName,
    CropNameDetailSignal? signal,
    int? signalId,
  }) {
    return CropNameDetailState(
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      cropName: cropName ?? this.cropName,
      signal: signal ?? this.signal,
      signalId: signalId ?? this.signalId,
    );
  }
}

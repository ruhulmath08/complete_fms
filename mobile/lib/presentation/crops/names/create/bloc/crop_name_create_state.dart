part of 'crop_name_create_bloc.dart';

enum CropNameCreateStatus { initial, submitting, failed, success }

class CropNameCreateState extends Equatable {
  const CropNameCreateState({
    this.status = CropNameCreateStatus.initial,
    this.errorMessage = '',
    this.cropNameId,
  });

  final CropNameCreateStatus status;
  final String errorMessage;
  final String? cropNameId;

  @override
  List<Object?> get props => [status, errorMessage, cropNameId];

  CropNameCreateState copyWith({
    CropNameCreateStatus? status,
    String? errorMessage,
    String? cropNameId,
  }) {
    return CropNameCreateState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      cropNameId: cropNameId ?? this.cropNameId,
    );
  }
}

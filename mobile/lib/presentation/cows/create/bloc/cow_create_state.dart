part of 'cow_create_bloc.dart';

enum CowCreateStatus { initial, submitting, failed, success }

class CowCreateState extends Equatable {
  const CowCreateState({
    this.status = CowCreateStatus.initial,
    this.errorMessage = '',
    this.cowId,
  });

  final CowCreateStatus status;
  final String errorMessage;
  final String? cowId;

  @override
  List<Object?> get props => [status, errorMessage, cowId];

  CowCreateState copyWith({
    CowCreateStatus? status,
    String? errorMessage,
    String? cowId,
  }) {
    return CowCreateState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      cowId: cowId ?? this.cowId,
    );
  }
}

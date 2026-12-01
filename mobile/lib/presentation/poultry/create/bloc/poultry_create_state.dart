part of 'poultry_create_bloc.dart';

enum PoultryCreateStatus { initial, submitting, failed, success }

class PoultryCreateState extends Equatable {
  const PoultryCreateState({
    this.status = PoultryCreateStatus.initial,
    this.errorMessage = '',
    this.groupId,
  });

  final PoultryCreateStatus status;
  final String errorMessage;
  final String? groupId;

  @override
  List<Object?> get props => [status, errorMessage, groupId];

  PoultryCreateState copyWith({
    PoultryCreateStatus? status,
    String? errorMessage,
    String? groupId,
  }) {
    return PoultryCreateState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      groupId: groupId ?? this.groupId,
    );
  }
}

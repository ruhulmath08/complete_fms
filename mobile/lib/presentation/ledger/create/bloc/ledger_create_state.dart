part of 'ledger_create_bloc.dart';

enum LedgerCreateStatus { initial, submitting, failed, success }

class LedgerCreateState extends Equatable {
  const LedgerCreateState({
    this.status = LedgerCreateStatus.initial,
    this.errorMessage = '',
    this.entryId,
  });

  final LedgerCreateStatus status;
  final String errorMessage;
  final String? entryId;

  @override
  List<Object?> get props => [status, errorMessage, entryId];

  LedgerCreateState copyWith({
    LedgerCreateStatus? status,
    String? errorMessage,
    String? entryId,
  }) {
    return LedgerCreateState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      entryId: entryId ?? this.entryId,
    );
  }
}

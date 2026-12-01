part of 'ledger_detail_bloc.dart';

enum LedgerDetailSignal { none, hydrate, exitEdit }

class LedgerDetailState extends Equatable {
  const LedgerDetailState({
    this.loading = true,
    this.saving = false,
    this.errorMessage = '',
    this.entry,
    this.signal = LedgerDetailSignal.none,
    this.signalId = 0,
  });

  final bool loading;
  final bool saving;
  final String errorMessage;
  final LedgerEntryEntity? entry;
  final LedgerDetailSignal signal;
  final int signalId;

  @override
  List<Object?> get props => [
    loading,
    saving,
    errorMessage,
    entry,
    signal,
    signalId,
  ];

  LedgerDetailState copyWith({
    bool? loading,
    bool? saving,
    String? errorMessage,
    bool clearError = false,
    LedgerEntryEntity? entry,
    LedgerDetailSignal? signal,
    int? signalId,
  }) {
    return LedgerDetailState(
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      entry: entry ?? this.entry,
      signal: signal ?? this.signal,
      signalId: signalId ?? this.signalId,
    );
  }
}

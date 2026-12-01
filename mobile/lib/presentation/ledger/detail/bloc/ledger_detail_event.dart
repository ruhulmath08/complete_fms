part of 'ledger_detail_bloc.dart';

sealed class LedgerDetailEvent {
  const LedgerDetailEvent();
}

final class LedgerDetailStarted extends LedgerDetailEvent {
  const LedgerDetailStarted(this.entryId);

  final String entryId;
}

final class LedgerDetailSaveRequested extends LedgerDetailEvent {
  const LedgerDetailSaveRequested({
    required this.entryId,
    required this.params,
  });

  final String entryId;
  final LedgerEntryWriteParamsEntity params;
}

final class LedgerDetailArchiveRequested extends LedgerDetailEvent {
  const LedgerDetailArchiveRequested(this.entryId);

  final String entryId;
}

part of 'ledger_create_bloc.dart';

sealed class LedgerCreateEvent {
  const LedgerCreateEvent();
}

final class LedgerCreateSubmitted extends LedgerCreateEvent {
  const LedgerCreateSubmitted(this.params);

  final LedgerEntryWriteParamsEntity params;
}

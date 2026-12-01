part of 'ledger_list_bloc.dart';

sealed class LedgerListEvent {
  const LedgerListEvent();
}

final class LedgerListRequested extends LedgerListEvent {
  const LedgerListRequested({
    required this.includeArchived,
    required this.from,
    required this.to,
    required this.requestId,
  });

  final bool includeArchived;
  final String from;
  final String to;
  final int requestId;
}

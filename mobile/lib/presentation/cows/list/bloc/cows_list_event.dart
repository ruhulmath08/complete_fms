part of 'cows_list_bloc.dart';

sealed class CowsListEvent {
  const CowsListEvent();
}

final class CowsListRequested extends CowsListEvent {
  const CowsListRequested({
    required this.includeArchived,
    required this.requestId,
  });

  final bool includeArchived;
  final int requestId;
}

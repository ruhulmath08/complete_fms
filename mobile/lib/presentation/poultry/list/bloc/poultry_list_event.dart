part of 'poultry_list_bloc.dart';

sealed class PoultryListEvent {
  const PoultryListEvent();
}

final class PoultryListRequested extends PoultryListEvent {
  const PoultryListRequested({
    required this.includeArchived,
    required this.requestId,
  });

  final bool includeArchived;
  final int requestId;
}

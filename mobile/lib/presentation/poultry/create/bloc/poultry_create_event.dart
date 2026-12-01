part of 'poultry_create_bloc.dart';

sealed class PoultryCreateEvent {
  const PoultryCreateEvent();
}

final class PoultryCreateSubmitted extends PoultryCreateEvent {
  const PoultryCreateSubmitted(this.params);

  final PoultryGroupWriteParamsEntity params;
}

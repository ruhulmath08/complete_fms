part of 'cow_create_bloc.dart';

sealed class CowCreateEvent {
  const CowCreateEvent();
}

final class CowCreateSubmitted extends CowCreateEvent {
  const CowCreateSubmitted({required this.params, this.imagePath});

  final CowWriteParamsEntity params;
  final String? imagePath;
}

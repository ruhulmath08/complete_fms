part of 'crop_name_create_bloc.dart';

sealed class CropNameCreateEvent {
  const CropNameCreateEvent();
}

final class CropNameCreateSubmitted extends CropNameCreateEvent {
  const CropNameCreateSubmitted(this.params);

  final CropNameWriteParamsEntity params;
}

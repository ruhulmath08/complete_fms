part of 'crop_cycle_create_bloc.dart';

sealed class CropCycleCreateEvent {
  const CropCycleCreateEvent();
}

final class CropCycleNamesRequested extends CropCycleCreateEvent {
  const CropCycleNamesRequested();
}

final class CropCycleCreateSubmitted extends CropCycleCreateEvent {
  const CropCycleCreateSubmitted(this.params);

  final CropCycleWriteParamsEntity params;
}

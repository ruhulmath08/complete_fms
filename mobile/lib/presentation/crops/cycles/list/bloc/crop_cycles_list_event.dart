part of 'crop_cycles_list_bloc.dart';

sealed class CropCyclesListEvent {
  const CropCyclesListEvent();
}

final class CropCyclesListRequested extends CropCyclesListEvent {
  const CropCyclesListRequested({
    required this.includeArchived,
    required this.requestId,
  });

  final bool includeArchived;
  final int requestId;
}

part of 'crop_names_list_bloc.dart';

sealed class CropNamesListEvent {
  const CropNamesListEvent();
}

final class CropNamesListRequested extends CropNamesListEvent {
  const CropNamesListRequested({
    required this.includeArchived,
    required this.requestId,
  });

  final bool includeArchived;
  final int requestId;
}

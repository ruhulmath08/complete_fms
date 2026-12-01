part of 'crop_name_detail_bloc.dart';

sealed class CropNameDetailEvent {
  const CropNameDetailEvent();
}

final class CropNameDetailStarted extends CropNameDetailEvent {
  const CropNameDetailStarted(this.cropNameId);

  final String cropNameId;
}

final class CropNameDetailSaveRequested extends CropNameDetailEvent {
  const CropNameDetailSaveRequested({
    required this.cropNameId,
    required this.params,
  });

  final String cropNameId;
  final CropNameWriteParamsEntity params;
}

final class CropNameDetailArchiveRequested extends CropNameDetailEvent {
  const CropNameDetailArchiveRequested(this.cropNameId);

  final String cropNameId;
}

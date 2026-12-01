part of 'cow_detail_bloc.dart';

sealed class CowDetailEvent {
  const CowDetailEvent();
}

final class CowDetailStarted extends CowDetailEvent {
  const CowDetailStarted({
    required this.cowId,
    this.milkOffset = 0,
    this.feedingOffset = 0,
  });

  final String cowId;
  final int milkOffset;
  final int feedingOffset;
}

final class CowDetailSaveRequested extends CowDetailEvent {
  const CowDetailSaveRequested({
    required this.cowId,
    required this.params,
    required this.milkOffset,
    required this.feedingOffset,
    this.imagePath,
  });

  final String cowId;
  final CowWriteParamsEntity params;
  final int milkOffset;
  final int feedingOffset;
  final String? imagePath;
}

final class CowDetailArchiveRequested extends CowDetailEvent {
  const CowDetailArchiveRequested({
    required this.cowId,
    required this.milkOffset,
    required this.feedingOffset,
  });

  final String cowId;
  final int milkOffset;
  final int feedingOffset;
}

final class CowMilkPageRequested extends CowDetailEvent {
  const CowMilkPageRequested({required this.offset});

  final int offset;
}

final class CowMilkSaveRequested extends CowDetailEvent {
  const CowMilkSaveRequested({
    required this.cowId,
    required this.producedAt,
    required this.quantity,
    required this.unit,
    required this.pricePerUnit,
    this.milkId,
    this.note,
  });

  final String cowId;
  final String? milkId;
  final String producedAt;
  final String quantity;
  final String unit;
  final String pricePerUnit;
  final String? note;
}

final class CowMilkDeleteRequested extends CowDetailEvent {
  const CowMilkDeleteRequested({
    required this.cowId,
    required this.milkId,
    required this.offset,
  });

  final String cowId;
  final String milkId;
  final int offset;
}

final class CowFeedingPageRequested extends CowDetailEvent {
  const CowFeedingPageRequested({required this.cowId, required this.offset});

  final String cowId;
  final int offset;
}

final class CowFeedingSaveRequested extends CowDetailEvent {
  const CowFeedingSaveRequested({
    required this.cowId,
    required this.fedAt,
    required this.feedName,
    required this.quantity,
    required this.unit,
    required this.unitCost,
    this.feedingId,
    this.note,
  });

  final String cowId;
  final String? feedingId;
  final String fedAt;
  final String feedName;
  final String quantity;
  final String unit;
  final String unitCost;
  final String? note;
}

final class CowFeedingDeleteRequested extends CowDetailEvent {
  const CowFeedingDeleteRequested({
    required this.cowId,
    required this.feedingId,
    required this.offset,
  });

  final String cowId;
  final String feedingId;
  final int offset;
}

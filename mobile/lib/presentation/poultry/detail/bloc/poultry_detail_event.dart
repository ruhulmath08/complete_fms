part of 'poultry_detail_bloc.dart';

sealed class PoultryDetailEvent {
  const PoultryDetailEvent();
}

final class PoultryDetailStarted extends PoultryDetailEvent {
  const PoultryDetailStarted(this.groupId);

  final String groupId;
}

final class PoultryDetailSaveRequested extends PoultryDetailEvent {
  const PoultryDetailSaveRequested({
    required this.groupId,
    required this.params,
  });

  final String groupId;
  final PoultryGroupWriteParamsEntity params;
}

final class PoultryDetailArchiveRequested extends PoultryDetailEvent {
  const PoultryDetailArchiveRequested(this.groupId);

  final String groupId;
}

final class PoultryEggSaveRequested extends PoultryDetailEvent {
  const PoultryEggSaveRequested({
    required this.groupId,
    required this.producedAt,
    required this.quantity,
    required this.unit,
    required this.pricePerUnit,
    this.eggId,
    this.note,
  });

  final String groupId;
  final String? eggId;
  final String producedAt;
  final String quantity;
  final String unit;
  final String pricePerUnit;
  final String? note;
}

final class PoultryEggDeleteRequested extends PoultryDetailEvent {
  const PoultryEggDeleteRequested({required this.groupId, required this.eggId});

  final String groupId;
  final String eggId;
}

final class PoultryFeedingSaveRequested extends PoultryDetailEvent {
  const PoultryFeedingSaveRequested({
    required this.groupId,
    required this.fedAt,
    required this.feedName,
    required this.quantity,
    required this.unit,
    this.feedingId,
    this.note,
  });

  final String groupId;
  final String? feedingId;
  final String fedAt;
  final String feedName;
  final String quantity;
  final String unit;
  final String? note;
}

final class PoultryFeedingDeleteRequested extends PoultryDetailEvent {
  const PoultryFeedingDeleteRequested({
    required this.groupId,
    required this.feedingId,
  });

  final String groupId;
  final String feedingId;
}

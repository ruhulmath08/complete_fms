part of 'crop_cycle_detail_bloc.dart';

sealed class CropCycleDetailEvent {
  const CropCycleDetailEvent();
}

final class CropCycleDetailStarted extends CropCycleDetailEvent {
  const CropCycleDetailStarted(this.cycleId);

  final String cycleId;
}

final class CropCycleDetailSaveRequested extends CropCycleDetailEvent {
  const CropCycleDetailSaveRequested({
    required this.cycleId,
    required this.params,
  });

  final String cycleId;
  final CropCycleWriteParamsEntity params;
}

final class CropCycleDetailArchiveRequested extends CropCycleDetailEvent {
  const CropCycleDetailArchiveRequested(this.cycleId);

  final String cycleId;
}

final class CropCycleExpenseSaveRequested extends CropCycleDetailEvent {
  const CropCycleExpenseSaveRequested({
    required this.cycleId,
    this.expenseId,
    required this.spentAt,
    required this.category,
    required this.amount,
    this.note,
  });

  final String cycleId;
  final String? expenseId;
  final String spentAt;
  final ExpenseCategoryEntity category;
  final String amount;
  final String? note;
}

final class CropCycleExpenseDeleteRequested extends CropCycleDetailEvent {
  const CropCycleExpenseDeleteRequested({
    required this.cycleId,
    required this.expenseId,
  });

  final String cycleId;
  final String expenseId;
}

final class CropCycleHarvestSaveRequested extends CropCycleDetailEvent {
  const CropCycleHarvestSaveRequested({
    required this.cycleId,
    this.harvestId,
    required this.harvestedAt,
    required this.quantity,
    required this.unit,
    this.saleAmount,
    this.note,
  });

  final String cycleId;
  final String? harvestId;
  final String harvestedAt;
  final String quantity;
  final String unit;
  final String? saleAmount;
  final String? note;
}

final class CropCycleHarvestDeleteRequested extends CropCycleDetailEvent {
  const CropCycleHarvestDeleteRequested({
    required this.cycleId,
    required this.harvestId,
  });

  final String cycleId;
  final String harvestId;
}

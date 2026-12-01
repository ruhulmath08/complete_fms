import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/entities/crop/harvest_entity.dart';
import 'package:mobile/domain/result.dart';

class UpdateHarvestUseCase {
  UpdateHarvestUseCase({required this.repository});

  final CropsRepository repository;

  Future<Result<HarvestEntity>> call({
    required String cycleId,
    required String harvestId,
    required String harvestedAt,
    required String quantity,
    required String unit,
    String? saleAmount,
    String? note,
  }) async {
    try {
      return Success(
        await repository.updateHarvest(
          cycleId: cycleId,
          harvestId: harvestId,
          harvestedAt: harvestedAt,
          quantity: quantity,
          unit: unit,
          saleAmount: saleAmount,
          note: note,
        ),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

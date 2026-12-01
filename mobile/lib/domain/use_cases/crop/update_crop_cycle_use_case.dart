import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/entities/crop/crop_cycle_entity.dart';
import 'package:mobile/domain/entities/crop/crop_cycle_write_params_entity.dart';
import 'package:mobile/domain/result.dart';

class UpdateCropCycleUseCase {
  UpdateCropCycleUseCase({required this.repository});

  final CropsRepository repository;

  Future<Result<CropCycleEntity>> call(
    String cycleId,
    CropCycleWriteParamsEntity params,
  ) async {
    try {
      return Success(await repository.updateCycle(cycleId, params));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/entities/crop/crop_cycle_entity.dart';
import 'package:mobile/domain/result.dart';

class ArchiveCropCycleUseCase {
  ArchiveCropCycleUseCase({required this.repository});

  final CropsRepository repository;

  Future<Result<CropCycleEntity>> call(String cycleId) async {
    try {
      return Success(await repository.archiveCycle(cycleId));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

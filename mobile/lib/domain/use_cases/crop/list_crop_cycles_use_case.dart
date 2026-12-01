import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/crop/crop_cycle_entity.dart';
import 'package:mobile/domain/result.dart';

class ListCropCyclesUseCase {
  ListCropCyclesUseCase({required this.repository});

  final CropsRepository repository;

  Future<Result<PagedResultEntity<CropCycleEntity>>> call({
    bool includeArchived = false,
  }) async {
    try {
      return Success(
        await repository.listCycles(includeArchived: includeArchived),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

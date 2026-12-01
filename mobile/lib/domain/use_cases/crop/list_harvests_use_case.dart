import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/crop/harvest_entity.dart';
import 'package:mobile/domain/result.dart';

class ListHarvestsUseCase {
  ListHarvestsUseCase({required this.repository});

  final CropsRepository repository;

  Future<Result<PagedResultEntity<HarvestEntity>>> call(String cycleId) async {
    try {
      return Success(await repository.listHarvests(cycleId));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

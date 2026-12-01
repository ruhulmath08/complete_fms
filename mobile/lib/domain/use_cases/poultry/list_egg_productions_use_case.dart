import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/poultry/egg_production_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/poultry/poultry_repository.dart';
import 'package:mobile/domain/result.dart';

class ListEggProductionsUseCase {
  ListEggProductionsUseCase({required this.repository});

  final PoultryRepository repository;

  Future<Result<PagedResultEntity<EggProductionEntity>>> call(
    String groupId,
  ) async {
    try {
      return Success(await repository.listEggs(groupId));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

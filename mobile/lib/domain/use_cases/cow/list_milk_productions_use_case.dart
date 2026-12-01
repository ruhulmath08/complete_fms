import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/cow/milk_production_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/cow/cows_repository.dart';
import 'package:mobile/domain/result.dart';

class ListMilkProductionsUseCase {
  ListMilkProductionsUseCase({required this.repository});

  final CowsRepository repository;

  Future<Result<PagedResultEntity<MilkProductionEntity>>> call(
    String cowId, {
    int limit = 10,
    int offset = 0,
  }) async {
    try {
      return Success(
        await repository.listMilk(cowId, limit: limit, offset: offset),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

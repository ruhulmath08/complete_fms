import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/cow/cow_feeding_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/cow/cows_repository.dart';
import 'package:mobile/domain/result.dart';

class ListCowFeedingsUseCase {
  ListCowFeedingsUseCase({required this.repository});

  final CowsRepository repository;

  Future<Result<PagedResultEntity<CowFeedingEntity>>> call(
    String cowId, {
    int limit = 10,
    int offset = 0,
  }) async {
    try {
      return Success(
        await repository.listFeedings(cowId, limit: limit, offset: offset),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

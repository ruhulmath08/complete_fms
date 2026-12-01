import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/cow/cow_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/cow/cows_repository.dart';
import 'package:mobile/domain/result.dart';

class ListCowsUseCase {
  ListCowsUseCase({required this.repository});

  final CowsRepository repository;

  Future<Result<PagedResultEntity<CowEntity>>> call({
    bool includeArchived = false,
  }) async {
    try {
      return Success(
        await repository.listCows(includeArchived: includeArchived),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

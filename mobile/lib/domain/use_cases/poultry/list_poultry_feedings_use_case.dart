import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/poultry/poultry_feeding_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/poultry/poultry_repository.dart';
import 'package:mobile/domain/result.dart';

class ListPoultryFeedingsUseCase {
  ListPoultryFeedingsUseCase({required this.repository});

  final PoultryRepository repository;

  Future<Result<PagedResultEntity<PoultryFeedingEntity>>> call(
    String groupId,
  ) async {
    try {
      return Success(await repository.listFeedings(groupId));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

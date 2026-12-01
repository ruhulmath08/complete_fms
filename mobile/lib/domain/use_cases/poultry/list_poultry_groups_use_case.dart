import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/poultry/poultry_group_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/poultry/poultry_repository.dart';
import 'package:mobile/domain/result.dart';

class ListPoultryGroupsUseCase {
  ListPoultryGroupsUseCase({required this.repository});

  final PoultryRepository repository;

  Future<Result<PagedResultEntity<PoultryGroupEntity>>> call({
    bool includeArchived = false,
  }) async {
    try {
      return Success(
        await repository.listGroups(includeArchived: includeArchived),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

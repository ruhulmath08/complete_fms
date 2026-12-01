import 'package:mobile/domain/entities/poultry/poultry_group_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/poultry/poultry_repository.dart';
import 'package:mobile/domain/result.dart';

class ArchivePoultryGroupUseCase {
  ArchivePoultryGroupUseCase({required this.repository});

  final PoultryRepository repository;

  Future<Result<PoultryGroupEntity>> call(String groupId) async {
    try {
      return Success(await repository.archiveGroup(groupId));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

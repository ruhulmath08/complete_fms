import 'package:mobile/domain/entities/poultry/poultry_group_entity.dart';
import 'package:mobile/domain/entities/poultry/poultry_group_write_params_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/poultry/poultry_repository.dart';
import 'package:mobile/domain/result.dart';

class UpdatePoultryGroupUseCase {
  UpdatePoultryGroupUseCase({required this.repository});

  final PoultryRepository repository;

  Future<Result<PoultryGroupEntity>> call(
    String groupId,
    PoultryGroupWriteParamsEntity params,
  ) async {
    try {
      return Success(await repository.updateGroup(groupId, params));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

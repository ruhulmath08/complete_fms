import 'package:mobile/domain/entities/poultry/poultry_group_entity.dart';
import 'package:mobile/domain/entities/poultry/poultry_group_write_params_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/poultry/poultry_repository.dart';
import 'package:mobile/domain/result.dart';

class CreatePoultryGroupUseCase {
  CreatePoultryGroupUseCase({required this.repository});

  final PoultryRepository repository;

  Future<Result<PoultryGroupEntity>> call(
    PoultryGroupWriteParamsEntity params,
  ) async {
    try {
      return Success(await repository.createGroup(params));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

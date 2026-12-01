import 'package:mobile/domain/entities/cow/cow_entity.dart';
import 'package:mobile/domain/entities/cow/cow_write_params_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/cow/cows_repository.dart';
import 'package:mobile/domain/result.dart';

class UpdateCowUseCase {
  UpdateCowUseCase({required this.repository});

  final CowsRepository repository;

  Future<Result<CowEntity>> call(
    String cowId,
    CowWriteParamsEntity params,
  ) async {
    try {
      return Success(await repository.updateCow(cowId, params));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/entities/crop/crop_name_entity.dart';
import 'package:mobile/domain/entities/crop/crop_name_write_params_entity.dart';
import 'package:mobile/domain/result.dart';

class UpdateCropNameUseCase {
  UpdateCropNameUseCase({required this.repository});

  final CropsRepository repository;

  Future<Result<CropNameEntity>> call(
    String cropNameId,
    CropNameWriteParamsEntity params,
  ) async {
    try {
      return Success(await repository.updateName(cropNameId, params));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

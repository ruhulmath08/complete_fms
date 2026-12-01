import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/entities/crop/crop_name_entity.dart';
import 'package:mobile/domain/entities/crop/crop_name_write_params_entity.dart';
import 'package:mobile/domain/result.dart';

class CreateCropNameUseCase {
  CreateCropNameUseCase({required this.repository});

  final CropsRepository repository;

  Future<Result<CropNameEntity>> call(CropNameWriteParamsEntity params) async {
    try {
      return Success(await repository.createName(params));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

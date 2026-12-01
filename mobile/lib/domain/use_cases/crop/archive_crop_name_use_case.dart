import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/entities/crop/crop_name_entity.dart';
import 'package:mobile/domain/result.dart';

class ArchiveCropNameUseCase {
  ArchiveCropNameUseCase({required this.repository});

  final CropsRepository repository;

  Future<Result<CropNameEntity>> call(String cropNameId) async {
    try {
      return Success(await repository.archiveName(cropNameId));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

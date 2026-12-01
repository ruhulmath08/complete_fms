import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/crop/crop_name_entity.dart';
import 'package:mobile/domain/result.dart';

class ListCropNamesUseCase {
  ListCropNamesUseCase({required this.repository});

  final CropsRepository repository;

  Future<Result<PagedResultEntity<CropNameEntity>>> call({
    bool includeArchived = false,
  }) async {
    try {
      return Success(
        await repository.listNames(includeArchived: includeArchived),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

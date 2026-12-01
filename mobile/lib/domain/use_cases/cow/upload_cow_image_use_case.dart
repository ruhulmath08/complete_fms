import 'package:mobile/domain/entities/cow/cow_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/cow/cows_repository.dart';
import 'package:mobile/domain/result.dart';

class UploadCowImageUseCase {
  UploadCowImageUseCase({required this.repository});

  final CowsRepository repository;

  Future<Result<CowEntity>> call(String cowId, String imagePath) async {
    try {
      return Success(await repository.uploadCowImage(cowId, imagePath));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

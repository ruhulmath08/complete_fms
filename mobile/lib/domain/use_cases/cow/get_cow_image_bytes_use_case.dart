import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/cow/cows_repository.dart';
import 'package:mobile/domain/result.dart';

class GetCowImageBytesUseCase {
  GetCowImageBytesUseCase({required this.repository});

  final CowsRepository repository;

  Future<Result<List<int>>> call(String cowId) async {
    try {
      return Success(await repository.getCowImageBytes(cowId));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

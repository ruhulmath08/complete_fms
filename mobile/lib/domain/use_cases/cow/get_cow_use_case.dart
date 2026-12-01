import 'package:mobile/domain/entities/cow/cow_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/cow/cows_repository.dart';
import 'package:mobile/domain/result.dart';

class GetCowUseCase {
  GetCowUseCase({required this.repository});

  final CowsRepository repository;

  Future<Result<CowEntity>> call(String cowId) async {
    try {
      return Success(await repository.getCow(cowId));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

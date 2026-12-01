import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/cow/cows_repository.dart';
import 'package:mobile/domain/result.dart';

class DeleteCowFeedingUseCase {
  DeleteCowFeedingUseCase({required this.repository});

  final CowsRepository repository;

  Future<Result<Unit>> call(String cowId, String feedingId) async {
    try {
      await repository.deleteFeeding(cowId, feedingId);
      return const Success(Unit.value);
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

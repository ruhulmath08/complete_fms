import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/poultry/poultry_repository.dart';
import 'package:mobile/domain/result.dart';

class DeletePoultryFeedingUseCase {
  DeletePoultryFeedingUseCase({required this.repository});

  final PoultryRepository repository;

  Future<Result<Unit>> call(String groupId, String feedingId) async {
    try {
      await repository.deleteFeeding(groupId, feedingId);
      return const Success(Unit.value);
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

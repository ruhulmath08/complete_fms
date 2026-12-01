import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/poultry/poultry_repository.dart';
import 'package:mobile/domain/result.dart';

class DeleteEggProductionUseCase {
  DeleteEggProductionUseCase({required this.repository});

  final PoultryRepository repository;

  Future<Result<Unit>> call(String groupId, String eggId) async {
    try {
      await repository.deleteEgg(groupId, eggId);
      return const Success(Unit.value);
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

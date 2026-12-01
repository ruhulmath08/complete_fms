import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/cow/cows_repository.dart';
import 'package:mobile/domain/result.dart';

class DeleteMilkProductionUseCase {
  DeleteMilkProductionUseCase({required this.repository});

  final CowsRepository repository;

  Future<Result<Unit>> call(String cowId, String milkId) async {
    try {
      await repository.deleteMilk(cowId, milkId);
      return const Success(Unit.value);
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/result.dart';

class DeleteHarvestUseCase {
  DeleteHarvestUseCase({required this.repository});

  final CropsRepository repository;

  Future<Result<Unit>> call(String cycleId, String harvestId) async {
    try {
      await repository.deleteHarvest(cycleId, harvestId);
      return const Success(Unit.value);
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

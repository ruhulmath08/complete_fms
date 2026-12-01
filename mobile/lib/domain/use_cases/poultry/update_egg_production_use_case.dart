import 'package:mobile/domain/entities/poultry/egg_production_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/poultry/poultry_repository.dart';
import 'package:mobile/domain/result.dart';

class UpdateEggProductionUseCase {
  UpdateEggProductionUseCase({required this.repository});

  final PoultryRepository repository;

  Future<Result<EggProductionEntity>> call({
    required String groupId,
    required String eggId,
    required String producedAt,
    required String quantity,
    required String unit,
    required String pricePerUnit,
    String? note,
  }) async {
    try {
      return Success(
        await repository.updateEgg(
          groupId: groupId,
          eggId: eggId,
          producedAt: producedAt,
          quantity: quantity,
          unit: unit,
          pricePerUnit: pricePerUnit,
          note: note,
        ),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

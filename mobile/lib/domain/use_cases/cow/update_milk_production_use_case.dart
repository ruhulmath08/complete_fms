import 'package:mobile/domain/entities/cow/milk_production_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/cow/cows_repository.dart';
import 'package:mobile/domain/result.dart';

class UpdateMilkProductionUseCase {
  UpdateMilkProductionUseCase({required this.repository});

  final CowsRepository repository;

  Future<Result<MilkProductionEntity>> call({
    required String cowId,
    required String milkId,
    required String producedAt,
    required String quantity,
    required String unit,
    required String pricePerUnit,
    String? note,
  }) async {
    try {
      return Success(
        await repository.updateMilk(
          cowId: cowId,
          milkId: milkId,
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

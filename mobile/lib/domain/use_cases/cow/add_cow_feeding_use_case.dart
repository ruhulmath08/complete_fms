import 'package:mobile/domain/entities/cow/cow_feeding_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/cow/cows_repository.dart';
import 'package:mobile/domain/result.dart';

class AddCowFeedingUseCase {
  AddCowFeedingUseCase({required this.repository});

  final CowsRepository repository;

  Future<Result<CowFeedingEntity>> call({
    required String cowId,
    required String fedAt,
    required String feedName,
    required String quantity,
    required String unit,
    required String unitCost,
    String? note,
  }) async {
    try {
      return Success(
        await repository.addFeeding(
          cowId: cowId,
          fedAt: fedAt,
          feedName: feedName,
          quantity: quantity,
          unit: unit,
          unitCost: unitCost,
          note: note,
        ),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

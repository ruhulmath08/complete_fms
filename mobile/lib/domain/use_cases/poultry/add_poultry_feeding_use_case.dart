import 'package:mobile/domain/entities/poultry/poultry_feeding_entity.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/poultry/poultry_repository.dart';
import 'package:mobile/domain/result.dart';

class AddPoultryFeedingUseCase {
  AddPoultryFeedingUseCase({required this.repository});

  final PoultryRepository repository;

  Future<Result<PoultryFeedingEntity>> call({
    required String groupId,
    required String fedAt,
    required String feedName,
    required String quantity,
    required String unit,
    String? note,
  }) async {
    try {
      return Success(
        await repository.addFeeding(
          groupId: groupId,
          fedAt: fedAt,
          feedName: feedName,
          quantity: quantity,
          unit: unit,
          note: note,
        ),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/entities/crop/cycle_summary_entity.dart';
import 'package:mobile/domain/result.dart';

class GetCropCycleSummaryUseCase {
  GetCropCycleSummaryUseCase({required this.repository});

  final CropsRepository repository;

  Future<Result<CycleSummaryEntity>> call(String cycleId) async {
    try {
      return Success(await repository.getCycleSummary(cycleId));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/crop/crop_expense_entity.dart';
import 'package:mobile/domain/result.dart';

class ListCropExpensesUseCase {
  ListCropExpensesUseCase({required this.repository});

  final CropsRepository repository;

  Future<Result<PagedResultEntity<CropExpenseEntity>>> call(
    String cycleId,
  ) async {
    try {
      return Success(await repository.listExpenses(cycleId));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

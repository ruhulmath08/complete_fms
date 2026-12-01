import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/result.dart';

class DeleteCropExpenseUseCase {
  DeleteCropExpenseUseCase({required this.repository});

  final CropsRepository repository;

  Future<Result<Unit>> call(String cycleId, String expenseId) async {
    try {
      await repository.deleteExpense(cycleId, expenseId);
      return const Success(Unit.value);
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

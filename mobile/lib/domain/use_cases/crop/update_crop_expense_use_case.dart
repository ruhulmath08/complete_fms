import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/entities/crop/crop_expense_entity.dart';
import 'package:mobile/domain/entities/crop/expense_category_entity.dart';
import 'package:mobile/domain/result.dart';

class UpdateCropExpenseUseCase {
  UpdateCropExpenseUseCase({required this.repository});

  final CropsRepository repository;

  Future<Result<CropExpenseEntity>> call({
    required String cycleId,
    required String expenseId,
    required String spentAt,
    required ExpenseCategoryEntity category,
    required String amount,
    String? note,
  }) async {
    try {
      return Success(
        await repository.updateExpense(
          cycleId: cycleId,
          expenseId: expenseId,
          spentAt: spentAt,
          category: category,
          amount: amount,
          note: note,
        ),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

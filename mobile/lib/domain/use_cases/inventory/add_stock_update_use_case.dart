import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/inventory/inventory_repository.dart';
import 'package:mobile/domain/entities/inventory/stock_change_type_entity.dart';
import 'package:mobile/domain/entities/inventory/stock_update_entity.dart';
import 'package:mobile/domain/result.dart';

class AddStockUpdateUseCase {
  AddStockUpdateUseCase({required this.repository});

  final InventoryRepository repository;

  Future<Result<StockUpdateEntity>> call({
    required String itemId,
    required String occurredAt,
    required StockChangeTypeEntity changeType,
    required String quantityChange,
    String? reason,
  }) async {
    try {
      return Success(
        await repository.addStockUpdate(
          itemId: itemId,
          occurredAt: occurredAt,
          changeType: changeType,
          quantityChange: quantityChange,
          reason: reason,
        ),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

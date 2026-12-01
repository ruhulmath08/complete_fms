import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/inventory/inventory_repository.dart';
import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/inventory/stock_update_entity.dart';
import 'package:mobile/domain/result.dart';

class ListStockUpdatesUseCase {
  ListStockUpdatesUseCase({required this.repository});

  final InventoryRepository repository;

  Future<Result<PagedResultEntity<StockUpdateEntity>>> call(
    String itemId,
  ) async {
    try {
      return Success(await repository.listStockUpdates(itemId));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

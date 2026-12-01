import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/inventory/inventory_repository.dart';
import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/inventory/inventory_category_entity.dart';
import 'package:mobile/domain/entities/inventory/stock_update_list_item_entity.dart';
import 'package:mobile/domain/result.dart';

class ListFertilizerStockUpdatesUseCase {
  ListFertilizerStockUpdatesUseCase({required this.repository});

  final InventoryRepository repository;

  Future<Result<PagedResultEntity<StockUpdateListItemEntity>>> call({
    int limit = 10,
    int offset = 0,
  }) async {
    try {
      return Success(
        await repository.listStockUpdatesByCategory(
          category: InventoryCategoryEntity.fertilizer,
          limit: limit,
          offset: offset,
        ),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

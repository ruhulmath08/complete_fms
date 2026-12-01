import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/inventory/inventory_repository.dart';
import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/inventory/inventory_item_entity.dart';
import 'package:mobile/domain/result.dart';

class ListInventoryItemsUseCase {
  ListInventoryItemsUseCase({required this.repository});

  final InventoryRepository repository;

  Future<Result<PagedResultEntity<InventoryItemEntity>>> call({
    bool includeArchived = false,
  }) async {
    try {
      return Success(
        await repository.listItems(includeArchived: includeArchived),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

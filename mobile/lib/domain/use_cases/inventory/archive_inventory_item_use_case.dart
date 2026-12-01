import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/inventory/inventory_repository.dart';
import 'package:mobile/domain/entities/inventory/inventory_item_entity.dart';
import 'package:mobile/domain/result.dart';

class ArchiveInventoryItemUseCase {
  ArchiveInventoryItemUseCase({required this.repository});

  final InventoryRepository repository;

  Future<Result<InventoryItemEntity>> call(String itemId) async {
    try {
      return Success(await repository.archiveItem(itemId));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

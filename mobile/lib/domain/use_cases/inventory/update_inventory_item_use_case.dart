import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/inventory/inventory_repository.dart';
import 'package:mobile/domain/entities/inventory/inventory_item_entity.dart';
import 'package:mobile/domain/entities/inventory/inventory_item_update_params_entity.dart';
import 'package:mobile/domain/result.dart';

class UpdateInventoryItemUseCase {
  UpdateInventoryItemUseCase({required this.repository});

  final InventoryRepository repository;

  Future<Result<InventoryItemEntity>> call(
    String itemId,
    InventoryItemUpdateParamsEntity params,
  ) async {
    try {
      return Success(await repository.updateItem(itemId, params));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

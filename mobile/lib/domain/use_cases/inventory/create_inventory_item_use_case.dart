import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/inventory/inventory_repository.dart';
import 'package:mobile/domain/entities/inventory/inventory_item_entity.dart';
import 'package:mobile/domain/entities/inventory/inventory_item_create_params_entity.dart';
import 'package:mobile/domain/result.dart';

class CreateInventoryItemUseCase {
  CreateInventoryItemUseCase({required this.repository});

  final InventoryRepository repository;

  Future<Result<InventoryItemEntity>> call(
    InventoryItemCreateParamsEntity params,
  ) async {
    try {
      return Success(await repository.createItem(params));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}

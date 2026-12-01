import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/inventory/inventory_item_create_params_entity.dart';
import 'package:mobile/domain/use_cases/inventory/create_inventory_item_use_case.dart';

part 'inventory_create_event.dart';

part 'inventory_create_state.dart';

class InventoryCreateBloc
    extends Bloc<InventoryCreateEvent, InventoryCreateState> {
  InventoryCreateBloc({required this.createInventoryItemUseCase})
    : super(const InventoryCreateState()) {
    on<InventoryCreateSubmitted>(_onSubmitted);
  }

  final CreateInventoryItemUseCase createInventoryItemUseCase;

  Future<void> _onSubmitted(
    InventoryCreateSubmitted event,
    Emitter<InventoryCreateState> emit,
  ) async {
    emit(
      state.copyWith(
        status: InventoryCreateStatus.submitting,
        errorMessage: '',
      ),
    );
    final result = await createInventoryItemUseCase(event.params);
    result.when(
      success: (item) => emit(
        state.copyWith(status: InventoryCreateStatus.success, itemId: item.id),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: InventoryCreateStatus.failed,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}

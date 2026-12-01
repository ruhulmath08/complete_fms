import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/domain/result.dart';
import 'package:mobile/domain/use_cases/inventory/list_fertilizer_stock_updates_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/list_inventory_items_use_case.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/presentation/inventory/list/bloc/inventory_list_bloc.dart';
import 'package:mobile/presentation/inventory/list/widgets/fertilizer_stock_table.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/inventory/inventory_category_entity.dart';
import 'package:mobile/domain/entities/inventory/stock_change_type_entity.dart';
import 'package:mobile/domain/entities/inventory/stock_update_list_item_entity.dart';

import '../../support/pump_app.dart';

class _MockListFertilizer extends Mock
    implements ListFertilizerStockUpdatesUseCase {}

class _MockListItems extends Mock implements ListInventoryItemsUseCase {}

StockUpdateListItemEntity _row(
  String id,
  String name,
  StockChangeTypeEntity type,
) => StockUpdateListItemEntity(
  id: id,
  inventoryItemId: 'item-$id',
  itemName: name,
  itemUnit: 'kg',
  itemCategory: InventoryCategoryEntity.fertilizer,
  occurredAt: '2026-11-10',
  changeType: type,
  quantityChange: '2.500',
  createdAt: '2026-11-10T10:00:00Z',
  reason: id == '1' ? 'Top dressing' : null,
);

class _FertilizerHost extends StatelessWidget {
  const _FertilizerHost({required this.usecase});

  final ListFertilizerStockUpdatesUseCase usecase;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          InventoryListBloc(
            listInventoryItemsUseCase: _MockListItems(),
            listFertilizerStockUpdatesUseCase: usecase,
          )..add(
            const FertilizerStockRequested(
              offset: 0,
              pageSize: 10,
              requestId: 1,
            ),
          ),
      child: BlocBuilder<InventoryListBloc, InventoryListState>(
        builder: (context, state) {
          return SingleChildScrollView(
            child: FertilizerStockTable(
              rows: state.fertilizerRows,
              loading: state.fertilizerLoading,
              errorMessage: state.fertilizerError,
              offset: state.fertilizerOffset,
              total: state.fertilizerTotal,
              onOffsetChanged: (next) {
                context.read<InventoryListBloc>().add(
                  FertilizerStockRequested(
                    offset: next,
                    pageSize: 10,
                    requestId: state.fertilizerRequestId + 1,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

void main() {
  late _MockListFertilizer usecase;

  setUp(() {
    usecase = _MockListFertilizer();
    getIt.registerSingleton<ListFertilizerStockUpdatesUseCase>(usecase);
  });

  tearDown(() async => getIt.reset());

  testWidgets('shows fertilizer stock history rows with pagination', (
    tester,
  ) async {
    when(() => usecase(limit: any(named: 'limit'), offset: 0)).thenAnswer(
      (_) async => Success(
        PagedResultEntity(
          items: [
            _row('1', 'Urea', StockChangeTypeEntity.use),
            _row('2', 'TSP', StockChangeTypeEntity.add),
          ],
          total: 25,
          limit: 10,
          offset: 0,
        ),
      ),
    );
    when(() => usecase(limit: any(named: 'limit'), offset: 10)).thenAnswer(
      (_) async => Success(
        PagedResultEntity(
          items: [_row('3', 'MOP', StockChangeTypeEntity.add)],
          total: 25,
          limit: 10,
          offset: 10,
        ),
      ),
    );

    await tester.binding.setSurfaceSize(const Size(900, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpLocalized(tester, _FertilizerHost(usecase: usecase));

    expect(find.text('Fertilizer stock history'), findsWidgets);
    expect(find.text('Urea'), findsOneWidget);
    expect(find.text('TSP'), findsOneWidget);
    expect(find.text('Use'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('2.500 kg'), findsNWidgets(2));
    expect(find.text('Top dressing'), findsOneWidget);
    expect(find.text('Page 1 of 3 · 25 total'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    verify(() => usecase(limit: 10, offset: 10)).called(1);
    expect(find.text('MOP'), findsOneWidget);
    expect(find.text('11'), findsOneWidget);
    expect(find.text('Page 2 of 3 · 25 total'), findsOneWidget);
  });

  testWidgets('shows empty message', (tester) async {
    when(
      () => usecase(
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer(
      (_) async => const Success(
        PagedResultEntity<StockUpdateListItemEntity>(
          items: [],
          total: 0,
          limit: 10,
          offset: 0,
        ),
      ),
    );
    await pumpLocalized(tester, _FertilizerHost(usecase: usecase));
    expect(find.text('No fertilizer stock updates yet.'), findsOneWidget);
  });
}

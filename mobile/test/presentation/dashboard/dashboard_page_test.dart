import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/domain/date_ranges.dart';
import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/result.dart';
import 'package:mobile/domain/use_cases/dashboard/get_dashboard_aggregates_use_case.dart';
import 'package:mobile/infrastructure/di/injection.dart';
import 'package:mobile/presentation/dashboard/bloc/dashboard_bloc.dart';
import 'package:mobile/presentation/dashboard/dashboard_page.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/domain/entities/dashboard/dashboard_aggregates_entity.dart';
import 'package:mobile/domain/entities/dashboard/dashboard_series_key_entity.dart';
import 'package:mobile/domain/entities/dashboard/dashboard_series_point_entity.dart';
import 'package:mobile/domain/entities/dashboard/egg_graph_point_entity.dart';

import '../../support/pump_app.dart';

class _MockGetDashboardAggregatesUseCase extends Mock
    implements GetDashboardAggregatesUseCase {}

DashboardAggregatesEntity _aggregates() {
  List<DashboardSeriesPointEntity> pts(List<String> v) => [
    for (var i = 0; i < v.length; i++)
      DashboardSeriesPointEntity(bucketStart: '2026-11-0${i + 1}', value: v[i]),
  ];
  return DashboardAggregatesEntity(
    from: '2026-11-09',
    to: '2026-11-13',
    grain: 'day',
    timezone: 'Asia/Dhaka',
    eggProduction: const [
      EggGraphPointEntity(date: '2026-11-01', henCount: 100, eggCount: 10),
      EggGraphPointEntity(date: '2026-11-02', henCount: 100, eggCount: 12),
    ],
    series: {
      DashboardSeriesKeyEntity.milk: pts(['5.5', '6.0']),
      DashboardSeriesKeyEntity.cowProduction: pts(['3', '4']),
      DashboardSeriesKeyEntity.expensesCost: pts(['40.00', '0.00']),
      DashboardSeriesKeyEntity.income: pts(['100.00', '20.00']),
    },
  );
}

void main() {
  late _MockGetDashboardAggregatesUseCase usecase;

  setUp(() {
    usecase = _MockGetDashboardAggregatesUseCase();
    when(
      () => usecase(
        from: any(named: 'from'),
        to: any(named: 'to'),
        grain: any(named: 'grain'),
      ),
    ).thenAnswer((_) async => Success(_aggregates()));
    getIt
      ..registerSingleton<GetDashboardAggregatesUseCase>(usecase)
      ..registerFactory(
        () => DashboardBloc(
          getDashboardAggregatesUseCase: getIt<GetDashboardAggregatesUseCase>(),
        ),
      );
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpDashboard(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 4000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpLocalized(tester, const DashboardPage());
  }

  testWidgets('loads the past 7 days with the egg graph', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpDashboard(tester);

    final weekRange = periodRange(PeriodKind.week);
    verify(() => usecase(from: weekRange.from, to: weekRange.to, grain: 'day'))
        .called(1);

    final week = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey('period-week')),
    );
    expect(week.selected, isTrue);

    for (final label in [
      'Egg production chart',
      'Milk chart',
      'Cow production chart',
      'Expenses cost chart',
      'Income chart',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }
    expect(find.textContaining('Asia/Dhaka'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('date pickers cannot select a future date', (tester) async {
    await pumpDashboard(tester);

    await tester.tap(find.byKey(const ValueKey('dashboard-to')));
    await tester.pumpAndSettle();

    final picker = tester.widget<CalendarDatePicker>(
      find.byType(CalendarDatePicker),
    );
    final today = DateTime.now();
    expect(picker.lastDate, DateTime(today.year, today.month, today.day));
  });

  testWidgets('switching period refetches with matching range and grain', (
    tester,
  ) async {
    await pumpDashboard(tester);

    await tester.tap(find.byKey(const ValueKey('period-year')));
    await tester.pumpAndSettle();
    final year = periodRange(PeriodKind.year);
    verify(() => usecase(from: year.from, to: year.to, grain: 'month'))
        .called(1);
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const ValueKey('period-year')))
          .selected,
      isTrue,
    );

    await tester.tap(find.byKey(const ValueKey('period-month')));
    await tester.pumpAndSettle();
    final month = periodRange(PeriodKind.month);
    verify(() => usecase(from: month.from, to: month.to, grain: 'day'))
        .called(1);

    await tester.tap(find.byKey(const ValueKey('period-day')));
    await tester.pumpAndSettle();
    verify(() => usecase(from: todayIso(), to: todayIso(), grain: 'day'))
        .called(1);
  });

  testWidgets('shows the failure message when loading fails', (tester) async {
    when(
      () => usecase(
        from: any(named: 'from'),
        to: any(named: 'to'),
        grain: any(named: 'grain'),
      ),
    ).thenAnswer(
      (_) async => Err(
        Failure(code: 'FUTURE_DATE_NOT_ALLOWED', message: 'No future dates'),
      ),
    );
    await pumpDashboard(tester);

    expect(find.text('No future dates'), findsOneWidget);
  });

  testWidgets('draws a zero egg count', (tester) async {
    when(
      () => usecase(
        from: any(named: 'from'),
        to: any(named: 'to'),
        grain: any(named: 'grain'),
      ),
    ).thenAnswer(
      (_) async => Success(
        DashboardAggregatesEntity(
          from: _aggregates().from,
          to: _aggregates().to,
          grain: _aggregates().grain,
          timezone: _aggregates().timezone,
          eggProduction: const [
            EggGraphPointEntity(date: '2026-11-01', henCount: 0, eggCount: 0),
          ],
          series: _aggregates().series,
        ),
      ),
    );
    await pumpDashboard(tester);
    expect(find.bySemanticsLabel('Egg production chart'), findsOneWidget);
    expect(find.text('No data in this period.'), findsNothing);
  });

  testWidgets('shows the empty state when no egg points arrive', (
    tester,
  ) async {
    when(
      () => usecase(
        from: any(named: 'from'),
        to: any(named: 'to'),
        grain: any(named: 'grain'),
      ),
    ).thenAnswer(
      (_) async => Success(
        DashboardAggregatesEntity(
          from: _aggregates().from,
          to: _aggregates().to,
          grain: _aggregates().grain,
          timezone: _aggregates().timezone,
          series: _aggregates().series,
        ),
      ),
    );
    await pumpDashboard(tester);
    expect(find.text('No data in this period.'), findsOneWidget);
  });

  testWidgets('renders Bangla labels', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 4000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpLocalized(
      tester,
      const DashboardPage(),
      locale: const Locale('bn'),
    );
    expect(find.text('ড্যাশবোর্ড'), findsOneWidget);
    expect(find.text('সপ্তাহ'), findsOneWidget);
    expect(find.text('পরিমাণ'), findsWidgets);
    expect(find.text('ডিম'), findsWidgets);
  });
}

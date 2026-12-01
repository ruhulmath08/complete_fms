import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mobile/data/datasources/auth/auth_local_datasource.dart';
import 'package:mobile/data/datasources/auth/auth_local_datasource_impl.dart';
import 'package:mobile/data/datasources/auth/auth_remote_datasource.dart';
import 'package:mobile/data/datasources/auth/auth_remote_datasource_impl.dart';
import 'package:mobile/data/datasources/cow/cows_datasource.dart';
import 'package:mobile/data/datasources/cow/cows_datasource_impl.dart';
import 'package:mobile/data/datasources/crop/crops_datasource.dart';
import 'package:mobile/data/datasources/crop/crops_datasource_impl.dart';
import 'package:mobile/data/datasources/dashboard/dashboard_datasource.dart';
import 'package:mobile/data/datasources/dashboard/dashboard_datasource_impl.dart';
import 'package:mobile/data/datasources/inventory/inventory_datasource.dart';
import 'package:mobile/data/datasources/inventory/inventory_datasource_impl.dart';
import 'package:mobile/data/datasources/ledger/ledger_datasource.dart';
import 'package:mobile/data/datasources/ledger/ledger_datasource_impl.dart';
import 'package:mobile/data/datasources/poultry/poultry_datasource.dart';
import 'package:mobile/data/datasources/poultry/poultry_datasource_impl.dart';
import 'package:mobile/data/network/api_activity.dart';
import 'package:mobile/data/network/api_client.dart';
import 'package:mobile/data/network/network_info.dart';
import 'package:mobile/data/repositories/auth/auth_repository_impl.dart';
import 'package:mobile/data/repositories/cow/cows_repository_impl.dart';
import 'package:mobile/data/repositories/crop/crops_repository_impl.dart';
import 'package:mobile/data/repositories/dashboard/dashboard_repository_impl.dart';
import 'package:mobile/data/repositories/inventory/inventory_repository_impl.dart';
import 'package:mobile/data/repositories/ledger/ledger_repository_impl.dart';
import 'package:mobile/data/repositories/poultry/poultry_repository_impl.dart';
import 'package:mobile/domain/repositories/auth/auth_repository.dart';
import 'package:mobile/domain/repositories/cow/cows_repository.dart';
import 'package:mobile/domain/repositories/crop/crops_repository.dart';
import 'package:mobile/domain/repositories/dashboard/dashboard_repository.dart';
import 'package:mobile/domain/repositories/inventory/inventory_repository.dart';
import 'package:mobile/domain/repositories/ledger/ledger_repository.dart';
import 'package:mobile/domain/repositories/poultry/poultry_repository.dart';
import 'package:mobile/domain/use_cases/auth/get_farm_settings_use_case.dart';
import 'package:mobile/domain/use_cases/auth/get_profile_image_bytes_use_case.dart';
import 'package:mobile/domain/use_cases/auth/get_profile_use_case.dart';
import 'package:mobile/domain/use_cases/auth/sign_in/is_sign_in_use_case.dart';
import 'package:mobile/domain/use_cases/auth/sign_in/sign_in_use_case.dart';
import 'package:mobile/domain/use_cases/auth/sign_in/sign_out_use_case.dart';
import 'package:mobile/domain/use_cases/auth/sign_up_use_case.dart';
import 'package:mobile/domain/use_cases/auth/update_farm_settings_use_case.dart';
import 'package:mobile/domain/use_cases/auth/update_profile_use_case.dart';
import 'package:mobile/domain/use_cases/cow/add_cow_feeding_use_case.dart';
import 'package:mobile/domain/use_cases/cow/add_milk_production_use_case.dart';
import 'package:mobile/domain/use_cases/cow/archive_cow_use_case.dart';
import 'package:mobile/domain/use_cases/cow/create_cow_use_case.dart';
import 'package:mobile/domain/use_cases/cow/delete_cow_feeding_use_case.dart';
import 'package:mobile/domain/use_cases/cow/delete_milk_production_use_case.dart';
import 'package:mobile/domain/use_cases/cow/get_cow_image_bytes_use_case.dart';
import 'package:mobile/domain/use_cases/cow/get_cow_use_case.dart';
import 'package:mobile/domain/use_cases/cow/list_cow_feedings_use_case.dart';
import 'package:mobile/domain/use_cases/cow/list_cows_use_case.dart';
import 'package:mobile/domain/use_cases/cow/list_milk_productions_use_case.dart';
import 'package:mobile/domain/use_cases/cow/update_cow_feeding_use_case.dart';
import 'package:mobile/domain/use_cases/cow/update_cow_use_case.dart';
import 'package:mobile/domain/use_cases/cow/update_milk_production_use_case.dart';
import 'package:mobile/domain/use_cases/cow/upload_cow_image_use_case.dart';
import 'package:mobile/domain/use_cases/crop/crops_usecases.dart';
import 'package:mobile/domain/use_cases/dashboard/dashboard_usecases.dart';
import 'package:mobile/domain/use_cases/inventory/inventory_usecases.dart';
import 'package:mobile/domain/use_cases/ledger/ledger_usecases.dart';
import 'package:mobile/domain/use_cases/poultry/add_egg_production_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/add_poultry_feeding_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/archive_poultry_group_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/create_poultry_group_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/delete_egg_production_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/delete_poultry_feeding_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/get_poultry_group_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/list_egg_productions_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/list_poultry_feedings_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/list_poultry_groups_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/update_egg_production_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/update_poultry_feeding_use_case.dart';
import 'package:mobile/domain/use_cases/poultry/update_poultry_group_use_case.dart';
import 'package:mobile/presentation/auth/sign_in/bloc/sign_in_bloc.dart';
import 'package:mobile/presentation/loading/loading_cubit.dart';
import 'package:mobile/presentation/locale/locale_cubit.dart';
import 'package:mobile/presentation/session/session_cubit.dart';

final getIt = GetIt.instance;

void configureDependencies({bool reset = false}) {
  if (reset) {
    getIt.reset();
  }

  final authLocalDatasource = AuthLocalDatasourceImpl();
  final networkInfo = NetworkInfoImpl(InternetConnection());
  final apiActivity = ApiActivity();
  final apiClient = ApiClient(
    authLocalDatasource,
    networkInfo,
    activity: apiActivity,
  );
  final authRemoteDatasource = AuthRemoteDatasourceImpl(apiClient);
  final cowsDatasource = CowsDatasourceImpl(apiClient);
  final poultryDatasource = PoultryDatasourceImpl(apiClient);
  final cropsDatasource = CropsDatasourceImpl(apiClient);
  final inventoryDatasource = InventoryDatasourceImpl(apiClient);
  final ledgerDatasource = LedgerDatasourceImpl(apiClient);
  final dashboardDatasource = DashboardDatasourceImpl(apiClient);
  final authRepo = AuthRepositoryImpl(
    authRemoteDatasource,
    authLocalDatasource,
  );
  final cowsRepo = CowsRepositoryImpl(cowsDatasource);
  final poultryRepo = PoultryRepositoryImpl(poultryDatasource);
  final cropsRepo = CropsRepositoryImpl(cropsDatasource);
  final inventoryRepo = InventoryRepositoryImpl(inventoryDatasource);
  final ledgerRepo = LedgerRepositoryImpl(ledgerDatasource);
  final dashboardRepo = DashboardRepositoryImpl(dashboardDatasource);

  getIt
    ..registerSingleton<NetworkInfo>(networkInfo)
    ..registerSingleton<AuthLocalDatasource>(authLocalDatasource)
    ..registerSingleton<ApiClient>(apiClient)
    ..registerSingleton<AuthRemoteDatasource>(authRemoteDatasource)
    ..registerSingleton<CowsDatasource>(cowsDatasource)
    ..registerSingleton<PoultryDatasource>(poultryDatasource)
    ..registerSingleton<CropsDatasource>(cropsDatasource)
    ..registerSingleton<InventoryDatasource>(inventoryDatasource)
    ..registerSingleton<LedgerDatasource>(ledgerDatasource)
    ..registerSingleton<DashboardDatasource>(dashboardDatasource)
    ..registerSingleton<AuthRepository>(authRepo)
    ..registerSingleton<CowsRepository>(cowsRepo)
    ..registerSingleton<PoultryRepository>(poultryRepo)
    ..registerSingleton<CropsRepository>(cropsRepo)
    ..registerSingleton<InventoryRepository>(inventoryRepo)
    ..registerSingleton<LedgerRepository>(ledgerRepo)
    ..registerSingleton<DashboardRepository>(dashboardRepo)
    ..registerLazySingleton(() => SignUpUseCase(repository: authRepo))
    ..registerLazySingleton(() => SignInUseCase(repository: authRepo))
    ..registerLazySingleton(() => SignOutUseCase(authRepository: authRepo))
    ..registerLazySingleton(() => GetProfileUseCase(repository: authRepo))
    ..registerLazySingleton(() => UpdateProfileUseCase(repository: authRepo))
    ..registerLazySingleton(() => GetFarmSettingsUseCase(repository: authRepo))
    ..registerLazySingleton(
      () => UpdateFarmSettingsUseCase(repository: authRepo),
    )
    ..registerLazySingleton(
      () => GetProfileImageBytesUseCase(repository: authRepo),
    )
    ..registerLazySingleton(() => IsSignedInUseCase(repository: authRepo))
    ..registerLazySingleton(() => ListCowsUseCase(repository: cowsRepo))
    ..registerLazySingleton(() => GetCowUseCase(repository: cowsRepo))
    ..registerLazySingleton(() => CreateCowUseCase(repository: cowsRepo))
    ..registerLazySingleton(() => UpdateCowUseCase(repository: cowsRepo))
    ..registerLazySingleton(() => ArchiveCowUseCase(repository: cowsRepo))
    ..registerLazySingleton(() => UploadCowImageUseCase(repository: cowsRepo))
    ..registerLazySingleton(() => GetCowImageBytesUseCase(repository: cowsRepo))
    ..registerLazySingleton(
      () => ListMilkProductionsUseCase(repository: cowsRepo),
    )
    ..registerLazySingleton(
      () => AddMilkProductionUseCase(repository: cowsRepo),
    )
    ..registerLazySingleton(
      () => UpdateMilkProductionUseCase(repository: cowsRepo),
    )
    ..registerLazySingleton(
      () => DeleteMilkProductionUseCase(repository: cowsRepo),
    )
    ..registerLazySingleton(() => ListCowFeedingsUseCase(repository: cowsRepo))
    ..registerLazySingleton(() => AddCowFeedingUseCase(repository: cowsRepo))
    ..registerLazySingleton(() => UpdateCowFeedingUseCase(repository: cowsRepo))
    ..registerLazySingleton(() => DeleteCowFeedingUseCase(repository: cowsRepo))
    ..registerLazySingleton(
      () => ListPoultryGroupsUseCase(repository: poultryRepo),
    )
    ..registerLazySingleton(
      () => GetPoultryGroupUseCase(repository: poultryRepo),
    )
    ..registerLazySingleton(
      () => CreatePoultryGroupUseCase(repository: poultryRepo),
    )
    ..registerLazySingleton(
      () => UpdatePoultryGroupUseCase(repository: poultryRepo),
    )
    ..registerLazySingleton(
      () => ArchivePoultryGroupUseCase(repository: poultryRepo),
    )
    ..registerLazySingleton(
      () => ListEggProductionsUseCase(repository: poultryRepo),
    )
    ..registerLazySingleton(
      () => AddEggProductionUseCase(repository: poultryRepo),
    )
    ..registerLazySingleton(
      () => UpdateEggProductionUseCase(repository: poultryRepo),
    )
    ..registerLazySingleton(
      () => DeleteEggProductionUseCase(repository: poultryRepo),
    )
    ..registerLazySingleton(
      () => ListPoultryFeedingsUseCase(repository: poultryRepo),
    )
    ..registerLazySingleton(
      () => AddPoultryFeedingUseCase(repository: poultryRepo),
    )
    ..registerLazySingleton(
      () => UpdatePoultryFeedingUseCase(repository: poultryRepo),
    )
    ..registerLazySingleton(
      () => DeletePoultryFeedingUseCase(repository: poultryRepo),
    )
    ..registerLazySingleton(() => ListCropNames(cropsRepo))
    ..registerLazySingleton(() => GetCropName(cropsRepo))
    ..registerLazySingleton(() => CreateCropName(cropsRepo))
    ..registerLazySingleton(() => UpdateCropName(cropsRepo))
    ..registerLazySingleton(() => ArchiveCropName(cropsRepo))
    ..registerLazySingleton(() => ListCropCycles(cropsRepo))
    ..registerLazySingleton(() => GetCropCycle(cropsRepo))
    ..registerLazySingleton(() => CreateCropCycle(cropsRepo))
    ..registerLazySingleton(() => UpdateCropCycle(cropsRepo))
    ..registerLazySingleton(() => ArchiveCropCycle(cropsRepo))
    ..registerLazySingleton(() => GetCropCycleSummary(cropsRepo))
    ..registerLazySingleton(() => ListCropExpenses(cropsRepo))
    ..registerLazySingleton(() => AddCropExpense(cropsRepo))
    ..registerLazySingleton(() => ListHarvests(cropsRepo))
    ..registerLazySingleton(() => AddHarvest(cropsRepo))
    ..registerLazySingleton(() => UpdateCropExpense(cropsRepo))
    ..registerLazySingleton(() => DeleteCropExpense(cropsRepo))
    ..registerLazySingleton(() => UpdateHarvest(cropsRepo))
    ..registerLazySingleton(() => DeleteHarvest(cropsRepo))
    ..registerLazySingleton(() => ListInventoryItems(inventoryRepo))
    ..registerLazySingleton(() => GetInventoryItem(inventoryRepo))
    ..registerLazySingleton(() => CreateInventoryItem(inventoryRepo))
    ..registerLazySingleton(() => UpdateInventoryItem(inventoryRepo))
    ..registerLazySingleton(() => ArchiveInventoryItem(inventoryRepo))
    ..registerLazySingleton(() => ListStockUpdates(inventoryRepo))
    ..registerLazySingleton(() => AddStockUpdate(inventoryRepo))
    ..registerLazySingleton(() => ListFertilizerStockUpdates(inventoryRepo))
    ..registerLazySingleton(() => ListLedgerEntries(ledgerRepo))
    ..registerLazySingleton(() => GetLedgerEntry(ledgerRepo))
    ..registerLazySingleton(() => CreateLedgerEntry(ledgerRepo))
    ..registerLazySingleton(() => UpdateLedgerEntry(ledgerRepo))
    ..registerLazySingleton(() => ArchiveLedgerEntry(ledgerRepo))
    ..registerLazySingleton(() => GetPeriodTotals(ledgerRepo))
    ..registerLazySingleton(() => GetLedgerSeries(ledgerRepo))
    ..registerLazySingleton(() => GetDashboardAggregates(dashboardRepo))
    ..registerFactory(() => SignInBloc(signInUseCase: getIt<SignInUseCase>()))
    ..registerSingleton(apiActivity)
    ..registerLazySingleton(() => LoadingCubit(apiActivity))
    ..registerLazySingleton(() => LocaleCubit())
    ..registerLazySingleton(
      () => SessionCubit(getIt<IsSignedInUseCase>(), getIt<SignOutUseCase>()),
    );
}

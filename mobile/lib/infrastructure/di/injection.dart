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
import 'package:mobile/domain/use_cases/crop/list_crop_names_use_case.dart';
import 'package:mobile/domain/use_cases/crop/get_crop_name_use_case.dart';
import 'package:mobile/domain/use_cases/crop/create_crop_name_use_case.dart';
import 'package:mobile/domain/use_cases/crop/update_crop_name_use_case.dart';
import 'package:mobile/domain/use_cases/crop/archive_crop_name_use_case.dart';
import 'package:mobile/domain/use_cases/crop/list_crop_cycles_use_case.dart';
import 'package:mobile/domain/use_cases/crop/get_crop_cycle_use_case.dart';
import 'package:mobile/domain/use_cases/crop/create_crop_cycle_use_case.dart';
import 'package:mobile/domain/use_cases/crop/update_crop_cycle_use_case.dart';
import 'package:mobile/domain/use_cases/crop/archive_crop_cycle_use_case.dart';
import 'package:mobile/domain/use_cases/crop/get_crop_cycle_summary_use_case.dart';
import 'package:mobile/domain/use_cases/crop/list_crop_expenses_use_case.dart';
import 'package:mobile/domain/use_cases/crop/add_crop_expense_use_case.dart';
import 'package:mobile/domain/use_cases/crop/list_harvests_use_case.dart';
import 'package:mobile/domain/use_cases/crop/add_harvest_use_case.dart';
import 'package:mobile/domain/use_cases/crop/update_crop_expense_use_case.dart';
import 'package:mobile/domain/use_cases/crop/delete_crop_expense_use_case.dart';
import 'package:mobile/domain/use_cases/crop/update_harvest_use_case.dart';
import 'package:mobile/domain/use_cases/crop/delete_harvest_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/list_inventory_items_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/get_inventory_item_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/create_inventory_item_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/update_inventory_item_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/archive_inventory_item_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/list_stock_updates_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/add_stock_update_use_case.dart';
import 'package:mobile/domain/use_cases/inventory/list_fertilizer_stock_updates_use_case.dart';
import 'package:mobile/domain/use_cases/ledger/list_ledger_entries_use_case.dart';
import 'package:mobile/domain/use_cases/ledger/get_ledger_entry_use_case.dart';
import 'package:mobile/domain/use_cases/ledger/create_ledger_entry_use_case.dart';
import 'package:mobile/domain/use_cases/ledger/update_ledger_entry_use_case.dart';
import 'package:mobile/domain/use_cases/ledger/archive_ledger_entry_use_case.dart';
import 'package:mobile/domain/use_cases/ledger/get_period_totals_use_case.dart';
import 'package:mobile/domain/use_cases/ledger/get_ledger_series_use_case.dart';
import 'package:mobile/domain/use_cases/dashboard/get_dashboard_aggregates_use_case.dart';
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
import 'package:mobile/presentation/auth/farm_settings/bloc/farm_settings_bloc.dart';
import 'package:mobile/presentation/auth/profile/bloc/profile_bloc.dart';
import 'package:mobile/presentation/auth/sign_in/bloc/sign_in_bloc.dart';
import 'package:mobile/presentation/auth/sign_up/bloc/sign_up_bloc.dart';
import 'package:mobile/presentation/cows/create/bloc/cow_create_bloc.dart';
import 'package:mobile/presentation/cows/detail/bloc/cow_detail_bloc.dart';
import 'package:mobile/presentation/cows/list/bloc/cows_list_bloc.dart';
import 'package:mobile/presentation/dashboard/bloc/dashboard_bloc.dart';
import 'package:mobile/presentation/crops/cycles/create/bloc/crop_cycle_create_bloc.dart';
import 'package:mobile/presentation/crops/cycles/detail/bloc/crop_cycle_detail_bloc.dart';
import 'package:mobile/presentation/crops/cycles/list/bloc/crop_cycles_list_bloc.dart';
import 'package:mobile/presentation/crops/names/create/bloc/crop_name_create_bloc.dart';
import 'package:mobile/presentation/crops/names/detail/bloc/crop_name_detail_bloc.dart';
import 'package:mobile/presentation/crops/names/list/bloc/crop_names_list_bloc.dart';
import 'package:mobile/presentation/inventory/create/bloc/inventory_create_bloc.dart';
import 'package:mobile/presentation/inventory/detail/bloc/inventory_detail_bloc.dart';
import 'package:mobile/presentation/inventory/list/bloc/inventory_list_bloc.dart';
import 'package:mobile/presentation/ledger/create/bloc/ledger_create_bloc.dart';
import 'package:mobile/presentation/ledger/detail/bloc/ledger_detail_bloc.dart';
import 'package:mobile/presentation/ledger/list/bloc/ledger_list_bloc.dart';
import 'package:mobile/presentation/poultry/create/bloc/poultry_create_bloc.dart';
import 'package:mobile/presentation/poultry/detail/bloc/poultry_detail_bloc.dart';
import 'package:mobile/presentation/poultry/list/bloc/poultry_list_bloc.dart';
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
    ..registerLazySingleton(() => ListCropNamesUseCase(repository: cropsRepo))
    ..registerLazySingleton(() => GetCropNameUseCase(repository: cropsRepo))
    ..registerLazySingleton(() => CreateCropNameUseCase(repository: cropsRepo))
    ..registerLazySingleton(() => UpdateCropNameUseCase(repository: cropsRepo))
    ..registerLazySingleton(() => ArchiveCropNameUseCase(repository: cropsRepo))
    ..registerLazySingleton(() => ListCropCyclesUseCase(repository: cropsRepo))
    ..registerLazySingleton(() => GetCropCycleUseCase(repository: cropsRepo))
    ..registerLazySingleton(() => CreateCropCycleUseCase(repository: cropsRepo))
    ..registerLazySingleton(() => UpdateCropCycleUseCase(repository: cropsRepo))
    ..registerLazySingleton(
      () => ArchiveCropCycleUseCase(repository: cropsRepo),
    )
    ..registerLazySingleton(
      () => GetCropCycleSummaryUseCase(repository: cropsRepo),
    )
    ..registerLazySingleton(
      () => ListCropExpensesUseCase(repository: cropsRepo),
    )
    ..registerLazySingleton(() => AddCropExpenseUseCase(repository: cropsRepo))
    ..registerLazySingleton(() => ListHarvestsUseCase(repository: cropsRepo))
    ..registerLazySingleton(() => AddHarvestUseCase(repository: cropsRepo))
    ..registerLazySingleton(
      () => UpdateCropExpenseUseCase(repository: cropsRepo),
    )
    ..registerLazySingleton(
      () => DeleteCropExpenseUseCase(repository: cropsRepo),
    )
    ..registerLazySingleton(() => UpdateHarvestUseCase(repository: cropsRepo))
    ..registerLazySingleton(() => DeleteHarvestUseCase(repository: cropsRepo))
    ..registerLazySingleton(
      () => ListInventoryItemsUseCase(repository: inventoryRepo),
    )
    ..registerLazySingleton(
      () => GetInventoryItemUseCase(repository: inventoryRepo),
    )
    ..registerLazySingleton(
      () => CreateInventoryItemUseCase(repository: inventoryRepo),
    )
    ..registerLazySingleton(
      () => UpdateInventoryItemUseCase(repository: inventoryRepo),
    )
    ..registerLazySingleton(
      () => ArchiveInventoryItemUseCase(repository: inventoryRepo),
    )
    ..registerLazySingleton(
      () => ListStockUpdatesUseCase(repository: inventoryRepo),
    )
    ..registerLazySingleton(
      () => AddStockUpdateUseCase(repository: inventoryRepo),
    )
    ..registerLazySingleton(
      () => ListFertilizerStockUpdatesUseCase(repository: inventoryRepo),
    )
    ..registerLazySingleton(
      () => ListLedgerEntriesUseCase(repository: ledgerRepo),
    )
    ..registerLazySingleton(() => GetLedgerEntryUseCase(repository: ledgerRepo))
    ..registerLazySingleton(
      () => CreateLedgerEntryUseCase(repository: ledgerRepo),
    )
    ..registerLazySingleton(
      () => UpdateLedgerEntryUseCase(repository: ledgerRepo),
    )
    ..registerLazySingleton(
      () => ArchiveLedgerEntryUseCase(repository: ledgerRepo),
    )
    ..registerLazySingleton(
      () => GetPeriodTotalsUseCase(repository: ledgerRepo),
    )
    ..registerLazySingleton(
      () => GetLedgerSeriesUseCase(repository: ledgerRepo),
    )
    ..registerLazySingleton(
      () => GetDashboardAggregatesUseCase(repository: dashboardRepo),
    )
    ..registerFactory(() => SignInBloc(signInUseCase: getIt<SignInUseCase>()))
    ..registerFactory(() => SignUpBloc(signUpUseCase: getIt<SignUpUseCase>()))
    ..registerFactory(
      () => ProfileBloc(
        getProfileUseCase: getIt<GetProfileUseCase>(),
        getProfileImageBytesUseCase: getIt<GetProfileImageBytesUseCase>(),
        updateProfileUseCase: getIt<UpdateProfileUseCase>(),
      ),
    )
    ..registerFactory(
      () => FarmSettingsBloc(
        getFarmSettingsUseCase: getIt<GetFarmSettingsUseCase>(),
        updateFarmSettingsUseCase: getIt<UpdateFarmSettingsUseCase>(),
      ),
    )
    ..registerFactory(
      () => CowsListBloc(listCowsUseCase: getIt<ListCowsUseCase>()),
    )
    ..registerFactory(
      () => CowCreateBloc(
        createCowUseCase: getIt<CreateCowUseCase>(),
        uploadCowImageUseCase: getIt<UploadCowImageUseCase>(),
      ),
    )
    ..registerFactory(
      () => CowDetailBloc(
        getCowUseCase: getIt<GetCowUseCase>(),
        updateCowUseCase: getIt<UpdateCowUseCase>(),
        uploadCowImageUseCase: getIt<UploadCowImageUseCase>(),
        archiveCowUseCase: getIt<ArchiveCowUseCase>(),
        listMilkProductionsUseCase: getIt<ListMilkProductionsUseCase>(),
        addMilkProductionUseCase: getIt<AddMilkProductionUseCase>(),
        updateMilkProductionUseCase: getIt<UpdateMilkProductionUseCase>(),
        deleteMilkProductionUseCase: getIt<DeleteMilkProductionUseCase>(),
        listCowFeedingsUseCase: getIt<ListCowFeedingsUseCase>(),
        addCowFeedingUseCase: getIt<AddCowFeedingUseCase>(),
        updateCowFeedingUseCase: getIt<UpdateCowFeedingUseCase>(),
        deleteCowFeedingUseCase: getIt<DeleteCowFeedingUseCase>(),
        getCowImageBytesUseCase: getIt<GetCowImageBytesUseCase>(),
      ),
    )
    ..registerFactory(
      () => PoultryListBloc(
        listPoultryGroupsUseCase: getIt<ListPoultryGroupsUseCase>(),
      ),
    )
    ..registerFactory(
      () => PoultryCreateBloc(
        createPoultryGroupUseCase: getIt<CreatePoultryGroupUseCase>(),
      ),
    )
    ..registerFactory(
      () => PoultryDetailBloc(
        getPoultryGroupUseCase: getIt<GetPoultryGroupUseCase>(),
        updatePoultryGroupUseCase: getIt<UpdatePoultryGroupUseCase>(),
        archivePoultryGroupUseCase: getIt<ArchivePoultryGroupUseCase>(),
        listEggProductionsUseCase: getIt<ListEggProductionsUseCase>(),
        addEggProductionUseCase: getIt<AddEggProductionUseCase>(),
        updateEggProductionUseCase: getIt<UpdateEggProductionUseCase>(),
        deleteEggProductionUseCase: getIt<DeleteEggProductionUseCase>(),
        listPoultryFeedingsUseCase: getIt<ListPoultryFeedingsUseCase>(),
        addPoultryFeedingUseCase: getIt<AddPoultryFeedingUseCase>(),
        updatePoultryFeedingUseCase: getIt<UpdatePoultryFeedingUseCase>(),
        deletePoultryFeedingUseCase: getIt<DeletePoultryFeedingUseCase>(),
      ),
    )
    ..registerFactory(
      () => CropNamesListBloc(
        listCropNamesUseCase: getIt<ListCropNamesUseCase>(),
      ),
    )
    ..registerFactory(
      () => CropNameCreateBloc(
        createCropNameUseCase: getIt<CreateCropNameUseCase>(),
      ),
    )
    ..registerFactory(
      () => CropNameDetailBloc(
        getCropNameUseCase: getIt<GetCropNameUseCase>(),
        updateCropNameUseCase: getIt<UpdateCropNameUseCase>(),
        archiveCropNameUseCase: getIt<ArchiveCropNameUseCase>(),
      ),
    )
    ..registerFactory(
      () => CropCyclesListBloc(
        listCropNamesUseCase: getIt<ListCropNamesUseCase>(),
        listCropCyclesUseCase: getIt<ListCropCyclesUseCase>(),
      ),
    )
    ..registerFactory(
      () => CropCycleCreateBloc(
        listCropNamesUseCase: getIt<ListCropNamesUseCase>(),
        createCropCycleUseCase: getIt<CreateCropCycleUseCase>(),
      ),
    )
    ..registerFactory(
      () => CropCycleDetailBloc(
        getCropCycleUseCase: getIt<GetCropCycleUseCase>(),
        listCropNamesUseCase: getIt<ListCropNamesUseCase>(),
        getCropCycleSummaryUseCase: getIt<GetCropCycleSummaryUseCase>(),
        listCropExpensesUseCase: getIt<ListCropExpensesUseCase>(),
        listHarvestsUseCase: getIt<ListHarvestsUseCase>(),
        updateCropCycleUseCase: getIt<UpdateCropCycleUseCase>(),
        archiveCropCycleUseCase: getIt<ArchiveCropCycleUseCase>(),
        addCropExpenseUseCase: getIt<AddCropExpenseUseCase>(),
        updateCropExpenseUseCase: getIt<UpdateCropExpenseUseCase>(),
        deleteCropExpenseUseCase: getIt<DeleteCropExpenseUseCase>(),
        addHarvestUseCase: getIt<AddHarvestUseCase>(),
        updateHarvestUseCase: getIt<UpdateHarvestUseCase>(),
        deleteHarvestUseCase: getIt<DeleteHarvestUseCase>(),
      ),
    )
    ..registerFactory(
      () => InventoryListBloc(
        listInventoryItemsUseCase: getIt<ListInventoryItemsUseCase>(),
        listFertilizerStockUpdatesUseCase:
            getIt<ListFertilizerStockUpdatesUseCase>(),
      ),
    )
    ..registerFactory(
      () => InventoryCreateBloc(
        createInventoryItemUseCase: getIt<CreateInventoryItemUseCase>(),
      ),
    )
    ..registerFactory(
      () => InventoryDetailBloc(
        getInventoryItemUseCase: getIt<GetInventoryItemUseCase>(),
        listStockUpdatesUseCase: getIt<ListStockUpdatesUseCase>(),
        updateInventoryItemUseCase: getIt<UpdateInventoryItemUseCase>(),
        archiveInventoryItemUseCase: getIt<ArchiveInventoryItemUseCase>(),
        addStockUpdateUseCase: getIt<AddStockUpdateUseCase>(),
      ),
    )
    ..registerFactory(
      () => LedgerListBloc(
        listLedgerEntriesUseCase: getIt<ListLedgerEntriesUseCase>(),
        getPeriodTotalsUseCase: getIt<GetPeriodTotalsUseCase>(),
        getLedgerSeriesUseCase: getIt<GetLedgerSeriesUseCase>(),
      ),
    )
    ..registerFactory(
      () => LedgerCreateBloc(
        createLedgerEntryUseCase: getIt<CreateLedgerEntryUseCase>(),
      ),
    )
    ..registerFactory(
      () => LedgerDetailBloc(
        getLedgerEntryUseCase: getIt<GetLedgerEntryUseCase>(),
        updateLedgerEntryUseCase: getIt<UpdateLedgerEntryUseCase>(),
        archiveLedgerEntryUseCase: getIt<ArchiveLedgerEntryUseCase>(),
      ),
    )
    ..registerFactory(
      () => DashboardBloc(
        getDashboardAggregatesUseCase: getIt<GetDashboardAggregatesUseCase>(),
      ),
    )
    ..registerSingleton(apiActivity)
    ..registerLazySingleton(() => LoadingCubit(apiActivity))
    ..registerLazySingleton(() => LocaleCubit())
    ..registerLazySingleton(
      () => SessionCubit(getIt<IsSignedInUseCase>(), getIt<SignOutUseCase>()),
    );
}

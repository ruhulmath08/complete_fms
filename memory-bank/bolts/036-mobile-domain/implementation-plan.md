---
stage: plan
bolt: 036-mobile-domain
created: "2026-12-01T09:33:12Z"
---

# Implementation Plan: 001-mobile-domain

## Objective

Split crop, inventory, ledger, and dashboard use cases into one `*UseCase` file each that returns `Result`. Pages stay widgets and fold that result so the same success value and the same failure message remain. Bloc extraction waits for the presentation bolts.

## Stories In Scope

- `004-split-crop-use-cases`
- `005-split-inventory-use-cases`
- `006-split-ledger-and-dashboard-use-cases`

## Deliverables

- Nineteen crop files under `mobile/lib/domain/use_cases/crop/`, one per class now in `crops_usecases.dart`: `ListCropNames`, `GetCropName`, `CreateCropName`, `UpdateCropName`, `ArchiveCropName`, `ListCropCycles`, `GetCropCycle`, `CreateCropCycle`, `UpdateCropCycle`, `ArchiveCropCycle`, `GetCropCycleSummary`, `ListCropExpenses`, `AddCropExpense`, `UpdateCropExpense`, `DeleteCropExpense`, `ListHarvests`, `AddHarvest`, `UpdateHarvest`, `DeleteHarvest`. Each becomes `{Name}UseCase` in `{snake_name}_use_case.dart`.
- Eight inventory files under `mobile/lib/domain/use_cases/inventory/`: `ListInventoryItems`, `GetInventoryItem`, `CreateInventoryItem`, `UpdateInventoryItem`, `ArchiveInventoryItem`, `ListStockUpdates`, `AddStockUpdate`, `ListFertilizerStockUpdates`.
- Seven ledger files under `mobile/lib/domain/use_cases/ledger/`: `ListLedgerEntries`, `GetLedgerEntry`, `CreateLedgerEntry`, `UpdateLedgerEntry`, `ArchiveLedgerEntry`, `GetPeriodTotals`, `GetLedgerSeries`.
- One dashboard file: `get_dashboard_aggregates_use_case.dart` (`GetDashboardAggregatesUseCase`).
- Deletion of `crops_usecases.dart`, `inventory_usecases.dart`, `ledger_usecases.dart`, and `dashboard_usecases.dart`.
- GetIt registrations swapped to the new types as lazy singletons with a named `repository` argument. Auth, cow, and poultry registrations stay as bolt 035 left them.
- Call sites updated so `flutter analyze` passes. Each site folds `Result`. Success still uses the same value. Failure still shows `failure.message`.
- Crop call sites: `crop_names_list_page.dart`, `crop_name_create_page.dart`, `crop_name_detail_page.dart`, `crop_cycles_list_page.dart`, `crop_cycle_create_page.dart`, `crop_cycle_detail_page.dart`.
- Inventory call sites: `inventory_list_page.dart`, `inventory_create_page.dart`, `inventory_detail_page.dart`, `fertilizer_stock_table.dart`.
- Ledger call sites: `ledger_list_page.dart`, `ledger_create_page.dart`, `ledger_detail_page.dart`.
- Dashboard call site: `dashboard_page.dart`.
- Test mocks that implement the old classes updated to the new types and to return `Result`: `crop_cycle_detail_page_test.dart`, `fertilizer_stock_table_test.dart`, `ledger_list_page_test.dart`, `dashboard_page_test.dart`. A mock that throws `Failure` today returns `Err` with that same failure. Assertions stay the same.

## Dependencies

- Bolt `035-mobile-domain` is complete. Auth, cow, and poultry use cases already return `Result`.
- `CropsRepository`, `InventoryRepository`, `LedgerRepository`, and `DashboardRepository` return entities or `void` and throw `Failure`. These use cases catch `Failure` and return `Err`, and wrap a value in `Success`. `DeleteCropExpense` and `DeleteHarvest` return `Result<Unit>`.
- Existing pages catch `Failure` today. They must fold `Result` in this bolt or the project will not compile. That edit does not add a Bloc.
- Four existing widget tests construct the old classes. They must change with the rename or they will not compile.
- No new package. No API change.

## Technical Approach

1. Add each use case as one public class. The constructor takes the repository as a named `required` argument named `repository`. Keep the current `call` arguments.
2. Wrap the existing repository call. A thrown `Failure` becomes `Err` with that same failure. A returned value becomes `Success`. A `void` delete awaits the repository, then returns success with the shared empty unit value.
3. Register the new types in `injection.dart` and remove the old registrations.
4. On each listed page and on `fertilizer_stock_table.dart`, replace `try` / `on Failure` around these use cases with `Result.when`. Keep the current setState, navigation, dialogs, and saving-flag cleanup.
5. Point the four widget tests at the new types. Success stubs return `Success` of the same entity. The dashboard failure stub returns `Err` instead of throwing.
6. Do not edit sign-in, auth, cow, or poultry use cases. Do not edit entity files, repository signatures, mappers, datasources, l10n, shared widgets, routes, or the app-wide cubits.

## Acceptance Criteria

- [ ] `crops_usecases.dart`, `inventory_usecases.dart`, `ledger_usecases.dart`, and `dashboard_usecases.dart` are deleted
- [ ] Each former class is one public `*UseCase` in its own file and returns `Result`
- [ ] A thrown `Failure` becomes `Err` with the same message. A value becomes `Success`. Deletes return `Result<Unit>`
- [ ] No presentation file imports a deleted `*_usecases.dart` file
- [ ] The four widget tests compile against the new types and keep the same assertions
- [ ] `flutter analyze` in `mobile/` reports no issues in the files this bolt changes
- [ ] Existing mobile tests that this bolt changes still pass
- [ ] No file under `web/` or `backend/` changes

## Out of Scope

- Blocs and page-folder moves
- Auth, cow, and poultry use cases
- Repository signature rewrites and mapper restyles
- Entity file splits
- Local datasources, l10n, shared widgets, route paths, and the three app-wide cubits
- The pre-existing analyzer infos and the Bangla localization failures recorded on bolt 035

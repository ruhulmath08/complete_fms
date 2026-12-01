---
stage: plan
bolt: 039-mobile-presentation
created: "2026-12-01T10:45:00Z"
---

# Implementation Plan: 003-mobile-presentation

## Objective

Move the nine crop-name, crop-cycle, and inventory pages onto the sign-in presentation shape. Each page gets its own flow folder, a Bloc that folds `Result`, and a GetIt factory. The farm owner still sees the same screens, fields, and outcomes.

## Stories In Scope

- `004-crop-name-pages-bloc`: crop-name list, create, and detail
- `005-crop-cycle-pages-bloc`: crop-cycle list, create, and detail
- `006-inventory-pages-bloc`: inventory list, create, and detail

## Deliverables

Nine flow folders, each with a page file and a `bloc/` folder whose event and state files are `part`s of the bloc file, matching `presentation/auth/sign_in`:

- `presentation/crops/names/list/`
- `presentation/crops/names/create/`
- `presentation/crops/names/detail/`
- `presentation/crops/cycles/list/`
- `presentation/crops/cycles/create/`
- `presentation/crops/cycles/detail/`
- `presentation/inventory/list/`
- `presentation/inventory/create/`
- `presentation/inventory/detail/`

`CropNameFormFields` stays in `presentation/crops/widgets/` because create and detail both use it. `CropCycleFormFields` stays there for the same reason. `InventoryItemFormFields` stays in `presentation/inventory/widgets/` because list, create, and detail use it. Shared widgets under `presentation/shared/widgets/` stay there.

`FertilizerStockTable` moves to `presentation/inventory/list/widgets/` because only the inventory list uses it. It stops calling `ListFertilizerStockUpdatesUseCase`. The inventory list Bloc loads that page with the same limit and offset, including the reload the list triggers today. The table still shows the same rows, error, and pagination controls.

`injection.dart` registers each new Bloc with `registerFactory`. `app_router.dart` updates imports only. Route paths, page constructors, and arguments stay the same. The old `pages/` files for these nine screens are removed after the move.

Two existing tests follow the move. `crop_cycle_detail_page_test.dart` updates its page import and registers `CropCycleDetailBloc` so the page resolves the same mocked use cases. `fertilizer_stock_table_test.dart` updates its import and drives the fertilizer load through the list Bloc. Both tests still cover the same rows and actions.

## Dependencies

- Bolt `038-mobile-presentation` is complete. Auth, cow, and poultry pages already use this Bloc shape.
- Crop and inventory use cases already return `Result`.
- No new package. No API change. No l10n change.

## Technical Approach

1. Keep each public page class name. The page widget is a `StatelessWidget` when it only provides the Bloc, and a `StatefulWidget` when it still owns text controllers or edit mode. The page file may call `getIt` only for its Bloc.
2. Give each current load and submit its own event. The Bloc calls the same use case with the same arguments and folds `Result`. Success keeps today's value and navigation. Failure keeps `failure.message`. A chained load stops on the first `Err` and does not apply a partial success. The crop-cycle detail load still requires the cycle, archived-inclusive names, summary, expenses, and harvests, in that order. The cycle list still loads names before cycles. Saving and busy flags still clear.
3. Leave form validation and the strings it shows where they are today.
4. Leave `presentation/auth/sign_in/`, the pages from bolt 038, ledger, dashboard, `SessionCubit`, `LocaleCubit`, `LoadingCubit`, theme, and `mobile/lib/l10n` untouched. Story `009-preserve-routes-copy-and-shell` stays in bolt 040. This bolt still keeps the routes and copy of the nine pages it moves.

## Acceptance Criteria

- [ ] Each of the nine pages has a flow folder with a page file and a `bloc/` folder of event, state, and bloc
- [ ] Each page widget is a `StatelessWidget` or a `StatefulWidget`
- [ ] No in-scope page file calls `getIt` for a use case or a repository
- [ ] Each user action that calls a use case today is handled by that page's Bloc with the same arguments
- [ ] Each new Bloc is registered with `registerFactory`
- [ ] Shared widgets are imported, and `CropNameFormFields`, `CropCycleFormFields`, and `InventoryItemFormFields` stay in their feature `widgets/` folders
- [ ] `presentation/auth/sign_in` and the bolt 038 pages are unchanged
- [ ] `AppRoutes` paths are unchanged, and no file under `mobile/lib/l10n` changes
- [ ] `flutter analyze` in `mobile/` reports no new issues in files this bolt changes
- [ ] The crop-cycle detail test and the fertilizer stock test still pass
- [ ] No files under `web/` or `backend/` change

## Out of Scope

- Sign-in, auth, cow, and poultry flows already moved in bolt 038
- Ledger and dashboard pages
- App-wide cubits, theme, and localization
- New screens, copy, or visual design
- Repository, mapper, datasource, and use-case edits
- The four pre-existing analyzer infos and the eight pre-existing test failures

---
stage: plan
bolt: 040-mobile-presentation
created: "2026-12-01T11:20:00Z"
---

# Implementation Plan: 003-mobile-presentation

## Objective

Move the ledger list, ledger create, ledger detail, and dashboard pages onto the sign-in presentation shape. Each page gets its own flow folder, a Bloc that folds `Result`, and a GetIt factory. Then check that routes, copy, and the app shell are unchanged. The farm owner still sees the same screens, fields, and outcomes.

## Stories In Scope

- `007-ledger-pages-bloc`: ledger list, create, and detail
- `008-dashboard-page-bloc`: dashboard
- `009-preserve-routes-copy-and-shell`: routes, copy, shell cubits, analyzer, and the existing suite

## Deliverables

Four flow folders, each with a page file and a `bloc/` folder whose event and state files are `part`s of the bloc file, matching `presentation/auth/sign_in`:

- `presentation/ledger/list/`
- `presentation/ledger/create/`
- `presentation/ledger/detail/`
- `presentation/dashboard/`

Keep the public class names: `LedgerListPage`, `LedgerCreatePage`, `LedgerDetailPage`, and `DashboardPage`.

`LedgerEntryFormFields` stays in `presentation/ledger/widgets/` because the list uses its labels and create and detail use the form. `LedgerSeriesChart` stays there too. It only draws a series the list Bloc already loaded, so it does not move and it does not call a use case. Shared widgets under `presentation/shared/widgets/` stay there, including the dashboard language selector and series chart.

`injection.dart` registers the four new Blocs with `registerFactory`, after the inventory factories. `app_router.dart` updates imports only. Paths and constructors stay: `const LedgerListPage()`, `const LedgerCreatePage()`, `LedgerDetailPage(entryId:)`, and `const DashboardPage()`. The old `ledger/pages/` and `dashboard/pages/` files are removed after the move.

Two existing tests follow the move. `ledger_list_page_test.dart` updates its page import and registers `LedgerListBloc` with the same mocked list, totals, and series use cases. `dashboard_page_test.dart` updates its page import and registers `DashboardBloc` with the same mocked aggregates use case. Both tests keep their current assertions.

## Dependencies

- Bolt `039-mobile-presentation` is complete. Crop and inventory pages already use this Bloc shape.
- Ledger and dashboard use cases already return `Result`.
- No new package. No API change. No l10n change.

## Technical Approach

1. Keep each public page class name. The page widget is a `StatelessWidget` when it only provides the Bloc, and a `StatefulWidget` when it still owns text controllers, edit mode, or a date picker. The page file may call `getIt` only for its Bloc.
2. Give each current load and submit its own event. The Bloc calls the same use case with the same arguments and folds `Result`. Success keeps today's value and navigation. Failure keeps `failure.message`. A chained load stops on the first `Err` and does not apply a partial success. Saving and busy flags still clear.
3. Ledger list still loads entries, then period totals, then the series, in that order. Entries and totals use the trimmed from and to dates. The series call still uses `normalizeRange` and `grainForRange`, and it is not sent if entries or totals failed. A later failure does not clear entries, totals, or a series that already loaded. The month bounds that fill the date fields stay on the page. The archived switch, Apply, pull-to-refresh, and returning from create or detail all reload with the current dates and archived flag.
4. Ledger create still navigates to the new entry on success. Ledger detail still hydrates the form on load, leaves edit mode and reloads after a successful save, and reloads after archive without forcing edit mode off.
5. Dashboard still owns the period chips, the from and to fields, and the date picker. The page computes the period range, including a custom range through `normalizeRange` and `grainForRange`, and the Bloc requests aggregates with that from, to, and grain. A newer request still discards an older response. The language selector stays on the page and still uses `LocaleCubit`.
6. Leave form validation and the strings it shows where they are today.
7. Story 009 is a check, not a new screen. After the move, confirm `AppRoutes` paths are unchanged, no file under `mobile/lib/l10n` changed, `SessionCubit`, `LocaleCubit`, and `LoadingCubit` are unchanged, and no file under `web/` or `backend/` changed. `flutter analyze` in `mobile/` should add no issues beyond the four infos already accepted on bolts 035 through 039. The existing suite should still be 74 passed and 8 failed, with edits only for the moved page imports and the two Bloc factories. The report will mark the literal analyzer-exit-0 and full-suite checks the same way those earlier bolts did.

## Acceptance Criteria

- [ ] Ledger list, ledger create, ledger detail, and dashboard each have a flow folder with a page file and a `bloc/` folder of event, state, and bloc
- [ ] Each page widget is a `StatelessWidget` or a `StatefulWidget`
- [ ] No in-scope page file calls `getIt` for a use case or a repository
- [ ] Each user action that calls a use case today is handled by that page's Bloc with the same arguments
- [ ] Each new Bloc is registered with `registerFactory`
- [ ] `LedgerEntryFormFields` and `LedgerSeriesChart` stay in `presentation/ledger/widgets/`, and shared widgets are imported rather than copied
- [ ] `AppRoutes` paths are unchanged, and no file under `mobile/lib/l10n` changes
- [ ] `SessionCubit`, `LocaleCubit`, and `LoadingCubit` are unchanged
- [ ] `flutter analyze` in `mobile/` reports no new issues in files this bolt changes
- [ ] The ledger list test and the dashboard test still make the same assertions after their import and Bloc registration updates
- [ ] No files under `web/` or `backend/` change

## Out of Scope

- Sign-in and the pages already moved in bolts 038 and 039
- App-wide cubit, theme, and localization edits
- New screens, copy, or visual design
- Repository, mapper, datasource, and use-case edits
- Fixing the four pre-existing analyzer infos or the eight pre-existing test failures

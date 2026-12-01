---
stage: implement
bolt: 040-mobile-presentation
created: "2026-12-01T11:30:00Z"
---

## Implementation Walkthrough: 003-mobile-presentation

### Summary

Ledger list, ledger create, ledger detail, and the dashboard now follow the sign-in presentation shape. Each page lives in its own flow folder, provides a Bloc from GetIt, and lets that Bloc call the use cases and fold Result. The screens still collect the same fields and show the same success and failure outcomes.

### Structure Overview

Four flow folders each contain a page and a `bloc/` folder whose event and state files are parts of the bloc file. The page widget is stateless when it only provides the Bloc. It stays stateful when it still owns text controllers, edit mode, or the dashboard date picker. GetIt on a page resolves only that page's Bloc.

Ledger form fields and the ledger series chart stay in the shared ledger widgets folder. The chart only draws a series the list Bloc already loaded. Shared widgets stay shared, including the dashboard language selector and series chart.

### Completed Work

- [x] `mobile/lib/presentation/ledger/list/` - Ledger list page and Bloc. Entries, period totals, and the series still load in that order, and a failure stops the chain.
- [x] `mobile/lib/presentation/ledger/create/` - Ledger create page and Bloc. Success still opens the new entry.
- [x] `mobile/lib/presentation/ledger/detail/` - Ledger detail page and Bloc for load, save, and archive. Save still leaves edit mode and reloads. Archive still reloads without forcing edit mode off.
- [x] `mobile/lib/presentation/dashboard/` - Dashboard page and Bloc. The page still owns the period chips, date fields, and date picker. A newer request still discards an older response.
- [x] `mobile/lib/infrastructure/di/injection.dart` - Factory registration for the four Blocs, added after the inventory factories.
- [x] `mobile/lib/infrastructure/router/app_router.dart` - Import paths for the moved pages. Route paths and arguments are unchanged.
- [x] `mobile/test/presentation/ledger/ledger_list_page_test.dart` - Import follows the moved page, and the test registers the list Bloc from the same mocked use cases.
- [x] `mobile/test/presentation/dashboard/dashboard_page_test.dart` - Import follows the moved page, and the test registers the dashboard Bloc from the same mocked use case.

### Key Decisions

- **Controllers stay on the page**: Create, detail, list dates, and the dashboard period stay on the widget that already owned them. The Bloc owns the use-case call.
- **Ledger chain stops on the first failure**: Entries load before totals, and totals load before the series. The series call still uses the normalized range and grain. A later failure does not clear data that already loaded.
- **Dashboard overlap stays**: Period changes can overlap. The Bloc drops a response when a newer request has already started, and it keeps the previous charts while a reload is in flight.
- **Behavior guard is the next stage**: This implement did not edit localization, `AppRoutes` paths, or the three app-wide cubit classes. The test stage records that check.

### Deviations from Plan

None.

### Dependencies Added

None.

### Developer Notes

`flutter analyze` in `mobile/` still exits 1 with the same four pre-existing infos. This bolt added no analyzer issues. The ledger list tests passed. The dashboard tests that are not the pre-existing chart-label and Bangla failures also passed. The full suite is the next stage. The previous `ledger/pages` and `dashboard/pages` files are removed.

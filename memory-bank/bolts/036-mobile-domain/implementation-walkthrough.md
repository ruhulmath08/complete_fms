---
stage: implement
bolt: 036-mobile-domain
created: 2026-12-01T09:38:03Z
---

## Implementation Walkthrough: 001-mobile-domain

### Summary

Crop, inventory, ledger, and dashboard use cases now live in one class per file and return Result. Pages and the fertilizer stock table fold that result and still show the same failure message. The four bundled files are gone. The four widget tests that named the old classes now return Result.

### Structure Overview

New use cases sit in the existing crop, inventory, ledger, and dashboard use-case folders. GetIt registers each as a lazy singleton with a named repository. Auth, cow, and poultry registrations from bolt 035 are unchanged. Pages stay stateful widgets. Blocs are still later bolts.

### Completed Work

- [x] Nineteen crop use-case files under `mobile/lib/domain/use_cases/crop/` — names, cycles, summary, expenses, and harvests
- [x] Eight inventory use-case files under `mobile/lib/domain/use_cases/inventory/` — items, stock updates, and fertilizer stock
- [x] Seven ledger use-case files under `mobile/lib/domain/use_cases/ledger/` — entries, period totals, and series
- [x] `mobile/lib/domain/use_cases/dashboard/get_dashboard_aggregates_use_case.dart` — dashboard aggregates
- [x] Deleted `crops_usecases.dart`, `inventory_usecases.dart`, `ledger_usecases.dart`, and `dashboard_usecases.dart`
- [x] `mobile/lib/infrastructure/di/injection.dart` — registers the new use cases
- [x] Crop list, create, and detail pages — fold the new results
- [x] Inventory list, create, and detail pages, plus `fertilizer_stock_table.dart` — fold the new results
- [x] Ledger list, create, and detail pages — fold the new results
- [x] `mobile/lib/presentation/dashboard/pages/dashboard_page.dart` — folds the aggregates result
- [x] `crop_cycle_detail_page_test.dart`, `fertilizer_stock_table_test.dart`, `ledger_list_page_test.dart`, and `dashboard_page_test.dart` — mocks return Result

### Key Decisions

- **Wrap in the use case**: These repositories still throw. The use case catches that and returns Err so pages keep the same message.
- **Empty deletes**: Expense and harvest deletes return success with the shared empty unit value.
- **Fold at current pages**: Chained loads stop after the first Err and do not apply a partial success. Saving flags still clear.
- **Tests follow the new type**: Success stubs wrap the same entity. The dashboard failure stub returns Err instead of throwing.

### Deviations from Plan

None. A formatter pass also touched three form-field widgets. Those formatting-only edits were restored.

### Dependencies Added

None.

### Developer Notes

`flutter analyze` in `mobile/` still reports the same four infos in the ledger datasource and generated localizations. No issues were reported in the files this bolt changed. The four updated widget tests finished 12 passed and 2 failed. The failures are the existing dashboard week-chart label and Bangla label tests. Formal test stage is still waiting on approval of this implement stage.

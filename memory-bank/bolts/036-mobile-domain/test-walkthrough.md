---
stage: test
bolt: 036-mobile-domain
created: 2026-12-01T09:40:00Z
---

## Test Report: 001-mobile-domain

### Summary

- **Tests**: 74/82 passed
- **Coverage**: not measured

### Test Files

- [x] `mobile/test/presentation/crops/crop_cycle_detail_page_test.dart` — crop cycle load, edit, and delete
- [x] `mobile/test/presentation/inventory/fertilizer_stock_table_test.dart` — fertilizer stock rows and empty state
- [x] `mobile/test/presentation/ledger/ledger_list_page_test.dart` — ledger totals and series chart
- [x] Existing domain, data, and presentation tests outside localization and the two dashboard failures — passed
- [ ] `mobile/test/l10n/cows_l10n_test.dart` — Bangla cow strings
- [ ] `mobile/test/l10n/crops_l10n_test.dart` — Bangla crop strings
- [ ] `mobile/test/l10n/inventory_l10n_test.dart` — Bangla inventory strings
- [ ] `mobile/test/l10n/ledger_l10n_test.dart` — Bangla ledger strings
- [ ] `mobile/test/l10n/ops_calc_l10n_test.dart` — Bangla operations strings
- [ ] `mobile/test/l10n/poultry_l10n_test.dart` — Bangla poultry strings
- [ ] `mobile/test/presentation/dashboard/dashboard_page_test.dart` — week-chart label and Bangla labels still fail; the failure-message, date-picker, and period tests pass

### Acceptance Criteria Validation

- ✅ **Bundled use-case files deleted**: `crops_usecases.dart`, `inventory_usecases.dart`, `ledger_usecases.dart`, and `dashboard_usecases.dart` are gone
- ✅ **One use case per file**: each former class is its own public use case and returns Result
- ✅ **Result mapping**: a thrown failure becomes Err, a value becomes Success, and the two deletes return the empty success unit
- ✅ **No deleted imports**: presentation no longer imports the deleted bundles
- ✅ **Updated widget tests**: crop, fertilizer, and ledger tests pass with the new types. The dashboard failure stub returns Err and that test passes
- ❌ **Analyzer exit 0**: `flutter analyze` in `mobile/` exits 1 with four infos
- ❌ **Existing suite passes**: 8 tests fail
- ✅ **Web and backend untouched**: this commit changes neither tree

### Issues Found

`flutter analyze` reports the same two null-aware infos in `ledger_datasource_impl.dart` and two deprecation infos in generated `app_localizations.dart`. Those files are not in this bolt.

Six localization tests fail because the Bangla locale is not supported by the current Material and Cupertino localization delegates. Two dashboard tests fail: the week-chart test looks for a cow chart label the app does not render, and the Bangla dashboard test hits the same missing Bangla material localizations. Those failures were already present before this bolt.

### Notes

Formal bolt completion is waiting on this report. The analyzer and the eight failures sit outside the behavior this bolt changed.

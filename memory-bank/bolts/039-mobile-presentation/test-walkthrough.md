---
stage: test
bolt: 039-mobile-presentation
created: "2026-12-01T11:11:00Z"
---

## Test Report: 003-mobile-presentation

### Summary

- **Tests**: 74/82 passed
- **Coverage**: not measured

### Test Files

- [x] `mobile/test/presentation/crops/crop_cycle_detail_page_test.dart` — crop cycle detail after the move
- [x] `mobile/test/presentation/inventory/fertilizer_stock_table_test.dart` — fertilizer history through the inventory list Bloc
- [x] Existing domain, data, and presentation tests outside localization and the two dashboard failures — passed
- [ ] `mobile/test/l10n/cows_l10n_test.dart` — Bangla cow strings
- [ ] `mobile/test/l10n/crops_l10n_test.dart` — Bangla crop strings
- [ ] `mobile/test/l10n/inventory_l10n_test.dart` — Bangla inventory strings
- [ ] `mobile/test/l10n/ledger_l10n_test.dart` — Bangla ledger strings
- [ ] `mobile/test/l10n/ops_calc_l10n_test.dart` — Bangla operations strings
- [ ] `mobile/test/l10n/poultry_l10n_test.dart` — Bangla poultry strings
- [ ] `mobile/test/presentation/dashboard/dashboard_page_test.dart` — week-chart label and Bangla labels

No new test file was added. The two tests this bolt edits follow a moved file and passed.

### Acceptance Criteria Validation

- ✅ **Flow folders**: crop-name, crop-cycle, and inventory list, create, and detail pages each have a page file and a bloc folder
- ✅ **Page widgets**: each page is a StatelessWidget or a StatefulWidget
- ✅ **No use-case lookup on the page**: each page calls `getIt` only for its Bloc
- ✅ **Bloc registration**: each new Bloc is registered with `registerFactory`
- ✅ **Shared widgets**: form fields used by more than one page stayed in the feature widgets folder, and shared widgets were not copied
- ✅ **Fertilizer table**: the table no longer loads rows itself, and the list Bloc owns that load
- ✅ **Sign-in unchanged**: `presentation/auth/sign_in` is not in this commit
- ✅ **Routes and copy**: `AppRoutes` paths are unchanged, and no file under `mobile/lib/l10n` changed
- ❌ **Analyzer exit 0**: `flutter analyze` in `mobile/` exits 1 with four infos. None are in files this bolt changed
- ❌ **Existing suite passes**: 8 tests fail
- ✅ **Tests this bolt changed**: the crop cycle detail test and the fertilizer stock table test passed
- ✅ **Web and backend untouched**: this commit changes neither tree

### Issues Found

`flutter analyze` reports the same two null-aware infos in `ledger_datasource_impl.dart` and two deprecation infos in generated `app_localizations.dart`.

Six localization tests fail because the Bangla locale is not supported by the current Material and Cupertino localization delegates. Two dashboard tests fail on a cow chart label the app does not render (`CowEntity production chart`) and on the same missing Bangla material localizations. Those failures were already present before this bolt.

### Notes

Formal bolt completion is waiting on this report. The analyzer infos and the eight failures sit outside the pages this bolt moved. Commit `329f9e2` is on `origin/main`.

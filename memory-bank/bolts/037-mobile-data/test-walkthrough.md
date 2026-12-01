---
stage: test
bolt: 037-mobile-data
created: 2026-12-01T09:45:00Z
---

## Test Report: 002-mobile-data

### Summary

- **Tests**: 74/82 passed
- **Coverage**: not measured

### Test Files

- [x] Existing domain, data, and presentation tests outside localization and the two dashboard failures — passed
- [ ] `mobile/test/l10n/cows_l10n_test.dart` — Bangla cow strings
- [ ] `mobile/test/l10n/crops_l10n_test.dart` — Bangla crop strings
- [ ] `mobile/test/l10n/inventory_l10n_test.dart` — Bangla inventory strings
- [ ] `mobile/test/l10n/ledger_l10n_test.dart` — Bangla ledger strings
- [ ] `mobile/test/l10n/ops_calc_l10n_test.dart` — Bangla operations strings
- [ ] `mobile/test/l10n/poultry_l10n_test.dart` — Bangla poultry strings
- [ ] `mobile/test/presentation/dashboard/dashboard_page_test.dart` — week-chart label and Bangla labels

No new test file was added. This bolt did not change a source file, so no existing test had to be renamed.

### Acceptance Criteria Validation

- ✅ **Models**: 24 in-scope model files have one public type and `fromJson`
- ✅ **Datasources**: each in-scope domain has an abstract class and a separate Impl returning decoded JSON, bytes, or void
- ✅ **No new local store**: cow, poultry, crop, inventory, ledger, and dashboard still have no local datasource
- ✅ **Auth sign-in unchanged**: remote and local auth datasources are not in this commit
- ✅ **Repositories and mappers unchanged**: this commit has no repository or mapper diff
- ❌ **Analyzer exit 0**: `flutter analyze` in `mobile/` exits 1 with four infos
- ❌ **Existing suite passes**: 8 tests fail
- ✅ **Web and backend untouched**: this commit changes neither tree, and it changes no file under `mobile/lib`

### Issues Found

`flutter analyze` reports the same two null-aware infos in `ledger_datasource_impl.dart` and two deprecation infos in generated `app_localizations.dart`. The ledger file already returns decoded JSON, so it was not restyled.

Six localization tests fail because the Bangla locale is not supported by the current Material and Cupertino localization delegates. Two dashboard tests fail on a cow chart label the app does not render and on the same missing Bangla material localizations. Those failures were already present before this bolt.

### Notes

Formal bolt completion is waiting on this report. The analyzer and the eight failures sit outside any file this bolt changed.

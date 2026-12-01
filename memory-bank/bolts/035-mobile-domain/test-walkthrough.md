---
stage: test
bolt: 035-mobile-domain
created: 2026-12-01T09:32:00Z
---

## Test Report: 001-mobile-domain

### Summary

- **Tests**: 74/82 passed
- **Coverage**: not measured

### Test Files

- [x] Existing domain, data, and presentation tests outside localization and dashboard — 74 passed
- [ ] `mobile/test/l10n/cows_l10n_test.dart` — Bangla cow strings
- [ ] `mobile/test/l10n/crops_l10n_test.dart` — Bangla crop strings
- [ ] `mobile/test/l10n/inventory_l10n_test.dart` — Bangla inventory strings
- [ ] `mobile/test/l10n/ledger_l10n_test.dart` — Bangla ledger strings
- [ ] `mobile/test/l10n/ops_calc_l10n_test.dart` — Bangla operations strings
- [ ] `mobile/test/l10n/poultry_l10n_test.dart` — Bangla poultry strings
- [ ] `mobile/test/presentation/dashboard/dashboard_page_test.dart` — week charts and Bangla labels

No new test file was added. The plan required new tests only if a rename broke an existing one. None of the failing files import the renamed use cases.

### Acceptance Criteria Validation

- ✅ **Bundled use-case files deleted**: `auth_usecases.dart`, `cows_usecases.dart`, and `poultry_usecases.dart` are gone
- ✅ **One use case per file**: each former auth, cow, and poultry class, plus profile image bytes, is its own public use case and returns Result
- ✅ **Result mapping**: auth use cases forward the repository result; cow and poultry use cases map a thrown failure to Err and a value to Success
- ✅ **Sign-in frozen**: `SignInUseCase`, `SignOutUseCase`, and `IsSignedInUseCase` are not in this commit
- ✅ **Profile page**: profile no longer calls the auth repository
- ✅ **No deleted imports**: presentation no longer imports the deleted bundles
- ✅ **Entity files**: 0 issues across auth, cow, crop, poultry, inventory, ledger, dashboard, and common
- ❌ **Analyzer exit 0**: `flutter analyze` in `mobile/` exits 1 with four infos
- ❌ **Existing suite passes**: 8 tests fail
- ✅ **Web and backend untouched**: this commit changes neither tree

### Issues Found

`flutter analyze` reports two null-aware infos in `ledger_datasource_impl.dart` and two deprecation infos in generated `app_localizations.dart`. Those files are not in this bolt.

Six localization tests fail because the Bangla locale is not supported by the current Material and Cupertino localization delegates. Two dashboard tests fail: the week-chart test looks for a cow chart label the app does not render, and the Bangla dashboard test hits the same missing Bangla material localizations. The failing tests, the dashboard page, and the localization files are unchanged by this bolt.

### Notes

Formal bolt completion is waiting on this report. The analyzer and the eight failures sit outside the files this bolt changed.

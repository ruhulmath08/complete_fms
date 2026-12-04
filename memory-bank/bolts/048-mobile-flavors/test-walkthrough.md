---
stage: test
bolt: 048-mobile-flavors
created: "2026-12-03T09:37:00Z"
---

## Test Report: 001-mobile-flavors

### Summary

- **Tests**: flavor tests 3/3 passed with no override, and 3/3 passed with `API_BASE_URL=http://localhost:8000`. The full `flutter test` run finished 92 passed and 5 failed.
- **Coverage**: not measured

### Test Files

- [x] `mobile/test/infrastructure/app_flavor_test.dart` — launcher names, the three default hosts, and the per-run host override

### Acceptance Criteria Validation

- ✅ **Flavor names**: development, staging, and production only
- ✅ **Entry points, Android flavors, and iOS schemes**: present, and Xcode lists the three schemes
- ✅ **Production id**: `com.farmmanager.mobile` on Android and iOS
- ✅ **Production launcher name**: `FMS`
- ✅ **Production host**: `http://10.0.2.2:8000` when `API_BASE_URL` is unset
- ✅ **Development**: id `com.farmmanager.mobile.development`, launcher name `FMS Dev`, host `http://10.0.2.2:8001`
- ✅ **Staging**: id `com.farmmanager.mobile.staging`, launcher name `FMS Stag`, host `http://10.0.2.2:8002`
- ✅ **Override**: with `API_BASE_URL=http://localhost:8000`, every flavor's client host is that value
- ✅ **Document**: `docs/05-flutter-flavors.md` names these ids, launcher names, and hosts
- ✅ **No new package or keystore**

### Issues Found

The five full-suite failures are the existing Bangla string tests for cows, crops, inventory, ledger, and poultry. Flutter reports that Material and Cupertino do not provide a `bn` localization delegate. Those tests do not load flavor config.

`flutter analyze` reports 8 existing infos and warnings in ledger, generated localizations, and the egg-chart tests. None are in the flavor files. A phone or emulator was not opened.

### Notes

The flavor unit test restores the production flavor after each case so later tests keep the existing host.

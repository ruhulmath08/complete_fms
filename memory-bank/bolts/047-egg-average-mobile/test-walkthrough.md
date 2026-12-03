---
stage: test
bolt: 047-egg-average-mobile
created: "2026-12-03T06:57:00Z"
---

## Test Report: 003-egg-average-mobile

### Summary

- **Tests**: the date, mapper, axis, and dashboard page tests passed. The full `flutter test` run finished 82 passed and 5 failed.
- **Coverage**: not measured

### Test Files

- [x] `mobile/test/domain/date_ranges_test.dart` - rolling Week, Month, and Year windows, short-month clamps, and Day
- [x] `mobile/test/data/dashboard_mappers_test.dart` - egg points carry a date and two integer counts; the other series stay on bucket and value
- [x] `mobile/test/presentation/dashboard/egg_axis_test.dart` - 90–110 with interval 10, 0–10 for zeros, integer minimum and maximum, and the existing X-axis labels including Bengali
- [x] `mobile/test/presentation/dashboard/dashboard_page_test.dart` - past-7-days load, Month and Year refetch, Day, a zero egg point, the empty egg list, and Bangla labels

### Acceptance Criteria Validation

- ✅ **2026-12-03 Week**: 2026-11-27 through 2026-12-03, grain `day`
- ✅ **2026-12-03 Month**: 2026-11-03 through 2026-12-03, grain `day`
- ✅ **2026-12-03 Year**: 2025-12-03 through 2026-12-03, grain `month`
- ✅ **2026-03-31 Month**: starts 2026-02-28 and stays grain `day`
- ✅ **2028-02-29 Year**: starts 2027-02-28
- ✅ **Day**: today through today, grain `day`
- ✅ **Same windows as web**: the checked dates match the web helper
- ✅ **Egg graph**: plots `hen_count` and `egg_count`; a zero point is drawn; an empty list shows "No data in this period."
- ✅ **`hen_headcount`**: not read
- ✅ **X-axis**: `2 Dec`, every other day of the month, `March`, and Bengali labels that differ from the English ones
- ✅ **Values of 100**: axis 90–110 with interval 10
- ✅ **Values of 0**: axis 0–10
- ✅ **Tick labels**: minimum, maximum, and interval are whole numbers, and the chart formats them without a decimal
- ✅ **Other charts**: milk, cow production, expenses, and income still render from their series on the same request

### Issues Found

The five full-suite failures are the existing Bangla string tests for cows, crops, inventory, ledger, and poultry. Flutter reports that Material and Cupertino do not provide a `bn` localization delegate. Those tests do not load the dashboard egg graph. A phone or emulator was not opened.

### Notes

The page does not divide `egg_count`. X-axis wording is unchanged, including Bengali calendar dates.

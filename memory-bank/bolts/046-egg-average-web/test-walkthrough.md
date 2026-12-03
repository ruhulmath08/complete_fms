---
stage: test
bolt: 046-egg-average-web
created: "2026-12-03T06:52:00Z"
---

## Test Report: 002-egg-average-web

### Summary

- **Tests**: 60/60 passed (`npm test` in `web`)
- **Coverage**: not measured

### Test Files

- [x] `web/src/shared/dates.test.ts` - rolling Week, Month, and Year windows, short-month clamps, Day, and custom grain by length
- [x] `web/src/features/dashboard/pages/DashboardPage.test.tsx` - past-7-days load, Month and Year refetch, Day, custom grain, zero egg point, empty egg list, and integer tick labels on the egg graph
- [x] `web/src/features/dashboard/eggAxis.test.ts` - 90–110 ticks, 0–10 for zeros, integer minimum and maximum, and the existing X-axis labels

### Acceptance Criteria Validation

- ✅ **2026-12-03 Week**: 2026-11-27 through 2026-12-03, grain `day`
- ✅ **2026-12-03 Month**: 2026-11-03 through 2026-12-03, grain `day`
- ✅ **2026-12-03 Year**: 2025-12-03 through 2026-12-03, grain `month`
- ✅ **2026-03-31 Month**: starts 2026-02-28 and stays grain `day`
- ✅ **2028-02-29 Year**: starts 2027-02-28
- ✅ **Day**: today through today, grain `day`
- ✅ **Custom range**: grain still follows range length
- ✅ **Egg graph**: plots `hen_count` and `egg_count` from `egg_production`; a zero point is drawn; an empty list shows the existing empty message
- ✅ **`hen_headcount`**: not read, and no separate hen chart
- ✅ **Values of 100**: axis 90–110 with ticks 90, 100, and 110
- ✅ **Values of 0**: axis 0–10
- ✅ **Tick labels**: minimum, maximum, and every tick are integers
- ✅ **Other charts**: milk, cow production, expenses, and income still render from their series on the same request

### Issues Found

None. The live signed-in dashboard was not opened in a browser. The page tests click Week, Month, Year, Day, and Apply.

### Notes

The page does not divide `egg_count`. X-axis wording is unchanged, including `2 Dec`, every other day-of-month, and `March`.

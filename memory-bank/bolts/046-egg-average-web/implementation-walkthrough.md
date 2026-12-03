---
stage: implement
bolt: 046-egg-average-web
created: "2026-12-03T06:50:00Z"
---

## Implementation Walkthrough: 002-egg-average-web

### Summary

The web Dashboard now requests the past 7 days, the past month, and the past 12 months, each ending today. The egg graph plots laying-bird quantity and eggs per day from the API point list. The Y-axis minimum, maximum, and tick labels are whole numbers. The other four charts are unchanged.

### Structure Overview

Date windows live in the shared date helper. The dashboard page maps one egg-production list into the Quantity and Eggs series. Axis padding stays in the egg-axis helper. Milk, cow production, expenses, and income still use the shared line chart.

### Completed Work

- [x] `web/src/shared/dates.ts` - rolling Week, Month, and Year windows with fixed grains
- [x] `web/src/features/dashboard/types.ts` - egg points carry a date and two integer counts
- [x] `web/src/features/dashboard/pages/DashboardPage.tsx` - egg graph reads those counts; other charts stay on their series
- [x] `web/src/features/dashboard/eggAxis.ts` - integer Y-axis minimum, maximum, and ticks
- [x] `web/src/shared/dates.test.ts` - window and clamp examples
- [x] `web/src/features/dashboard/eggAxis.test.ts` - integer axis examples
- [x] `web/src/features/dashboard/pages/DashboardPage.test.tsx` - past-7-days default and year refetch

### Key Decisions

- **Pinned grains**: Week and Month always request day grain, and Year always requests month grain, so a 32-day month does not switch to week buckets.
- **One egg list**: Quantity and Eggs both come from `egg_production`. The page does not divide the egg count.
- **No new package**: The existing egg chart and the shared line chart stay.

### Deviations from Plan

None.

### Dependencies Added

None.

### Developer Notes

Day remains a single day. Custom ranges still choose grain by length. X-axis label wording is unchanged, so a month that crosses two calendar months can repeat a day number.

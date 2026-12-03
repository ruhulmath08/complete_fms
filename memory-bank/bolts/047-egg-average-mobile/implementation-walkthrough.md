---
stage: implement
bolt: 047-egg-average-mobile
created: "2026-12-03T06:55:00Z"
---

## Implementation Walkthrough: 003-egg-average-mobile

### Summary

The mobile Dashboard now requests the past 7 days, the past month, and the past 12 months, each ending today. The Syncfusion egg graph plots laying-bird quantity and eggs per day from the API point list. The Y-axis minimum, maximum, interval, and tick labels are whole numbers. The other four charts are unchanged.

### Structure Overview

Date windows live in the shared date helper. The dashboard model parses egg points separately from the other series. The dashboard page maps one egg-production list into Quantity and Eggs. Axis padding stays in the egg-axis helper, and the chart formats those ticks as whole numbers. Milk, cow production, expenses, and income still use the shared line chart.

### Completed Work

- [x] `mobile/lib/domain/date_ranges.dart` - rolling Week, Month, and Year windows with fixed grains
- [x] `mobile/lib/domain/entities/dashboard/egg_graph_point_entity.dart` - date and two integer counts
- [x] `mobile/lib/data/models/dashboard/egg_graph_point_model.dart` - JSON for those counts
- [x] `mobile/lib/data/models/dashboard/dashboard_series_bundle_model.dart` - egg list separated from the other series
- [x] `mobile/lib/data/mappers/dashboard/dashboard_mappers.dart` - maps the egg list without averaging
- [x] `mobile/lib/presentation/dashboard/dashboard_page.dart` - egg graph reads those counts
- [x] `mobile/lib/presentation/dashboard/egg_axis.dart` - integer minimum, maximum, and interval
- [x] `mobile/lib/presentation/dashboard/egg_production_chart.dart` - whole-number Y labels
- [x] Date, mapper, axis, and dashboard page tests updated

### Key Decisions

- **Pinned grains**: Week and Month always request day grain, and Year always requests month grain, so a 32-day month does not switch to week buckets.
- **One egg list**: Quantity and Eggs both come from `egg_production`. The page does not divide the egg count.
- **No new package or copy**: Syncfusion stays on this graph, and the existing English and Bengali labels stay.

### Deviations from Plan

None.

### Dependencies Added

None.

### Developer Notes

Day remains a single day. Custom ranges still choose grain by length. X-axis label wording is unchanged, including Bengali calendar dates, so a month that crosses two calendar months can repeat a day number.

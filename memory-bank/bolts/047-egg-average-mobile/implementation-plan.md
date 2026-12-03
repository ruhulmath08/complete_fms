---
stage: plan
bolt: 047-egg-average-mobile
created: "2026-12-03T06:53:00Z"
---

## Implementation Plan: 003-egg-average-mobile

### Objective

Request the same rolling windows as web, and plot API `hen_count` and `egg_count` on the existing Syncfusion egg graph. The phone does not calculate the daily average.

### Deliverables

- `periodRange` for Week, Month, and Year matches the web windows. Day stays today through today.
- Named grains stay fixed: Week and Month use `day`, Year uses `month`, including a rolling month longer than 31 days.
- Custom ranges still use `grainForRange`.
- The egg graph reads `date`, `hen_count`, and `egg_count` from `series.egg_production`.
- Quantity, Eggs, the intent `007` X-axis labels, Bengali calendar dates, and the empty state stay.
- Y-axis minimum, maximum, interval, and tick labels are integers, with the existing ±10 padding floored at 0.
- Milk, cow production, expenses, and income keep their charts and `{ bucket_start, value }` points, requested on the same window.
- No new package, no new English or Bengali strings, and no Syncfusion chart outside the egg graph.

### Dependencies

- `045-egg-average-api`: complete. The aggregates response no longer includes `hen_headcount`.
- `046-egg-average-web`: complete. Mobile windows must match that helper for the same today.
- Existing Flutter Dashboard, `mobile/lib/domain/date_ranges.dart`, and `EggProductionChart`. No new library.

### Technical Approach

Change `periodRange` in `mobile/lib/domain/date_ranges.dart` to the same rules as web.

- Week is today and the six days before it, grain `day`. On 2026-12-03 that is 2026-11-27 through 2026-12-03.
- Month starts on the same day in the previous month, or the last day of that month when the day does not exist, grain `day`. On 2026-12-03 that is 2026-11-03. On 2026-03-31 that is 2026-02-28.
- Year starts on the same month and day one year earlier, or 28 February when the previous year has no 29 February, grain `month`. On 2026-12-03 that is 2025-12-03. On 2028-02-29 that is 2027-02-28.
- Day stays today through today, grain `day`.

Parse `egg_production` as `{ date, hen_count, egg_count }` in the dashboard model and mapper. Keep the other four series on `{ bucket_start, value }`. Remove `hen_headcount` from the mobile series key.

In `dashboard_page.dart`, map Quantity from `hen_count` and Eggs from `egg_count`, using `date` as the X value. Do not divide `egg_count`. A zero count is still a point. An empty `egg_production` list keeps the existing empty message. The other charts keep reading `bucket_start` and `value`.

In `egg_axis.dart`, keep the ±10 range and make the minimum, maximum, and interval whole numbers. On the egg chart, format the Y-axis labels as whole numbers. A value of 100 still draws 90 to 110 with interval 10, all zeros still draw 0 to 10, and 20 with 100 still draws 10 to 110.

Leave `eggXAxisLabel` and `eggXInterval` as they are, including Bengali labels for calendar dates, day of month, and month names.

Update `date_ranges_test.dart`, `dashboard_mappers_test.dart`, `egg_axis_test.dart`, and `dashboard_page_test.dart` to the new windows, the new egg point, and integer ticks.

### Acceptance Criteria

- [ ] On 2026-12-03, Week requests 2026-11-27 through 2026-12-03 with grain `day`
- [ ] On 2026-12-03, Month requests 2026-11-03 through 2026-12-03 with grain `day`
- [ ] On 2026-12-03, Year requests 2025-12-03 through 2026-12-03 with grain `month`
- [ ] On 2026-03-31, Month starts on 2026-02-28 and stays grain `day`
- [ ] On 2028-02-29, Year starts on 2027-02-28
- [ ] Day still requests today through today with grain `day`
- [ ] The same today produces the same `from`, `to`, and grain as web
- [ ] The egg graph plots `hen_count` and `egg_count` and does not average them
- [ ] `hen_headcount` is not read
- [ ] A zero count is drawn, and an empty egg list shows the existing empty message
- [ ] Intent `007` X-axis labels stay, including Bengali calendar dates
- [ ] Plotted values of 100 draw an axis from 90 to 110 with interval 10
- [ ] Plotted values of 0 draw an axis from 0 to 10
- [ ] Every egg-graph tick label is an integer
- [ ] Milk, cow production, expenses, and income still render from their current series
- [ ] Mobile tests for these windows and the egg graph pass

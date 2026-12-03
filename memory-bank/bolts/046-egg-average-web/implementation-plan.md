---
stage: plan
bolt: 046-egg-average-web
created: "2026-12-03T06:48:00Z"
---

## Implementation Plan: 002-egg-average-web

### Objective

Request rolling Week, Month, and Year windows that end today, and plot API `hen_count` and `egg_count` on an integer Y-axis. The page does not calculate the daily average.

### Deliverables

- `periodRange` for Week, Month, and Year matches the approved windows. Day stays today through today.
- Named grains stay fixed: Week and Month use `day`, Year uses `month`, including a rolling month longer than 31 days.
- Custom ranges still use `grainForRange`.
- The egg graph reads `date`, `hen_count`, and `egg_count` from `series.egg_production`.
- Quantity and Eggs, the intent `007` X-axis labels, and the empty state stay.
- Y-axis minimum, maximum, and tick labels are integers, with the existing ±10 padding floored at 0.
- Milk, cow production, expenses, and income keep their charts and `{ bucket_start, value }` points, requested on the same window.
- No new chart package.

### Dependencies

- `045-egg-average-api`: complete. The aggregates response no longer includes `hen_headcount`.
- Existing React Dashboard, `web/src/shared/dates.ts`, and `EggProductionChart`. No new library.

### Technical Approach

Change `periodRange` in `web/src/shared/dates.ts`.

- Week is today and the six days before it, grain `day`. On 2026-12-03 that is 2026-11-27 through 2026-12-03.
- Month starts on the same day in the previous month, or the last day of that month when the day does not exist, grain `day`. On 2026-12-03 that is 2026-11-03. On 2026-03-31 that is 2026-02-28.
- Year starts on the same month and day one year earlier, or 28 February when the previous year has no 29 February, grain `month`. On 2026-12-03 that is 2025-12-03. On 2028-02-29 that is 2027-02-28.
- Day stays today through today, grain `day`.

Update `web/src/features/dashboard/types.ts` so `egg_production` is `{ date, hen_count, egg_count }` and the other four series stay `{ bucket_start, value }`. Remove `hen_headcount` from the web series type.

In `DashboardPage.tsx`, map Quantity from `hen_count` and Eggs from `egg_count`, using `date` as the X value. Do not divide `egg_count`. A zero count is still a point. An empty `egg_production` list keeps the existing empty message. The other charts keep reading `bucket_start` and `value`.

In `eggAxis.ts`, keep the ±10 range. Render every egg-graph tick label as a whole number. The step stays an integer so a value of 100 still draws 90, 100, and 110, all zeros still draw 0 to 10, and 20 with 100 still draws 10 to 110.

Leave `eggAxis` label modes as they are: calendar dates for week, every other day-of-month for month, and `Jan` through `Dec` with `March` spelled out for year.

Update `dates.test.ts`, `DashboardPage.test.tsx`, and `eggAxis.test.ts` to the new windows, the new egg point, and integer ticks.

### Acceptance Criteria

- [ ] On 2026-12-03, Week requests 2026-11-27 through 2026-12-03 with grain `day`
- [ ] On 2026-12-03, Month requests 2026-11-03 through 2026-12-03 with grain `day`
- [ ] On 2026-12-03, Year requests 2025-12-03 through 2026-12-03 with grain `month`
- [ ] On 2026-03-31, Month starts on 2026-02-28
- [ ] On 2028-02-29, Year starts on 2027-02-28
- [ ] Day still requests today through today with grain `day`
- [ ] A rolling month longer than 31 days still uses grain `day`
- [ ] A custom range still uses `grainForRange`
- [ ] The egg graph plots `hen_count` and `egg_count` and does not average them
- [ ] `hen_headcount` is not read
- [ ] Plotted values of 100 draw an axis from 90 to 110 with ticks at 90, 100, and 110
- [ ] Plotted values of 0 draw an axis from 0 to 10
- [ ] Every egg-graph tick label is an integer
- [ ] Milk, cow production, expenses, and income still render from their current series
- [ ] Web tests for these windows and the egg graph pass

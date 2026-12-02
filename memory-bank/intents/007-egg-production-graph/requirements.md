---
intent: 007-egg-production-graph
phase: inception
status: inception-complete
created: "2026-12-02T11:37:00Z"
updated: "2026-12-02T12:15:00Z"
type: enhancement
---

# Requirements: Egg Production Graph

## Intent Overview

Improve the Dashboard **Egg production** graph on **web and mobile**, and change the dashboard aggregate so the graph's quantity is the number of hens and ducks.

The graph plots two series on one Y-axis. **Quantity** is a filled area with markers and is the current bird count of non-archived **layer, local, and duck** groups. **Eggs** is a marked line and stays the existing egg total per bucket. The separate **Hen headcount** graph is removed. Milk, cow production, expenses/cost, income, and the ledger graph stay as they are.

The Y-axis range comes from the plotted API values: minimum is the smallest plotted value minus 10, and maximum is the largest plotted value plus 10. A quantity of 100 and no other plotted extreme produces an axis from 90 to 110. The X-axis shows dates. Day and week use a calendar date such as `2 Dec`. Month uses the day of the month, labeled every other day. Year uses month names `Jan`, `Feb`, `March`, `Apr`, `May`, `Jun`, `Jul`, `Aug`, `Sep`, `Oct`, `Nov`, `Dec`.

Mobile may use Syncfusion for this graph, following the supplied chart sample. Web matches the same look without that package.

This follows sealed intent `006-refactor-app-architecture`. Do not reopen sealed intents `001`–`006`.

## Business Goals

| Goal | Success Metric | Priority |
|------|----------------|----------|
| One egg production graph | Web and mobile each show Quantity and Eggs on the Egg production graph and do not show a Hen headcount graph | Must |
| Quantity means hens and ducks | The quantity series sums bird counts for layer, local, and duck groups only | Must |
| Scale follows the response | A plotted value of 100 with no wider extreme draws an axis from 90 to 110 | Must |
| Dates match the period | Day and week show calendar dates, month shows every other day number, year shows the month names above | Must |
| Clients match | Web and mobile show the same series, the same axis meaning, and the same labels for the same range | Must |

## Beneficiaries

- **Farm owners** — read hen and duck quantity together with egg totals on the Dashboard
- **Developers** — one quantity rule in the API, Syncfusion only on the mobile egg graph, and the existing chart widgets left in place for every other graph

## Key Outcomes

- The Egg production graph draws Quantity (layer + local + duck) and Eggs from the dashboard aggregate
- The Hen headcount graph is gone from web and mobile
- The Y-axis is padded by 10 around the plotted values
- Year labels are month names; shorter periods label dates as agreed

## Success Measurement

- With layer, local, duck, and broiler groups present, quantity equals the bird count of the first three and ignores broilers
- A response whose plotted values are all 100 draws a Y-axis from 90 to 110 on web and mobile
- Year range labels months `Jan`, `Feb`, `March`, `Apr`, and the same style for later months that are inside the range
- Month range labels day numbers at an interval of 2
- The Dashboard no longer contains a Hen headcount chart
- Milk, cow production, expenses/cost, income, and the ledger chart keep their current series

## Concerns

- Egg totals can sit far from the bird count. Both series are plotted values, so a low egg total and a high bird count widen the axis by the ±10 rule. The axis is not locked to the bird count alone
- `hen_headcount` today includes broilers. This intent changes that value's meaning and stops showing it as its own chart
- Syncfusion is new on mobile. The ledger chart and the other Dashboard charts keep the current painter and the current web SVG chart

---

## Scope

### In Scope

- Dashboard Egg production graph on web and mobile: Quantity area plus Eggs line, one shared Y-axis, legend, markers, dashed vertical grid
- Remove the Dashboard Hen headcount graph on web and mobile
- Y-axis labeled Quantity. Minimum = smallest plotted value − 10, not below 0. Maximum = largest plotted value + 10
- X-axis labels by period, as in FR-4
- API dashboard aggregate: quantity is the current bird count of non-archived layer, local, and duck groups, repeated on each bucket. Egg totals stay the current per-bucket sum
- Mobile Syncfusion chart for this graph only. Web reproduces the look in the existing stack
- Tests for the aggregate rule and the client chart labels. Mobile EN and BN strings for labels this graph adds or changes

### Out of Scope

- Reopening sealed intents `001`–`006`
- Milk, cow production, expenses/cost, income, and ledger chart redesign
- Poultry egg-production history tables
- Historical bird-count reconstruction. Quantity stays a current snapshot repeated on each bucket
- New period kinds
- Syncfusion, or any new chart package, on web
- Showing future dates. The farm-local future-date rule from intent `005` stays

---

## Functional Requirements

### FR-1: Quantity is hens and ducks
- **Description**: The quantity series is the number of birds in non-archived layer, local, and duck groups. Broilers are excluded. The count is the current snapshot, repeated on every bucket in the selected range. Egg totals stay the sum of egg quantity already returned as `egg_production`.
- **Acceptance Criteria**:
  - Given non-archived groups of 40 layer birds, 10 local birds, 25 ducks, and 30 broilers, every bucket's quantity value is 75
  - Archived layer, local, and duck groups are not included
  - Broiler groups are not included
  - `egg_production` is unchanged: each bucket is the owner's egg quantity whose local date falls in that bucket
  - Web and mobile both plot this quantity value as the Quantity series
- **Priority**: Must
- **Related Stories**: `001-egg-graph-api` / `001-laying-bird-quantity`

### FR-2: Y-axis range from the plotted values
- **Description**: The Egg production graph has one Y-axis labeled Quantity. Its minimum and maximum are computed from the Quantity and Eggs values in the API response. Padding is 10 on each side. The axis does not use a fixed maximum and does not use the sample's 50 percent headroom.
- **Acceptance Criteria**:
  - Minimum = smallest plotted Quantity or Eggs value − 10. If that result is negative, the minimum is 0
  - Maximum = largest plotted Quantity or Eggs value + 10
  - Worked example: every plotted value is 100. The axis runs from 90 to 110 and shows ticks at 90, 100, and 110
  - Worked example: plotted values include 20 and 100. The axis runs from 10 to 110
  - A larger largest value raises the maximum. A smaller smallest value lowers the minimum until the floor of 0
  - An empty series shows the existing empty state and does not draw a broken axis
- **Priority**: Must
- **Related Stories**: `002-egg-graph-web` / `002-web-y-axis-range`; `003-egg-graph-mobile` / `003-mobile-axes`

### FR-3: One egg graph, no hen-headcount graph
- **Description**: The Dashboard Egg production graph draws Quantity and Eggs together. The separate Hen headcount graph is removed on web and mobile. The other Dashboard graphs stay.
- **Acceptance Criteria**:
  - The Egg production graph shows a filled Quantity area with point markers and an Eggs line with point markers
  - A legend under the plot names Quantity and Eggs
  - Vertical grid lines are dashed. Horizontal major grid lines are omitted
  - Quantity is green. Eggs are red
  - The Dashboard does not show a chart titled Hen headcount
  - Milk, cow production, expenses/cost, and income still render as their own charts with their current series
- **Priority**: Must
- **Related Stories**: `002-egg-graph-web` / `001-web-egg-graph-series`; `003-egg-graph-mobile` / `002-mobile-egg-graph-series`

### FR-4: X-axis dates by period
- **Description**: The X-axis shows the date for the selected Dashboard period. Labels are formatted on the client from the existing buckets. Future dates stay excluded.
- **Acceptance Criteria**:
  - Day and week label each shown bucket as a calendar date. The English form is day plus short month, for example `2 Dec`
  - Month labels the day of the month and shows every other day, matching the interval of 2 in the reference (1, 3, 5, and so on for the days in the range)
  - Year labels each month bucket with these names, in calendar order, and only for months present in the response: `Jan`, `Feb`, `March`, `Apr`, `May`, `Jun`, `Jul`, `Aug`, `Sep`, `Oct`, `Nov`, `Dec`
  - Web and mobile show the same labels for the same range, aside from mobile Bengali locale text in FR-6
  - A custom range uses the grain it already selects: month grain uses the year month names; day grain uses the calendar date
- **Priority**: Must
- **Related Stories**: `002-egg-graph-web` / `003-web-x-axis-labels`; `003-egg-graph-mobile` / `003-mobile-axes`

### FR-5: Mobile Syncfusion, web without a new chart package
- **Description**: The mobile Egg production graph uses Syncfusion and follows the supplied chart sample's structure: category X-axis, numeric Y-axis, area series, markers, and a line-and-dot legend. The web Egg production graph matches that look with the existing React chart stack. No new chart package is added to web. Other mobile charts keep the current custom painter.
- **Acceptance Criteria**:
  - Mobile depends on Syncfusion Flutter Charts and uses it for the Egg production graph
  - The web app's package manifest does not gain a chart library for this intent
  - The ledger chart and the other Dashboard charts on mobile still use the current painter
  - Empty data on either client shows the existing empty copy and does not throw
- **Priority**: Must
- **Related Stories**: `003-egg-graph-mobile` / `001-mobile-syncfusion-egg-graph`; `002-egg-graph-web` / `001-web-egg-graph-series`

### FR-6: Aggregate contract and copy
- **Description**: The dashboard aggregate keeps the `hen_headcount` series key and changes its meaning to the FR-1 quantity. Clients read that series as Quantity on the egg graph and do not render a Hen headcount chart. New or changed mobile chart strings exist in English and Bengali. Web chart chrome stays English, consistent with the current Dashboard.
- **Acceptance Criteria**:
  - `GET` dashboard aggregates still returns `series.hen_headcount` and `series.egg_production` with `bucket_start` and `value`
  - `hen_headcount` values match FR-1. A regression test covers the broiler exclusion
  - Owner scope is unchanged. Another owner's birds and eggs are absent
  - Mobile English strings include Quantity and Eggs. Mobile Bengali strings include the equivalent labels
  - Web legend text is `Quantity` and `Eggs`
- **Priority**: Must
- **Related Stories**: `001-egg-graph-api` / `002-egg-series-and-owner-scope`; `002-egg-graph-web` / `001-web-egg-graph-series`; `003-egg-graph-mobile` / `004-mobile-chart-copy`

---

## Non-Functional Requirements

### NFR-1: Performance
- **Metric**: Network calls to draw the Egg production graph
- **Target**: The graph uses the existing dashboard aggregates response. This intent adds no second request

### NFR-2: Readability
- **Metric**: Buckets on one egg graph
- **Target**: A month of day buckets and a year of month buckets both keep the FR-4 label interval, and the highest marker sits inside the FR-2 axis

### NFR-3: Security
- **Metric**: Authorization of the aggregate
- **Target**: The quantity and egg series stay limited to the signed-in owner's farm. The filter change does not widen access

### NFR-4: Empty and partial data
- **Metric**: Graph behavior when a series has no points or a bucket value is missing
- **Target**: The client shows the existing empty state when both series are empty. A missing numeric value is treated as no point and is not drawn as a fabricated quantity

### NFR-5: Localization
- **Metric**: Mobile strings added or changed for this graph
- **Target**: Each new or changed string has an English value and a Bengali value. Day and month labels on mobile follow the active locale. The English forms in FR-4 are the English acceptance examples

---

## Constraints

### Technical Constraints

**Project-wide standards**: Required standards will be loaded from the memory-bank standards folder by the Construction Agent.

**Intent-specific constraints**:
- Quantity is `series.hen_headcount` with a new meaning. Do not add a second headcount field
- Poultry types that count are `layer`, `local`, and `duck`. `broiler` does not count. Archived groups do not count
- Year period already requests month grain. Do not add a year grain
- Web chart implementation stays in the existing React stack. Mobile egg graph may add `syncfusion_flutter_charts`. The supplied sample is a structure reference, not a second product axis and not the ±50 percent maximum
- Shared mobile `SeriesChart` and web `SeriesChart` remain the implementation for every graph this intent does not change
- Do not edit application code in Inception

### Business Constraints
- Ship as intent `007` after sealed intent `006`
- One goal: the Egg production graph and the quantity that feeds it

---

## Assumptions

| Assumption | Risk if Invalid | Mitigation |
|------------|-----------------|------------|
| Both Quantity and Eggs are plotted values for the ±10 padding | The owner wanted ±10 around the hen count only, which would clip egg totals that sit outside that band | FR-2 states both series expand the axis. Reject or correct this at Checkpoint 2 |
| A computed minimum below 0 is shown as 0 | The owner wants a negative minimum when the smallest value is under 10 | FR-2 floors the minimum at 0. Correct at Checkpoint 2 if a negative axis is required |
| The JSON key stays `hen_headcount` | Clients or tests should see a renamed series | FR-6 keeps the key and changes the sum |
| `March` is spelled out and the other year labels stay three letters, as chosen at Checkpoint 1 | The owner wants `Mar` for every month | The year name list is fixed in FR-4 |

---

## Open Questions

| Question | Owner | Due Date | Resolution |
|----------|-------|----------|------------|
| Which birds are quantity? | Product owner | Checkpoint 1 | Resolved: layer, local, and duck. Broilers excluded |
| Does the hen-headcount chart remain? | Product owner | Checkpoint 1 | Resolved: Quantity and Eggs share the egg graph. Remove the Hen headcount chart |
| How are X-axis labels formatted? | Product owner | Checkpoint 1 | Resolved: day and week as `2 Dec`; month as every other day number; year as `Jan`, `Feb`, `March`, `Apr`, and the same style through `Dec` |
| How is the Y-axis range computed? | Product owner | Checkpoint 1 | Resolved: minimum = actual − 10, maximum = actual + 10. Example: actual 100 → 90 to 110. Applied to the smallest and largest plotted values, with a floor of 0 |
| Which chart stack? | Product owner | Checkpoint 1 | Resolved: Syncfusion on mobile for this graph. Web matches the look with no new chart package |

---

## Reference

- Attached graph: Y-axis `(Quantity)`, green Quantity area with markers, red Eggs line with markers, legend under the plot, vertical dashed grid
- Supplied chart sample: category date axis, numeric axis, area series, markers, legend. The sample's second axis and 50 percent headroom are not the rule for this intent
- Checkpoint 1 answers recorded in the inception log on 2026-12-02

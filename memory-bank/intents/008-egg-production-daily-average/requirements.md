---
intent: 008-egg-production-daily-average
phase: inception
status: inception-complete
created: '2026-12-03T06:02:00Z'
updated: '2026-12-03T06:36:00Z'
type: enhancement
---

# Requirements: Egg Production Daily Average

## Intent Overview

Change the dashboard aggregate so the egg graph is `egg_production`: a list of `{ date, hen_count, egg_count }`. Both counts are integers. `hen_count` is the laying-bird quantity from intent `007`. `egg_count` is an eggs-per-day quantity, so the year view plots the average eggs per day for each month bucket and does not plot a monthly total above quantity.

Week, month, and year each end today and cover the preceding period. Web and mobile read `date`, `hen_count`, and `egg_count` from the API. The average is calculated by the API. The egg graph Y-axis keeps the intent `007` range, and its minimum, maximum, and tick labels are integers.

Milk, cow production, expenses, and income keep their current series meaning and point shape. This follows intent `007-egg-production-graph`. Inception does not change application code.

## Business Goals

| Goal | Success Metric | Priority |
|------|----------------|----------|
| One egg-graph list | The aggregate returns `egg_production` as `{ date, hen_count, egg_count }` | Must |
| Counts are whole numbers | `hen_count` and `egg_count` are integers, and `hen_count` is the intent `007` laying-bird quantity | Must |
| Year view stays comparable | A month bucket's `egg_count` is the average eggs per day, so a monthly total is not plotted above quantity | Must |
| Rolling windows end today | Week is the past 7 days, month is the past month, and year is the past 12 months, each ending today | Must |
| Clients plot the API values | Web and mobile read the three fields and plot `egg_count` as returned | Must |
| Integer axis | Y-axis minimum, maximum, and tick labels are integers, using the intent `007` padding | Must |

## Beneficiaries

- **Farm owners** — read laying-bird quantity and eggs per day on the Dashboard, with week, month, and year on a comparable scale

## Key Outcomes

- The egg graph is one list of integer points
- Year points are daily averages, including a partial month through today
- Week, month, and year end today and cover the preceding period
- An empty bucket and a zero hen count both show 0
- Milk, cow production, expenses, and income keep their current point shape and meaning

## Success Measurement

- On 2026-12-03, Week requests 2026-11-27 through 2026-12-03, Month requests 2026-11-03 through 2026-12-03, and Year requests 2025-12-03 through 2026-12-03
- 300 eggs across a 30-day month bucket with `hen_count` 75 produce `egg_count` 10, and the graph plots 10
- A day with no eggs produces `egg_count` 0, and a farm with no laying birds produces `hen_count` 0
- Plotted values of 100 produce a Y-axis from 90 to 110 with integer tick labels

## Concerns

- A rolling month can cross two calendar months, so intent `007` day-of-month labels can repeat. The label rule stays
- Milk, cow production, expenses, and income share the dashboard period control, so they are requested for the new windows. Their formulas and point shape stay as they are
- Rounding is half up, including 0.5 to 1. A different rounding rule would change low-volume months

---

## Scope

### In Scope

- `series.egg_production` as a list of `{ date, hen_count, egg_count }`
- Integer laying-bird `hen_count` on every point
- Day-grain `egg_count` as that day's eggs; month-grain `egg_count` as the integer average eggs per day
- Partial buckets use only the days in the selected range through today
- Empty buckets and a zero hen count show 0
- Week, month, and year windows that end today, on web and mobile
- Egg graph Y-axis minimum, maximum, and tick labels as integers, with the intent `007` padding
- Web and mobile plot the API fields

### Out of Scope

- Changing the meaning or point shape of milk, cow production, expenses, and income
- Changing the Day view from today through today
- Redesigning intent `007` X-axis label wording
- Reopening sealed intents `001`–`006`
- Application code changes during Inception

---

## Functional Requirements

### FR-1: Egg graph points
- **Description**: The dashboard aggregate returns the egg graph as `series.egg_production`, a list of `{ date, hen_count, egg_count }`. `date` is the bucket start as `YYYY-MM-DD`. `hen_count` and `egg_count` are JSON integers. Laying-bird quantity travels on `hen_count`. The signed-in owner's farm remains the only data included.
- **Acceptance Criteria**:
  - Each `egg_production` element has `date`, `hen_count`, and `egg_count`
  - `date` is the bucket start in `YYYY-MM-DD`
  - `hen_count` and `egg_count` are integers, including 0
  - The aggregate body has no `series.hen_headcount` key
  - `series.milk`, `series.cow_production`, `series.expenses_cost`, and `series.income` each remain a list of `{ bucket_start, value }`
  - Another owner's birds and eggs are absent
- **Priority**: Must
- **Related Stories**: `001-egg-average-api` / `001-egg-production-points`

### FR-2: Laying-bird quantity
- **Description**: `hen_count` is the intent `007` laying-bird quantity: the current bird count of non-archived layer, local, and duck groups. Broilers are excluded. Archived groups are excluded. The same count is repeated on every bucket in the response. A farm with no laying birds sends 0, and the graph shows 0.
- **Acceptance Criteria**:
  - Given non-archived groups of 40 layer birds, 10 local birds, 25 ducks, and 30 broilers, every point's `hen_count` is 75
  - Archived layer, local, and duck groups are excluded
  - Broiler groups are excluded
  - Given no laying birds, every point's `hen_count` is 0 and the quantity series shows 0
  - A day with no eggs leaves `hen_count` at the laying-bird quantity
- **Priority**: Must
- **Related Stories**: `001-egg-average-api` / `002-laying-bird-hen-count`

### FR-3: Eggs per day
- **Description**: `egg_count` is an eggs-per-day integer so week, month, and year stay comparable. On day grain, `egg_count` is the eggs recorded on that farm-local day. On month grain, `egg_count` is the average eggs per day for the days of that bucket that fall inside the selected range through today. Days in that span with no eggs count in the divisor. The result rounds half up: a fraction of 0.5 or more rounds to the next integer. An empty bucket is still returned, with `egg_count` 0. Future farm-local dates stay excluded.
- **Acceptance Criteria**:
  - A day bucket with 12 eggs has `egg_count` 12
  - A day bucket with no eggs has `egg_count` 0, and the point is present
  - A month bucket covering 30 days with 300 eggs has `egg_count` 10
  - A month bucket with 1 egg over 2 days has `egg_count` 1
  - A month bucket with 2 eggs over 3 days has `egg_count` 1
  - Given today 2026-12-03 and a year range of 2025-12-03 through 2026-12-03, the December 2026 bucket uses 2026-12-01 through 2026-12-03. 10 eggs in those three days produce `egg_count` 3
  - In that same range, the December 2025 bucket uses 2025-12-03 through 2025-12-31, which is 29 days
  - A full month inside the range, such as January 2026, uses all of its calendar days
  - The plotted year value for 300 eggs in a 30-day month is 10, while `hen_count` stays 75 when that is the laying-bird quantity
  - Eggs on a future farm-local date are excluded
- **Priority**: Must
- **Related Stories**: `001-egg-average-api` / `003-eggs-per-day`

### FR-4: Windows that end today
- **Description**: Week, month, and year end today and cover the preceding period. Web and mobile request the same windows. Day stays today through today. Named periods use a fixed grain: week and month use day grain, and year uses month grain. Intent `007` X-axis labels stay: week uses a calendar date such as `2 Dec`, month uses the day of the month every other day, and year uses `Jan`, `Feb`, `March`, `Apr`, `May`, `Jun`, `Jul`, `Aug`, `Sep`, `Oct`, `Nov`, `Dec`.
- **Acceptance Criteria**:
  - Given today 2026-12-03, Week requests `from` 2026-11-27, `to` 2026-12-03, and grain `day` (7 days)
  - Given today 2026-12-03, Month requests `from` 2026-11-03, `to` 2026-12-03, and grain `day`
  - Given today 2026-12-03, Year requests `from` 2025-12-03, `to` 2026-12-03, and grain `month`
  - Given today 2026-03-31, Month starts on 2026-02-28, the last day of the previous month
  - Given today 2028-02-29, Year starts on 2027-02-28
  - Day still requests today through today with grain `day`
  - Web and mobile send the same `from`, `to`, and grain for the same view and the same today
  - A rolling month longer than 31 days, such as 2026-02-28 through 2026-03-31, still uses day grain
  - Week, month, and year X-axis labels follow the intent `007` rules for those views
- **Priority**: Must
- **Related Stories**: `002-egg-average-web` / `001-web-rolling-windows`; `003-egg-average-mobile` / `001-mobile-rolling-windows`

### FR-5: Clients plot API values on an integer axis
- **Description**: Web and mobile draw Quantity from `hen_count` and Eggs from `egg_count`. The API supplies the average. The egg graph Y-axis uses the intent `007` range: minimum is the smallest plotted value minus 10, floored at 0, and maximum is the largest plotted value plus 10. The minimum, maximum, and tick labels are integers.
- **Acceptance Criteria**:
  - Web and mobile plot `hen_count` as Quantity and `egg_count` as Eggs
  - The clients plot `egg_count` as returned. The month-bucket average is produced by the API
  - Every plotted value of 100 draws an axis from 90 to 110 and shows ticks at 90, 100, and 110
  - Plotted values include 20 and 100. The axis runs from 10 to 110
  - A smallest plotted value of 0 draws a minimum of 0
  - Every plotted value of 0 draws an axis from 0 to 10
  - The minimum, the maximum, and every tick label are integers
- **Priority**: Must
- **Related Stories**: `002-egg-average-web` / `002-web-plot-api-points`, `003-web-integer-y-axis`; `003-egg-average-mobile` / `002-mobile-plot-api-points`, `003-mobile-integer-y-axis`

### FR-6: Other series and a shared period
- **Description**: Milk, cow production, expenses, and income keep their current calculation and their `{ bucket_start, value }` points. Week, month, and year are one dashboard period, so those series are requested for the same `from`, `to`, and grain as the egg graph. A custom range keeps the existing grain choice. A custom range on month grain uses the FR-3 average for `egg_count`.
- **Acceptance Criteria**:
  - Milk, cow production, expenses, and income still use their current sums and headcount rules
  - Those four series still use `{ bucket_start, value }`
  - Choosing Week, Month, or Year requests one aggregate for the FR-4 window, and all series in that response use that window
  - A custom range still uses the existing length rule for grain
  - A custom month-grain range returns month-bucket `egg_count` as the FR-3 average
- **Priority**: Must
- **Related Stories**: `001-egg-average-api` / `001-egg-production-points`, `003-eggs-per-day`; `002-egg-average-web` / `001-web-rolling-windows`; `003-egg-average-mobile` / `001-mobile-rolling-windows`

---

## Non-Functional Requirements

### NFR-1: Performance
- **Metric**: Network calls to draw the egg graph
- **Target**: The graph uses the existing dashboard aggregates request. This intent adds no second request

### NFR-2: Whole numbers
- **Metric**: Egg graph counts and Y-axis labels
- **Target**: `hen_count`, `egg_count`, the axis minimum, the axis maximum, and every egg-graph tick label are integers

### NFR-3: Security
- **Metric**: Authorization of the aggregate
- **Target**: Egg points stay limited to the signed-in owner's farm. The new point shape does not widen access

### NFR-4: Empty buckets
- **Metric**: A bucket with no eggs, or a farm with no laying birds
- **Target**: The bucket is present. `egg_count` is 0 when no eggs fall in it. `hen_count` is 0 when the laying-bird quantity is 0. The graph plots those zeros. The existing empty state remains for an `egg_production` list with no points

### NFR-5: Client agreement
- **Metric**: Web and mobile for the same owner and the same today
- **Target**: Both clients request the same window and plot the same `hen_count` and `egg_count` values

---

## Constraints

### Technical Constraints

**Project-wide standards**: Required standards will be loaded from the memory-bank standards folder by the Construction Agent.

**Intent-specific constraints**:
- `hen_count` uses the intent `007` laying-bird definition. Poultry types that count are `layer`, `local`, and `duck`. `broiler` does not count. Archived groups do not count
- The month-bucket average is an API result. Web and mobile plot `egg_count`
- Half-up rounding is the integer rule for a month-bucket average. A remainder of exactly 0.5 rounds up
- Named periods pin their grain. The existing length-based grain rule remains for custom ranges
- Milk, cow production, expenses, and income keep their current formulas and `{ bucket_start, value }` shape
- Do not edit application code in Inception

### Business Constraints
- Ship as intent `008` after `007-egg-production-graph`
- Week, month, and year egg values stay comparable as eggs per day

---

## Assumptions

| Assumption | Risk if Invalid | Mitigation |
|------------|-----------------|------------|
| Half-up rounding is the integer rule, so 0.5 becomes 1 | The owner wants the average truncated toward 0 | FR-3 states half up. Correct at Checkpoint 2 |
| `series.hen_headcount` is removed because `hen_count` is on each egg point | Another screen still reads `hen_headcount` | FR-1 removes the key. Correct at Checkpoint 2 if the key must remain |
| Milk, cow production, expenses, and income use the new shared windows and keep their formulas | Those charts must stay on the old calendar windows | FR-6 states one shared window. Correct at Checkpoint 2 if they need separate ranges |
| Day stays today through today | The owner wants Day removed or widened | FR-4 leaves Day as it is |
| A zero hen count shows 0 and leaves `egg_count` on the egg rules | A zero hen count should also force `egg_count` to 0 | FR-2 and FR-3 keep the egg total. Correct at Checkpoint 2 if eggs must be cleared |
| Intent `007` X-axis labels stay, including repeated day numbers on a month that crosses two calendar months | The rolling month should use calendar dates such as `3 Nov` | FR-4 keeps the intent `007` labels |

---

## Open Questions

| Question | Owner | Due Date | Resolution |
|----------|-------|----------|------------|
| Who are the primary users? | Product owner | Checkpoint 1 | Resolved: farm owners |
| Which outcomes are in scope? | Product owner | Checkpoint 1 | Resolved: the listed egg-graph contract, integer counts, month-bucket daily average, client plotting, and integer Y-axis |
| What stays fixed? | Product owner | Checkpoint 1 | Resolved: milk, cow production, expenses, and income stay unchanged in meaning and point shape. `hen_count` keeps the intent `007` definition |
| How long is each view, and what is the Y-axis? | Product owner | Checkpoint 1 | Resolved: week is the past 7 days, month is the past month, year is the past 12 months, each ending today. Y-axis stays smallest − 10 through largest + 10, floored at 0, with integer minimum, maximum, and tick labels |
| How are empty, partial, and zero-hen buckets shown? | Product owner | Checkpoint 1 | Resolved: an empty bucket shows 0. A partial bucket averages the days in the selected range through today. A zero hen count shows 0. Week, month, and year stay comparable |

---

## Reference

- Intent `007-egg-production-graph` quantity rule, Y-axis padding, and X-axis labels
- Checkpoint 1 answers recorded in the inception log on 2026-12-03
- Worked window, with today 2026-12-03: Week 2026-11-27–2026-12-03, Month 2026-11-03–2026-12-03, Year 2025-12-03–2026-12-03

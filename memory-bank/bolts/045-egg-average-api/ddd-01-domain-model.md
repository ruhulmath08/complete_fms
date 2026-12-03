---
unit: 001-egg-average-api
bolt: 045-egg-average-api
stage: model
status: complete
updated: "2026-12-03T06:37:00Z"
---

# Static Model - 045-egg-average-api

## Bounded Context

**Dashboard analytics**, read side only. This bolt replaces the egg-graph portion of the aggregates read model. The egg graph is `egg_production`: a list of `{ date, hen_count, egg_count }`. It does not own poultry-group editing, egg recording, window selection, or chart rendering.

Intent `007` published quantity on `hen_headcount` and egg totals on `egg_production` as `{ bucket_start, value }`. This bolt removes `hen_headcount` from the snapshot and puts the laying-bird quantity on each egg point. Milk, cow production, expenses, and income stay separate series of `{ bucket_start, value }`.

Prior decisions that constrain this context:

- ADR-002: persistence stays behind repository ports. The domain does not choose a session style.
- ADR-005: egg rows and poultry groups are read only for the requesting owner.
- ADR-004: an archived poultry group stays stored and is excluded from the laying-bird quantity.

## Domain Entities

| Entity | Properties | Business Rules |
|--------|------------|----------------|
| PoultryGroup | id, owner_id, type, bird_count, is_archived | Owned by one farm. Type is broiler, duck, layer, or local. Archived groups are inactive and do not contribute birds |
| EggProduction | owner_id, produced_at, quantity | An egg record belongs to one owner. Its farm-local date decides which day, and therefore which bucket, receives it |
| EggGraphPoint | date, hen_count, egg_count | One bucket of the egg graph. `date` is the bucket start. Both counts are integers. The point is returned even when both counts are 0 |
| DashboardSeriesPoint | bucket_start, value | One point of milk, cow production, expenses, or income. This bolt does not change that shape or those formulas |
| DashboardSnapshot | owner_id, from, to, grain, timezone, egg_production, other_series | A read model for one request. It is not stored. It never writes poultry, egg, milk, or ledger rows |
| FarmSettings | owner_id, timezone | Supplies the farm-local clock already used to reject a range that ends in the future |

## Value Objects

| Value Object | Properties | Constraints |
|--------------|------------|-------------|
| PoultryType | broiler, duck, layer, or local | Laying types are duck, layer, and local. Broiler is not a laying type |
| BirdCount | non-negative integer | A missing count counts as zero |
| LayingBirdQuantity | integer | Sum of BirdCount for the owner's non-archived laying groups. The same integer is copied onto every EggGraphPoint as `hen_count`. Zero laying birds produce `hen_count` 0 and do not force `egg_count` to 0 |
| EggCount | integer ≥ 0 | Eggs per day for one bucket. JSON integer, not a decimal string |
| BucketDate | YYYY-MM-DD | The start of the bucket. This is the point's `date` |
| DateRange | from, to | Inclusive farm-local calendar dates. `to` must not be after farm-local today |
| PeriodGrain | day, week, or month | The bucket size requested by the client. This bolt does not add a grain. A year view is a client window that requests month grain |
| IncludedDays | ordered farm-local dates | For a day bucket, the single bucket date when it falls inside the range. For a month bucket, the calendar days of that month that also fall inside the selected range through today. Days with no egg records remain in the set |
| HalfUpQuotient | numerator, divisor | `egg_count` for a month bucket. Divisor is the count of IncludedDays. Numerator is the eggs whose farm-local date is in that set. A divisor of 0 yields 0. Otherwise round half up: a fraction of 0.5 or more rounds to the next integer. The result is an EggCount |
| SeriesKey | egg_production, milk, cow_production, expenses_cost, income | `hen_headcount` is not a key in this snapshot |

## Aggregates

| Aggregate Root | Members | Invariants |
|----------------|---------|------------|
| PoultryGroup | The group itself | Owner is fixed. Archived groups and broiler groups do not contribute to LayingBirdQuantity. This bolt adds no command to the group |
| DashboardSnapshot | egg_production points plus four unchanged series | Computed for one owner, one DateRange, and one PeriodGrain. `egg_production` is the only egg-graph series. Each point has `date`, `hen_count`, and `egg_count`. `hen_count` is the current LayingBirdQuantity on every point. Day grain sets `egg_count` to that day's eggs, as an integer, or 0 when that day has none. Month grain sets `egg_count` to the HalfUpQuotient of IncludedDays. Week grain, when requested, keeps its existing bucket boundaries and uses the same eggs-per-day rule as its bucket size: a day-sized bucket uses the day rule. Another owner's groups and eggs are absent. Milk, cow production, expenses, and income keep their current sums and `{ bucket_start, value }` points for the same range and grain |

Worked invariants:

- 40 layer + 10 local + 25 duck + 30 broiler, none archived, produces `hen_count` 75 on every point.
- A day with 12 eggs has `egg_count` 12. A day with no eggs is still returned with `egg_count` 0.
- 300 eggs across 30 included days produce `egg_count` 10. One egg over 2 days produces 1. Two eggs over 3 days produce 1.
- Today 2026-12-03 and range 2025-12-03 through 2026-12-03: December 2026 uses 2026-12-01 through 2026-12-03, so 10 eggs in those three days produce `egg_count` 3. December 2025 uses 2025-12-03 through 2025-12-31 (29 days). January 2026 uses all 31 days.
- 300 eggs in a 30-day month with laying-bird quantity 75 produce `egg_count` 10 and `hen_count` 75. The monthly total is not the plotted value.
- A custom range on month grain uses the same month-bucket quotient.

## Domain Events

| Event | Trigger | Payload |
|-------|---------|---------|
| LayingBirdQuantityCalculated | Aggregates are requested | owner_id, hen_count, bucket_count |
| EggsPerDayCalculated | Each egg point is built | owner_id, date, grain, included_day_count, egg_count |
| DashboardAggregatesViewed | The existing aggregates query succeeds | owner_id, from, to, grain |
| FutureDateRejected | The range ends after farm-local today | owner_id, to, today_local |

No new event is stored. These names describe the query. The bolt does not add a write model.

## Domain Services

| Service | Operations | Dependencies |
|---------|------------|--------------|
| LayingBirdQuantityService | quantity_for(owner_id) → LayingBirdQuantity | Poultry groups for that owner |
| EggsPerDayService | count_for(owner_id, bucket, grain, range) → EggCount | Egg records for that owner, farm-local clock, IncludedDays, HalfUpQuotient |
| DashboardAggregateService | get_aggregates(owner_id, from, to, grain) → DashboardSnapshot | LayingBirdQuantityService, EggsPerDayService, existing milk, cow, and ledger series, farm clock |

`get_aggregates` still validates the date range and rejects a future end date before it builds series. It still answers with one snapshot. It does not accept a second query for the egg graph.

## Repository Interfaces

| Repository | Entity | Methods |
|------------|--------|---------|
| PoultryGroupRepository | PoultryGroup | sum_laying_birds(owner_id) → LayingBirdQuantity. Includes duck, layer, and local. Excludes broiler and archived. Filters by owner |
| EggProductionRepository | EggProduction | eggs_by_local_day(owner_id, from, to) → eggs on each farm-local day in the range. Filters by owner. Days with no rows are absent from the map and count as zero eggs |
| DashboardReadRepository | DashboardSnapshot | get_aggregates(owner_id, from, to, grain). Same route as today. Egg graph uses EggGraphPoint. The other four series stay DashboardSeriesPoint. No `hen_headcount` field |

Ports stay free of persistence details, per ADR-002. Every read filters `owner_id`, per ADR-005.

## Ubiquitous Language

| Term | Definition |
|------|------------|
| Laying bird | A bird in a non-archived duck, layer, or local group |
| Broiler | A poultry group type that is excluded from the laying-bird quantity |
| Laying-bird quantity | The current sum of laying-bird counts for one owner. It is `hen_count` |
| Hen count | The integer laying-bird quantity on an egg-graph point. A farm with no laying birds sends 0 |
| Egg count | The integer eggs per day for one bucket. It is not a monthly total |
| Eggs per day | The comparable quantity across day buckets and month buckets. A day bucket is that day's eggs. A month bucket is the average eggs per included day |
| Included days | The farm-local days of a bucket that also lie in the selected range through today, including days with no eggs |
| Half up | The rounding rule for a month-bucket average. A remainder of exactly 0.5 rounds to the next integer |
| Bucket date | The start of the bucket, returned as `date` |
| Egg graph point | `{ date, hen_count, egg_count }` |
| Empty bucket | A bucket that is still returned. `egg_count` is 0 when no eggs fall on its included days |
| Dashboard snapshot | The egg-graph list plus milk, cow production, expenses, and income for one owner and one range |
| Farm-local today | The calendar date of now in the farm timezone. A range ending after it is rejected |
| Hen headcount | The series key removed by this bolt. Quantity now travels only as `hen_count` |

## Story Coverage

| Story | Domain coverage |
|-------|-----------------|
| 001-egg-production-points | EggGraphPoint, SeriesKey without `hen_headcount`, the four unchanged series, and owner isolation. A point with no birds and no eggs is `{ date, 0, 0 }` |
| 002-laying-bird-hen-count | LayingBirdQuantity, PoultryType, archived and broiler exclusions, and the same integer on every point. The worked example is 40 layer + 10 local + 25 duck + 30 broiler = 75. Zero laying birds show 0 and leave `egg_count` on the egg rules |
| 003-eggs-per-day | IncludedDays, HalfUpQuotient, day-grain totals, empty buckets, the December 2025 and December 2026 partial buckets, a full January, the 300-eggs-to-10 example, custom month grain, and future-date exclusion |

## Open Questions (for Technical Design)

None. Checkpoint 1 and Checkpoint 2 fixed the point shape, the laying-bird definition, half-up rounding, partial buckets, and the removal of `hen_headcount`. Window selection stays a client concern.

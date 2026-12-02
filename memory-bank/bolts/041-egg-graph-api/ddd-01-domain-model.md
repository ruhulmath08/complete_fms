---
unit: 001-egg-graph-api
bolt: 041-egg-graph-api
stage: model
status: complete
updated: "2026-12-02T12:18:00Z"
---

# Static Model - 041-egg-graph-api

## Bounded Context

**Dashboard analytics**, read side only. This bolt changes the meaning of the existing **hen headcount** series so it is the current **laying-bird quantity**. It does not own poultry-group editing, egg recording, or chart rendering.

The context already publishes six series for one owner and one date range: `egg_production`, `hen_headcount`, `milk`, `cow_production`, `expenses_cost`, and `income`. This bolt changes only how `hen_headcount` is calculated. Egg totals, the other four series, the route, the series keys, and owner scope stay as they are.

## Domain Entities

| Entity | Properties | Business Rules |
|--------|------------|----------------|
| PoultryGroup | id, owner_id, type, bird_count, is_archived | Owned by one farm. Type is broiler, duck, layer, or local. Archived groups are inactive |
| EggProduction | owner_id, produced_at, quantity | An egg total belongs to the owner. Its farm-local date decides which bucket receives it. This bolt does not change that rule |
| DashboardBucket | bucket_start, value | One point in the requested grain. Value is a decimal quantity |
| DashboardSnapshot | owner_id, from, to, grain, timezone, series | A read model for one request. It is not stored. It never writes poultry or egg rows |
| FarmSettings | owner_id, timezone | Supplies the farm-local clock already used to reject a range that ends in the future |

## Value Objects

| Value Object | Properties | Constraints |
|--------------|------------|-------------|
| PoultryType | broiler, duck, layer, or local | Only duck, layer, and local are laying types. Broiler is not |
| BirdCount | non-negative integer | A missing count counts as zero |
| LayingBirdQuantity | decimal | Sum of BirdCount for the owner's non-archived laying groups. The same number is copied onto every bucket |
| DateRange | from, to | Inclusive calendar dates. `to` must not be after farm-local today |
| PeriodGrain | day, week, month, or year | Chooses the buckets. This bolt does not add a grain |
| SeriesPoint | bucket_start, value | JSON shape of one dashboard point |
| SeriesKey | egg_production, hen_headcount, milk, cow_production, expenses_cost, income | `hen_headcount` keeps its key and now means LayingBirdQuantity |

## Aggregates

| Aggregate Root | Members | Invariants |
|----------------|---------|------------|
| PoultryGroup | The group itself | Owner is fixed. Archived groups and broiler groups do not contribute to LayingBirdQuantity. This bolt does not add commands to the group |
| DashboardSnapshot | Six series of SeriesPoint | Computed for one owner, one DateRange, and one PeriodGrain. `hen_headcount` is the laying-bird snapshot on every bucket. `egg_production` is still the per-bucket egg sum. The other four series are unchanged. Another owner's groups and eggs are absent |

## Domain Events

| Event | Trigger | Payload |
|-------|---------|---------|
| LayingBirdQuantityCalculated | Aggregates are requested | owner_id, quantity, bucket_count |
| DashboardAggregatesViewed | The existing aggregates query succeeds | owner_id, from, to, grain |
| FutureDateRejected | The range ends after farm-local today | owner_id, to, today_local |

No new event is stored. These names describe the query. The bolt does not add a write model.

## Domain Services

| Service | Operations | Dependencies |
|---------|------------|--------------|
| LayingBirdQuantityService | quantity_for(owner_id) → one current total | Poultry groups for that owner |
| DashboardAggregateService | get_aggregates(owner_id, from, to, grain) → DashboardSnapshot | LayingBirdQuantityService, existing egg sum, existing milk, cow, and ledger series, farm clock |

`get_aggregates` still validates the date range and rejects a future end date before it builds series.

## Repository Interfaces

| Repository | Entity | Methods |
|------------|--------|---------|
| PoultryGroupRepository | PoultryGroup | sum_laying_birds(owner_id) → BirdCount. Includes duck, layer, and local. Excludes broiler and archived. Filters by owner |
| EggProductionRepository | EggProduction | Existing sum by owner, farm-local date, and grain. Unchanged |
| DashboardReadRepository | DashboardSnapshot | get_aggregates(owner_id, from, to, grain). Same query as today. No new field and no second query |

## Ubiquitous Language

| Term | Definition |
|------|------------|
| Laying bird | A bird in a non-archived duck, layer, or local group |
| Broiler | A poultry group type that is not a laying bird and is excluded from quantity |
| Laying-bird quantity | The current sum of laying-bird counts for one owner |
| Snapshot | That current sum repeated on every bucket. It is not a reconstruction of past flock size |
| Hen headcount | The existing series key `hen_headcount`. In this intent it carries the laying-bird quantity. The chart label Quantity is a client concern |
| Egg production | The existing per-bucket sum of egg quantity. Unchanged |
| Dashboard snapshot | The six series returned for one owner and one range |
| Farm-local today | The calendar date of now in the farm timezone. A range ending after it is rejected |

## Story Coverage

| Story | Domain coverage |
|-------|-----------------|
| 001-laying-bird-quantity | LayingBirdQuantity, PoultryType, the archived and broiler exclusions, and the snapshot repeated on every bucket. The worked example is 40 layer + 10 local + 25 duck + 30 broiler = 75 |
| 002-egg-series-and-owner-scope | DashboardSnapshot keeps `egg_production` and the other four series, keeps both keys and the SeriesPoint shape, and stays limited to the requesting owner |

## Open Questions (for Technical Design)

None. Checkpoint 1 and Checkpoint 2 fixed the bird types, the snapshot rule, the unchanged egg series, and the kept JSON key.

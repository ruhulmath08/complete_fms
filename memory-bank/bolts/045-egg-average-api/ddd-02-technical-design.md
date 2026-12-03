---
unit: 001-egg-average-api
bolt: 045-egg-average-api
stage: design
status: complete
updated: "2026-12-03T06:39:00Z"
---

# Technical Design - 045-egg-average-api

## Architecture Pattern

Extend the existing modular FastAPI dashboard read model. Keep `GET /api/v1/dashboard/aggregates`. Change the egg-graph series inside the current aggregate service and add one pure rule for eggs per day.

**Rationale**: The route, owner scope, grain parsing, and the other four series already exist. Intent `008` changes the egg-graph payload and the egg calculation. Web and mobile bolts consume this response later. No new module, table, or endpoint.

## Layer Structure

```text
┌─────────────────────────────────────┐
│ Presentation                        │  Aggregates schema: egg points change; other series stay
├─────────────────────────────────────┤
│ Application                         │  DashboardAggregateService builds one snapshot
├─────────────────────────────────────┤
│ Domain                              │  Included days and half-up eggs per day
├─────────────────────────────────────┤
│ Infrastructure                      │  Existing poultry group and egg tables; no migration
└─────────────────────────────────────┘
```

### Backend touchpoints (this bolt)

```text
backend/app/modules/dashboard/
├── domain/          # pure included-day and half-up rule
├── application/     # one laying-bird integer and one egg count per bucket
└── presentation/    # egg_production points; drop hen_headcount

backend/tests/
├── unit/            # half-up and partial-month examples
└── integration/
    └── test_dashboard_api.py
```

No web or mobile files in this bolt.

## Construction Decisions

| Decision | Choice | Notes |
|----------|--------|-------|
| Route | Keep `GET /api/v1/dashboard/aggregates` | Approved contract. Same query: `from`, `to`, `grain` |
| Version path | Stay on `/api/v1` | The egg-graph shape is breaking. Both clients in this product change in later bolts. A new version path is not added |
| Egg series | `series.egg_production` is `{ date, hen_count, egg_count }` | `date` is the bucket start, `YYYY-MM-DD`. Both counts are JSON integers |
| Removed key | `series.hen_headcount` is absent | Quantity travels only on `hen_count` |
| Who counts | Non-archived `duck`, `layer`, and `local` | `broiler` excluded. Worked example: 40 + 10 + 25, ignoring 30 broilers, is 75 |
| When | Current snapshot | The same integer is copied onto every egg point. No historical flock |
| Eggs per day | One rule for every bucket | `egg_count` = eggs on the bucket's included days ÷ the number of those days, rounded half up |
| Included days | Bucket span clipped to `[from, to]` | Days with no eggs stay in the divisor. `to` is already rejected when it is after farm-local today |
| Rounding | Half up, not banker's rounding | 1 egg over 2 days is 1. 2 eggs over 3 days is 1. 100 eggs over 30 days is 3. 300 over 30 is 10 |
| Zero birds | `hen_count` 0 | `egg_count` still follows the egg rule |
| Empty bucket | Point is present | `egg_count` is 0 |
| Other series | Unchanged | `milk`, `cow_production`, `expenses_cost`, and `income` stay `{ bucket_start, value }` with their current formulas |
| Grain | Unchanged request values | This bolt does not add a grain. A one-day bucket and a multi-day bucket share the eggs-per-day rule |
| Future dates | Unchanged | Existing farm-local rejection stays |
| Migration | None | No new column |
| ADR | One candidate for Stage 3 | Staying on `v1` while breaking the egg-graph shape differs from the API versioning standard |

## API Design

Base: `/api/v1`. Auth: Bearer access token. JSON snake_case. Errors `{code, message, details?}`.

| Endpoint | Method | Auth | Request | Response |
|----------|--------|------|---------|----------|
| `/api/v1/dashboard/aggregates` | GET | Owner | `from`, `to`, `grain` as the route accepts them today | DashboardAggregates |

Response shape:

```json
{
  "from": "YYYY-MM-DD",
  "to": "YYYY-MM-DD",
  "grain": "month",
  "timezone": "Asia/Dhaka",
  "series": {
    "egg_production": [
      { "date": "YYYY-MM-DD", "hen_count": 75, "egg_count": 10 }
    ],
    "milk": [{ "bucket_start": "YYYY-MM-DD", "value": "0.00" }],
    "cow_production": [{ "bucket_start": "YYYY-MM-DD", "value": "0.00" }],
    "expenses_cost": [{ "bucket_start": "YYYY-MM-DD", "value": "0.00" }],
    "income": [{ "bucket_start": "YYYY-MM-DD", "value": "0.00" }]
  }
}
```

`hen_count` and `egg_count` are JSON numbers with no fractional part. The other series keep their current decimal-string `value`.

### Eggs-per-day rule

For each existing bucket start:

1. Take the calendar days that belong to that bucket.
2. Keep the days that also satisfy `from ≤ day ≤ to`.
3. Sum egg quantity whose farm-local date is one of those days. A day with no rows contributes 0.
4. If the day count is 0, `egg_count` is 0.
5. Otherwise divide the sum by the day count and round half up to an integer.

A day bucket has one included day, so `egg_count` is that day's eggs. A month bucket uses the clipped month. The December examples are:

- Range 2025-12-03 through 2026-12-03, today 2026-12-03.
- December 2026 uses 2026-12-01 through 2026-12-03. Ten eggs produce `egg_count` 3.
- December 2025 uses 2025-12-03 through 2025-12-31, which is 29 days.
- January 2026 uses all 31 days.

Half-up is implemented with an explicit half-up quantize. Python's default `round` is not the rule, because it uses banker's rounding.

## Data Persistence

| Table | Columns used | Relationships |
|-------|----------------|---------------|
| Poultry groups | owner_id, type, bird_count, is_archived | No new column. Sum `bird_count` where owner matches, type is duck, layer, or local, and the group is not archived. Return an integer |
| Egg production | owner_id, produced_at, quantity | No new column. Group by farm-local date inside the range, then apply the eggs-per-day rule in memory |

No Alembic revision. SQLAlchemy stays synchronous behind the existing service, per ADR-002. Both reads filter `owner_id`, per ADR-005.

## Security Design

| Concern | Approach |
|---------|----------|
| Authentication | Existing bearer access token on the aggregates route |
| Authorization | The laying-bird sum and the egg read both filter by the signed-in owner. Another owner's groups and eggs are absent |
| Data Encryption | No new secret or payload. Transport stays the existing HTTPS deployment |

## NFR Implementation

| Requirement | Design Approach |
|-------------|-----------------|
| Performance | One aggregates response. Day totals are computed from the existing egg read. No second request |
| Scalability | One scalar laying-bird sum per owner, then one integer average per bucket already built for the range |
| Reliability | No laying birds yields `hen_count` 0. No eggs on an included day yields a present point with `egg_count` 0. The other series still return |
| Whole numbers | Domain rule returns integers. The schema declares `hen_count` and `egg_count` as integers |
| Client agreement | The response fields are the contract. This bolt does not calculate a display average for the clients |

## Error Handling

| Error Type | Code | Response |
|------------|------|----------|
| Missing or invalid token | 401 | Existing auth error |
| `to` after farm-local today | 422 | Existing future-date error |
| Unknown grain or inverted range | 422 | Existing validation error |
| No laying groups | 200 | Every `hen_count` is 0 |
| No eggs in a bucket | 200 | That point's `egg_count` is 0 |

No new error code.

## External Dependencies

| Service | Purpose | Integration |
|---------|---------|-------------|
| PostgreSQL | Poultry groups and egg rows | Existing SQLAlchemy session |
| Web and mobile | Later bolts `046` and `047` | Same GET. This bolt does not call them |

## Test Plan

| Case | Expected |
|------|----------|
| Successful body | `egg_production` points have `date`, `hen_count`, and `egg_count`. `hen_headcount` is absent. The other four series still use `bucket_start` and `value` |
| 40 layer, 10 local, 25 duck, 30 broiler, all active | Every `hen_count` is 75 |
| An archived layer, local, or duck group | Its birds are not in the 75 |
| Only active broilers, or no laying groups | Every `hen_count` is 0 |
| A day with no eggs | The point is present and `egg_count` is 0. `hen_count` stays 75 when that is the quantity |
| Day grain, 12 eggs that day | `egg_count` is 12 |
| Month bucket, 300 eggs over 30 included days | `egg_count` is 10 |
| 1 egg over 2 days | `egg_count` is 1 |
| 2 eggs over 3 days | `egg_count` is 1 |
| Today 2026-12-03, range 2025-12-03 through 2026-12-03, 10 eggs on 1–3 Dec 2026 | December 2026 `egg_count` is 3 |
| That same range | December 2025 uses 29 days. January 2026 uses 31 days |
| 300 eggs over 30 days and quantity 75 | `egg_count` is 10 and `hen_count` is 75 |
| Custom month grain | The same average |
| Eggs after farm-local today | Existing rejection, or those eggs are outside the range |
| A second owner | Their birds and eggs are absent |

## Story Coverage

| Story | Design coverage |
|-------|-----------------|
| 001-egg-production-points | Response shape, removed key, unchanged series, owner filter |
| 002-laying-bird-hen-count | Type filter, archive filter, integer snapshot, zero birds |
| 003-eggs-per-day | Included days, half-up, partial December, full January, empty bucket, custom month grain |

---
unit: 001-egg-graph-api
bolt: 041-egg-graph-api
stage: design
status: complete
updated: "2026-12-02T12:21:00Z"
---

# Technical Design - 041-egg-graph-api

## Architecture Pattern

Extend the existing modular FastAPI dashboard read model. Do not add a module, a route, or a column. Change the laying-bird rule inside the current aggregate service.

**Rationale**: `GET /api/v1/dashboard/aggregates` already returns `hen_headcount`. Intent `007` changes that series' meaning and keeps the key, the egg series, and the other four series. Clients in later bolts read the same response.

## Layer Structure

```text
┌─────────────────────────────────────┐
│ Presentation                        │  Existing aggregates schema, unchanged
├─────────────────────────────────────┤
│ Application                         │  DashboardAggregateService
├─────────────────────────────────────┤
│ Domain                              │  Laying-bird rule: duck, layer, local; not archived
├─────────────────────────────────────┤
│ Infrastructure                      │  Existing poultry group and egg tables; no migration
└─────────────────────────────────────┘
```

### Backend touchpoints (this bolt)

```text
backend/app/modules/dashboard/
├── application/     # hen-headcount sum becomes the laying-bird snapshot
├── presentation/    # response schema stays; document the new meaning
└── domain/          # no new type file unless the rule does not fit the service

backend/tests/integration/
└── test_dashboard_api.py   # broiler exclusion, archive exclusion, egg series, owner scope
```

No web or mobile files in this bolt.

## Construction Decisions

| Decision           | Choice                                    | Notes                                                                    |
| ------------------ | ----------------------------------------- | ------------------------------------------------------------------------ |
| Series key         | Keep `hen_headcount`                      | Clients label it Quantity. No second field                               |
| Who counts         | Non-archived `duck`, `layer`, and `local` | `broiler` excluded. Worked example: 40 + 10 + 25 + 30 broiler = 75       |
| When               | Current snapshot                          | Same decimal copied onto every bucket in the range. No historical flock  |
| Missing bird count | Treat as 0                                | Does not fail the request                                                |
| Egg series         | Unchanged                                 | Still the owner's egg quantity by farm-local date and bucket             |
| Other series       | Unchanged                                 | `milk`, `cow_production`, `expenses_cost`, `income` stay on the response |
| Route and grain    | Unchanged                                 | Same query parameters. No new grain                                      |
| Future dates       | Unchanged                                 | Existing farm-local rejection stays                                      |
| Migration          | None                                      | Filter uses the existing group type and archive flag                     |
| ADR                | No                                        | One filter on an existing read model. Stage 3 can be skipped             |

## API Design

Base: `/api/v1`. Auth: Bearer access token. JSON snake_case. Errors `{code, message, details?}`.

| Endpoint                       | Method | Auth  | Request                                                      | Response            |
| ------------------------------ | ------ | ----- | ------------------------------------------------------------ | ------------------- |
| `/api/v1/dashboard/aggregates` | GET    | Owner | `from`, `to`, `grain` (`day` \| `week` \| `month` \| `year`) | DashboardAggregates |

Response shape, unchanged:

```json
{
  "from": "YYYY-MM-DD",
  "to": "YYYY-MM-DD",
  "grain": "month",
  "timezone": "Asia/Dhaka",
  "series": {
    "egg_production": [{ "bucket_start": "YYYY-MM-DD", "value": "0.00" }],
    "hen_headcount": [{ "bucket_start": "YYYY-MM-DD", "value": "75.00" }],
    "milk": [{ "bucket_start": "YYYY-MM-DD", "value": "0.00" }],
    "cow_production": [{ "bucket_start": "YYYY-MM-DD", "value": "0.00" }],
    "expenses_cost": [{ "bucket_start": "YYYY-MM-DD", "value": "0.00" }],
    "income": [{ "bucket_start": "YYYY-MM-DD", "value": "0.00" }]
  }
}
```

`value` stays a decimal string. For `hen_headcount`, every bucket in the range has the same laying-bird total.

## Data Persistence

| Table          | Columns used                            | Relationships                                                                                                     |
| -------------- | --------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| Poultry groups | owner_id, type, bird_count, is_archived | No new column. Sum `bird_count` where owner matches, type is duck, layer, or local, and the group is not archived |
| Egg production | owner_id, produced_at, quantity         | Unchanged. Existing bucket sum                                                                                    |

No Alembic revision.

## Security Design

| Concern         | Approach                                                                                                 |
| --------------- | -------------------------------------------------------------------------------------------------------- |
| Authentication  | Existing bearer access token on the aggregates route                                                     |
| Authorization   | The sum and the egg query both filter by the signed-in owner. Another owner's groups and eggs are absent |
| Data Encryption | No new secret or payload. Transport stays the existing HTTPS deployment                                  |

## NFR Implementation

| Requirement                 | Design Approach                                                                                         |
| --------------------------- | ------------------------------------------------------------------------------------------------------- |
| Performance                 | One aggregates response. The new predicate is part of the existing headcount read, not a second request |
| Scalability                 | One scalar sum per owner, then copied onto the buckets already built for the range                      |
| Reliability                 | Empty laying stock yields `0` on every bucket. The request still returns the other series               |
| Readability of the contract | Tests name the laying-bird rule so the kept key cannot be read as "all poultry"                         |

## Error Handling

| Error Type                      | Code | Response                          |
| ------------------------------- | ---- | --------------------------------- |
| Missing or invalid token        | 401  | Existing auth error               |
| `to` after farm-local today     | 422  | Existing future-date error        |
| Unknown grain or inverted range | 422  | Existing validation error         |
| No laying groups                | 200  | `hen_headcount` values are `0.00` |

No new error code.

## External Dependencies

| Service        | Purpose                     | Integration                            |
| -------------- | --------------------------- | -------------------------------------- |
| PostgreSQL     | Poultry groups and egg rows | Existing SQLAlchemy session            |
| Web and mobile | Later bolts                 | Same GET. This bolt does not call them |

## Test Plan

| Case                                                | Expected                                                              |
| --------------------------------------------------- | --------------------------------------------------------------------- |
| 40 layer, 10 local, 25 duck, 30 broiler, all active | Every `hen_headcount` value is 75                                     |
| An archived layer, local, or duck group             | Its birds are not in the 75                                           |
| Only active broilers                                | Every `hen_headcount` value is 0                                      |
| Two or more buckets                                 | The same snapshot on each bucket                                      |
| Eggs inside the range                               | `egg_production` still sums those quantities by bucket                |
| A second owner                                      | Their birds and eggs are absent from the first owner's response       |
| Successful body                                     | All six series keys remain, each point has `bucket_start` and `value` |

## Story Coverage

| Story                          | Design coverage                                            |
| ------------------------------ | ---------------------------------------------------------- |
| 001-laying-bird-quantity       | Type filter, archive filter, snapshot copy, worked example |
| 002-egg-series-and-owner-scope | Unchanged egg sum, six keys, owner filter, no new request  |

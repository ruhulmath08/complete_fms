---
bolt: 045-egg-average-api
created: "2026-12-03T06:42:00Z"
status: accepted
superseded_by: null
---

# ADR-008: Keep the Egg-Graph Shape Change on /api/v1

## Context

Intent `008` changes `GET /api/v1/dashboard/aggregates`. `series.egg_production` becomes a list of `{ date, hen_count, egg_count }`, and `series.hen_headcount` is removed. API conventions say a breaking response change requires a new version path. Both product clients, web and mobile, will be updated in later bolts of this same intent. There is no external consumer of the old egg-graph shape.

## Decision

Keep the breaking egg-graph response on `GET /api/v1/dashboard/aggregates`. Do not add `/api/v2` for this change. Web bolt `046-egg-average-web` and mobile bolt `047-egg-average-mobile` adopt the new fields. Milk, cow production, expenses, and income stay on the same response with their current point shape.

## Rationale

The dashboard aggregate is an internal contract for the two clients shipped with this product. A second public version would leave the old `hen_headcount` series and the old egg points in place after both clients have moved, with no remaining caller. The exception is limited to this egg-graph shape. It does not change the versioning rule for other breaking API changes.

### Alternatives Considered

| Alternative | Pros | Cons | Why Rejected |
|-------------|------|------|--------------|
| Add `/api/v2/dashboard/aggregates` | Matches the versioning standard | Two live dashboard contracts, and both clients would still have to move | No external caller needs the old shape |
| Keep `hen_headcount` and add the new fields beside it | Non-breaking and additive | Clients could keep reading the old series, and the egg graph would have two quantity sources | The approved contract removes `hen_headcount` |
| Leave the old shape and average on the clients | No API break | The requirements say the API calculates the average and the clients plot those fields | Rejected by the requirements |

## Consequences

### Positive

- One aggregates route and one egg-graph shape
- Later client bolts can switch directly to `date`, `hen_count`, and `egg_count`

### Negative

- This response change breaks a caller that still expects `hen_headcount` and `{ bucket_start, value }` egg points
- The API versioning standard has a recorded exception for this route

### Risks

- An unnoticed caller of `hen_headcount` fails when the key disappears. Mitigation: this product's web and mobile bolts are the callers, and they change before the feature is used. The integration test asserts the key is absent and the new fields are present.

## Related

- **Stories**: `001-egg-production-points`, `002-laying-bird-hen-count`, `003-eggs-per-day`
- **Standards**: API conventions, versioning. This ADR is an exception for the dashboard egg graph. It does not rewrite the standard.
- **Previous ADRs**: None

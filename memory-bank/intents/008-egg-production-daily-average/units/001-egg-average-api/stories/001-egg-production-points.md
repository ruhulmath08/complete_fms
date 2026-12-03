---
id: 001-egg-production-points
unit: 001-egg-average-api
intent: 008-egg-production-daily-average
status: complete
priority: must
created: '2026-12-03T06:33:00Z'
assigned_bolt: 045-egg-average-api
implemented: true
---

# Story: 001-egg-production-points

## User Story

**As a** farm owner
**I want** the dashboard egg graph returned as one list of dates and counts
**So that** web and mobile can read the same fields

## Acceptance Criteria

- [ ] **Given** a successful aggregates response, **When** `series.egg_production` is read, **Then** each element has `date`, `hen_count`, and `egg_count`
- [ ] **Given** a bucket, **When** its point is read, **Then** `date` is that bucket start as `YYYY-MM-DD`
- [ ] **Given** any point, **When** the counts are read, **Then** `hen_count` and `egg_count` are JSON integers
- [ ] **Given** a successful response, **When** the body is read, **Then** `series.hen_headcount` is absent
- [ ] **Given** a successful response, **When** the other series are read, **Then** `milk`, `cow_production`, `expenses_cost`, and `income` are still lists of `{ bucket_start, value }`
- [ ] **Given** two owners, **When** one requests aggregates, **Then** the other owner's birds and eggs are absent

## Technical Notes

Keep the existing aggregates route, grain parsing, and future-date rejection. Replace the egg-graph payload only. Milk, cow production, expenses, and income keep their current formulas.

## Dependencies

### Requires

- None

### Enables

- 002-laying-bird-hen-count
- 003-eggs-per-day
- 002-web-plot-api-points
- 002-mobile-plot-api-points

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Owner has no egg rows and no laying birds | Each returned point has `hen_count` 0 and `egg_count` 0 |
| Eggs on a future farm-local date | Still rejected by the existing future-date rule |

## Out of Scope

- The laying-bird sum itself
- The daily-average formula
- Chart axes

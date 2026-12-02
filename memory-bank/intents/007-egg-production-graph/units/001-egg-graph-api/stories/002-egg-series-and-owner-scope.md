---
id: 002-egg-series-and-owner-scope
unit: 001-egg-graph-api
intent: 007-egg-production-graph
status: complete
priority: must
created: '2026-12-02T12:09:00Z'
assigned_bolt: 041-egg-graph-api
implemented: true
---

# Story: 002-egg-series-and-owner-scope

## User Story

**As a** farm owner
**I want** egg totals and my other dashboard series to stay mine alone
**So that** the graph change does not expose another farm or drop a chart's data

## Acceptance Criteria

- [ ] **Given** the aggregates response, **When** it is read, **Then** `series.hen_headcount` and `series.egg_production` are still present and each point has `bucket_start` and `value`
- [ ] **Given** egg rows inside and outside the range, **When** aggregates are requested, **Then** `egg_production` is still the sum of egg quantity whose farm-local date falls in each bucket
- [ ] **Given** two owners, **When** one requests aggregates, **Then** the other owner's birds and eggs are absent
- [ ] **Given** a successful response, **When** the body is read, **Then** `milk`, `cow_production`, `expenses_cost`, and `income` are still present
- [ ] **Given** the dashboard route, **When** this story is done, **Then** clients still use the existing aggregates request and no new headcount field exists

## Technical Notes

Keep the route, grain parsing, and future-date rejection from intent `005`. Update the existing dashboard API test so it expects the laying-bird sum and still asserts the series keys.

## Dependencies

### Requires

- 001-laying-bird-quantity

### Enables

- 001-web-egg-graph-series
- 001-mobile-syncfusion-egg-graph

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Eggs on a future local date | Still rejected by the existing future-date rule |
| Owner has eggs and no laying groups | `egg_production` keeps its sums and `hen_headcount` is 0 |

## Out of Scope

- Axis formatting
- Removing the Hen headcount chart

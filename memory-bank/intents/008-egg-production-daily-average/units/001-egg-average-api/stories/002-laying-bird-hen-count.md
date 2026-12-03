---
id: 002-laying-bird-hen-count
unit: 001-egg-average-api
intent: 008-egg-production-daily-average
status: complete
priority: must
created: '2026-12-03T06:33:00Z'
assigned_bolt: 045-egg-average-api
implemented: true
---

# Story: 002-laying-bird-hen-count

## User Story

**As a** farm owner
**I want** each egg-graph point to carry my current laying-bird count
**So that** quantity means hens and ducks on every date

## Acceptance Criteria

- [ ] **Given** non-archived groups of 40 layer birds, 10 local birds, 25 ducks, and 30 broilers, **When** aggregates are requested, **Then** every point's `hen_count` is 75
- [ ] **Given** an archived layer, local, or duck group, **When** aggregates are requested, **Then** that group is excluded from `hen_count`
- [ ] **Given** broiler groups only, **When** aggregates are requested, **Then** `hen_count` is 0
- [ ] **Given** a farm with no laying birds, **When** aggregates are requested, **Then** every point's `hen_count` is 0
- [ ] **Given** a day with no eggs, **When** that bucket is returned, **Then** `hen_count` stays the laying-bird quantity
- [ ] **Given** several buckets, **When** the points are read, **Then** the same `hen_count` is repeated on each point

## Technical Notes

Use the intent `007` rule: current `bird_count` of non-archived `layer`, `local`, and `duck` groups. Return it as an integer on `hen_count`.

## Dependencies

### Requires

- 001-egg-production-points

### Enables

- 002-web-plot-api-points
- 002-mobile-plot-api-points

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Bird count is stored as a whole number | `hen_count` is that integer, not a decimal string |
| Eggs exist and laying birds do not | `hen_count` is 0 and `egg_count` still follows the egg rules |

## Out of Scope

- Historical bird counts
- The egg average
- Chart rendering

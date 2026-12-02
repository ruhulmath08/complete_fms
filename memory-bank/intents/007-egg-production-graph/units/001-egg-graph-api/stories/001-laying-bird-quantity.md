---
id: 001-laying-bird-quantity
unit: 001-egg-graph-api
intent: 007-egg-production-graph
status: complete
priority: must
created: '2026-12-02T12:09:00Z'
assigned_bolt: 041-egg-graph-api
implemented: true
---

# Story: 001-laying-bird-quantity

## User Story

**As a** farm owner
**I want** the dashboard quantity to count my hens and ducks
**So that** broilers do not change the egg graph

## Acceptance Criteria

- [ ] **Given** non-archived groups of 40 layer birds, 10 local birds, 25 ducks, and 30 broilers, **When** dashboard aggregates are requested, **Then** every `hen_headcount` bucket value is 75
- [ ] **Given** an archived layer, local, or duck group, **When** aggregates are requested, **Then** that group's `bird_count` is not included
- [ ] **Given** only non-archived broilers, **When** aggregates are requested, **Then** every `hen_headcount` value is 0
- [ ] **Given** a range with more than one bucket, **When** aggregates are requested, **Then** the same current snapshot is repeated on every bucket

## Technical Notes

Change the existing hen-headcount sum in the dashboard aggregate service. Count `PoultryType` values `layer`, `local`, and `duck` where `is_archived` is false. Do not reconstruct past flock sizes.

## Dependencies

### Requires

- None

### Enables

- 002-egg-series-and-owner-scope
- Web and mobile egg-graph stories

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| No poultry groups | Every bucket is 0 |
| Null `bird_count` | Treated as 0 |
| Mixed archived and active ducks | Only the active duck count is included |

## Out of Scope

- Egg totals
- Chart labels
- A new series key

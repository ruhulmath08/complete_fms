---
id: 003-eggs-per-day
unit: 001-egg-average-api
intent: 008-egg-production-daily-average
status: complete
priority: must
created: '2026-12-03T06:33:00Z'
assigned_bolt: 045-egg-average-api
implemented: true
---

# Story: 003-eggs-per-day

## User Story

**As a** farm owner
**I want** each egg count to be eggs per day
**So that** the year view does not plot a monthly total above my laying-bird quantity

## Acceptance Criteria

- [ ] **Given** day grain and 12 eggs on that farm-local day, **When** aggregates are requested, **Then** that point's `egg_count` is 12
- [ ] **Given** day grain and no eggs that day, **When** aggregates are requested, **Then** that point is present and `egg_count` is 0
- [ ] **Given** a month bucket of 30 days with 300 eggs, **When** aggregates are requested, **Then** `egg_count` is 10
- [ ] **Given** a month bucket with 1 egg over 2 days, **When** aggregates are requested, **Then** `egg_count` is 1
- [ ] **Given** a month bucket with 2 eggs over 3 days, **When** aggregates are requested, **Then** `egg_count` is 1
- [ ] **Given** today 2026-12-03 and a range of 2025-12-03 through 2026-12-03, **When** the December 2026 bucket is read, **Then** it uses 2026-12-01 through 2026-12-03, and 10 eggs in those three days produce `egg_count` 3
- [ ] **Given** that same range, **When** the December 2025 bucket is read, **Then** it uses 2025-12-03 through 2025-12-31 (29 days)
- [ ] **Given** that same range, **When** January 2026 is read, **Then** the divisor is all 31 days of January
- [ ] **Given** 300 eggs in a 30-day month and a laying-bird quantity of 75, **When** the year point is read, **Then** `egg_count` is 10 and `hen_count` is 75
- [ ] **Given** a custom range whose grain is month, **When** aggregates are requested, **Then** each month bucket uses this same average
- [ ] **Given** eggs on a future farm-local date, **When** aggregates are requested, **Then** those eggs are excluded

## Technical Notes

The divisor is the farm-local days of the bucket that also fall in the selected range through today. Days with no eggs still count. Round half up: a fraction of 0.5 or more rounds to the next integer. Day grain returns that day's eggs, which is already an eggs-per-day value.

## Dependencies

### Requires

- 001-egg-production-points

### Enables

- 002-web-plot-api-points
- 002-mobile-plot-api-points

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| A month bucket with no days inside the range | The bucket is not given a fabricated positive average; `egg_count` is 0 if the point is returned |
| Eggs recorded on some days only | Silent days stay in the divisor |

## Out of Scope

- Client-side averaging
- Week and month window selection
- Y-axis ticks

---
id: 002-mobile-plot-api-points
unit: 003-egg-average-mobile
intent: 008-egg-production-daily-average
status: complete
priority: must
created: '2026-12-03T06:33:00Z'
assigned_bolt: 047-egg-average-mobile
implemented: true
---

# Story: 002-mobile-plot-api-points

## User Story

**As a** farm owner
**I want** the mobile egg graph to plot the counts the API sends
**So that** the year view shows the same daily average as web

## Acceptance Criteria

- [ ] **Given** `egg_production` points, **When** the egg graph renders, **Then** Quantity uses `hen_count` and Eggs uses `egg_count`
- [ ] **Given** a month-grain response, **When** the graph renders, **Then** it plots `egg_count` as returned and does not divide by days
- [ ] **Given** a point with `egg_count` 0, **When** the graph renders, **Then** that point is drawn at 0
- [ ] **Given** a point with `hen_count` 0, **When** the graph renders, **Then** Quantity is drawn at 0
- [ ] **Given** an `egg_production` list with no points, **When** the graph renders, **Then** the existing empty state is shown
- [ ] **Given** Week, Month, and Year, **When** the X-axis renders, **Then** the intent `007` labels stay, including Bengali calendar dates when that locale is active
- [ ] **Given** the Dashboard, **When** the egg graph loads, **Then** it uses the one aggregates response already requested for the period
- [ ] **Given** the other Dashboard charts, **When** this story is done, **Then** they still use their current series

## Technical Notes

Keep Syncfusion on this graph only. Map `date` to the category axis. Quantity and Eggs strings from intent `007` stay.

## Dependencies

### Requires

- 001-mobile-rolling-windows
- 001-egg-production-points
- 002-laying-bird-hen-count
- 003-eggs-per-day

### Enables

- 003-mobile-integer-y-axis

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| A month window crosses two calendar months | Day-of-month labels can repeat |
| A zero egg count beside a positive hen count | Both series are drawn |

## Out of Scope

- Computing the average on the device
- Syncfusion on any other chart
- New copy

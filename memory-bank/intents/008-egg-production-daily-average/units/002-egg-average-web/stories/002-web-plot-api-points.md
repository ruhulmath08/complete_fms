---
id: 002-web-plot-api-points
unit: 002-egg-average-web
intent: 008-egg-production-daily-average
status: complete
priority: must
created: '2026-12-03T06:33:00Z'
assigned_bolt: 046-egg-average-web
implemented: true
---

# Story: 002-web-plot-api-points

## User Story

**As a** farm owner
**I want** the web egg graph to plot the counts the API sends
**So that** the year view shows the daily average without the page calculating it

## Acceptance Criteria

- [ ] **Given** `egg_production` points, **When** the egg graph renders, **Then** Quantity uses `hen_count` and Eggs uses `egg_count`
- [ ] **Given** a month-grain response, **When** the graph renders, **Then** it plots `egg_count` as returned and does not divide by days
- [ ] **Given** a point with `egg_count` 0, **When** the graph renders, **Then** that point is drawn at 0
- [ ] **Given** a point with `hen_count` 0, **When** the graph renders, **Then** Quantity is drawn at 0
- [ ] **Given** an `egg_production` list with no points, **When** the graph renders, **Then** the existing empty state is shown
- [ ] **Given** Week, **When** the X-axis renders, **Then** labels stay calendar dates such as `2 Dec`
- [ ] **Given** Month, **When** the X-axis renders, **Then** labels stay the day of the month on every other day
- [ ] **Given** Year, **When** the X-axis renders, **Then** labels stay `Jan`, `Feb`, `March`, `Apr`, `May`, `Jun`, `Jul`, `Aug`, `Sep`, `Oct`, `Nov`, and `Dec`
- [ ] **Given** the Dashboard, **When** the egg graph loads, **Then** it uses the one aggregates response already requested for the period

## Technical Notes

Read `date` as the bucket date. Leave the milk, cow production, expenses, and income charts on their current series keys.

## Dependencies

### Requires

- 001-web-rolling-windows
- 001-egg-production-points
- 002-laying-bird-hen-count
- 003-eggs-per-day

### Enables

- 003-web-integer-y-axis

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| A month window crosses two calendar months | Day-of-month labels can repeat, matching the intent `007` rule |
| A zero egg count beside a positive hen count | Both points are drawn |

## Out of Scope

- Computing the average in the browser
- Changing the other four charts' series
- Mobile

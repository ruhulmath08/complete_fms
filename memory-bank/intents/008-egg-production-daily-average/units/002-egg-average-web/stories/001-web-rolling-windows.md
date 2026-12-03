---
id: 001-web-rolling-windows
unit: 002-egg-average-web
intent: 008-egg-production-daily-average
status: complete
priority: must
created: '2026-12-03T06:33:00Z'
assigned_bolt: 046-egg-average-web
implemented: true
---

# Story: 001-web-rolling-windows

## User Story

**As a** farm owner
**I want** Week, Month, and Year to end today and cover the preceding period
**So that** the web Dashboard shows the recent past rather than the calendar start

## Acceptance Criteria

- [ ] **Given** today 2026-12-03, **When** Week is selected, **Then** the request uses `from` 2026-11-27, `to` 2026-12-03, and grain `day`
- [ ] **Given** today 2026-12-03, **When** Month is selected, **Then** the request uses `from` 2026-11-03, `to` 2026-12-03, and grain `day`
- [ ] **Given** today 2026-12-03, **When** Year is selected, **Then** the request uses `from` 2025-12-03, `to` 2026-12-03, and grain `month`
- [ ] **Given** today 2026-03-31, **When** Month is selected, **Then** `from` is 2026-02-28
- [ ] **Given** today 2028-02-29, **When** Year is selected, **Then** `from` is 2027-02-28
- [ ] **Given** today, **When** Day is selected, **Then** the request is still today through today with grain `day`
- [ ] **Given** a rolling month longer than 31 days, such as 2026-02-28 through 2026-03-31, **When** Month is selected, **Then** the grain is still `day`
- [ ] **Given** a custom range, **When** it is applied, **Then** grain still follows the existing length rule
- [ ] **Given** Week, Month, or Year, **When** the aggregates request is sent, **Then** milk, cow production, expenses, and income use that same window

## Technical Notes

Change the web `periodRange` for week, month, and year. Keep one aggregates request. The X-axis label rules from intent `007` stay with the chart stories.

## Dependencies

### Requires

- None for the date helper
- 001-egg-production-points before the Dashboard can render the new points

### Enables

- 002-web-plot-api-points

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Today is the 31st and the previous month is shorter | Month starts on the last day of the previous month |
| Today is 29 February and the previous year is not a leap year | Year starts on 28 February |

## Out of Scope

- The daily-average formula
- Mobile windows
- Removing the Day control

---
id: 001-mobile-rolling-windows
unit: 003-egg-average-mobile
intent: 008-egg-production-daily-average
status: complete
priority: must
created: '2026-12-03T06:33:00Z'
assigned_bolt: 047-egg-average-mobile
implemented: true
---

# Story: 001-mobile-rolling-windows

## User Story

**As a** farm owner
**I want** the mobile Week, Month, and Year ranges to match the web Dashboard
**So that** both apps show the same preceding period ending today

## Acceptance Criteria

- [ ] **Given** today 2026-12-03, **When** Week is selected, **Then** the request uses `from` 2026-11-27, `to` 2026-12-03, and grain `day`
- [ ] **Given** today 2026-12-03, **When** Month is selected, **Then** the request uses `from` 2026-11-03, `to` 2026-12-03, and grain `day`
- [ ] **Given** today 2026-12-03, **When** Year is selected, **Then** the request uses `from` 2025-12-03, `to` 2026-12-03, and grain `month`
- [ ] **Given** today 2026-03-31, **When** Month is selected, **Then** `from` is 2026-02-28
- [ ] **Given** today 2028-02-29, **When** Year is selected, **Then** `from` is 2027-02-28
- [ ] **Given** today, **When** Day is selected, **Then** the request is still today through today with grain `day`
- [ ] **Given** a rolling month longer than 31 days, **When** Month is selected, **Then** the grain is still `day`
- [ ] **Given** the same today, **When** web and mobile select the same view, **Then** they send the same `from`, `to`, and grain

## Technical Notes

Change the mobile `periodRange` for week, month, and year so it matches the web helper. Keep one aggregates request.

## Dependencies

### Requires

- None for the date helper

### Enables

- 002-mobile-plot-api-points

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Today is the 31st and the previous month is shorter | Month starts on the last day of the previous month |
| Today is 29 February and the previous year is not a leap year | Year starts on 28 February |

## Out of Scope

- The daily-average formula
- Web windows
- New localized period names

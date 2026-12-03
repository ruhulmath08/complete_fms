---
id: 003-mobile-integer-y-axis
unit: 003-egg-average-mobile
intent: 008-egg-production-daily-average
status: complete
priority: must
created: '2026-12-03T06:33:00Z'
assigned_bolt: 047-egg-average-mobile
implemented: true
---

# Story: 003-mobile-integer-y-axis

## User Story

**As a** farm owner
**I want** the mobile egg graph scale and its labels to be whole numbers
**So that** the axis matches web and the integer counts

## Acceptance Criteria

- [ ] **Given** every plotted Quantity and Eggs value is 100, **When** the axis is drawn, **Then** it runs from 90 to 110 and shows ticks at 90, 100, and 110
- [ ] **Given** plotted values include 20 and 100, **When** the axis is drawn, **Then** it runs from 10 to 110
- [ ] **Given** the smallest plotted value is 0, **When** the axis is drawn, **Then** the minimum is 0
- [ ] **Given** every plotted value is 0, **When** the axis is drawn, **Then** it runs from 0 to 10
- [ ] **Given** any egg-graph response of integers, **When** the axis is drawn, **Then** the minimum, the maximum, and every tick label are integers

## Technical Notes

Keep the intent `007` padding on the Syncfusion numeric axis. Plotted values are `hen_count` and `egg_count`.

## Dependencies

### Requires

- 002-mobile-plot-api-points

### Enables

- None

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| One plotted value | Minimum and maximum still use that value ± 10, floored at 0 |
| A tick step that would be fractional | The displayed tick labels are still integers |

## Out of Scope

- The API average
- X-axis labels
- The other Dashboard charts

---
id: 002-web-y-axis-range
unit: 002-egg-graph-web
intent: 007-egg-production-graph
status: complete
priority: must
created: '2026-12-02T12:09:00Z'
assigned_bolt: 042-egg-graph-web
implemented: true
---

# Story: 002-web-y-axis-range

## User Story

**As a** farm owner
**I want** the web egg graph scale to sit just outside my numbers
**So that** the highest point stays on the chart

## Acceptance Criteria

- [ ] **Given** the egg graph, **When** it renders, **Then** the Y-axis is labeled Quantity
- [ ] **Given** every plotted Quantity and Eggs value is 100, **When** the axis is drawn, **Then** it runs from 90 to 110 and shows ticks at 90, 100, and 110
- [ ] **Given** plotted values include 20 and 100, **When** the axis is drawn, **Then** it runs from 10 to 110
- [ ] **Given** the smallest plotted value is 0, **When** the axis is drawn, **Then** the minimum is 0 rather than -10
- [ ] **Given** a larger maximum arrives in a later response, **When** the graph refreshes, **Then** the axis maximum rises by that new maximum plus 10

## Technical Notes

Plotted values are the numeric Quantity and Eggs points on the graph. Do not use the sample chart's 50 percent headroom. Do not add a second Y-axis.

## Dependencies

### Requires

- 001-web-egg-graph-series

### Enables

- None

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| One point only | Minimum and maximum still use that value ±10, floored at 0 |
| Non-numeric value | That point is skipped and does not become a fabricated number |

## Out of Scope

- API calculation
- X-axis labels

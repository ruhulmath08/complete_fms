---
id: 002-mobile-egg-graph-series
unit: 003-egg-graph-mobile
intent: 007-egg-production-graph
status: complete
priority: must
created: '2026-12-02T12:09:00Z'
assigned_bolt: 043-egg-graph-mobile
implemented: true
---

# Story: 002-mobile-egg-graph-series

## User Story

**As a** farm owner
**I want** egg production and bird quantity on one mobile chart
**So that** the phone matches the web graph

## Acceptance Criteria

- [ ] **Given** aggregates with egg and headcount points, **When** the Dashboard renders, **Then** the Egg production graph shows a green filled Quantity area with markers and a red Eggs line with markers
- [ ] **Given** that graph, **When** it is shown, **Then** a legend under the plot names Quantity and Eggs
- [ ] **Given** that graph, **When** it is shown, **Then** vertical grid lines are dashed and horizontal major grid lines are omitted
- [ ] **Given** the Dashboard, **When** it finishes loading, **Then** no chart is titled Hen headcount
- [ ] **Given** headcount points and no egg points, **When** the graph renders, **Then** Quantity still draws and Eggs adds no points

## Technical Notes

Quantity is `hen_headcount` from the aggregate model. Eggs are `egg_production`. Both series share one Y-axis.

## Dependencies

### Requires

- 001-mobile-syncfusion-egg-graph

### Enables

- 004-mobile-chart-copy

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| A null point value | The point is dropped and is not drawn as 0 unless the API value is actually 0 |

## Out of Scope

- Axis numeric range and date text
- Localized strings beyond the keys this story needs to compile

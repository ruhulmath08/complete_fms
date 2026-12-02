---
id: 001-web-egg-graph-series
unit: 002-egg-graph-web
intent: 007-egg-production-graph
status: complete
priority: must
created: '2026-12-02T12:09:00Z'
assigned_bolt: 042-egg-graph-web
implemented: true
---

# Story: 001-web-egg-graph-series

## User Story

**As a** farm owner
**I want** egg production and bird quantity on one web chart
**So that** I can compare them without a separate hen chart

## Acceptance Criteria

- [ ] **Given** aggregates with egg and headcount points, **When** the Dashboard renders, **Then** the Egg production graph shows a green filled Quantity area with markers and a red Eggs line with markers
- [ ] **Given** that graph, **When** it is shown, **Then** a legend under the plot reads `Quantity` and `Eggs`
- [ ] **Given** that graph, **When** it is shown, **Then** vertical grid lines are dashed and horizontal major grid lines are omitted
- [ ] **Given** the Dashboard, **When** it finishes loading, **Then** no chart is titled Hen headcount
- [ ] **Given** the other series, **When** the Dashboard renders, **Then** milk, cow production, expenses/cost, and income still render as their own charts
- [ ] **Given** both egg and headcount series are empty, **When** the graph renders, **Then** the existing empty message is shown and the page does not throw
- [ ] **Given** `web/package.json`, **When** this story is done, **Then** it has no new chart library

## Technical Notes

Read Quantity from `series.hen_headcount`. The shared `SeriesChart` stays in place for the charts this story does not change. One aggregates request still feeds the page.

## Dependencies

### Requires

- 002-egg-series-and-owner-scope

### Enables

- 002-web-y-axis-range
- 003-web-x-axis-labels

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Headcount present and eggs empty | Quantity still draws; Eggs has no points |
| Ledger page | Unchanged |

## Out of Scope

- Y-axis numeric range
- X-axis date text
- Mobile

---
id: 001-mobile-syncfusion-egg-graph
unit: 003-egg-graph-mobile
intent: 007-egg-production-graph
status: complete
priority: must
created: '2026-12-02T12:09:00Z'
assigned_bolt: 043-egg-graph-mobile
implemented: true
---

# Story: 001-mobile-syncfusion-egg-graph

## User Story

**As a** developer
**I want** the mobile egg graph drawn with Syncfusion
**So that** the chart can follow the supplied sample without changing the other charts

## Acceptance Criteria

- [ ] **Given** the mobile app, **When** dependencies are resolved, **Then** `syncfusion_flutter_charts` is declared and used by the Egg production graph
- [ ] **Given** the egg graph, **When** it builds, **Then** it is a Syncfusion Cartesian chart with a category X-axis, a numeric Y-axis, an area series, markers, and a legend
- [ ] **Given** the ledger chart and the milk, cow production, expenses/cost, and income charts, **When** they build, **Then** they still use the current `SeriesChart` painter
- [ ] **Given** both series are empty, **When** the dashboard builds, **Then** the existing empty message is shown and the widget does not throw
- [ ] **Given** the dashboard page, **When** this story is done, **Then** it still loads aggregates through its existing Bloc and does not add a second request

## Technical Notes

The supplied `MyDataBodyWeightChart` is a structure reference. Do not copy its second axis or its 50 percent maximum. Keep intent `006` boundaries: the page does not call a repository directly.

## Dependencies

### Requires

- 002-egg-series-and-owner-scope

### Enables

- 002-mobile-egg-graph-series
- 003-mobile-axes

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Chart license or init step required by the package | Documented in the bolt and applied only for this graph |
| Widget test without a surface | The chart can be pumped without throwing on empty data |

## Out of Scope

- Series colors and the removed hen chart
- Axis label text
- Bengali copy

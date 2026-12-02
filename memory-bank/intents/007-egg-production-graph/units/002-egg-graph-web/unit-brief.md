---
unit: 002-egg-graph-web
intent: 007-egg-production-graph
phase: inception
status: complete
created: '2026-12-02T12:09:00Z'
updated: '2026-12-02T12:09:00Z'
unit_type: web
default_bolt_type: simple-construction-bolt
---

# Unit Brief: 002-egg-graph-web

## Purpose

Show Quantity and Eggs on the web Egg production graph, with the agreed axes, and remove the Hen headcount chart.

## Scope

### In Scope

- Egg graph: green filled Quantity area with markers, red Eggs line with markers, legend under the plot
- Y-axis labeled Quantity, padded by 10 around the plotted values, floored at 0
- X-axis labels for day, week, month, year, and custom ranges
- Remove the Hen headcount chart
- Leave milk, cow production, expenses/cost, income, and the ledger chart on the current SVG chart
- Do not add a chart package

### Out of Scope

- The aggregate calculation
- Mobile
- Syncfusion
- Other Dashboard behavior (period buttons, future-date block, landing route)

## Assigned Requirements

| FR | Requirement | Priority |
|----|-------------|----------|
| FR-2 | Y-axis ±10 | Must |
| FR-3 | Quantity and Eggs; no Hen headcount chart | Must |
| FR-4 | X-axis dates by period | Must |
| FR-5 | No new web chart package | Must |
| FR-6 | Legend text Quantity and Eggs | Must |

## Domain Concepts

### Key Entities

| Entity | Description | Attributes |
|--------|-------------|------------|
| Chart point | One aggregates bucket | bucket_start, value |
| Egg graph | The Dashboard egg chart | Quantity series, Eggs series |

### Key Operations

| Operation | Description | Inputs | Outputs |
|-----------|-------------|--------|---------|
| Plot egg graph | Draw both series | egg_production, hen_headcount | one chart |
| Format axis | Labels and Y range | period, points | tick labels and min/max |

## Story Summary

| Metric | Count |
|--------|-------|
| Total Stories | 3 |
| Must Have | 3 |
| Should Have | 0 |
| Could Have | 0 |

### Stories

| Story ID | Title | Priority | Status |
|----------|-------|----------|--------|
| 001-web-egg-graph-series | Web egg graph series | Must | Draft |
| 002-web-y-axis-range | Web Y-axis range | Must | Draft |
| 003-web-x-axis-labels | Web X-axis labels | Must | Draft |

## Dependencies

### Depends On

| Unit | Reason |
|------|--------|
| 001-egg-graph-api | Quantity values come from `hen_headcount` |

### Depended By

| Unit | Reason |
|------|--------|
| None | |

### External Dependencies

| System | Purpose | Risk |
|--------|---------|------|
| Dashboard aggregates | Series JSON | Low |

## Technical Context

### Suggested Technology

React Dashboard page and `web/src/shared/ui/SeriesChart.tsx`. The egg graph may be a dedicated chart beside the shared SVG chart so the other graphs stay line charts. Follow `memory-bank/standards`.

### Integration Points

| Integration | Type | Protocol |
|-------------|------|----------|
| Dashboard aggregates | Existing query | HTTPS JSON |

### Data Storage

| Data | Type | Volume | Retention |
|------|------|--------|-----------|
| None | Client state only | One range | Request lifetime |

## Constraints

- `package.json` gains no chart library
- Shared `SeriesChart` remains the chart for every graph this unit does not change
- English copy only, matching the current Dashboard

## Success Criteria

### Functional

- [ ] Egg chart shows Quantity and Eggs and the Dashboard has no Hen headcount chart
- [ ] Values of 100 draw an axis from 90 to 110
- [ ] Year labels use the approved month names

### Non-Functional

- [ ] The page still uses one aggregates request
- [ ] Empty series show the existing empty message

### Quality

- [ ] Dashboard tests cover the removed chart, the legend, and the year labels

## Bolt Suggestions

| Bolt | Type | Stories | Objective |
|------|------|---------|-----------|
| 042-egg-graph-web | simple-construction-bolt | 001, 002, 003 | Web egg graph |

## Notes

Build after `041-egg-graph-api`. The web bolt does not wait for mobile.

---
id: 042-egg-graph-web
unit: 002-egg-graph-web
intent: 007-egg-production-graph
type: simple-construction-bolt
status: planned
stories:
  - 001-web-egg-graph-series
  - 002-web-y-axis-range
  - 003-web-x-axis-labels
created: "2026-12-02T12:09:00Z"
started: null
completed: null
current_stage: null
stages_completed: []
requires_bolts:
  - 041-egg-graph-api
enables_bolts: []
requires_units:
  - 001-egg-graph-api
blocks: true
complexity:
  avg_complexity: 2
  avg_uncertainty: 1
  max_dependencies: 2
  testing_scope: 2
---

# Bolt: 042-egg-graph-web

## Objective

Draw Quantity and Eggs on the web Egg production graph, apply the ±10 Y-axis and the period labels, and remove the Hen headcount chart.

## Stories Included

- [ ] **001-web-egg-graph-series**: Web egg graph series - Priority: Must
- [ ] **002-web-y-axis-range**: Web Y-axis range - Priority: Must
- [ ] **003-web-x-axis-labels**: Web X-axis labels - Priority: Must

## Bolt Type

**Type**: simple-construction-bolt
**Definition**: `.specsmd/aidlc/templates/construction/bolt-types/simple-construction-bolt.md`

## Stages

- [ ] **1. Plan** → `implementation-plan.md`
- [ ] **2. Implement** → `implementation-walkthrough.md`
- [ ] **3. Test** → `test-walkthrough.md`

## Dependencies

### Requires

- 041-egg-graph-api
- Unit `001-egg-graph-api`

### Enables

- None

## Success Criteria

- [ ] The egg graph shows Quantity and Eggs, and Hen headcount is gone
- [ ] A flat 100 draws an axis from 90 to 110
- [ ] Year labels use `Jan`, `Feb`, `March`, `Apr`, and the rest of the approved set
- [ ] No chart package is added to the web app
- [ ] The other Dashboard charts still render

## Notes

This bolt can run in parallel with `043-egg-graph-mobile` after the API bolt. Keep the shared line chart for every graph this bolt does not change.

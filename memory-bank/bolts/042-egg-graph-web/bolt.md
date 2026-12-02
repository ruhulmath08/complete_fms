---
id: 042-egg-graph-web
unit: 002-egg-graph-web
intent: 007-egg-production-graph
type: simple-construction-bolt
status: complete
stories:
  - 001-web-egg-graph-series
  - 002-web-y-axis-range
  - 003-web-x-axis-labels
created: '2026-12-02T12:09:00Z'
started: '2026-12-02T12:31:00Z'
completed: '2026-12-02T12:37:20Z'
current_stage: null
stages_completed:
  - name: plan
    completed: '2026-12-02T12:32:00Z'
    artifact: implementation-plan.md
  - name: implement
    completed: '2026-12-02T12:36:00Z'
    artifact: implementation-walkthrough.md
  - name: test
    completed: '2026-12-02T12:37:00Z'
    artifact: test-walkthrough.md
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

- [x] **001-web-egg-graph-series**: Web egg graph series - Priority: Must
- [x] **002-web-y-axis-range**: Web Y-axis range - Priority: Must
- [x] **003-web-x-axis-labels**: Web X-axis labels - Priority: Must

## Bolt Type

**Type**: simple-construction-bolt
**Definition**: `.specsmd/aidlc/templates/construction/bolt-types/simple-construction-bolt.md`

## Stages

- [x] **1. Plan** → `implementation-plan.md`
- [x] **2. Implement** → `implementation-walkthrough.md`
- [x] **3. Test** → `test-walkthrough.md`

## Dependencies

### Requires

- 041-egg-graph-api
- Unit `001-egg-graph-api`

### Enables

- None

## Success Criteria

- [x] The egg graph shows Quantity and Eggs, and Hen headcount is gone
- [x] A flat 100 draws an axis from 90 to 110
- [x] Year labels use `Jan`, `Feb`, `March`, `Apr`, and the rest of the approved set
- [x] No chart package is added to the web app
- [x] The other Dashboard charts still render

## Notes

This bolt can run in parallel with `043-egg-graph-mobile` after the API bolt. Keep the shared line chart for every graph this bolt does not change.

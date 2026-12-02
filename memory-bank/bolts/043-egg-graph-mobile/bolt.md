---
id: 043-egg-graph-mobile
unit: 003-egg-graph-mobile
intent: 007-egg-production-graph
type: simple-construction-bolt
status: complete
stories:
  - 001-mobile-syncfusion-egg-graph
  - 002-mobile-egg-graph-series
created: '2026-12-02T12:09:00Z'
started: '2026-12-02T12:38:00Z'
completed: '2026-12-02T12:37:20Z'
current_stage: null
stages_completed:
  - name: plan
    completed: '2026-12-02T12:38:00Z'
    artifact: implementation-plan.md
  - name: implement
    completed: '2026-12-02T12:42:00Z'
    artifact: implementation-walkthrough.md
  - name: test
    completed: '2026-12-02T12:44:00Z'
    artifact: test-walkthrough.md
requires_bolts:
  - 041-egg-graph-api
enables_bolts:
  - 044-egg-graph-mobile
requires_units:
  - 001-egg-graph-api
blocks: true
complexity:
  avg_complexity: 2
  avg_uncertainty: 2
  max_dependencies: 2
  testing_scope: 2
---

# Bolt: 043-egg-graph-mobile

## Objective

Add Syncfusion for the mobile Egg production graph and draw Quantity and Eggs on it. Leave every other chart on the current painter.

## Stories Included

- [x] **001-mobile-syncfusion-egg-graph**: Syncfusion egg graph - Priority: Must
- [x] **002-mobile-egg-graph-series**: Mobile egg graph series - Priority: Must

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

- 044-egg-graph-mobile

## Success Criteria

- [x] The egg graph is a Syncfusion Cartesian chart
- [x] Quantity is a green area and Eggs is a red line, with a legend and dashed vertical grid
- [x] The Hen headcount chart is gone
- [x] Ledger and the other Dashboard charts still use `SeriesChart`
- [x] The dashboard Bloc still performs one aggregates load

## Notes

The supplied sample is structure only. Do not copy its second axis or its 50 percent maximum. Axis text and translations are `044-egg-graph-mobile`.

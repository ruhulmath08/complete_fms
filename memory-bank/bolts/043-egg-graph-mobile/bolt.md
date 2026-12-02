---
id: 043-egg-graph-mobile
unit: 003-egg-graph-mobile
intent: 007-egg-production-graph
type: simple-construction-bolt
status: planned
stories:
  - 001-mobile-syncfusion-egg-graph
  - 002-mobile-egg-graph-series
created: "2026-12-02T12:09:00Z"
started: null
completed: null
current_stage: null
stages_completed: []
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

- [ ] **001-mobile-syncfusion-egg-graph**: Syncfusion egg graph - Priority: Must
- [ ] **002-mobile-egg-graph-series**: Mobile egg graph series - Priority: Must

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

- 044-egg-graph-mobile

## Success Criteria

- [ ] The egg graph is a Syncfusion Cartesian chart
- [ ] Quantity is a green area and Eggs is a red line, with a legend and dashed vertical grid
- [ ] The Hen headcount chart is gone
- [ ] Ledger and the other Dashboard charts still use `SeriesChart`
- [ ] The dashboard Bloc still performs one aggregates load

## Notes

The supplied sample is structure only. Do not copy its second axis or its 50 percent maximum. Axis text and translations are `044-egg-graph-mobile`.

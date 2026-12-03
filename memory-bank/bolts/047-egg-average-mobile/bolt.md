---
id: 047-egg-average-mobile
unit: 003-egg-average-mobile
intent: 008-egg-production-daily-average
type: simple-construction-bolt
status: complete
stories:
  - 001-mobile-rolling-windows
  - 002-mobile-plot-api-points
  - 003-mobile-integer-y-axis
created: '2026-12-03T06:33:00Z'
started: '2026-12-03T06:53:00Z'
completed: '2026-12-03T06:57:57Z'
current_stage: null
stages_completed:
  - name: plan
    completed: '2026-12-03T06:55:00Z'
    artifact: implementation-plan.md
  - name: implement
    completed: '2026-12-03T06:57:00Z'
    artifact: implementation-walkthrough.md
  - name: test
    completed: '2026-12-03T06:57:57Z'
    artifact: test-walkthrough.md
requires_bolts:
  - 045-egg-average-api
enables_bolts: []
requires_units:
  - 001-egg-average-api
blocks: false
complexity:
  avg_complexity: 2
  avg_uncertainty: 1
  max_dependencies: 2
  testing_scope: 2
---

# Bolt: 047-egg-average-mobile

## Objective

Request the same rolling windows as web and plot API `hen_count` and `egg_count` on the Syncfusion egg graph with an integer Y-axis.

## Stories Included

- [ ] **001-mobile-rolling-windows**: Mobile rolling windows - Priority: Must
- [ ] **002-mobile-plot-api-points**: Mobile plot API points - Priority: Must
- [ ] **003-mobile-integer-y-axis**: Mobile integer Y-axis - Priority: Must

## Bolt Type

**Type**: simple-construction-bolt
**Definition**: `.specsmd/aidlc/templates/construction/bolt-types/simple-construction-bolt.md`

## Stages

- [ ] **1. Plan**: Pending → `implementation-plan.md`
- [ ] **2. Implement**: Pending → source and `implementation-walkthrough.md`
- [ ] **3. Test**: Pending → tests and `test-walkthrough.md`

## Dependencies

### Requires

- 045-egg-average-api

### Enables

- None

## Success Criteria

- [ ] All three stories implemented
- [ ] Mobile windows match web for the same today
- [ ] Plotted values of 100 draw an axis from 90 to 110 with integer ticks
- [ ] Tests passing

## Notes

Can run in parallel with `046-egg-average-web` after the API bolt. Syncfusion stays limited to this egg graph.

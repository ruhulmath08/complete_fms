---
id: 046-egg-average-web
unit: 002-egg-average-web
intent: 008-egg-production-daily-average
type: simple-construction-bolt
status: complete
stories:
  - 001-web-rolling-windows
  - 002-web-plot-api-points
  - 003-web-integer-y-axis
created: '2026-12-03T06:33:00Z'
started: '2026-12-03T06:48:00Z'
completed: '2026-12-03T06:52:59Z'
current_stage: null
stages_completed:
  - name: plan
    completed: '2026-12-03T06:50:00Z'
    artifact: implementation-plan.md
  - name: implement
    completed: '2026-12-03T06:52:00Z'
    artifact: implementation-walkthrough.md
  - name: test
    completed: '2026-12-03T06:52:59Z'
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

# Bolt: 046-egg-average-web

## Objective

Request the rolling web windows and plot API `hen_count` and `egg_count` on an integer Y-axis.

## Stories Included

- [ ] **001-web-rolling-windows**: Web rolling windows - Priority: Must
- [ ] **002-web-plot-api-points**: Web plot API points - Priority: Must
- [ ] **003-web-integer-y-axis**: Web integer Y-axis - Priority: Must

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
- [ ] On 2026-12-03, Week, Month, and Year request the specified windows
- [ ] Plotted values of 100 draw an axis from 90 to 110 with integer ticks
- [ ] Tests passing

## Notes

Can run in parallel with `047-egg-average-mobile` after the API bolt. The shared period control also fetches milk, cow production, expenses, and income for the new window.

---
id: 044-egg-graph-mobile
unit: 003-egg-graph-mobile
intent: 007-egg-production-graph
type: simple-construction-bolt
status: complete
stories:
  - 004-mobile-chart-copy
  - 003-mobile-axes
created: '2026-12-02T12:09:00Z'
started: '2026-12-02T12:38:00Z'
completed: '2026-12-02T12:37:21Z'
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
  - 043-egg-graph-mobile
enables_bolts: []
requires_units: []
blocks: true
complexity:
  avg_complexity: 2
  avg_uncertainty: 1
  max_dependencies: 2
  testing_scope: 2
---

# Bolt: 044-egg-graph-mobile

## Objective

Add English and Bengali egg-graph copy, then apply the ±10 Y-axis and the period date labels on the mobile chart.

## Stories Included

- [x] **004-mobile-chart-copy**: Mobile chart copy - Priority: Must
- [x] **003-mobile-axes**: Mobile axes - Priority: Must

## Bolt Type

**Type**: simple-construction-bolt
**Definition**: `.specsmd/aidlc/templates/construction/bolt-types/simple-construction-bolt.md`

## Stages

- [x] **1. Plan** → `implementation-plan.md`
- [x] **2. Implement** → `implementation-walkthrough.md`
- [x] **3. Test** → `test-walkthrough.md`

## Dependencies

### Requires

- 043-egg-graph-mobile

### Enables

- None

## Success Criteria

- [x] Quantity and Eggs exist in English and Bengali
- [x] A flat 100 draws an axis from 90 to 110
- [x] English year labels use the approved month names, including `March`
- [x] Bengali day and month labels follow the Bengali locale
- [x] Future dates stay blocked

## Notes

Do copy before the axis story so the legend and locale labels exist when the axis tests run. This bolt does not wait for the web bolt.

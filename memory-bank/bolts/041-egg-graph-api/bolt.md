---
id: 041-egg-graph-api
unit: 001-egg-graph-api
intent: 007-egg-production-graph
type: ddd-construction-bolt
status: complete
stories:
  - 001-laying-bird-quantity
  - 002-egg-series-and-owner-scope
created: '2026-12-02T12:09:00Z'
started: '2026-12-02T12:18:00Z'
completed: '2026-12-02T12:30:25Z'
current_stage: null
stages_completed:
  - name: domain-model
    completed: '2026-12-02T12:21:00Z'
    artifact: ddd-01-domain-model.md
  - name: design
    completed: '2026-12-02T12:24:00Z'
    artifact: ddd-02-technical-design.md
  - name: adr-analysis
    completed: '2026-12-02T12:26:00Z'
    artifact: null
  - name: implement
    completed: '2026-12-02T12:27:00Z'
    artifact: implementation-walkthrough.md
  - name: test
    completed: '2026-12-02T12:29:00Z'
    artifact: ddd-03-test-report.md
requires_bolts: []
enables_bolts:
  - 042-egg-graph-web
  - 043-egg-graph-mobile
requires_units: []
blocks: false
complexity:
  avg_complexity: 2
  avg_uncertainty: 1
  max_dependencies: 1
  testing_scope: 2
---

# Bolt: 041-egg-graph-api

## Objective

Change dashboard `hen_headcount` to the current laying-bird snapshot and prove egg totals, the other series, and owner scope still hold.

## Stories Included

- [ ] **001-laying-bird-quantity**: Laying-bird quantity - Priority: Must
- [ ] **002-egg-series-and-owner-scope**: Egg series and owner scope - Priority: Must

## Bolt Type

**Type**: ddd-construction-bolt
**Definition**: `.specsmd/aidlc/templates/construction/bolt-types/ddd-construction-bolt.md`

## Stages

- ✅ **1. Domain model** → `ddd-01-domain-model.md`
- ✅ **2. Technical design** → `ddd-02-technical-design.md`
- ✅ **3. ADR analysis** → skipped, no ADR
- ✅ **4. Implement** → `implementation-walkthrough.md`
- ✅ **5. Test report** → `ddd-03-test-report.md`

## Dependencies

### Requires

- None

### Enables

- 042-egg-graph-web
- 043-egg-graph-mobile

## Success Criteria

- [ ] Active layer, local, and duck birds sum to the quantity, and broilers do not
- [ ] `egg_production` and the other series stay on the same response
- [ ] Another owner's birds and eggs are absent
- [ ] Backend tests cover the new sum

## Notes

Do not rename `hen_headcount` and do not add a historical flock series.

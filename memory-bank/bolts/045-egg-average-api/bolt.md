---
id: 045-egg-average-api
unit: 001-egg-average-api
intent: 008-egg-production-daily-average
type: ddd-construction-bolt
status: complete
stories:
  - 001-egg-production-points
  - 002-laying-bird-hen-count
  - 003-eggs-per-day
created: '2026-12-03T06:33:00Z'
started: '2026-12-03T06:37:00Z'
completed: '2026-12-03T06:47:57Z'
current_stage: null
stages_completed:
  - name: domain-model
    completed: '2026-12-03T06:39:00Z'
    artifact: ddd-01-domain-model.md
  - name: design
    completed: '2026-12-03T06:40:00Z'
    artifact: ddd-02-technical-design.md
  - name: adr-analysis
    completed: '2026-12-03T06:43:00Z'
    artifact: adr-008-egg-graph-stays-on-v1.md
  - name: implement
    completed: '2026-12-03T06:45:00Z'
    artifact: backend/app/modules/dashboard/domain/rules.py
  - name: test
    completed: '2026-12-03T06:47:57Z'
    artifact: ddd-03-test-report.md
requires_bolts: []
enables_bolts:
  - 046-egg-average-web
  - 047-egg-average-mobile
requires_units: []
blocks: false
complexity:
  avg_complexity: 2
  avg_uncertainty: 1
  max_dependencies: 1
  testing_scope: 2
---

# Bolt: 045-egg-average-api

## Objective

Return the egg graph as integer `{ date, hen_count, egg_count }` points, with the laying-bird snapshot and an eggs-per-day count that averages month buckets half up.

## Stories Included

- [ ] **001-egg-production-points**: Egg production points - Priority: Must
- [ ] **002-laying-bird-hen-count**: Laying-bird hen count - Priority: Must
- [ ] **003-eggs-per-day**: Eggs per day - Priority: Must

## Bolt Type

**Type**: ddd-construction-bolt
**Definition**: `.specsmd/aidlc/templates/construction/bolt-types/ddd-construction-bolt.md`

## Stages

- [ ] **1. Domain model**: Pending → `ddd-01-domain-model.md`
- [ ] **2. Technical design**: Pending → `ddd-02-technical-design.md`
- [ ] **3. ADR analysis**: Pending → optional
- [ ] **4. Implement**: Pending → source
- [ ] **5. Test report**: Pending → `ddd-03-test-report.md`

## Dependencies

### Requires

- None

### Enables

- 046-egg-average-web
- 047-egg-average-mobile

## Success Criteria

- [ ] All three stories implemented
- [ ] 300 eggs over 30 days return `egg_count` 10
- [ ] `series.hen_headcount` is absent and the other four series keep `{ bucket_start, value }`
- [ ] Tests passing

## Notes

Follows completed bolt `041-egg-graph-api`. This bolt replaces the egg-graph portion of that contract.

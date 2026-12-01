---
id: 037-mobile-data
unit: 002-mobile-data
intent: 006-refactor-app-architecture
type: simple-construction-bolt
status: complete
stories:
  - 001-align-auth-cow-poultry-data
  - 002-align-crop-inventory-data
  - 003-align-ledger-dashboard-data
  - 004-limit-repository-and-mapper-edits
created: '2026-12-01T09:09:00Z'
started: '2026-12-01T09:42:51Z'
completed: '2026-12-01T09:46:02Z'
current_stage: null
stages_completed:
  - name: plan
    completed: '2026-12-01T09:43:00Z'
    artifact: implementation-plan.md
  - name: implement
    completed: '2026-12-01T09:44:00Z'
    artifact: implementation-walkthrough.md
  - name: test
    completed: '2026-12-01T09:46:00Z'
    artifact: test-walkthrough.md
requires_bolts:
  - 036-mobile-domain
enables_bolts:
  - 038-mobile-presentation
requires_units: []
blocks: false
complexity:
  avg_complexity: 2
  avg_uncertainty: 1
  max_dependencies: 2
  testing_scope: 2
---

# Bolt: 037-mobile-data

## Objective

Confirm model and datasource shape for every in-scope domain, and limit repository or mapper edits to compile breaks.

## Stories Included

- [x] **001-align-auth-cow-poultry-data**: Align auth, cow, and poultry data files - Priority: Must
- [x] **002-align-crop-inventory-data**: Align crop and inventory data files - Priority: Must
- [x] **003-align-ledger-dashboard-data**: Align ledger and dashboard data files - Priority: Must
- [x] **004-limit-repository-and-mapper-edits**: Limit repository and mapper edits - Priority: Must

## Bolt Type

**Type**: simple-construction-bolt
**Definition**: `.specsmd/aidlc/templates/construction/bolt-types/simple-construction-bolt.md`

## Stages

- [x] **1. Plan**: Pending → `implementation-plan.md`
- [x] **2. Implement**: Pending → `implementation-walkthrough.md`
- [x] **3. Test**: Pending → `test-walkthrough.md`

## Dependencies

### Requires
- 036-mobile-domain

### Enables
- 038-mobile-presentation

## Success Criteria

- [ ] All stories in this bolt meet their acceptance criteria
- [ ] `flutter analyze` in `mobile/` exits 0
- [ ] Existing mobile tests affected by this bolt pass
- [ ] No files under `web/` or `backend/` change

## Notes

Sign-in files stay frozen. Shared widgets stay shared. Pages may be stateless or stateful.

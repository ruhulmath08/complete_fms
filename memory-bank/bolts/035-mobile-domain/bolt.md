---
id: 035-mobile-domain
unit: 001-mobile-domain
intent: 006-refactor-app-architecture
type: simple-construction-bolt
status: complete
stories:
  - 007-keep-entity-files-single-type
  - 001-split-auth-use-cases
  - 002-split-cow-use-cases
  - 003-split-poultry-use-cases
created: '2026-12-01T09:09:00Z'
started: '2026-12-01T09:19:00Z'
completed: '2026-12-01T09:31:06Z'
current_stage: null
stages_completed:
  - name: plan
    completed: '2026-12-01T09:21:00Z'
    artifact: implementation-plan.md
  - name: implement
    completed: '2026-12-01T09:29:00Z'
    artifact: implementation-walkthrough.md
  - name: test
    completed: '2026-12-01T09:32:00Z'
    artifact: test-walkthrough.md
requires_bolts: []
enables_bolts:
  - 036-mobile-domain
requires_units: []
blocks: false
complexity:
  avg_complexity: 2
  avg_uncertainty: 1
  max_dependencies: 1
  testing_scope: 2
---

# Bolt: 035-mobile-domain

## Objective

Split auth, cow, and poultry use cases onto Result-returning files, and confirm entity files stay one public type.

## Stories Included

- [x] **007-keep-entity-files-single-type**: Keep entity files to one public type - Priority: Must
- [x] **001-split-auth-use-cases**: Split remaining auth use cases - Priority: Must
- [x] **002-split-cow-use-cases**: Split cow use cases - Priority: Must
- [x] **003-split-poultry-use-cases**: Split poultry use cases - Priority: Must

## Bolt Type

**Type**: simple-construction-bolt
**Definition**: `.specsmd/aidlc/templates/construction/bolt-types/simple-construction-bolt.md`

## Stages

- [x] **1. Plan**: Pending → `implementation-plan.md`
- [x] **2. Implement**: Pending → `implementation-walkthrough.md`
- [x] **3. Test**: Pending → `test-walkthrough.md`

## Dependencies

### Requires
- None

### Enables
- 036-mobile-domain

## Success Criteria

- [ ] All stories in this bolt meet their acceptance criteria
- [ ] `flutter analyze` in `mobile/` exits 0
- [ ] Existing mobile tests affected by this bolt pass
- [ ] No files under `web/` or `backend/` change

## Notes

Sign-in files stay frozen. Shared widgets stay shared. Pages may be stateless or stateful.

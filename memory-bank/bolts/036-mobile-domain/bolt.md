---
id: 036-mobile-domain
unit: 001-mobile-domain
intent: 006-refactor-app-architecture
type: simple-construction-bolt
status: complete
stories:
  - 004-split-crop-use-cases
  - 005-split-inventory-use-cases
  - 006-split-ledger-and-dashboard-use-cases
created: '2026-12-01T09:09:00Z'
started: '2026-12-01T09:33:12Z'
completed: '2026-12-01T09:41:51Z'
current_stage: null
stages_completed:
  - name: plan
    completed: '2026-12-01T09:34:37Z'
    artifact: implementation-plan.md
  - name: implement
    completed: '2026-12-01T09:39:00Z'
    artifact: implementation-walkthrough.md
  - name: test
    completed: '2026-12-01T09:40:00Z'
    artifact: test-walkthrough.md
requires_bolts:
  - 035-mobile-domain
enables_bolts:
  - 037-mobile-data
requires_units: []
blocks: false
complexity:
  avg_complexity: 2
  avg_uncertainty: 1
  max_dependencies: 2
  testing_scope: 2
---

# Bolt: 036-mobile-domain

## Objective

Split crop, inventory, ledger, and dashboard use cases onto Result-returning files.

## Stories Included

- [x] **004-split-crop-use-cases**: Split crop use cases - Priority: Must
- [x] **005-split-inventory-use-cases**: Split inventory use cases - Priority: Must
- [x] **006-split-ledger-and-dashboard-use-cases**: Split ledger and dashboard use cases - Priority: Must

## Bolt Type

**Type**: simple-construction-bolt
**Definition**: `.specsmd/aidlc/templates/construction/bolt-types/simple-construction-bolt.md`

## Stages

- [x] **1. Plan**: Pending → `implementation-plan.md`
- [x] **2. Implement**: Pending → `implementation-walkthrough.md`
- [x] **3. Test**: Pending → `test-walkthrough.md`

## Dependencies

### Requires
- 035-mobile-domain

### Enables
- 037-mobile-data

## Success Criteria

- [ ] All stories in this bolt meet their acceptance criteria
- [ ] `flutter analyze` in `mobile/` exits 0
- [ ] Existing mobile tests affected by this bolt pass
- [ ] No files under `web/` or `backend/` change

## Notes

Sign-in files stay frozen. Shared widgets stay shared. Pages may be stateless or stateful.

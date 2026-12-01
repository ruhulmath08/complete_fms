---
id: 039-mobile-presentation
unit: 003-mobile-presentation
intent: 006-refactor-app-architecture
type: simple-construction-bolt
status: complete
stories:
  - 004-crop-name-pages-bloc
  - 005-crop-cycle-pages-bloc
  - 006-inventory-pages-bloc
created: '2026-12-01T09:09:00Z'
started: '2026-12-01T10:45:00Z'
completed: '2026-12-01T11:12:18Z'
current_stage: null
stages_completed:
  - name: plan
    completed: '2026-12-01T10:54:00Z'
    artifact: implementation-plan.md
  - name: implement
    completed: '2026-12-01T11:11:00Z'
    artifact: implementation-walkthrough.md
  - name: test
    completed: '2026-12-01T11:11:00Z'
    artifact: test-walkthrough.md
requires_bolts:
  - 038-mobile-presentation
enables_bolts:
  - 040-mobile-presentation
requires_units: []
blocks: false
complexity:
  avg_complexity: 2
  avg_uncertainty: 1
  max_dependencies: 2
  testing_scope: 2
---

# Bolt: 039-mobile-presentation

## Objective

Move crop-name, crop-cycle, and inventory pages onto sign-in-shaped Blocs.

## Stories Included

- [x] **004-crop-name-pages-bloc**: Crop-name pages use Blocs - Priority: Must
- [x] **005-crop-cycle-pages-bloc**: Crop-cycle pages use Blocs - Priority: Must
- [x] **006-inventory-pages-bloc**: Inventory pages use Blocs - Priority: Must

## Bolt Type

**Type**: simple-construction-bolt
**Definition**: `.specsmd/aidlc/templates/construction/bolt-types/simple-construction-bolt.md`

## Stages

- [x] **1. Plan**: Pending → `implementation-plan.md`
- [x] **2. Implement**: Pending → `implementation-walkthrough.md`
- [x] **3. Test**: Pending → `test-walkthrough.md`

## Dependencies

### Requires
- 038-mobile-presentation

### Enables
- 040-mobile-presentation

## Success Criteria

- [ ] All stories in this bolt meet their acceptance criteria
- [ ] `flutter analyze` in `mobile/` exits 0
- [ ] Existing mobile tests affected by this bolt pass
- [ ] No files under `web/` or `backend/` change

## Notes

Sign-in files stay frozen. Shared widgets stay shared. Pages may be stateless or stateful.

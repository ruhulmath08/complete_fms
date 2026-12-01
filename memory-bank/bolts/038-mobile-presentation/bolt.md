---
id: 038-mobile-presentation
unit: 003-mobile-presentation
intent: 006-refactor-app-architecture
type: simple-construction-bolt
status: complete
stories:
  - 001-auth-pages-bloc
  - 002-cow-pages-bloc
  - 003-poultry-pages-bloc
created: '2026-12-01T09:09:00Z'
started: '2026-12-01T09:48:00Z'
completed: '2026-12-01T10:44:30Z'
current_stage: null
stages_completed:
  - name: plan
    completed: '2026-12-01T09:49:00Z'
    artifact: implementation-plan.md
  - name: implement
    completed: '2026-12-01T09:59:00Z'
    artifact: implementation-walkthrough.md
  - name: test
    completed: '2026-12-01T10:34:00Z'
    artifact: test-walkthrough.md
requires_bolts:
  - 037-mobile-data
enables_bolts:
  - 039-mobile-presentation
requires_units: []
blocks: false
complexity:
  avg_complexity: 2
  avg_uncertainty: 1
  max_dependencies: 2
  testing_scope: 2
---

# Bolt: 038-mobile-presentation

## Objective

Move auth, cow, and poultry pages onto sign-in-shaped Blocs.

## Stories Included

- [x] **001-auth-pages-bloc**: Auth pages use Blocs - Priority: Must
- [x] **002-cow-pages-bloc**: Cow pages use Blocs - Priority: Must
- [x] **003-poultry-pages-bloc**: Poultry pages use Blocs - Priority: Must

## Bolt Type

**Type**: simple-construction-bolt
**Definition**: `.specsmd/aidlc/templates/construction/bolt-types/simple-construction-bolt.md`

## Stages

- [x] **1. Plan**: Pending → `implementation-plan.md`
- [x] **2. Implement**: Pending → `implementation-walkthrough.md`
- [x] **3. Test**: Pending → `test-walkthrough.md`

## Dependencies

### Requires
- 037-mobile-data

### Enables
- 039-mobile-presentation

## Success Criteria

- [ ] All stories in this bolt meet their acceptance criteria
- [ ] `flutter analyze` in `mobile/` exits 0
- [ ] Existing mobile tests affected by this bolt pass
- [ ] No files under `web/` or `backend/` change

## Notes

Sign-in files stay frozen. Shared widgets stay shared. Pages may be stateless or stateful.

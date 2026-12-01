---
id: 040-mobile-presentation
unit: 003-mobile-presentation
intent: 006-refactor-app-architecture
type: simple-construction-bolt
status: complete
stories:
  - 007-ledger-pages-bloc
  - 008-dashboard-page-bloc
  - 009-preserve-routes-copy-and-shell
created: '2026-12-01T09:09:00Z'
started: '2026-12-01T11:20:00Z'
completed: '2026-12-01T11:34:08Z'
current_stage: null
stages_completed:
  - name: plan
    completed: '2026-12-01T11:26:00Z'
    artifact: implementation-plan.md
  - name: implement
    completed: '2026-12-01T11:30:00Z'
    artifact: implementation-walkthrough.md
  - name: test
    completed: '2026-12-01T11:31:00Z'
    artifact: test-walkthrough.md
requires_bolts:
  - 039-mobile-presentation
enables_bolts: []
requires_units: []
blocks: false
complexity:
  avg_complexity: 2
  avg_uncertainty: 1
  max_dependencies: 2
  testing_scope: 3
---

# Bolt: 040-mobile-presentation

## Objective

Move ledger and dashboard onto Blocs, then prove routes, copy, shell cubits, analyzer, and tests.

## Stories Included

- [x] **007-ledger-pages-bloc**: Ledger pages use Blocs - Priority: Must
- [x] **008-dashboard-page-bloc**: Dashboard uses a Bloc - Priority: Must
- [x] **009-preserve-routes-copy-and-shell**: Preserve routes, copy, and shell - Priority: Must

## Bolt Type

**Type**: simple-construction-bolt
**Definition**: `.specsmd/aidlc/templates/construction/bolt-types/simple-construction-bolt.md`

## Stages

- [x] **1. Plan**: Pending → `implementation-plan.md`
- [x] **2. Implement**: Pending → `implementation-walkthrough.md`
- [x] **3. Test**: Pending → `test-walkthrough.md`

## Dependencies

### Requires
- 039-mobile-presentation

### Enables
- None

## Success Criteria

- [ ] All stories in this bolt meet their acceptance criteria
- [ ] `flutter analyze` in `mobile/` exits 0
- [ ] Existing mobile tests affected by this bolt pass
- [ ] No files under `web/` or `backend/` change

## Notes

Sign-in files stay frozen. Shared widgets stay shared. Pages may be stateless or stateful.

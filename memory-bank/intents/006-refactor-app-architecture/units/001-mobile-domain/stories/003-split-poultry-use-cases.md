---
id: 003-split-poultry-use-cases
unit: 001-mobile-domain
intent: 006-refactor-app-architecture
status: complete
priority: must
created: '2026-12-01T09:09:00Z'
assigned_bolt: 035-mobile-domain
implemented: true
---

# Story: 003-split-poultry-use-cases

## User Story

**As a** developer
**I want** every class in `poultry_usecases.dart` moved to its own Result-returning use case
**So that** poultry screens depend on the same use-case shape as sign-in

## Acceptance Criteria

- [ ] **Given** `poultry_usecases.dart` exists, **When** the split finishes, **Then** the file is deleted
- [ ] **Given** the 13 poultry classes from ListPoultryGroups through DeletePoultryFeeding, **When** each is moved, **Then** each is one public `*UseCase` in its own file returning Result
- [ ] **Given** GetIt, **When** registration is updated, **Then** old poultry use-case types are no longer registered

## Technical Notes

Classes: ListPoultryGroups, GetPoultryGroup, CreatePoultryGroup, UpdatePoultryGroup, ArchivePoultryGroup, ListEggProductions, AddEggProduction, UpdateEggProduction, DeleteEggProduction, ListPoultryFeedings, AddPoultryFeeding, UpdatePoultryFeeding, DeletePoultryFeeding.

## Dependencies

### Requires
- 002-split-cow-use-cases

### Enables
- 003-poultry-pages-bloc

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Delete egg or feeding | Return `Result<Unit>` |

## Out of Scope

- Poultry pages

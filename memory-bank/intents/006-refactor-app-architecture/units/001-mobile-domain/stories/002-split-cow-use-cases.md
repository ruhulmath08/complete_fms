---
id: 002-split-cow-use-cases
unit: 001-mobile-domain
intent: 006-refactor-app-architecture
status: complete
priority: must
created: '2026-12-01T09:09:00Z'
assigned_bolt: 035-mobile-domain
implemented: true
---

# Story: 002-split-cow-use-cases

## User Story

**As a** developer
**I want** every class in `cows_usecases.dart` moved to its own Result-returning use case
**So that** cow screens can call one type per operation the way sign-in does

## Acceptance Criteria

- [ ] **Given** `cows_usecases.dart` exists, **When** the split finishes, **Then** the file is deleted
- [ ] **Given** the 15 cow classes ListCows, GetCow, CreateCow, UpdateCow, ArchiveCow, UploadCowImage, GetCowImageBytes, ListMilkProductions, AddMilkProduction, UpdateMilkProduction, DeleteMilkProduction, ListCowFeedings, AddCowFeeding, UpdateCowFeeding, and DeleteCowFeeding, **When** each is moved, **Then** each is one public `*UseCase` returning `Future<Result<T>>` or `Future<Result<Unit>>`
- [ ] **Given** GetIt still registers `ListCows`, **When** registration is updated, **Then** it registers `ListCowsUseCase` and the other new types, and the old types are gone

## Technical Notes

Keep method arguments the same. Wrap thrown `Failure` into `Err` inside the use case.

## Dependencies

### Requires
- 001-split-auth-use-cases

### Enables
- 002-cow-pages-bloc

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Delete methods that return void | Return `Result<Unit>` |
| Paged list methods | Return `Result<PagedResultEntity<...>>` |

## Out of Scope

- Cow pages
- Cow repository redesign

---
id: 009-preserve-routes-copy-and-shell
unit: 003-mobile-presentation
intent: 006-refactor-app-architecture
status: complete
priority: must
created: '2026-12-01T09:09:00Z'
assigned_bolt: 040-mobile-presentation
implemented: true
---

# Story: 009-preserve-routes-copy-and-shell

## User Story

**As a** developer
**I want** proof that the refactor did not change owner-facing behavior or the app shell
**So that** farm owners still reach the same screens with the same words and the same outcomes

## Acceptance Criteria

- [ ] **Given** `AppRoutes` is compared with the pre-refactor route set, **When** the guard runs, **Then** the path set is unchanged
- [ ] **Given** `mobile/lib/l10n` is diffed, **When** the guard runs, **Then** no file there changes
- [ ] **Given** the same owner action on an in-scope page, **When** it is triggered, **Then** it calls the same use case with the same arguments
- [ ] **Given** `SessionCubit`, `LocaleCubit`, and `LoadingCubit` class files, **When** they are diffed, **Then** they are unchanged
- [ ] **Given** `flutter analyze` in mobile, **When** it runs, **Then** it exits 0
- [ ] **Given** the existing mobile test suite, **When** it runs, **Then** it passes, with test edits only for a renamed type, moved file, or constructor
- [ ] **Given** git diff, **When** it is reviewed, **Then** no file under web or backend changes

## Technical Notes

This story is the exit check for FR-6 and NFR-1 through NFR-4. It does not add screens.

## Dependencies

### Requires
- 008-dashboard-page-bloc

### Enables
- None

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| A test imports a deleted use-case file | Update the import and keep the same assertion |
| A route file imports a moved page | Change only that import |

## Out of Scope

- New tests that are not required by a moved type
- Visual redesign

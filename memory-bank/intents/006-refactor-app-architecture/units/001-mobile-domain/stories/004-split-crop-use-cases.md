---
id: 004-split-crop-use-cases
unit: 001-mobile-domain
intent: 006-refactor-app-architecture
status: complete
priority: must
created: '2026-12-01T09:09:00Z'
assigned_bolt: 036-mobile-domain
implemented: true
---

# Story: 004-split-crop-use-cases

## User Story

**As a** developer
**I want** every class in `crops_usecases.dart` moved to its own Result-returning use case
**So that** crop name and cycle screens share the sign-in use-case rule

## Acceptance Criteria

- [ ] **Given** `crops_usecases.dart` exists, **When** the split finishes, **Then** the file is deleted
- [ ] **Given** all 19 crop classes from ListCropNames through DeleteHarvest, **When** each is moved, **Then** each is one public `*UseCase` returning Result
- [ ] **Given** a delete expense or delete harvest call, **When** it fails with Failure, **Then** the use case returns `Err` and does not throw

## Technical Notes

Include names, cycles, summary, expenses, and harvests. Do not change argument lists.

## Dependencies

### Requires
- 003-split-poultry-use-cases

### Enables
- 004-crop-name-pages-bloc
- 005-crop-cycle-pages-bloc

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Summary and paged lists | Wrap the existing entity in Success |

## Out of Scope

- Crop pages

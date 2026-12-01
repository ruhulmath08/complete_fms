---
id: 007-keep-entity-files-single-type
unit: 001-mobile-domain
intent: 006-refactor-app-architecture
status: complete
priority: must
created: '2026-12-01T09:09:00Z'
assigned_bolt: 035-mobile-domain
implemented: true
---

# Story: 007-keep-entity-files-single-type

## User Story

**As a** developer
**I want** every in-scope entity file left with one public type and no data-layer import
**So that** domain values stay on the auth entity shape while use cases move

## Acceptance Criteria

- [ ] **Given** an entity file under auth, cow, crop, poultry, inventory, ledger, dashboard, or common, **When** it is checked, **Then** it declares one public type
- [ ] **Given** a file contains two public types, **When** the check runs, **Then** it is split and call sites are updated
- [ ] **Given** screens read entity fields, **When** the check finishes, **Then** those field names are unchanged
- [ ] **Given** an entity file, **When** imports are reviewed, **Then** it does not import Flutter, Dio, `mobile/data`, or a model

## Technical Notes

Do not move auth entities that sign-in already uses. Split only when a file actually has more than one public type.

## Dependencies

### Requires
- None

### Enables
- 001-split-auth-use-cases

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| File already complies | Leave it unchanged |

## Out of Scope

- Use-case splits except the import updates a split forces
- JSON models

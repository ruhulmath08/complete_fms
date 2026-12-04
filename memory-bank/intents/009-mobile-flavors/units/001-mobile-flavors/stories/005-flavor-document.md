---
id: 005-flavor-document
unit: 001-mobile-flavors
intent: 009-mobile-flavors
status: complete
priority: must
created: '2026-12-03T09:28:00Z'
assigned_bolt: 048-mobile-flavors
implemented: true
---

# Story: 005-flavor-document

## User Story

**As a** developer
**I want** `docs/05-flutter-flavors.md` to describe the three flavors
**So that** the run commands, names, ids, and hosts match the app

## Acceptance Criteria

- [ ] **Given** the flavor document, **When** it names the flavors, **Then** they are development, staging, and production
- [ ] **Given** the flavor document, **When** it is read, **Then** it does not describe dev, test, and prod as the flavors of this app
- [ ] **Given** a flavor row, **When** it is compared with the requirements, **Then** the application id, launcher name, and API host match

## Technical Notes

The current document describes dev, test, and prod, including a placeholder production host. Replace that contract. Include the command that passes `--flavor` and the matching Dart entry point.

## Dependencies

### Requires

- 002-production-identity
- 003-separate-installs
- 004-flavor-api-hosts

### Enables

- None

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Development and staging hosts are still unnamed | The document is not finished with invented hosts |

## Out of Scope

- API and web README changes, except a pointer that already belongs in the mobile README if the run command there would otherwise be wrong

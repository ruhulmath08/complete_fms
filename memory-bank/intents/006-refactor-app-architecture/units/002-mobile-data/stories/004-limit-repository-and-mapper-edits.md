---
id: 004-limit-repository-and-mapper-edits
unit: 002-mobile-data
intent: 006-refactor-app-architecture
status: complete
priority: must
created: '2026-12-01T09:09:00Z'
assigned_bolt: 037-mobile-data
implemented: true
---

# Story: 004-limit-repository-and-mapper-edits

## User Story

**As a** developer
**I want** repository and mapper diffs limited to compile breaks that a use case cannot absorb
**So that** the data layer is not restyled while use cases return Result

## Acceptance Criteria

- [ ] **Given** a use case can wrap a thrown Failure, **When** the repository is reviewed, **Then** its signature stays
- [ ] **Given** a use case cannot return Result without a signature change, **When** the repository changes, **Then** only that method changes, and the owner-visible Failure message stays
- [ ] **Given** a mapper, **When** the unit finishes, **Then** it changes only for an import or type break from a moved model or entity
- [ ] **Given** the diff, **When** it is reviewed, **Then** no repository method list is rewritten for style

## Technical Notes

Prefer the use-case wrap from unit 001. This story is the exception path.

## Dependencies

### Requires
- 003-align-ledger-dashboard-data
- 006-split-ledger-and-dashboard-use-cases

### Enables
- 009-preserve-routes-copy-and-shell

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Auth repository already returns Result | Do not rewrite those methods |

## Out of Scope

- Page behavior changes
- New mapper functions for unchanged models

---
id: 001-flavor-entry-points
unit: 001-mobile-flavors
intent: 009-mobile-flavors
status: complete
priority: must
created: '2026-12-03T09:28:00Z'
assigned_bolt: 048-mobile-flavors
implemented: true
---

# Story: 001-flavor-entry-points

## User Story

**As a** developer
**I want** to build development, staging, or production from its own entry point
**So that** the app starts as that flavor

## Acceptance Criteria

- [ ] **Given** the mobile app, **When** the flavors are listed, **Then** the names are `development`, `staging`, and `production`
- [ ] **Given** flavor `development`, **When** it is built, **Then** it uses a Dart entry point, an Android product flavor named `development`, and an iOS scheme named `development`
- [ ] **Given** flavor `staging`, **When** it is built, **Then** it uses a Dart entry point, an Android product flavor named `staging`, and an iOS scheme named `staging`
- [ ] **Given** flavor `production`, **When** it is built, **Then** it uses a Dart entry point, an Android product flavor named `production`, and an iOS scheme named `production`
- [ ] **Given** the flavor list, **When** construction finishes, **Then** no flavor other than these three has been added

## Technical Notes

Follow the Kirin shape: one shared startup function and a one-line entry point per flavor. The Android product flavor name and the iOS scheme name match the `--flavor` argument. Do not copy Kirin keystores, encrypted env files, or deep links.

## Dependencies

### Requires

- None

### Enables

- 002-production-identity
- 003-separate-installs
- 004-flavor-api-hosts

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Android build with no `--flavor` | The build does not pick an unnamed flavor. The flavor document says to pass `--flavor` |
| A fourth flavor name from Kirin | It is not added |

## Out of Scope

- Launcher names, application ids, and API hosts, which are the following stories
- Keystores, encrypted env files, deep links, and Sentry

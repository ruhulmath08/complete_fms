---
id: 003-separate-installs
unit: 001-mobile-flavors
intent: 009-mobile-flavors
status: complete
priority: must
created: '2026-12-03T09:28:00Z'
assigned_bolt: 048-mobile-flavors
implemented: true
---

# Story: 003-separate-installs

## User Story

**As a** farm owner
**I want** development and staging to install beside production
**So that** trying another environment does not replace the production app

## Acceptance Criteria

- [ ] **Given** the development flavor, **When** it is installed on Android or iOS, **Then** the application id is `com.farmmanager.mobile.development` and the launcher name is `FMS Dev`
- [ ] **Given** the staging flavor, **When** it is installed on Android or iOS, **Then** the application id is `com.farmmanager.mobile.staging` and the launcher name is `FMS Stag`
- [ ] **Given** production is already installed, **When** development or staging is installed, **Then** the production app remains installed

## Technical Notes

Use an application id suffix on Android and the same bundle id on iOS. Launcher names are the same string on both platforms.

## Dependencies

### Requires

- 001-flavor-entry-points
- 002-production-identity

### Enables

- 005-flavor-document

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Development and staging are both installed | Both remain, because their application ids differ |
| The suffix is applied to production | That does not happen. Production stays `com.farmmanager.mobile` |

## Out of Scope

- API hosts
- Keystores that would make the installs store-signed

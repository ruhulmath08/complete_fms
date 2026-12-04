---
id: 002-production-identity
unit: 001-mobile-flavors
intent: 009-mobile-flavors
status: complete
priority: must
created: '2026-12-03T09:28:00Z'
assigned_bolt: 048-mobile-flavors
implemented: true
---

# Story: 002-production-identity

## User Story

**As a** farm owner
**I want** the production app to keep its application id and API host
**So that** the published install is not replaced or pointed at another host

## Acceptance Criteria

- [ ] **Given** the production flavor, **When** it is installed on Android, **Then** the application id is `com.farmmanager.mobile`
- [ ] **Given** the production flavor, **When** it is installed on iOS, **Then** the bundle id is `com.farmmanager.mobile`
- [ ] **Given** the production flavor and no `API_BASE_URL` override, **When** the app calls the API, **Then** the host is `http://10.0.2.2:8000`
- [ ] **Given** the production flavor, **When** it is installed on Android or iOS, **Then** the launcher name is `FMS`

## Technical Notes

The application id and API host are the values already in the project. The launcher name changes from Android `mobile` and iOS `Farm Manager` to `FMS` on both platforms. That label change is approved. The application id does not gain a suffix.

## Dependencies

### Requires

- 001-flavor-entry-points

### Enables

- 003-separate-installs
- 005-flavor-document

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| `API_BASE_URL` is set | That value overrides the host for the run. The production default stays `http://10.0.2.2:8000` |
| An existing production install is on the device | The production flavor updates that install because the application id is unchanged |

## Out of Scope

- Development and staging ids and names
- A new production host

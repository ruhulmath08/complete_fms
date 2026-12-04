---
id: 004-flavor-api-hosts
unit: 001-mobile-flavors
intent: 009-mobile-flavors
status: complete
priority: must
created: '2026-12-03T09:28:00Z'
assigned_bolt: 048-mobile-flavors
implemented: true
---

# Story: 004-flavor-api-hosts

## User Story

**As a** farm owner
**I want** each flavor to call its own API host
**So that** development and staging do not read or write production data

## Acceptance Criteria

- [ ] **Given** the production flavor and no `API_BASE_URL` override, **When** the app calls the API, **Then** the host is `http://10.0.2.2:8000`
- [ ] **Given** the development flavor and no override, **When** the app calls the API, **Then** the host is the development URL named in the requirements, and that URL is not `http://10.0.2.2:8000`
- [ ] **Given** the staging flavor and no override, **When** the app calls the API, **Then** the host is the staging URL named in the requirements, and that URL is not `http://10.0.2.2:8000`
- [ ] **Given** the development and staging defaults, **When** they are compared, **Then** they are different hosts
- [ ] **Given** `API_BASE_URL` is set, **When** any flavor starts, **Then** that value is used for the run and the flavor default is unchanged

## Technical Notes

The repo currently defines only `http://10.0.2.2:8000`. Do not invent a development or staging URL. Record the two URLs in `requirements.md` before the implement stage. The flavor is selected before the API client is created, so the client uses that flavor's host.

## Dependencies

### Requires

- 001-flavor-entry-points
- The development and staging URLs named in `requirements.md`

### Enables

- 005-flavor-document

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| The two non-production URLs are still unnamed | Implementation of this story waits. It does not copy the production host |
| The override points a development build at the production host | The override is explicit for that run. The development default stays off the production host |

## Out of Scope

- Changing the API
- New request paths or headers

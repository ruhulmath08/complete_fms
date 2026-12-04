---
intent: 009-mobile-flavors
phase: inception
status: units-decomposed
updated: "2026-12-03T09:28:00Z"
---

# Mobile Flavors - Unit Decomposition

## Units Overview

This intent changes the Flutter app only. Project type `full-product` also enables backend and web units. Both are skipped because the approved requirements leave the API and the web app unchanged.

### Unit 1: `001-mobile-flavors`

**Description**: Add the development, staging, and production flavors: entry point, Android product flavor, iOS scheme, launcher name, application id, and default API host. Update `docs/05-flutter-flavors.md` to match.

**Assigned FRs**: FR-1, FR-2, FR-3, FR-4, FR-5

**Dependencies**:

- Depends on: None
- Depended by: None

**Unit Type**: mobile
**Default Bolt Type**: simple-construction-bolt
**Estimated Complexity**: M

## Requirement-to-Unit Mapping

- **FR-1**: Three flavors → `001-mobile-flavors`
- **FR-2**: Production identity and host → `001-mobile-flavors`
- **FR-3**: Development and staging installs → `001-mobile-flavors`
- **FR-4**: API host per flavor → `001-mobile-flavors`
- **FR-5**: Flavor document → `001-mobile-flavors`

## Unit Dependency Graph

```text
[001-mobile-flavors]
```

## Execution Order

1. `001-mobile-flavors` is the only unit. Bolt `048-mobile-flavors` covers it.

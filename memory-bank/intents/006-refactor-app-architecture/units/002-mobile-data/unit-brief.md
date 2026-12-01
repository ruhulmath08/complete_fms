---
unit: 002-mobile-data
intent: 006-refactor-app-architecture
unit_type: mobile
default_bolt_type: simple-construction-bolt
phase: inception
status: complete
created: '2026-12-01T09:09:00Z'
updated: '2026-12-01T09:09:00Z'
---

# Unit Brief: Mobile Data

## Purpose

Align in-scope models and datasources with the auth file shape, and touch repositories or mappers only when a use case cannot return `Result` or the app does not compile.

## Scope

### In Scope
- Models and datasources for auth, cow, crop, poultry, inventory, ledger, and dashboard
- Repository and mapper edits allowed only by FR-5
- Same API paths and JSON keys

### Out of Scope
- A new local datasource for any non-auth feature
- Redesigning sign-in remote or local datasource behavior
- Use-case file splits (unit `001-mobile-domain`)
- Page Blocs
- Web and API

---

## Assigned Requirements

| FR | Requirement | Priority |
|----|-------------|----------|
| FR-4 | Models and datasources match the auth file shape | Must |
| FR-5 | Repositories and mappers change only to support the new shape | Must |

---

## Domain Concepts

### Key Entities
| Entity | Description | Attributes |
|--------|-------------|------------|
| `*Model` | JSON DTO | One public type, `fromJson` |
| Datasource | Abstract class plus Impl | Decoded JSON, bytes, or void |
| Repository | Existing port | Unchanged unless FR-5 requires a `Result` signature |

### Key Operations
| Operation | Description | Inputs | Outputs |
|-----------|-------------|--------|---------|
| Align files | Confirm or fix model and datasource shape | Current data files | Same API paths |
| Limit edits | Change a repository or mapper only for a compile break | Use case that cannot wrap `Failure` | Smallest diff that compiles |

---

## Story Summary

| Metric | Count |
|--------|-------|
| Total Stories | 4 |
| Must Have | 4 |
| Should Have | 0 |
| Could Have | 0 |

### Stories

| Story ID | Title | Priority | Status |
|----------|-------|----------|--------|
| 001-align-auth-cow-poultry-data | Align auth, cow, and poultry data files | Must | Planned |
| 002-align-crop-inventory-data | Align crop and inventory data files | Must | Planned |
| 003-align-ledger-dashboard-data | Align ledger and dashboard data files | Must | Planned |
| 004-limit-repository-and-mapper-edits | Limit repository and mapper edits | Must | Planned |

---

## Dependencies

### Depends On
| Unit | Reason |
|------|--------|
| 001-mobile-domain | Use cases already return Result before repository signatures move |

### Depended By
| Unit | Reason |
|------|--------|
| 003-mobile-presentation | Pages compile against the settled data types |

### External Dependencies
| System | Purpose | Risk |
|--------|---------|------|
| Existing FastAPI backend | Same JSON the datasources already parse | Low |

---

## Technical Context

### Suggested Technology
Flutter, Dart, flutter_bloc, GetIt, and the existing `Result` type. Bolt type is `simple-construction-bolt` because this is a structural refactor of an existing client, not a new bounded context.

### Integration Points
| Integration | Type | Protocol |
|-------------|------|----------|
| GetIt `injection.dart` | In-process | Factory and lazy singleton registration |
| Existing FastAPI backend | HTTP | Unchanged JSON via `ApiClient` |

### Data Storage
| Data | Type | Volume | Retention |
|------|------|--------|-----------|
| Auth tokens | Existing local datasource | One session | Unchanged |
| Farm records | Remote JSON only | Current pages | Unchanged |

---

## Constraints

- Do not add local datasources to cows, poultry, crops, inventory, ledger, or dashboard.
- Auth remote and local datasources keep their current sign-in behavior.
- A repository diff must sit next to a use case that could not compile by wrapping `Failure`.

---

## Success Criteria

### Functional
- [ ] Every in-scope model file has one public model and `fromJson`
- [ ] Every in-scope datasource is an abstract class plus a separate Impl and does not return entities
- [ ] Non-auth domains still have no local datasource
- [ ] API paths used today are unchanged

### Non-Functional
- [ ] `flutter analyze` in `mobile/` exits 0 after this unit
- [ ] Existing mobile tests that this unit touches still pass

### Quality
- [ ] Every assigned story's acceptance criteria pass
- [ ] No files under `web/` or `backend/` change

---

## Bolt Suggestions

| Bolt | Type | Stories | Objective |
|------|------|---------|-----------|
| 037-mobile-data | simple-construction-bolt | 001, 002, 003, 004 | Align data files and limit repository edits |

---

## Notes

Most datasources already return `Map<String, dynamic>` and already have an Impl. This unit is a conformance pass, not a rewrite.

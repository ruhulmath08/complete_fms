---
unit: 001-mobile-domain
intent: 006-refactor-app-architecture
unit_type: mobile
default_bolt_type: simple-construction-bolt
phase: inception
status: complete
created: '2026-12-01T09:09:00Z'
updated: '2026-12-01T09:09:00Z'
---

# Unit Brief: Mobile Domain

## Purpose

Replace bundled use-case classes with one `*UseCase` file each that returns `Result`, and keep domain entities on the auth shape.

## Scope

### In Scope
- Use cases now declared in `auth_usecases.dart`, `cows_usecases.dart`, `poultry_usecases.dart`, `crops_usecases.dart`, `inventory_usecases.dart`, `ledger_usecases.dart`, and `dashboard_usecases.dart`
- A new forwarding use case for `AuthRepository.getProfileImageBytes`
- Entity files under auth, cow, crop, poultry, inventory, ledger, dashboard, and common
- GetIt registrations for the new use-case types

### Out of Scope
- Sign-in use cases in `domain/use_cases/auth/sign_in/`
- Page widgets and Blocs
- Model, datasource, repository, and mapper redesigns except a compile break caused by a renamed use case
- Web and API

---

## Assigned Requirements

| FR | Requirement | Priority |
|----|-------------|----------|
| FR-2 | Each use case is one class per file and returns Result | Must |
| FR-3 | Entities stay one type per file | Must |

---

## Domain Concepts

### Key Entities
| Entity | Description | Attributes |
|--------|-------------|------------|
| `*UseCase` | One application operation | Named repository dependency, `call` |
| `*Entity` | Domain value already used by screens | Existing fields |
| `Result<T>` / `Result<Unit>` | Success or `Failure` | Unchanged `Failure` message |

### Key Operations
| Operation | Description | Inputs | Outputs |
|-----------|-------------|--------|---------|
| Split and wrap | Move a bundled class into its own file and return Result | Repository method | `Future<Result<T>>` |
| Forward | Profile image bytes | `AuthRepository.getProfileImageBytes` | `Future<Result<List<int>>>` |
| Check entities | Confirm one public type per file | Entity source files | No field renames |

---

## Story Summary

| Metric | Count |
|--------|-------|
| Total Stories | 7 |
| Must Have | 7 |
| Should Have | 0 |
| Could Have | 0 |

### Stories

| Story ID | Title | Priority | Status |
|----------|-------|----------|--------|
| 001-split-auth-use-cases | Split remaining auth use cases | Must | Planned |
| 002-split-cow-use-cases | Split cow use cases | Must | Planned |
| 003-split-poultry-use-cases | Split poultry use cases | Must | Planned |
| 004-split-crop-use-cases | Split crop use cases | Must | Planned |
| 005-split-inventory-use-cases | Split inventory use cases | Must | Planned |
| 006-split-ledger-and-dashboard-use-cases | Split ledger and dashboard use cases | Must | Planned |
| 007-keep-entity-files-single-type | Keep entity files to one public type | Must | Planned |

---

## Dependencies

### Depends On
| Unit | Reason |
|------|--------|
| None | First unit |

### Depended By
| Unit | Reason |
|------|--------|
| 002-mobile-data | Repository edits wait until use cases exist |
| 003-mobile-presentation | Blocs call the new use-case types |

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

- Do not edit `domain/use_cases/auth/sign_in/`.
- Where the repository already returns `Result`, forward it. Otherwise wrap the value in `Success` and catch `Failure` into `Err`.
- Do not rename entity fields.

---

## Success Criteria

### Functional
- [ ] The seven bundled `*_usecases.dart` files are gone
- [ ] Every former class, plus profile image bytes, has its own `*_use_case.dart` returning `Result`
- [ ] Sign-in use cases still behave as they do today
- [ ] Each entity file has one public type and no Flutter or data import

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
| 035-mobile-domain | simple-construction-bolt | 001, 002, 003, 007 | Auth, cows, poultry, and the entity check |
| 036-mobile-domain | simple-construction-bolt | 004, 005, 006 | Crops, inventory, ledger, and dashboard |

---

## Notes

Class names gain a `UseCase` suffix. File names are snake_case of that name. Constructors take the repository as a named required argument.

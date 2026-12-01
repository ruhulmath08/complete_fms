---
unit: 003-mobile-presentation
intent: 006-refactor-app-architecture
unit_type: mobile
default_bolt_type: simple-construction-bolt
phase: inception
status: complete
created: '2026-12-01T09:09:00Z'
updated: '2026-12-01T09:09:00Z'
---

# Unit Brief: Mobile Presentation

## Purpose

Move each existing page except sign-in onto a sign-in-shaped Bloc without changing what the farm owner can see or do.

## Scope

### In Scope
- 22 pages: sign up, profile, farm settings, cows, poultry, crop names, crop cycles, inventory, ledger, and dashboard
- A Bloc per page, registered as a GetIt factory
- Feature widgets that stay shared inside their feature
- Route import updates when a page file moves

### Out of Scope
- `presentation/auth/sign_in`
- Copy, layout, and new screens
- `presentation/shared/widgets` moves or copies
- Edits to `SessionCubit`, `LocaleCubit`, or `LoadingCubit`
- Web and API

---

## Assigned Requirements

| FR | Requirement | Priority |
|----|-------------|----------|
| FR-1 | Each existing page follows the sign-in presentation shape | Must |
| FR-6 | Owner-facing behavior stays the same | Must |

---

## Domain Concepts

### Key Entities
| Entity | Description | Attributes |
|--------|-------------|------------|
| Page | Existing screen | StatelessWidget or StatefulWidget |
| Bloc | Events, state, and use-case calls | Loading, failure, success or loaded data |
| Shared widget | Widget under presentation/shared | Imported, not copied |

### Key Operations
| Operation | Description | Inputs | Outputs |
|-----------|-------------|--------|---------|
| Provide Bloc | Page builds a Bloc from GetIt | Route opens the page | BlocProvider |
| Dispatch | User action becomes an event | Same arguments as today | Use case `call` |
| Guard | Prove routes, copy, and shell cubits | Finished pages | Unchanged owner outcome |

---

## Story Summary

| Metric | Count |
|--------|-------|
| Total Stories | 9 |
| Must Have | 9 |
| Should Have | 0 |
| Could Have | 0 |

### Stories

| Story ID | Title | Priority | Status |
|----------|-------|----------|--------|
| 001-auth-pages-bloc | Auth pages use Blocs | Must | Planned |
| 002-cow-pages-bloc | Cow pages use Blocs | Must | Planned |
| 003-poultry-pages-bloc | Poultry pages use Blocs | Must | Planned |
| 004-crop-name-pages-bloc | Crop-name pages use Blocs | Must | Planned |
| 005-crop-cycle-pages-bloc | Crop-cycle pages use Blocs | Must | Planned |
| 006-inventory-pages-bloc | Inventory pages use Blocs | Must | Planned |
| 007-ledger-pages-bloc | Ledger pages use Blocs | Must | Planned |
| 008-dashboard-page-bloc | Dashboard uses a Bloc | Must | Planned |
| 009-preserve-routes-copy-and-shell | Preserve routes, copy, and shell | Must | Planned |

---

## Dependencies

### Depends On
| Unit | Reason |
|------|--------|
| 001-mobile-domain | Blocs call the new use-case types |
| 002-mobile-data | Types and imports are settled |

### Depended By
| Unit | Reason |
|------|--------|
| None | Leaf unit |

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

- The page widget may be a StatelessWidget or a StatefulWidget.
- The page does not call a use case or a repository.
- Do not change files under `mobile/lib/l10n`.
- Do not change the set of `AppRoutes` paths.

---

## Success Criteria

### Functional
- [ ] All 22 pages have event, state, and bloc files
- [ ] No in-scope page calls `getIt` for a use case or repository
- [ ] Shared widgets are not duplicated
- [ ] Route paths, l10n, and the three app-wide cubit classes are unchanged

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
| 038-mobile-presentation | simple-construction-bolt | 001, 002, 003 | Auth, cow, and poultry pages |
| 039-mobile-presentation | simple-construction-bolt | 004, 005, 006 | Crop and inventory pages |
| 040-mobile-presentation | simple-construction-bolt | 007, 008, 009 | Ledger, dashboard, and the behavior guard |

---

## Notes

Sign-in remains the only frozen presentation flow. Sequence the three bolts so `injection.dart` is edited by one bolt at a time.

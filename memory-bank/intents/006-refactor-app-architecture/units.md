---
intent: 006-refactor-app-architecture
phase: inception
status: units-decomposed
updated: '2026-12-01T09:09:00Z'
---

# Refactor App Architecture - Unit Decomposition

## Units Overview

This intent decomposes into 3 mobile units. The project enables backend and web units, and this intent assigns them no requirements: the approved scope is Flutter only.

Each functional requirement belongs to one unit. Stories inside a unit are split by feature so a bolt stays small. Mobile decomposition in `project.yaml` is feature-based; the unit boundary here is the layer named by the requirement, because the same rule applies to every feature.

### Unit 1: `001-mobile-domain`

**Description**: Split bundled use cases into one `*UseCase` per file that returns `Result`. Keep entities one public type per file.

**Assigned FRs**: FR-2, FR-3

**Stories**:

- 001-split-auth-use-cases
- 002-split-cow-use-cases
- 003-split-poultry-use-cases
- 004-split-crop-use-cases
- 005-split-inventory-use-cases
- 006-split-ledger-and-dashboard-use-cases
- 007-keep-entity-files-single-type

**Deliverables**:

- One use-case file per former bundled class, plus `GetProfileImageBytesUseCase`
- Deleted `*_usecases.dart` bundles
- GetIt registrations for the new use-case types
- Entity files that still have one public type and no data or Flutter imports

**Dependencies**:

- Depends on: None
- Depended by: `002-mobile-data`, `003-mobile-presentation`

**Unit Type**: mobile
**Default Bolt Type**: simple-construction-bolt
**Estimated Complexity**: M

### Unit 2: `002-mobile-data`

**Description**: Keep models and datasources on the auth file shape. Change repositories and mappers only when a `Result` use case cannot compile without that change.

**Assigned FRs**: FR-4, FR-5

**Stories**:

- 001-align-auth-cow-poultry-data
- 002-align-crop-inventory-data
- 003-align-ledger-dashboard-data
- 004-limit-repository-and-mapper-edits

**Deliverables**:

- Abstract datasource plus `Impl` for each in-scope domain, still returning decoded JSON
- One public model per file
- Repository or mapper diffs only where FR-5 allows them

**Dependencies**:

- Depends on: `001-mobile-domain` (use cases exist before any repository signature change)
- Depended by: `003-mobile-presentation`

**Unit Type**: mobile
**Default Bolt Type**: simple-construction-bolt
**Estimated Complexity**: M

### Unit 3: `003-mobile-presentation`

**Description**: Give each existing page a sign-in-shaped Bloc. Leave routes, copy, shell cubits, and shared widgets in place.

**Assigned FRs**: FR-1, FR-6

**Stories**:

- 001-auth-pages-bloc
- 002-cow-pages-bloc
- 003-poultry-pages-bloc
- 004-crop-name-pages-bloc
- 005-crop-cycle-pages-bloc
- 006-inventory-pages-bloc
- 007-ledger-pages-bloc
- 008-dashboard-page-bloc
- 009-preserve-routes-copy-and-shell

**Deliverables**:

- A flow folder and Bloc for each of the 22 in-scope pages
- Pages that no longer call use cases or repositories
- Unchanged route paths, l10n files, and app-wide cubits

**Dependencies**:

- Depends on: `001-mobile-domain`, `002-mobile-data`
- Depended by: None

**Unit Type**: mobile
**Default Bolt Type**: simple-construction-bolt
**Estimated Complexity**: L

## Requirement-to-Unit Mapping

- **FR-1** Page Blocs → `003-mobile-presentation`
- **FR-2** One use case per file returning `Result` → `001-mobile-domain`
- **FR-3** One entity type per file → `001-mobile-domain`
- **FR-4** Model and datasource file shape → `002-mobile-data`
- **FR-5** Repository and mapper edits only when needed → `002-mobile-data`
- **FR-6** Owner-facing behavior stays → `003-mobile-presentation`

## Unit Dependency Graph

```text
001-mobile-domain ──► 002-mobile-data ──► 003-mobile-presentation
```

## Execution Order

1. `001-mobile-domain` — use cases and entity check
2. `002-mobile-data` — model, datasource, and limited repository alignment
3. `003-mobile-presentation` — page Blocs, then the behavior guard

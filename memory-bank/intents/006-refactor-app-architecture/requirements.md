---
intent: 006-refactor-app-architecture
phase: inception
status: inception-complete
created: "2026-12-01T08:48:00Z"
updated: "2026-12-01T09:16:00Z"
type: refactor
---

# Requirements: Refactor App Architecture

## Intent Overview

Refactor the Flutter mobile app so every feature other than sign-in follows the sign-in architecture in the presentation, domain, and data layers. Developers are the users of this intent. Farm owners see the same screens, copy, and outcomes as they do today.

Sign-in stays the reference and is not redesigned. This intent follows sealed intent `005-resolve-operations-and-calculations-issue`.

Reference directories:

- `mobile/lib/presentation/auth/sign_in`
- `mobile/lib/domain/entities/auth`
- `mobile/lib/domain/use_cases/auth/sign_in`
- `mobile/lib/data/models/auth`
- `mobile/lib/data/datasources/auth`

## Business Goals

| Goal                          | Success Metric                                                                                                                        | Priority |
| ----------------------------- | ------------------------------------------------------------------------------------------------------------------------------------- | -------- |
| One mobile architecture       | Every in-scope page has a sign-in-shaped Bloc, and every in-scope use case is one `*UseCase` class in its own file returning `Result` | Must     |
| No product change             | Same routes, same visible copy, same owner outcomes                                                                                   | Must     |
| Sign-in remains the reference | Sign-in page, bloc, and sign-in use cases are not redesigned                                                                          | Must     |
| Analysis and tests            | `flutter analyze` reports no issues in `mobile/`, and the existing `mobile` test suite passes                                         | Must     |

## Beneficiaries

- **Developers** — one place to look for how a mobile feature is structured
- **Farm owners** — no intended change to what they can do, or to the words on the screen

## Key Outcomes

- Remaining auth, cows, poultry, crops, inventory, ledger, and dashboard follow sign-in across presentation, domain, and data
- Pages may be `StatelessWidget` or `StatefulWidget`
- Repositories and mappers change only to support that shape or to keep the app compiling
- Shared widgets stay shared
- Web and API stay unchanged

---

## Scope

### In Scope

- Flutter `mobile/` only
- These feature areas: auth (everything except the sign-in flow itself), cows, poultry, crops, inventory, ledger, dashboard
- These existing pages, each moved onto the sign-in presentation shape:
  - Auth: sign up, profile, farm settings
  - Cows: list, create, detail
  - Poultry: list, create, detail
  - Crops: crop-name list, create, detail; crop-cycle list, create, detail
  - Inventory: list, create, detail
  - Ledger: list, create, detail
  - Dashboard
- Domain use cases for those areas, including a use case for profile image bytes so profile stops calling `AuthRepository` from the page
- Data models and datasources for those areas, aligned to the auth model and datasource file shape
- Repository and mapper edits only where a use case cannot return `Result`, or the project does not compile, without them
- GetIt registration and route imports required by the moves above
- Existing mobile tests updated only when an import, type name, or constructor change forces it

### Out of Scope

- Redesigning sign-in (`presentation/auth/sign_in`, `domain/use_cases/auth/sign_in`)
- Web (`web/`) and API (`backend/`)
- New screens, new owner actions, copy changes, or visual redesign
- Reopening intents `001` through `005`
- Moving or duplicating `presentation/shared/widgets`
- New local datasources for features that do not already persist on device
- Changing `SessionCubit`, `LocaleCubit`, `LoadingCubit`, router structure, or theme, except an import or registration line a moved page requires

---

## Functional Requirements

### FR-1: Each existing page follows the sign-in presentation shape

- **Description**: Each in-scope page owns a flow folder patterned on `presentation/auth/sign_in`: a page file, a `bloc/` folder (`event`, `state`, and `bloc`), and a `widgets/` folder only for widgets that belong to that page. The page widget is a `StatelessWidget` or a `StatefulWidget`. The page does not call use cases or repositories. The Bloc does. The Bloc is a GetIt factory, provided with `BlocProvider`, and folds `Result` the way `SignInBloc` does. User actions and loads are Bloc events. Loading, failure, and success (or loaded data) live in Bloc state. Widgets under `presentation/shared/widgets` stay there and are imported. A widget already shared by more than one page in the same feature stays in that feature's `widgets/` folder and is not copied into each page.
- **Acceptance Criteria**:
  - All 22 in-scope pages listed in Scope have a `bloc/` with event, state, and bloc files, and a page that is either a `StatelessWidget` or a `StatefulWidget`
  - No in-scope page file calls `getIt` for a use case or a repository
  - Each new Bloc is registered with `registerFactory`
  - `presentation/shared/widgets` still contains the same shared widgets, and no feature folder contains a copy of one
  - `presentation/auth/sign_in` is unchanged
- **Priority**: Must
- **Related Stories**: `003-mobile-presentation` stories `001` through `008`

### FR-2: Each use case is one class per file and returns Result

- **Description**: Split every bundled `*_usecases.dart` class into its own file under `domain/use_cases/{domain}/`. Name the class `{Action}UseCase` and the file `{action}_use_case.dart`, matching `SignInUseCase`. The constructor takes the repository as a named `required` argument. `call` returns `Future<Result<T>>`. Operations with no payload return `Future<Result<Unit>>`. Add one use case that forwards `AuthRepository.getProfileImageBytes` so profile can stop calling the repository. Delete the bundled files after the split. Sign-in use case files stay as they are. Register each use case as a GetIt lazy singleton and remove the old class registrations.
- **Acceptance Criteria**:
  - `auth_usecases.dart`, `cows_usecases.dart`, `poultry_usecases.dart`, `crops_usecases.dart`, `inventory_usecases.dart`, `ledger_usecases.dart`, and `dashboard_usecases.dart` are gone
  - Each former class in those files, plus the profile-image use case, exists as exactly one public class in its own `*_use_case.dart` file and returns `Result`
  - `domain/use_cases/auth/sign_in/` still contains only `SignInUseCase`, `SignOutUseCase`, and `IsSignedInUseCase`, with their current behavior
  - No presentation file imports a deleted `*_usecases.dart` file
- **Priority**: Must
- **Related Stories**: `001-mobile-domain` stories `001` through `006`

### FR-3: Entities stay one type per file

- **Description**: Domain entities for the in-scope features stay on the auth entity shape: one public `*Entity` (or params) type per `*_entity.dart` file, Equatable where the type is a value, and no Flutter or data-layer imports. Do not rename fields, merge types, or move sign-in-related auth entities. Split a file only if it contains more than one public type.
- **Acceptance Criteria**:
  - Every file under `domain/entities/{auth,cow,crop,poultry,inventory,ledger,dashboard,common}` has one public type
  - No entity file imports `package:flutter`, `package:dio`, `mobile/data`, or a model
  - Entity field names used by current screens are unchanged
- **Priority**: Must
- **Related Stories**: `001-mobile-domain` story `007-keep-entity-files-single-type`

### FR-4: Models and datasources match the auth file shape

- **Description**: In-scope JSON DTOs stay one public `*Model` per file, with `fromJson`, as in `data/models/auth`. Each in-scope domain keeps an abstract datasource and a separate `*Impl` that talks to `ApiClient` and returns decoded JSON (`Map`, `List`, bytes, or `void`), not entities. Do not add a local datasource to cows, poultry, crops, inventory, ledger, or dashboard. Auth remote and local datasources stay the sign-in implementation; other auth flows keep using them. Do not change JSON keys or request paths.
- **Acceptance Criteria**:
  - Each model file under the in-scope `data/models/` folders has one public model type and a `fromJson` constructor
  - Each in-scope datasource has an abstract class and an `Impl` class in a separate file
  - Cows, poultry, crops, inventory, ledger, and dashboard still have no local datasource
  - Datasource methods used by current features still call the same API paths
- **Priority**: Must
- **Related Stories**: `002-mobile-data` stories `001` through `003`

### FR-5: Repositories and mappers change only to support the new shape

- **Description**: Use cases return `Result`. Where the repository already returns `Result`, the use case forwards it, as `SignInUseCase` does. Where the repository still returns a value or `void`, the use case wraps success in `Success` and catches `Failure` into `Err`. Change a repository signature or a mapper only when the use case cannot return `Result` without that change, or when the app does not compile without it. Do not rewrite repository method lists or mapper field mappings for style.
- **Acceptance Criteria**:
  - Every in-scope use case returns `Result` without a presentation file catching `Failure` from a repository
  - A repository or mapper diff exists only next to a use-case `Result` wrap that could not compile, or a type or import break caused by FR-2 or FR-4
  - Owner-visible failure text for the same failure stays the same
- **Priority**: Must
- **Related Stories**: `002-mobile-data` story `004-limit-repository-and-mapper-edits`

### FR-6: Owner-facing behavior stays the same

- **Description**: Routes, fields, actions, validation, and success and failure outcomes stay the same. No new screens. No new or edited owner-facing strings. No layout or visual redesign. `SessionCubit`, `LocaleCubit`, `LoadingCubit`, theme, and the router keep their current roles. A route file may change only the import of a page that moved.
- **Acceptance Criteria**:
  - The set of `AppRoutes` paths is unchanged
  - No file under `mobile/lib/l10n` changes
  - The same owner action on each in-scope page still triggers the same use-case call with the same arguments
  - `SessionCubit`, `LocaleCubit`, and `LoadingCubit` class files are unchanged
- **Priority**: Must
- **Related Stories**: `003-mobile-presentation` story `009-preserve-routes-copy-and-shell`

---

## Non-Functional Requirements

### NFR-1: Analyzer

- **Metric**: `flutter analyze` in `mobile/`
- **Target**: Exit code 0 and no issues
- **Priority**: Must

### NFR-2: Existing tests

- **Metric**: Existing `mobile` test suite
- **Target**: Passes. Update a test only to follow a renamed type, moved file, or constructor change required by FR-1 or FR-2
- **Priority**: Must

### NFR-3: Unchanged clients

- **Metric**: Diff outside `mobile/`
- **Target**: No changes under `web/` or `backend/`
- **Priority**: Must

### NFR-4: Behavior stability

- **Metric**: Owner-visible result of each current page action
- **Target**: Same success path and same failure message as before the refactor
- **Priority**: Must

---

## Constraints

### Technical Constraints

**Project-wide standards**: Construction loads `memory-bank/standards/`.

**Intent-specific constraints**:

- This intent overrides the coding-standard rule that non-auth pages call use cases directly and catch `Failure`. In-scope pages call a Bloc. The Bloc consumes `Result`.
- The page widget may be a `StatelessWidget` or a `StatefulWidget`.
- Sign-in page, sign-in bloc, and `domain/use_cases/auth/sign_in/` are frozen.
- Do not add local datasources to features that do not already persist on device.
- Do not duplicate or relocate `presentation/shared/widgets`.

### Business Constraints

- Ship after sealed intent `005`. Do not reopen that work.
- No new owner-facing capability in this intent.

---

## Assumptions

| Assumption                                                                  | Risk if Invalid                                                           | Mitigation                                                                   |
| --------------------------------------------------------------------------- | ------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| One Bloc per existing page matches sign-in                                  | A single Bloc per feature area was intended                               | FR-1 lists each page; reject at review if the unit of work should be coarser |
| Use cases may wrap `Failure` into `Result` while repository signatures stay | Sign-in forwarding was meant to force every repository to return `Result` | FR-5 allows a repository change only when the wrap cannot compile            |
| Profile image bytes need a new forwarding use case                          | That call was meant to stay on the repository                             | FR-2 includes it because the page currently calls `AuthRepository`           |
| `flutter analyze` and the existing test suite are sufficient proof          | Missing Bloc tests hide a broken event                                    | NFR-2 does not require new tests; add them only if review asks               |

---

## Open Questions

| Question                                                                                      | Owner     | Due Date   | Resolution                                                                                                                                                  |
| --------------------------------------------------------------------------------------------- | --------- | ---------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Who is the primary user?                                                                      | Inception | 2026-12-01 | Resolved: developers                                                                                                                                        |
| Which layers must match sign-in?                                                              | Inception | 2026-12-01 | Resolved: presentation, domain, and data. Pages may be stateless or stateful                                                                                |
| What is out of scope?                                                                         | Inception | 2026-12-01 | Resolved: web, API, sign-in redesign, new screens, copy, visual design, and app-wide cubits, router, and theme except required wiring                       |
| How is success measured?                                                                      | Inception | 2026-12-01 | Resolved: `flutter analyze` clean and existing tests pass, with the sign-in shape in place                                                                  |
| How wide is the feature list, and how far may repositories, mappers, and shared widgets move? | Inception | 2026-12-01 | Resolved: auth, cows, poultry, crops, inventory, ledger, and dashboard. Repositories and mappers only as needed. Shared widgets stay shared. Behavior stays |

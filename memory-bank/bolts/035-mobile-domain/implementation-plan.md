---
stage: plan
bolt: 035-mobile-domain
created: "2026-12-01T09:19:00Z"
---

# Implementation Plan: 001-mobile-domain

## Objective

Split the remaining auth, cow, and poultry use cases into one `*UseCase` file each that returns `Result`, and confirm entity files already hold one public type. Sign-in stays frozen. Pages stay widgets; Bloc extraction waits for bolt `038-mobile-presentation`.

## Stories In Scope

- `007-keep-entity-files-single-type`
- `001-split-auth-use-cases`
- `002-split-cow-use-cases`
- `003-split-poultry-use-cases`

## Deliverables

- Six auth use-case files under `mobile/lib/domain/use_cases/auth/`, beside the frozen `sign_in/` folder:
  - `sign_up_use_case.dart` (`SignUpUseCase`)
  - `get_profile_use_case.dart` (`GetProfileUseCase`)
  - `update_profile_use_case.dart` (`UpdateProfileUseCase`)
  - `get_farm_settings_use_case.dart` (`GetFarmSettingsUseCase`)
  - `update_farm_settings_use_case.dart` (`UpdateFarmSettingsUseCase`)
  - `get_profile_image_bytes_use_case.dart` (`GetProfileImageBytesUseCase`)
- Fifteen cow use-case files under `mobile/lib/domain/use_cases/cow/`, one per class now in `cows_usecases.dart`: `ListCows`, `GetCow`, `CreateCow`, `UpdateCow`, `ArchiveCow`, `UploadCowImage`, `GetCowImageBytes`, `ListMilkProductions`, `AddMilkProduction`, `UpdateMilkProduction`, `DeleteMilkProduction`, `ListCowFeedings`, `AddCowFeeding`, `UpdateCowFeeding`, `DeleteCowFeeding`. Each becomes `{Name}UseCase` in `{snake_name}_use_case.dart`.
- Thirteen poultry use-case files under `mobile/lib/domain/use_cases/poultry/`, one per class now in `poultry_usecases.dart`: `ListPoultryGroups`, `GetPoultryGroup`, `CreatePoultryGroup`, `UpdatePoultryGroup`, `ArchivePoultryGroup`, `ListEggProductions`, `AddEggProduction`, `UpdateEggProduction`, `DeleteEggProduction`, `ListPoultryFeedings`, `AddPoultryFeeding`, `UpdatePoultryFeeding`, `DeletePoultryFeeding`.
- Deletion of `auth_usecases.dart`, `cows_usecases.dart`, and `poultry_usecases.dart`.
- GetIt registrations swapped to the new types as lazy singletons.
- Call sites that name the old types updated so `flutter analyze` passes. Cow and poultry call sites fold `Result` and keep the same success value and the same `Failure.message`. Profile image loads call `GetProfileImageBytesUseCase` instead of `AuthRepository`.
- An entity-file check across `domain/entities/{auth,cow,crop,poultry,inventory,ledger,dashboard,common}`. Split a file only if it declares more than one public type.

## Dependencies

- `AuthRepository` already returns `Result` for sign-up, profile, farm settings, and profile image bytes. Those use cases forward the repository result.
- `CowsRepository` and `PoultryRepository` still return entities or `void` and throw `Failure`. Those use cases catch `Failure` and return `Err`, and wrap a value in `Success`. `void` operations return `Result<Unit>`.
- Existing pages for cows and poultry catch `Failure` today. They must fold `Result` in this bolt or the project will not compile. That edit does not add a Bloc.
- No new package. No API change.

## Technical Approach

1. Check entity files first. Leave a compliant file unchanged. Do not rename fields and do not move auth entities that sign-in uses.
2. Add each use case as one public class. Constructor takes the repository as a named `required` argument named `repository`, matching `SignInUseCase`. Keep the current `call` arguments.
3. Auth methods that already return `Result` are forwarded. Do not wrap them again. `GetProfileImageBytesUseCase.call` forwards `getProfileImageBytes`.
4. Cow and poultry use cases wrap the existing repository call. A thrown `Failure` becomes `Err` with that same failure. A returned value becomes `Success`.
5. Register the new types in `injection.dart` and remove the old registrations. Leave crop, inventory, ledger, and dashboard registrations alone.
6. Update imports and type names at the current call sites:
   - `sign_up_page.dart`, `profile_page.dart`, `farm_settings_page.dart`
   - cow list, create, and detail pages, plus `cow_image_panel.dart`
   - poultry list, create, and detail pages
7. On cow and poultry screens, replace `try` / `on Failure` around these use cases with `Result.when`. Success still assigns the same value. Failure still shows `failure.message`. Do not change layout, copy, or navigation.
8. Do not edit `domain/use_cases/auth/sign_in/`, including `IsSignedInUseCase`.
9. Run `flutter analyze` in `mobile/` and the existing mobile test suite. No current test names these classes, so new tests are not required unless a rename breaks one.

## Acceptance Criteria

- [ ] `auth_usecases.dart`, `cows_usecases.dart`, and `poultry_usecases.dart` are deleted
- [ ] Each former class, plus `GetProfileImageBytesUseCase`, is one public `*UseCase` in its own file and returns `Result`
- [ ] Auth use cases forward an existing `Result`. Cow and poultry use cases map a thrown `Failure` to `Err` and a value to `Success`
- [ ] `SignInUseCase`, `SignOutUseCase`, and `IsSignedInUseCase` are unchanged
- [ ] Profile no longer calls `AuthRepository` from the page
- [ ] No presentation file imports a deleted `*_usecases.dart` file
- [ ] Every entity file in the in-scope folders has one public type, no Flutter, Dio, `mobile/data`, or model import, and unchanged field names
- [ ] `flutter analyze` in `mobile/` exits 0
- [ ] The existing mobile test suite passes
- [ ] No file under `web/` or `backend/` changes

## Out of Scope

- Blocs and page-folder moves
- Crop, inventory, ledger, and dashboard use cases
- Repository signature rewrites and mapper restyles
- Local datasources, l10n, shared widgets, route paths, and the three app-wide cubits

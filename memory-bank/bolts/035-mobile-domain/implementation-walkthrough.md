---
stage: implement
bolt: 035-mobile-domain
created: 2026-12-01T09:27:00Z
---

## Implementation Walkthrough: 001-mobile-domain

### Summary

Auth, cow, and poultry use cases now live in one class per file. Auth use cases forward the repository Result. Cow and poultry use cases return Success or Err and wrap thrown failures. Existing pages fold that Result and still show the same failure message. Entity files were checked and left as they were.

### Structure Overview

New use cases sit beside the frozen sign-in folder for auth, and under the cow and poultry use-case folders. GetIt registers each new type with a named repository. Pages that previously called the bundled classes now call the new types. Crop, inventory, ledger, and dashboard bundles are unchanged.

### Completed Work

- [x] `mobile/lib/domain/use_cases/auth/sign_up_use_case.dart` - Forwards sign-up
- [x] `mobile/lib/domain/use_cases/auth/get_profile_use_case.dart` - Forwards profile load
- [x] `mobile/lib/domain/use_cases/auth/update_profile_use_case.dart` - Forwards profile save
- [x] `mobile/lib/domain/use_cases/auth/get_farm_settings_use_case.dart` - Forwards farm settings load
- [x] `mobile/lib/domain/use_cases/auth/update_farm_settings_use_case.dart` - Forwards farm settings save
- [x] `mobile/lib/domain/use_cases/auth/get_profile_image_bytes_use_case.dart` - Forwards profile image bytes
- [x] `mobile/lib/domain/use_cases/cow/list_cows_use_case.dart` - Lists cows
- [x] `mobile/lib/domain/use_cases/cow/get_cow_use_case.dart` - Loads one cow
- [x] `mobile/lib/domain/use_cases/cow/create_cow_use_case.dart` - Creates a cow
- [x] `mobile/lib/domain/use_cases/cow/update_cow_use_case.dart` - Updates a cow
- [x] `mobile/lib/domain/use_cases/cow/archive_cow_use_case.dart` - Archives a cow
- [x] `mobile/lib/domain/use_cases/cow/upload_cow_image_use_case.dart` - Uploads a cow image
- [x] `mobile/lib/domain/use_cases/cow/get_cow_image_bytes_use_case.dart` - Loads cow image bytes
- [x] `mobile/lib/domain/use_cases/cow/list_milk_productions_use_case.dart` - Lists milk rows
- [x] `mobile/lib/domain/use_cases/cow/add_milk_production_use_case.dart` - Adds a milk row
- [x] `mobile/lib/domain/use_cases/cow/update_milk_production_use_case.dart` - Updates a milk row
- [x] `mobile/lib/domain/use_cases/cow/delete_milk_production_use_case.dart` - Deletes a milk row
- [x] `mobile/lib/domain/use_cases/cow/list_cow_feedings_use_case.dart` - Lists cow feedings
- [x] `mobile/lib/domain/use_cases/cow/add_cow_feeding_use_case.dart` - Adds a cow feeding
- [x] `mobile/lib/domain/use_cases/cow/update_cow_feeding_use_case.dart` - Updates a cow feeding
- [x] `mobile/lib/domain/use_cases/cow/delete_cow_feeding_use_case.dart` - Deletes a cow feeding
- [x] `mobile/lib/domain/use_cases/poultry/list_poultry_groups_use_case.dart` - Lists poultry groups
- [x] `mobile/lib/domain/use_cases/poultry/get_poultry_group_use_case.dart` - Loads one group
- [x] `mobile/lib/domain/use_cases/poultry/create_poultry_group_use_case.dart` - Creates a group
- [x] `mobile/lib/domain/use_cases/poultry/update_poultry_group_use_case.dart` - Updates a group
- [x] `mobile/lib/domain/use_cases/poultry/archive_poultry_group_use_case.dart` - Archives a group
- [x] `mobile/lib/domain/use_cases/poultry/list_egg_productions_use_case.dart` - Lists egg rows
- [x] `mobile/lib/domain/use_cases/poultry/add_egg_production_use_case.dart` - Adds an egg row
- [x] `mobile/lib/domain/use_cases/poultry/update_egg_production_use_case.dart` - Updates an egg row
- [x] `mobile/lib/domain/use_cases/poultry/delete_egg_production_use_case.dart` - Deletes an egg row
- [x] `mobile/lib/domain/use_cases/poultry/list_poultry_feedings_use_case.dart` - Lists poultry feedings
- [x] `mobile/lib/domain/use_cases/poultry/add_poultry_feeding_use_case.dart` - Adds a poultry feeding
- [x] `mobile/lib/domain/use_cases/poultry/update_poultry_feeding_use_case.dart` - Updates a poultry feeding
- [x] `mobile/lib/domain/use_cases/poultry/delete_poultry_feeding_use_case.dart` - Deletes a poultry feeding
- [x] `mobile/lib/infrastructure/di/injection.dart` - Registers the new use cases
- [x] `mobile/lib/presentation/auth/pages/sign_up_page.dart` - Calls the sign-up use case
- [x] `mobile/lib/presentation/auth/pages/profile_page.dart` - Calls profile and image use cases
- [x] `mobile/lib/presentation/auth/pages/farm_settings_page.dart` - Calls farm-settings use cases
- [x] `mobile/lib/presentation/cows/pages/cows_list_page.dart` - Folds the list result
- [x] `mobile/lib/presentation/cows/pages/cow_create_page.dart` - Folds create and image upload
- [x] `mobile/lib/presentation/cows/pages/cow_detail_page.dart` - Folds cow, milk, and feeding results
- [x] `mobile/lib/presentation/cows/widgets/cow_image_panel.dart` - Folds image-byte results
- [x] `mobile/lib/presentation/poultry/pages/poultry_list_page.dart` - Folds the list result
- [x] `mobile/lib/presentation/poultry/pages/poultry_create_page.dart` - Folds create
- [x] `mobile/lib/presentation/poultry/pages/poultry_detail_page.dart` - Folds group, egg, and feeding results
- [x] Deleted `auth_usecases.dart`, `cows_usecases.dart`, and `poultry_usecases.dart`

### Key Decisions

- **Wrap in the use case**: Cow and poultry repositories still throw. The use case catches that and returns Err so pages can keep the same message.
- **Forward auth results**: Auth repositories already return Result, so those use cases do not wrap again.
- **Fold at current pages**: Detail, list, and create pages read Success or Err in place. Blocs stay in the later presentation bolt.
- **Empty deletes**: Delete use cases return success with the shared empty unit value.
- **Entities unchanged**: Every auth, cow, poultry, crop, inventory, ledger, dashboard, and common entity file already has one public type.

### Deviations from Plan

None. Sign-in use cases were formatted by accident and restored before this walkthrough.

### Dependencies Added

None.

### Developer Notes

`flutter analyze` in `mobile/` reports four existing infos in the ledger datasource and generated localizations. No issues were reported in the files this bolt changed. The suite finished 74 passed and 8 failed. The failures are Bangla localization tests and two dashboard chart tests. Those files were not part of this bolt. Formal test stage is still waiting on approval of this implement stage.

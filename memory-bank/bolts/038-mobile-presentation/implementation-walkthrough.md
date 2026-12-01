---
stage: implement
bolt: 038-mobile-presentation
created: "2026-12-01T09:59:00Z"
---

## Implementation Walkthrough: 003-mobile-presentation

### Summary

Auth, cow, and poultry pages now follow the sign-in presentation shape. Each page lives in its own flow folder, provides a Bloc from GetIt, and lets that Bloc call the use cases and fold Result. The screens still collect the same fields and show the same success and failure outcomes.

### Structure Overview

Nine flow folders each contain a page and a `bloc/` folder whose event and state files are parts of the bloc file. The page widget is stateless when it only provides the Bloc. It stays stateful when it still owns text controllers, a picked image, or edit mode. GetIt on a page resolves only that page's Bloc.

`ProfileImagePreview` now lives with the profile flow. Cow and poultry form fields stay in their feature widget folders. `CowImagePanel` stays shared by cow create and cow detail, and it no longer loads a remote image itself. The cow detail Bloc loads those bytes and the panel displays them.

### Completed Work

- [x] `mobile/lib/presentation/auth/sign_up/` - Sign-up page and Bloc. The page still requires a profile image before submit and navigates to sign-in on success.
- [x] `mobile/lib/presentation/auth/profile/` - Profile page, Bloc, and the profile image preview. Load and save still fetch the profile and then the image bytes.
- [x] `mobile/lib/presentation/auth/farm_settings/` - Farm settings page and Bloc for load and save.
- [x] `mobile/lib/presentation/cows/list/` - Cow list page and Bloc, including the archived switch and refresh.
- [x] `mobile/lib/presentation/cows/create/` - Cow create page and Bloc. A missing name or breed stays on the page. Image upload still runs only after create succeeds.
- [x] `mobile/lib/presentation/cows/detail/` - Cow detail page and Bloc for the cow, milk, feeding, archive, image upload, and remote image bytes.
- [x] `mobile/lib/presentation/poultry/list/` - Poultry list page and Bloc.
- [x] `mobile/lib/presentation/poultry/create/` - Poultry create page and Bloc.
- [x] `mobile/lib/presentation/poultry/detail/` - Poultry detail page and Bloc for the group, eggs, feeding, and archive.
- [x] `mobile/lib/presentation/cows/widgets/cow_image_panel.dart` - Shared panel that previews a local pick or bytes supplied by the page.
- [x] `mobile/lib/infrastructure/di/injection.dart` - Factory registration for the nine Blocs.
- [x] `mobile/lib/infrastructure/router/app_router.dart` - Import paths for the moved pages. Route paths and arguments are unchanged.
- [x] `mobile/test/presentation/auth/profile_image_preview_test.dart` - Import follows the moved preview.
- [x] `mobile/test/presentation/cows/row_total_test.dart` - Import follows the moved cow detail page. `rowTotal` stays on that page.

### Key Decisions

- **Controllers stay on the page**: Sign-up, profile, farm settings, create, and detail screens already own text fields and pickers. Those widgets remain stateful. The Bloc owns the use-case call.
- **Detail screens keep their layout**: The existing detail markup stayed in place. The Bloc holds loaded records, errors, and one-shot signals for form hydration, leaving edit mode, and resetting a milk, egg, or feeding form after a successful write.
- **Remote cow image moved with the use case**: Create still only picks a local file. Detail asks the Bloc for bytes when the cow has an image URL. A failed image does not fail the rest of the page.
- **Chained loads stop on the first failure**: Profile still requires image bytes after the profile. Poultry still requires eggs, when the group can lay, and feedings before it shows the group. Cow detail still shows the cow before milk and feeding finish, and a later list failure does not clear the cow.

### Deviations from Plan

None.

### Dependencies Added

None.

### Developer Notes

`flutter analyze` in `mobile/` still exits 1 with the same four pre-existing infos. This bolt added no analyzer issues. The full test suite is the next stage. Sign-in, localization, and the app-wide cubits were not edited.

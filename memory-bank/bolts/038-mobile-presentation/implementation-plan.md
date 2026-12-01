---
stage: plan
bolt: 038-mobile-presentation
created: "2026-12-01T09:48:00Z"
---

# Implementation Plan: 003-mobile-presentation

## Objective

Move the nine auth, cow, and poultry pages onto the sign-in presentation shape. Each page gets its own flow folder, a Bloc that folds `Result`, and a GetIt factory. The farm owner still sees the same screens, fields, and outcomes.

## Stories In Scope

- `001-auth-pages-bloc`: sign up, profile, farm settings
- `002-cow-pages-bloc`: cow list, create, detail
- `003-poultry-pages-bloc`: poultry list, create, detail

## Deliverables

Nine flow folders, each with a page file and a `bloc/` folder whose event and state files are `part`s of the bloc file, matching `presentation/auth/sign_in`:

- `presentation/auth/sign_up/`
- `presentation/auth/profile/`
- `presentation/auth/farm_settings/`
- `presentation/cows/list/`
- `presentation/cows/create/`
- `presentation/cows/detail/`
- `presentation/poultry/list/`
- `presentation/poultry/create/`
- `presentation/poultry/detail/`

`ProfileImagePreview` moves into `presentation/auth/profile/widgets/` because only the profile page uses it. `CowFormFields` and `CowImagePanel` stay in `presentation/cows/widgets/`. `PoultryGroupFormFields` stays in `presentation/poultry/widgets/`. Shared widgets under `presentation/shared/widgets/` stay there.

`CowImagePanel` stops calling `GetCowImageBytesUseCase`. The cow detail Bloc loads those bytes and passes them in. The create page still only picks a local file. Local pick, sizing, and the failed-image placeholder stay on the panel.

`injection.dart` registers each new Bloc with `registerFactory`, supplying the use cases that page already calls. `app_router.dart` updates imports only. Route paths, page constructors, and arguments stay the same. The old `pages/` files for these nine screens are removed after the move.

Two existing tests follow the moved files: `profile_image_preview_test.dart` and `row_total_test.dart`. `rowTotal` and `formatHistoryDate` stay with the cow detail flow.

## Dependencies

- Bolts `035-mobile-domain` and `037-mobile-data` are complete. Auth use cases already forward `Result`. Cow and poultry use cases already wrap `Failure`.
- `SignInBloc` is the pattern: `BlocProvider` from `getIt<SignInBloc>()`, `part` event and state files, Equatable state, and `Result` folded inside the Bloc.
- No new package. No API change. No l10n change.

## Technical Approach

1. Keep each public page class name. The page widget is a `StatelessWidget` when it only provides the Bloc, and a `StatefulWidget` when it still owns text controllers, a picked image path, or another local control. The page file may call `getIt` only for its Bloc. It does not call `getIt` for a use case or a repository.
2. Give each current load and submit its own event. The Bloc calls the same use case with the same arguments and folds `Result`. Success keeps today's value and navigation. Failure keeps `failure.message`. A chained load stops on the first `Err` and does not apply a partial success. Saving and busy flags still clear.
3. Leave form validation and the strings it shows where they are today. Sign-in keeps its own field checks inside `SignInBloc`; these pages do not gain a new validation design.
4. Leave `presentation/auth/sign_in/`, `SessionCubit`, `LocaleCubit`, `LoadingCubit`, theme, and `mobile/lib/l10n` untouched. Crop, inventory, ledger, and dashboard pages stay for bolts 039 and 040. Story `009-preserve-routes-copy-and-shell` stays in bolt 040; this bolt still keeps the routes and copy of the nine pages it moves.

## Acceptance Criteria

- [ ] Each of the nine pages has a flow folder with a page file and a `bloc/` folder of event, state, and bloc
- [ ] Each page widget is a `StatelessWidget` or a `StatefulWidget`
- [ ] No in-scope page file calls `getIt` for a use case or a repository
- [ ] Each user action that calls a use case today is handled by that page's Bloc with the same arguments
- [ ] Each new Bloc is registered with `registerFactory`
- [ ] Shared widgets are imported, not copied, and `CowFormFields`, `CowImagePanel`, and `PoultryGroupFormFields` stay in their feature `widgets/` folders
- [ ] `presentation/auth/sign_in` is unchanged
- [ ] `AppRoutes` paths are unchanged, and no file under `mobile/lib/l10n` changes
- [ ] `flutter analyze` in `mobile/` reports no new issues in files this bolt changes
- [ ] Existing tests this bolt changes still compile and pass
- [ ] No files under `web/` or `backend/` change

## Out of Scope

- Sign-in files, app-wide cubits, theme, and localization
- Crop, inventory, ledger, and dashboard pages
- New screens, copy, or visual design
- Repository, mapper, datasource, and use-case edits
- The four pre-existing analyzer infos and the eight pre-existing test failures

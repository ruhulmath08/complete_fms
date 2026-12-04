---
stage: plan
bolt: 048-mobile-flavors
created: "2026-12-03T09:32:00Z"
---

## Implementation Plan: 001-mobile-flavors

### Objective

Add development, staging, and production flavors to the Flutter app. Each flavor has a Dart entry point, an Android product flavor, an iOS scheme, a launcher name, an application id, and a default API host. Production keeps `com.farmmanager.mobile` and `http://10.0.2.2:8000`. Rewrite `docs/05-flutter-flavors.md` to this contract.

### Deliverables

- `development`, `staging`, and `production` entry points that call one shared startup function
- Android product flavors and iOS schemes with those names
- Launcher names `FMS Dev`, `FMS Stag`, and `FMS` on Android and iOS
- Application ids `com.farmmanager.mobile.development`, `com.farmmanager.mobile.staging`, and `com.farmmanager.mobile`
- Production default host `http://10.0.2.2:8000`
- Development and staging default hosts set to the URLs named in the requirements, different from each other and from production
- `API_BASE_URL` still overrides the host for that run
- `docs/05-flutter-flavors.md` matches the names, ids, launcher names, hosts, and run commands
- No new pub package and no new keystore

### Dependencies

- Existing mobile startup in `mobile/lib/main.dart`, `ApiConfig`, and `configureDependencies()`. The flavor is chosen before GetIt builds the API client.
- Android application id `com.farmmanager.mobile` and iOS bundle id `com.farmmanager.mobile`.
- Current Android label `mobile` and iOS display name `Farm Manager`. Both become the flavor launcher name.
- Debug signing stays as it is.
- Development and staging API hosts are not in the repo. Story `004-flavor-api-hosts` does not invent them. Those two URLs are named in `requirements.md` before Stage 2 writes the host constants.

### Technical Approach

Add `AppFlavor` with `development`, `staging`, and `production`. Each value carries its launcher name and default API host. `ApiConfig.baseUrl` uses `API_BASE_URL` when that dart-define is non-empty, otherwise the current flavor's host.

Change `main.dart` so startup is `appMain(AppFlavor flavor)`. Call `AppFlavor` selection before `configureDependencies()`, then keep the existing session bootstrap and `runApp`. `main()` in `lib/main.dart` starts production, which is the current app. Add `lib/main_development.dart`, `lib/main_staging.dart`, and `lib/main_production.dart`, each calling `appMain` with that flavor.

Set `MaterialApp.title` from the flavor launcher name. Leave localized shell copy, including `l10n.appTitle`, unchanged.

Android, in `mobile/android/app/build.gradle.kts`:

- Add flavor dimension `env`.
- Add product flavors `development`, `staging`, and `production`.
- `development` uses `applicationIdSuffix` `.development` and launcher name `FMS Dev`.
- `staging` uses `applicationIdSuffix` `.staging` and launcher name `FMS Stag`.
- `production` has no suffix and launcher name `FMS`.
- Point `android:label` at `@string/app_name` so the `resValue` is the launcher label.
- Leave every flavor on the existing debug signing config.

iOS:

- Add Debug, Release, and Profile xcconfigs for each flavor. Each sets `FLUTTER_TARGET` to that flavor's entry point and `APP_DISPLAY_NAME` to its launcher name.
- Add shared schemes `development`, `staging`, and `production`. Their Run, Profile, and Archive actions use `Debug-<flavor>`, `Profile-<flavor>`, and `Release-<flavor>`.
- Clone the existing Debug, Release, and Profile build configurations for the project, the Runner target, and RunnerTests. Flavor Runner configs set the bundle id and base xcconfig. Production bundle id stays `com.farmmanager.mobile`.
- Set `CFBundleDisplayName` to `$(APP_DISPLAY_NAME)`.
- Keep the existing Runner scheme so the unflavored configurations still resolve.

Rewrite `docs/05-flutter-flavors.md` so it no longer describes dev, test, and prod. Document these commands from `mobile/`:

- `flutter run --flavor development -t lib/main_development.dart`
- `flutter run --flavor staging -t lib/main_staging.dart`
- `flutter run --flavor production -t lib/main_production.dart`

Update the mobile README run command so it does not tell the reader to launch without a flavor.

Tests in Stage 3 cover the three launcher names, the three hosts, and the `API_BASE_URL` override. `flutter analyze` covers the new Dart files. Native ids and scheme names are checked against the Gradle file and the Xcode project.

### Acceptance Criteria

- [ ] The flavor names are `development`, `staging`, and `production`, and no other flavor is added
- [ ] Each flavor has a Dart entry point, an Android product flavor of that name, and an iOS scheme of that name
- [ ] Production application id and bundle id stay `com.farmmanager.mobile`
- [ ] Production launcher name is `FMS` on Android and iOS
- [ ] Production requests go to `http://10.0.2.2:8000` when `API_BASE_URL` is unset
- [ ] Development application id is `com.farmmanager.mobile.development` and its launcher name is `FMS Dev`
- [ ] Staging application id is `com.farmmanager.mobile.staging` and its launcher name is `FMS Stag`
- [ ] Development and staging default hosts differ from each other and from `http://10.0.2.2:8000`
- [ ] A non-empty `API_BASE_URL` overrides the host for that run and does not change the flavor default
- [ ] `docs/05-flutter-flavors.md` matches these names, ids, launcher names, and hosts
- [ ] `pubspec.yaml` gains no package, and no keystore is added
- [ ] The flavor unit test and `flutter analyze` pass

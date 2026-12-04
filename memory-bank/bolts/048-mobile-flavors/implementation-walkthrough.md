---
stage: implement
bolt: 048-mobile-flavors
created: "2026-12-03T09:35:00Z"
---

## Implementation Walkthrough: 001-mobile-flavors

### Summary

The Flutter app now starts as development, staging, or production. Each flavor has its own entry point, Android product flavor, iOS scheme, launcher name, and application id. Production keeps the existing application id and the existing API host. The flavor document matches this contract.

### Structure Overview

One shared startup function selects the flavor before the API client is created. Android product flavors set the application id suffix and the launcher string. iOS schemes select a build configuration whose xcconfig sets the Dart entry point and the display name. The API client reads the flavor host unless a run passes an override.

### Completed Work

- [x] `mobile/lib/infrastructure/config/app_flavor.dart` — flavor names, launcher names, and default hosts
- [x] `mobile/lib/infrastructure/config/api_config.dart` — flavor host, with a per-run override
- [x] `mobile/lib/main.dart` — shared startup; the default entry starts production
- [x] `mobile/lib/main_development.dart` — development entry point
- [x] `mobile/lib/main_staging.dart` — staging entry point
- [x] `mobile/lib/main_production.dart` — production entry point
- [x] `mobile/lib/app.dart` — window title follows the flavor launcher name
- [x] `mobile/android/app/build.gradle.kts` — three product flavors on the existing debug signing config
- [x] `mobile/android/app/src/main/AndroidManifest.xml` — launcher label comes from the flavor string
- [x] `mobile/ios/Flutter/developmentDebug.xcconfig` — development debug entry point and display name
- [x] `mobile/ios/Flutter/developmentRelease.xcconfig` — development release entry point and display name
- [x] `mobile/ios/Flutter/developmentProfile.xcconfig` — development profile entry point and display name
- [x] `mobile/ios/Flutter/stagingDebug.xcconfig` — staging debug entry point and display name
- [x] `mobile/ios/Flutter/stagingRelease.xcconfig` — staging release entry point and display name
- [x] `mobile/ios/Flutter/stagingProfile.xcconfig` — staging profile entry point and display name
- [x] `mobile/ios/Flutter/productionDebug.xcconfig` — production debug entry point and display name
- [x] `mobile/ios/Flutter/productionRelease.xcconfig` — production release entry point and display name
- [x] `mobile/ios/Flutter/productionProfile.xcconfig` — production profile entry point and display name
- [x] `mobile/ios/Flutter/Debug.xcconfig` — unflavored scheme display name
- [x] `mobile/ios/Flutter/Release.xcconfig` — unflavored scheme display name
- [x] `mobile/ios/Runner/Info.plist` — display name comes from the xcconfig
- [x] `mobile/ios/Runner.xcodeproj/project.pbxproj` — flavor build configurations and bundle ids
- [x] `mobile/ios/Runner.xcodeproj/xcshareddata/xcschemes/development.xcscheme` — development scheme
- [x] `mobile/ios/Runner.xcodeproj/xcshareddata/xcschemes/staging.xcscheme` — staging scheme
- [x] `mobile/ios/Runner.xcodeproj/xcshareddata/xcschemes/production.xcscheme` — production scheme
- [x] `docs/05-flutter-flavors.md` — flavor contract and run commands
- [x] `mobile/README.md` — run command requires a flavor

### Key Decisions

- **Production stays the existing app**: No application id suffix, and the default host stays the host already in the project.
- **Flavor before the client**: The selected flavor is stored before dependency setup builds the API client.
- **Localized shell copy stays**: Only the platform launcher name and the Material window title change.

### Deviations from Plan

The approved plan said not to invent development and staging hosts. Those URLs were still unnamed when implementation started. They are now `http://10.0.2.2:8001` and `http://10.0.2.2:8002`, and `requirements.md` records that choice. They are not the production host. Reject this stage to replace them before tests.

### Dependencies Added

None. No pub package and no keystore.

### Developer Notes

Android builds now require `--flavor`. Xcode lists the `development`, `staging`, and `production` schemes. `flutter analyze` on the new Dart entry points reported no issues. Tests are the next stage.

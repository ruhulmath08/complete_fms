# Flutter flavors

The mobile app has three flavors: **development**, **staging**, and **production**. Each flavor is a Dart entry point, an Android product flavor, and an iOS scheme. The names match the `--flavor` argument. Kirin’s encrypted env files, per-flavor keystores, and deep links are not part of this app.

| Flavor      | Entry point                 | Application id                       | Launcher name | Default API            |
| ----------- | --------------------------- | ------------------------------------ | ------------- | ---------------------- |
| development | `lib/main_development.dart` | `com.farmmanager.mobile.development` | FMS Dev       | `http://10.0.2.2:8001` |
| staging     | `lib/main_staging.dart`     | `com.farmmanager.mobile.staging`     | FMS Stag      | `http://10.0.2.2:8002` |
| production  | `lib/main_production.dart`  | `com.farmmanager.mobile`             | FMS           | `http://10.0.2.2:8000` |

The application id is the same on Android and iOS. Production keeps the id and the API host the app already used. Development and staging install beside it. `10.0.2.2` is the Android emulator’s route to the host machine.

`--dart-define=API_BASE_URL=...` overrides the host for that run only. Use it for the iOS simulator (`http://localhost:8000`) or a phone on the LAN.

## Run

From `mobile/`:

```bash
flutter run --flavor development -t lib/main_development.dart
flutter run --flavor staging -t lib/main_staging.dart
flutter run --flavor production -t lib/main_production.dart
```

Android requires `--flavor` once product flavors exist. Pass `-t` as well so the Dart entry point matches the native flavor.

Release example:

```bash
flutter build apk --flavor production -t lib/main_production.dart
flutter build ios --flavor production -t lib/main_production.dart
```

## How this is wired

Do these steps in order. The flavor has to be chosen before GetIt builds the API client, and the Android flavor name, the iOS scheme name, and the Dart target have to be the same word.

### 1. Define the flavor

`lib/infrastructure/config/app_flavor.dart` holds the three values. Each value carries the launcher name and the default API host. `AppFlavorConfig.current` defaults to production so tests that never call `appMain` still use the existing host.

```dart
enum AppFlavor {
  development,
  staging,
  production;

  String get launcherName => switch (this) {
        AppFlavor.development => 'FMS Dev',
        AppFlavor.staging => 'FMS Stag',
        AppFlavor.production => 'FMS',
      };

  String get apiBaseUrl => switch (this) {
        AppFlavor.development => 'http://10.0.2.2:8001',
        AppFlavor.staging => 'http://10.0.2.2:8002',
        AppFlavor.production => 'http://10.0.2.2:8000',
      };
}
```

`AppFlavorConfig.use` stores the flavor for the process.

### 2. Point the API client at that flavor

`lib/infrastructure/config/api_config.dart` reads `API_BASE_URL` first. When that dart-define is empty, it uses `AppFlavorConfig.current.apiBaseUrl`. `String.fromEnvironment` is a compile-time constant, so the override is fixed for the run.

### 3. Select the flavor before startup

`lib/main.dart` exposes `appMain`. It stores the flavor, then calls `configureDependencies()`, then bootstraps the session and runs the app. `main()` in that file starts production.

```dart
Future<void> appMain(AppFlavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  AppFlavorConfig.use(flavor);
  configureDependencies();
  await getIt<SessionCubit>().bootstrap();
  runApp(FarmManagerApp());
}

Future<void> main() => appMain(AppFlavor.production);
```

Each other entry point is one line:

```dart
Future<void> main() => appMain(AppFlavor.development);
```

The files are `lib/main_development.dart`, `lib/main_staging.dart`, and `lib/main_production.dart`.

`FarmManagerApp` sets `MaterialApp.title` from `AppFlavorConfig.current.launcherName`. Localized shell copy is unchanged.

### 4. Add the Android product flavors

In `android/app/build.gradle.kts`, after `buildTypes`:

```kotlin
flavorDimensions += "env"
productFlavors {
    create("development") {
        dimension = "env"
        applicationIdSuffix = ".development"
    }
    create("staging") {
        dimension = "env"
        applicationIdSuffix = ".staging"
    }
    create("production") {
        dimension = "env"
    }
}
```

`applicationId` in `defaultConfig` stays `com.farmmanager.mobile`. The suffix makes the development id `com.farmmanager.mobile.development` and the staging id `com.farmmanager.mobile.staging`. Production has no suffix.

Put the launcher name in a `strings.xml` for each flavor, not in `resValue`. This project's Android Gradle Plugin leaves generated resource values disabled, so `resValue` fails the build.

- `android/app/src/development/res/values/strings.xml` — `FMS Dev`
- `android/app/src/staging/res/values/strings.xml` — `FMS Stag`
- `android/app/src/production/res/values/strings.xml` — `FMS`

**Example:**

```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">FMS Dev</string>
</resources>

```

```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">FMS Stag</string>
</resources>
```

```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">FMS</string>
</resources>
```

In `android/app/src/main/AndroidManifest.xml`, set `android:label="@string/app_name"` so that string is the launcher label. Every flavor keeps the existing debug signing config.

The product flavor name must equal `--flavor`. `development` works. A name such as `flavor_development` would not match this command.

### 5. Add the iOS schemes

Flutter on iOS looks up a scheme with the flavor name, then a build configuration named `Debug-<flavor>`, `Profile-<flavor>`, or `Release-<flavor>`.

For each flavor, add three xcconfigs under `ios/Flutter/`:

- `developmentDebug.xcconfig`, `developmentRelease.xcconfig`, `developmentProfile.xcconfig`
- the same three files for `staging` and `production`

A debug file includes the Pods debug xcconfig. Release and Profile include the Pods release xcconfig. Each file then sets the entry point and the display name:

```
#include? "Pods/Target Support Files/Pods-Runner/Pods-Runner.debug.xcconfig"
#include "Generated.xcconfig"
FLUTTER_TARGET=lib/main_development.dart
APP_DISPLAY_NAME=FMS Dev
```

`ios/Flutter/Debug.xcconfig` and `Release.xcconfig` set `APP_DISPLAY_NAME=FMS` so the original Runner scheme still has a name. `ios/Runner/Info.plist` uses that variable:

```xml
<key>CFBundleDisplayName</key>
<string>$(APP_DISPLAY_NAME)</string>
```

In `ios/Runner.xcodeproj/project.pbxproj`, clone Debug, Release, and Profile for the project, the Runner target, and RunnerTests. Name the clones `Debug-development`, `Release-development`, `Profile-development`, and the same pattern for staging and production. Point each Runner clone at that flavor’s xcconfig. Set the Runner bundle id:

- development: `com.farmmanager.mobile.development`
- staging: `com.farmmanager.mobile.staging`
- production: `com.farmmanager.mobile`

Add a shared scheme for each flavor at `ios/Runner.xcodeproj/xcshareddata/xcschemes/`. Copy `Runner.xcscheme` and set the actions to the matching configurations. For development that is `Debug-development`, `Profile-development`, and `Release-development`. Leave the original Runner scheme in place.

Check the project from `mobile/`:

```bash
xcodebuild -project ios/Runner.xcodeproj -list
```

The scheme list should include `development`, `staging`, and `production`, and the build configurations should include `Debug-development` through `Profile-production`.

### 6. Give each flavor its own launcher icon

Android is already on the farm artwork. Development shows **DEV**, staging shows **STG**, and production shows **FMS**. iOS still has its own icon sets. Replace the PNGs in those sets when the iOS artwork should match.

#### Android

`android:icon` is `@mipmap/ic_launcher`. A flavor folder replaces `src/main` for that flavor. Each of `development`, `staging`, and `production` has:

- `res/mipmap-mdpi`, `mipmap-hdpi`, `mipmap-xhdpi`, `mipmap-xxhdpi`, and `mipmap-xxxhdpi`
- in each density: `ic_launcher.png`, `ic_launcher_foreground.png`, `ic_launcher_background.png`, and `ic_launcher_monochrome.png`
- `res/mipmap-anydpi-v26/ic_launcher.xml`, which points the adaptive icon at the foreground, background, and monochrome drawables

The five density sizes are 48, 72, 96, 144, and 192 pixels. To change an Android icon, replace those PNGs in that flavor’s folder and keep the file names. Leave `ic_launcher.xml` as it is unless the drawable names change. Uninstall the old install before checking the home-screen icon. Android keeps the previous icon until the app is removed.

#### iOS

Each flavor already has an icon set in `ios/Runner/Assets.xcassets/`:

- `AppIcon-development.appiconset`
- `AppIcon-staging.appiconset`
- `AppIcon-production.appiconset`

The Runner build configurations already select them with `ASSETCATALOG_COMPILER_APPICON_NAME`. Development uses `AppIcon-development`, staging uses `AppIcon-staging`, and production uses `AppIcon-production`. The original Debug, Release, and Profile configurations stay on `AppIcon`. Do not rename the sets.

To change an iOS icon, replace the PNGs inside that flavor’s `.appiconset`. Keep every filename already listed in that folder’s `Contents.json`. The pixel size is the point size times the scale:

| Filename                    | Pixels |
| --------------------------- | ------ |
| `Icon-App-20x20@1x.png`     | 20     |
| `Icon-App-20x20@2x.png`     | 40     |
| `Icon-App-20x20@3x.png`     | 60     |
| `Icon-App-29x29@1x.png`     | 29     |
| `Icon-App-29x29@2x.png`     | 58     |
| `Icon-App-29x29@3x.png`     | 87     |
| `Icon-App-40x40@1x.png`     | 40     |
| `Icon-App-40x40@2x.png`     | 80     |
| `Icon-App-40x40@3x.png`     | 120    |
| `Icon-App-60x60@2x.png`     | 120    |
| `Icon-App-60x60@3x.png`     | 180    |
| `Icon-App-76x76@1x.png`     | 76     |
| `Icon-App-76x76@2x.png`     | 152    |
| `Icon-App-83.5x83.5@2x.png` | 167    |
| `Icon-App-1024x1024@1x.png` | 1024   |

Start from one 1024×1024 PNG with no transparency and no rounded corner. iOS masks the icon itself. Export the smaller files from that image, then copy them over the files above in the flavor’s app icon set. In Xcode this is the same job: open `Runner/Assets.xcassets`, select `AppIcon-development` (or staging, or production), and drop the image into each slot.

Delete the app from the simulator or device before installing again. iOS does not refresh a changed icon on an update of the same install.

### 7. Check the Dart side

From `mobile/`:

```bash
flutter test test/infrastructure/app_flavor_test.dart
flutter test test/infrastructure/app_flavor_test.dart --dart-define=API_BASE_URL=http://localhost:8000
flutter analyze lib/main.dart lib/main_development.dart lib/main_staging.dart lib/main_production.dart lib/app.dart lib/infrastructure/config
```

The first test run checks the three launcher names and the three default hosts. The second run checks that `API_BASE_URL` replaces the host for that run. The flavor defaults stay in `app_flavor.dart`.

### 8. Generate Icons

Generate one icon per flavor at [icon.kitchen](https://icon.kitchen/). Make the three designs distinct: development reads **DEV**, staging reads **STG**, and production reads **FMS**. Download the Android pack and the iOS pack from the same design.

#### Android

The Android download is a `res` folder. Copy it onto the flavor, replacing the mipmap files:

- `android/app/src/development/res/`
- `android/app/src/staging/res/`
- `android/app/src/production/res/`

Leave `res/values/strings.xml` in place. That file is the launcher name (`FMS Dev`, `FMS Stag`, or `FMS`), and the icon pack does not contain it. The copied files are the density PNGs (`ic_launcher.png`, `ic_launcher_foreground.png`, `ic_launcher_background.png`, `ic_launcher_monochrome.png`) and `mipmap-anydpi-v26/ic_launcher.xml`.

#### iOS

The iOS download is an `AppIcon.appiconset`. Its `Contents.json` has `"author": "iconkitchen"`, and the 1024 image is `AppIcon~ios-marketing.png`. Copy those files into the set the flavor already uses, and keep the folder name:

- `ios/Runner/Assets.xcassets/AppIcon-development.appiconset`
- `ios/Runner/Assets.xcassets/AppIcon-staging.appiconset`
- `ios/Runner/Assets.xcassets/AppIcon-production.appiconset`

Replace `Contents.json` and the PNGs. Delete any PNG in that folder that the new `Contents.json` does not name. Do not rename the folders. The Runner build configurations already select them with `ASSETCATALOG_COMPILER_APPICON_NAME`.

Uninstall the app from the device or simulator before installing again. Both platforms keep the previous home-screen icon until that install is removed.

## Files

- `lib/infrastructure/config/app_flavor.dart` — flavor, launcher name, and API host
- `lib/infrastructure/config/api_config.dart` — flavor host, unless `API_BASE_URL` is set
- `lib/main.dart`, `lib/main_development.dart`, `lib/main_staging.dart`, `lib/main_production.dart`
- `lib/app.dart` — window title is the launcher name
- `android/app/build.gradle.kts` — product flavors
- `android/app/src/main/AndroidManifest.xml` — launcher label is `@string/app_name`, icon is `@mipmap/ic_launcher`
- `android/app/src/{development,staging,production}/res/mipmap-*/` — legacy, foreground, background, and monochrome launcher icons
- `android/app/src/{development,staging,production}/res/mipmap-anydpi-v26/ic_launcher.xml` — adaptive icon for that flavor
- `ios/Runner/Assets.xcassets/AppIcon-{development,staging,production}.appiconset` — iOS icon set for that flavor
- `ios/Flutter/{development,staging,production}{Debug,Release,Profile}.xcconfig`
- `ios/Runner.xcodeproj/project.pbxproj` — `Debug-<flavor>`, `Release-<flavor>`, and `Profile-<flavor>`
- `ios/Runner.xcodeproj/xcshareddata/xcschemes/{development,staging,production}.xcscheme`
- `ios/Runner/Info.plist` — display name is `$(APP_DISPLAY_NAME)`
- `test/infrastructure/app_flavor_test.dart` — names, hosts, and the override

## Not included

- Flavors other than development, staging, and production
- Encrypted env files
- A signing keystore per flavor
- Deep-link host and scheme per flavor
- A Sentry environment tied to the flavor

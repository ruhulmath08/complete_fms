---
intent: 009-mobile-flavors
phase: inception
status: complete
created: '2026-12-03T09:03:00Z'
updated: '2026-12-03T09:31:00Z'
type: infrastructure
---

# Requirements: Mobile flavors

## Intent Overview

Add three flavors to the Flutter app: development, staging, and production. Each flavor has its own launcher name, application id, and default API host. Production keeps the application id and API host that the app already uses.

The primary users are mobile app users, especially farm owners. The change is mobile-only. Kirin’s keystores, encrypted env files, deep links, and extra flavors stay out.

Checkpoint 1 is answered. Checkpoint 2 has not approved these requirements. Inception does not change application code.

## Business Goals

| Goal | Success Metric | Priority |
|------|----------------|----------|
| Three flavors | development, staging, and production each build and launch | Must |
| Distinct installs | Each flavor has its own application id, so a non-production install does not replace production | Must |
| Visible identity | Development shows FMS Dev, staging shows FMS Stag, and production shows FMS | Must |
| The right host | Each flavor sends API requests to its own default host | Must |
| Production unchanged | Production keeps `com.farmmanager.mobile` and `http://10.0.2.2:8000` | Must |

## Beneficiaries

- **Farm owners** — open the production app they already have, and are not switched onto a development or staging install

## Key Outcomes

- Three flavors exist: development, staging, and production
- Production keeps application id `com.farmmanager.mobile` and API host `http://10.0.2.2:8000`
- Development and staging use different application ids and different API hosts from production and from each other
- Development shows FMS Dev, staging shows FMS Stag, and production shows FMS, on Android and iOS
- `docs/05-flutter-flavors.md` matches this contract

## Success Measurement

- A production build launches with application id `com.farmmanager.mobile` and calls `http://10.0.2.2:8000`
- A development build and a staging build launch with different application ids and different launcher names, and neither calls `http://10.0.2.2:8000`
- Development launches as FMS Dev, staging as FMS Stag, and production as FMS, on Android and iOS

## Concerns

| Concern | Response |
|---------|----------|
| A flavor change replaces the published app | Production keeps `com.farmmanager.mobile` on Android and iOS. Development and staging add a suffix |
| A non-production flavor calls the production API | Development and staging hosts are not `http://10.0.2.2:8000` |
| The repo has only one mobile API host | Production keeps that host. Development uses port 8001 and staging uses port 8002 on the same emulator address |
| Kirin also ships keystores, encrypted env files, deep links, and more flavors | Those stay out of scope |

## Scope

### In Scope

- Mobile flavors named development, staging, and production
- A launcher name, an application id, and a default API host for each flavor
- Production identity and host left as they are today
- `docs/05-flutter-flavors.md` updated to this contract

### Out of Scope

- API or web changes
- Kirin keystores, encrypted env files, deep links, Sentry, and flavors other than these three
- Changing the production application id or the production API host
- Application code changes during Inception

## Functional Requirements

### FR-1: Three flavors

- **Description**: The Flutter app has three flavors named development, staging, and production. Each flavor is selected the way Kirin selects an environment: a Dart entry point, an Android product flavor, and an iOS scheme. No other flavors are added.
- **Acceptance Criteria**:
  - The flavor names are `development`, `staging`, and `production`
  - Each flavor has a Dart entry point, an Android product flavor of that name, and an iOS scheme of that name
  - No flavor other than these three is added
- **Priority**: Must
- **Related Stories**: 001-flavor-entry-points

### FR-2: Production identity and host stay as they are

- **Description**: Production uses the application id and API host already in the project. Its launcher name is FMS on Android and iOS.
- **Acceptance Criteria**:
  - Production Android application id is `com.farmmanager.mobile`
  - Production iOS bundle id is `com.farmmanager.mobile`
  - Production default API host is `http://10.0.2.2:8000`
  - Production launcher name is `FMS` on Android and iOS
- **Priority**: Must
- **Related Stories**: 002-production-identity

### FR-3: Development and staging are separate installs

- **Description**: Development and staging each have an application id and a launcher name that differ from production and from each other, on Android and iOS. A non-production install does not replace the production app.
- **Acceptance Criteria**:
  - Development application id is `com.farmmanager.mobile.development` on Android and iOS
  - Staging application id is `com.farmmanager.mobile.staging` on Android and iOS
  - Development launcher name is `FMS Dev` on Android and iOS
  - Staging launcher name is `FMS Stag` on Android and iOS
- **Priority**: Must
- **Related Stories**: 003-separate-installs

### FR-4: Each flavor calls its own API host

- **Description**: Each flavor has a default API host. Production uses the host already in the mobile app. Development and staging use different local ports so they do not call that host.
- **Acceptance Criteria**:
  - Production requests go to `http://10.0.2.2:8000` when no override is set
  - Development requests go to `http://10.0.2.2:8001` when no override is set
  - Staging requests go to `http://10.0.2.2:8002` when no override is set
- **Priority**: Must
- **Related Stories**: 004-flavor-api-hosts

### FR-5: The flavor document matches this contract

- **Description**: `docs/05-flutter-flavors.md` describes development, staging, and production with the names, application ids, launcher names, and API hosts in FR-1 through FR-4.
- **Acceptance Criteria**:
  - The document names development, staging, and production
  - The document does not describe dev, test, and prod as the flavors of this app
  - Each row matches the application id, launcher name, and API host in these requirements
- **Priority**: Must
- **Related Stories**: 005-flavor-document

## Non-Functional Requirements

### NFR-1: No new package

- **Description**: Flavors use the Flutter tool, Gradle, and Xcode.
- **Metric**: `mobile/pubspec.yaml` dependencies
- **Target**: No flavor package is added
- **Priority**: Must

### NFR-2: Existing debug signing

- **Description**: Signing stays on the debug keystore already used for release builds in this project.
- **Metric**: Android `signingConfig` and iOS signing settings
- **Target**: No new keystore and no per-flavor signing config
- **Priority**: Must

## Constraints

- Mobile only. The API and the web app stay unchanged
- Production application id stays `com.farmmanager.mobile`
- Production API host stays `http://10.0.2.2:8000`
- Kirin keystores, encrypted env files, deep links, and extra flavors stay out
- The existing `--dart-define=API_BASE_URL` override remains available. It does not change a flavor’s default host

## Assumptions

| Assumption | Risk if Invalid | Mitigation |
|------------|-----------------|------------|
| `com.farmmanager.mobile` is the published application id | A suffix on the wrong id would ship a second production app | FR-2 keeps this id on the production flavor only |
| `http://10.0.2.2:8000` is the production API host | Development or staging could be aimed at the only host the app has | FR-4 forbids that host for the other two flavors |
| Production launcher name becomes `FMS` on both platforms | Android currently says `mobile` and iOS currently says `Farm Manager`, so both labels change | Checkpoint 2 set the production launcher name to `FMS` |

## Open Questions

| Question | Owner | Due Date | Resolution |
|----------|-------|----------|------------|
| Who are the primary users? | Product owner | Checkpoint 1 | Resolved: mobile app users, especially farm owners |
| Which flavors, and what must each have? | Product owner | Checkpoint 1 | Resolved: development, staging, and production, each with its own launcher name, application id, and default API host. Production keeps the existing application id and API host |
| What stays out? | Product owner | Checkpoint 1 | Resolved: API, web, Kirin keystores, encrypted env files, deep links, and extra flavors |
| How is success measured? | Product owner | Checkpoint 1 | Resolved: each flavor builds and launches with its own name and application id and calls its own host. Production keeps the existing identity and host |
| What is the main risk? | Product owner | Checkpoint 1 | Resolved: do not change the published app’s identity, and do not point a non-production flavor at the production host |
| What are the launcher names? | Product owner | Checkpoint 2 | Resolved: development is `FMS Dev`, staging is `FMS Stag`, production is `FMS`, on Android and iOS |
| What are the development and staging API hosts? | Product owner | Stage 2 | Resolved for this bolt: `http://10.0.2.2:8001` and `http://10.0.2.2:8002`. The repo had no other host. These ports are not the production host |

## Reference

- Current Android application id: `mobile/android/app/build.gradle.kts` (`com.farmmanager.mobile`)
- Current Android launcher label: `mobile/android/app/src/main/AndroidManifest.xml` (`mobile`)
- Current iOS bundle id: `mobile/ios/Runner.xcodeproj/project.pbxproj` (`com.farmmanager.mobile`)
- Current iOS display name: `mobile/ios/Runner/Info.plist` (`Farm Manager`)
- Current mobile API host: `mobile/lib/infrastructure/config/api_config.dart` (`http://10.0.2.2:8000`)
- Kirin flavor shape, extras excluded: `docs/05-flutter-flavors.md`
- Process: `docs/03-add-or-update-work.md`, `docs/04-process-details.md`

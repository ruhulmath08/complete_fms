---
unit: 001-mobile-flavors
intent: 009-mobile-flavors
phase: inception
status: complete
unit_type: mobile
default_bolt_type: simple-construction-bolt
created: '2026-12-03T09:28:00Z'
updated: '2026-12-03T09:28:00Z'
---

# Unit Brief: Mobile Flavors

## Purpose

Give the Flutter app three flavors so a farm owner can keep the production install, and a developer can build development or staging beside it. Each flavor has its own launcher name, application id, and default API host.

## Scope

### In Scope

- Dart entry points for `development`, `staging`, and `production`
- Android product flavors and iOS schemes with those names
- Launcher names `FMS Dev`, `FMS Stag`, and `FMS` on Android and iOS
- Application ids `com.farmmanager.mobile.development`, `com.farmmanager.mobile.staging`, and `com.farmmanager.mobile`
- Production API host `http://10.0.2.2:8000`
- Development and staging API hosts, once those URLs are named
- `docs/05-flutter-flavors.md` rewritten to this contract

### Out of Scope

- API and web changes
- A new package, a new keystore, encrypted env files, deep links, Sentry, and any flavor other than these three
- Choosing development or staging URLs that are not written into the requirements

## Assigned Requirements

| FR | Requirement | Priority |
|----|-------------|----------|
| FR-1 | Three flavors, each with an entry point, an Android product flavor, and an iOS scheme | Must |
| FR-2 | Production keeps `com.farmmanager.mobile` and `http://10.0.2.2:8000`, and shows `FMS` | Must |
| FR-3 | Development and staging use separate application ids and launcher names | Must |
| FR-4 | Each flavor calls its own default API host | Must |
| FR-5 | `docs/05-flutter-flavors.md` matches this contract | Must |

## Domain Concepts

### Key Entities

| Entity | Description | Attributes |
|--------|-------------|------------|
| Flavor | One installable environment | name, launcher name, application id, default API host |

### Key Operations

| Operation | Description | Inputs | Outputs |
|-----------|-------------|--------|---------|
| Select flavor | Choose the environment at build time | flavor name | entry point, native flavor, host |
| Call API | Send the existing client requests | flavor default host, optional `API_BASE_URL` | request to that host |

## Story Summary

| Metric | Count |
|--------|-------|
| Total Stories | 5 |
| Must Have | 5 |
| Should Have | 0 |
| Could Have | 0 |

### Stories

| Story ID | Title | Priority | Status |
|----------|-------|----------|--------|
| 001-flavor-entry-points | Flavor entry points | Must | Draft |
| 002-production-identity | Production identity | Must | Draft |
| 003-separate-installs | Separate installs | Must | Draft |
| 004-flavor-api-hosts | Flavor API hosts | Must | Draft |
| 005-flavor-document | Flavor document | Must | Draft |

## Dependencies

### Depends On

| Unit | Reason |
|------|--------|
| None | This unit does not wait on another unit |

### Depended By

| Unit | Reason |
|------|--------|
| None | No later unit consumes this one |

### External Dependencies

| System | Purpose | Risk |
|--------|---------|------|
| Farm API | Existing backend the flavor host points at | Medium. Development and staging hosts are not named yet |
| Kirin WellWa app | Reference for the entry-point, product-flavor, and scheme shape | Low. Nothing from Kirin is linked at runtime |

## Technical Context

### Suggested Technology

Flutter entry points, Android `productFlavors`, and iOS schemes plus xcconfig. No new pub package.

### Integration Points

| Integration | Type | Protocol |
|-------------|------|----------|
| Farm API | Existing mobile client | HTTP, current request shapes |

### Data Storage

| Data | Type | Volume | Retention |
|------|------|--------|-----------|
| None | Flavor settings are build-time constants | n/a | n/a |

## Constraints

- Production application id stays `com.farmmanager.mobile`
- Production API host stays `http://10.0.2.2:8000`
- Signing stays on the existing debug keystore
- `--dart-define=API_BASE_URL` still overrides the flavor default

## Success Criteria

### Functional

- [ ] `development`, `staging`, and `production` each have an entry point, an Android product flavor, and an iOS scheme
- [ ] Production launches as `FMS` with id `com.farmmanager.mobile` and host `http://10.0.2.2:8000`
- [ ] Development launches as `FMS Dev` with id `com.farmmanager.mobile.development`
- [ ] Staging launches as `FMS Stag` with id `com.farmmanager.mobile.staging`
- [ ] Development and staging call hosts other than `http://10.0.2.2:8000`, and those hosts differ from each other
- [ ] `docs/05-flutter-flavors.md` matches these values

### Non-Functional

- [ ] `pubspec.yaml` gains no flavor package
- [ ] No new keystore is added

### Quality

- [ ] All five story acceptance criteria pass
- [ ] `flutter test` and `flutter analyze` pass for the mobile app

## Bolt Suggestions

| Bolt | Type | Stories | Objective |
|------|------|---------|-----------|
| 048-mobile-flavors | simple-construction-bolt | 001 through 005 | Wire the three flavors and document them |

## Notes

The development and staging API hosts are still an open question in `requirements.md`. Story `004-flavor-api-hosts` cannot invent them. Name the two URLs before the implement stage of bolt `048-mobile-flavors`.

---
id: 048-mobile-flavors
unit: 001-mobile-flavors
intent: 009-mobile-flavors
type: simple-construction-bolt
status: complete
stories:
  - 001-flavor-entry-points
  - 002-production-identity
  - 003-separate-installs
  - 004-flavor-api-hosts
  - 005-flavor-document
created: '2026-12-03T09:28:00Z'
started: '2026-12-03T09:32:00Z'
completed: '2026-12-03T09:56:11Z'
current_stage: null
stages_completed:
  - name: plan
    completed: '2026-12-03T09:33:00Z'
    artifact: implementation-plan.md
  - name: implement
    completed: '2026-12-03T09:35:00Z'
    artifact: implementation-walkthrough.md
  - name: test
    completed: '2026-12-03T09:56:11Z'
    artifact: test-walkthrough.md
requires_bolts: []
enables_bolts: []
requires_units: []
blocks: false
complexity:
  avg_complexity: 2
  avg_uncertainty: 2
  max_dependencies: 2
  testing_scope: 2
---

# Bolt: 048-mobile-flavors

## Overview

Wire development, staging, and production on the Flutter app, and rewrite the flavor document to match.

## Objective

One simple construction bolt covers the entry points, the production identity, the separate development and staging installs, the per-flavor API host, and `docs/05-flutter-flavors.md`.

## Stories Included

- [ ] **001-flavor-entry-points**: Flavor entry points (Must)
- [ ] **002-production-identity**: Production identity (Must)
- [ ] **003-separate-installs**: Separate installs (Must)
- [ ] **004-flavor-api-hosts**: Flavor API hosts (Must)
- [ ] **005-flavor-document**: Flavor document (Must)

## Bolt Type

**Type**: simple-construction-bolt
**Definition**: `.specsmd/aidlc/templates/construction/bolt-types/simple-construction-bolt.md`

## Stages

- ✅ **1. Plan**: Complete → `implementation-plan.md`
- ✅ **2. Implement**: Complete → `implementation-walkthrough.md`
- ✅ **3. Test**: Complete → `test-walkthrough.md`

## Dependencies

### Requires

- None. This is the only bolt in the intent

### Enables

- None

## Success Criteria

- [ ] All five stories implemented
- [ ] Production id stays `com.farmmanager.mobile` and its default host stays `http://10.0.2.2:8000`
- [ ] Launcher names are `FMS Dev`, `FMS Stag`, and `FMS`
- [ ] Development and staging hosts are the named URLs, not the production host
- [ ] `flutter test` and `flutter analyze` pass

## Notes

Uncertainty is medium because the development and staging API hosts are not in the repo. Name those two URLs in the requirements before the implement stage. Do not copy `http://10.0.2.2:8000` onto the other flavors. Do not add a package, a keystore, or a flavor beyond these three.

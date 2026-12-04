---
intent: 009-mobile-flavors
created: "2026-12-03T09:03:00Z"
completed: "2026-12-03T09:31:00Z"
status: complete
---

# Inception Log: 009-mobile-flavors

## Overview

**Intent**: Add development, staging, and production flavors to the Flutter app. Each flavor has its own launcher name, application id, and default API host. Production keeps the application id and API host already in the project.
**Type**: brown-field (infrastructure)
**Created**: 2026-12-03T09:03:00Z

## Artifacts Created

| Artifact | Status | File |
|----------|--------|------|
| Requirements | Approved | requirements.md |
| System Context | Approved | system-context.md |
| Units | Approved | units.md, units/001-mobile-flavors/unit-brief.md |
| Stories | Approved | units/001-mobile-flavors/stories/ |
| Bolt Plan | Approved | memory-bank/bolts/048-mobile-flavors/bolt.md |

## Summary

| Metric | Count |
|--------|-------|
| Functional Requirements | 5 |
| Non-Functional Requirements | 2 |
| Units | 1 |
| Stories | 5 |
| Bolts Planned | 1 |

## Units Breakdown

| Unit | Stories | Bolts | Priority |
|------|---------|-------|----------|
| 001-mobile-flavors | 5 | 1 | Must |

## Decision Log

| Date | Decision | Rationale | Approved |
|------|----------|-----------|----------|
| 2026-12-03T09:09:00Z | Reset this intent to draft and restart Inception at the menu | The first pass marked the intent complete and changed the app before Checkpoints 1–4 | Yes |
| 2026-12-03T09:22:00Z | Primary users are mobile app users, especially farm owners | Checkpoint 1 | Yes |
| 2026-12-03T09:22:00Z | Flavors are development, staging, and production. Each has its own launcher name, application id, and default API host. Production keeps the existing application id and API host | Checkpoint 1 | Yes |
| 2026-12-03T09:22:00Z | Mobile only. Kirin keystores, encrypted env files, deep links, and extra flavors stay out | Checkpoint 1 | Yes |
| 2026-12-03T09:22:00Z | Success means each flavor builds and launches with its own name and application id and calls its intended host | Checkpoint 1 | Yes |
| 2026-12-03T09:22:00Z | Do not change the published identity, and do not point a non-production flavor at the production host. The source of truth is the application id and API host already in the project | Checkpoint 1. Those values are `com.farmmanager.mobile` and `http://10.0.2.2:8000` | Yes |
| 2026-12-03T09:27:00Z | Launcher names are FMS Dev, FMS Stag, and FMS on Android and iOS | Checkpoint 2. Production application id and API host stay unchanged | Yes |
| 2026-12-03T09:31:00Z | Approve the context, the mobile-only unit, five stories, and bolt 048-mobile-flavors | Checkpoint 3 | Yes |

## Scope Changes

| Date | Change | Reason | Impact |
|------|--------|--------|--------|
| 2026-12-03T09:09:00Z | Requirements returned to draft | Inception must be approved step by step before Construction | Requirements are no longer treated as approved |
| 2026-12-03T09:22:00Z | Flavor names are development, staging, and production | Checkpoint 1 replaced the earlier dev, test, and prod names | FR-1 uses the Checkpoint 1 names |
| 2026-12-03T09:27:00Z | Launcher names are FMS Dev, FMS Stag, and FMS | Checkpoint 2 replaced the previous production labels and the proposed development and staging names | FR-2 and FR-3 |

## Ready for Construction

**Checklist**:
- [x] All requirements documented
- [x] System context defined
- [x] Units decomposed
- [x] Stories created for all units
- [x] Bolts planned
- [x] Human review complete

## Next Steps

1. Construction starts with `/specsmd-construction-agent --unit="001-mobile-flavors" --bolt-id="048-mobile-flavors"`
2. Name the development and staging API hosts before the implement stage of bolt `048-mobile-flavors`

## Dependencies

Mobile only. No API or web unit.

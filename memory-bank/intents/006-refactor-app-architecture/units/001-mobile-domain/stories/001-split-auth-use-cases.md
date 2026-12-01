---
id: 001-split-auth-use-cases
unit: 001-mobile-domain
intent: 006-refactor-app-architecture
status: complete
priority: must
created: '2026-12-01T09:09:00Z'
assigned_bolt: 035-mobile-domain
implemented: true
---

# Story: 001-split-auth-use-cases

## User Story

**As a** developer
**I want** each remaining auth operation in its own use-case file that returns Result
**So that** profile, sign-up, and farm settings can follow sign-in without calling the repository from a page

## Acceptance Criteria

- [ ] **Given** `auth_usecases.dart` still lists SignUp, GetProfile, UpdateProfile, GetFarmSettings, and UpdateFarmSettings, **When** the split finishes, **Then** that file is deleted and each class exists as one public `*UseCase` in its own file
- [ ] **Given** profile still loads image bytes through `AuthRepository`, **When** the split finishes, **Then** `GetProfileImageBytesUseCase` forwards `getProfileImageBytes` and returns `Future<Result<List<int>>>`
- [ ] **Given** a use case whose repository method already returns Result, **When** it is called, **Then** it forwards that Result
- [ ] **Given** a use case whose repository method returns a value, **When** it is called, **Then** success is `Success` and a thrown `Failure` is `Err` with the same message
- [ ] **Given** sign-in use cases, **When** this story is reviewed, **Then** `SignInUseCase`, `SignOutUseCase`, and `IsSignedInUseCase` are unchanged

## Technical Notes

Source classes: `SignUp`, `GetProfile`, `UpdateProfile`, `GetFarmSettings`, `UpdateFarmSettings`. New class: `GetProfileImageBytesUseCase`. Named required repository constructor. Register each as a GetIt lazy singleton and remove the old registrations.

## Dependencies

### Requires
- None

### Enables
- 001-auth-pages-bloc

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Repository already returns Result | Forward it; do not wrap twice |
| Void result | Return `Result<Unit>` |

## Out of Scope

- Sign-in use case files
- Page widgets

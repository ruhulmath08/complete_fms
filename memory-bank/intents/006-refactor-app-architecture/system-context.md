---
intent: 006-refactor-app-architecture
phase: inception
status: context-defined
updated: '2026-12-01T09:09:00Z'
---

# Refactor App Architecture - System Context

## System Overview

This intent changes the structure of the existing Flutter farm-manager client. Sign-in is the reference architecture. Every other mobile feature moves onto that shape in presentation, domain, and data. The running app, the owner-facing screens, and the FastAPI backend stay in place.

## Actors

- **Developer** (Human): Changes Flutter code so features match sign-in. Does not gain a new product screen.
- **Farm owner** (Human): Keeps using sign-in, records, and dashboard. Sees the same routes, copy, and outcomes.
- **GetIt composition root** (System): Registers use cases and the new Blocs inside the existing mobile process.
- **Existing FastAPI backend** (External system): Already serves owner JSON. This intent does not change it.

## External Systems

- **FastAPI backend**: Existing owner API. Direction: outbound from the phone. Data: the same JSON requests and responses the app sends today. Protocol: HTTPS JSON through `ApiClient`. Risk: Low, because paths and keys stay put.
- **On-device auth token store**: `AuthLocalDatasource` already used by sign-in. Direction: local. Other features do not gain a local store.

No new third-party service is introduced. There is no legacy system to bridge and no planned integration in this intent.

## Data Flows

### Inbound

- Owner input already collected by the current pages (form fields, list filters, row actions) enters the new Bloc instead of the page state.
- API JSON still arrives as decoded maps, lists, bytes, or void through the existing datasource methods.
- No new payload, header, or query parameter is added.

### Outbound

- The phone still calls the same API paths with the same bodies.
- Bloc state still drives the same success navigation and the same failure text.
- No event is published to another client. Web and the API do not consume a new contract.

## Context Diagram

```mermaid
C4Context
    title System Context - 006-refactor-app-architecture

    Person(dev, "Developer", "Refactors the Flutter client")
    Person(owner, "Farm owner", "Uses the same screens")
    System(mobile, "Flutter mobile app", "Presentation, domain, and data under refactor")
    System_Ext(api, "Existing FastAPI backend", "Unchanged owner API")

    Rel(dev, mobile, "Changes structure")
    Rel(owner, mobile, "Uses existing flows")
    Rel(mobile, api, "Same JSON requests and responses")
```

## High-Level Constraints

- Flutter `mobile/` only. Web and API directories stay untouched.
- Sign-in page, sign-in bloc, and `domain/use_cases/auth/sign_in/` stay frozen.
- Pages may be stateless or stateful. Shared widgets stay in `presentation/shared/widgets`.
- `SessionCubit`, `LocaleCubit`, `LoadingCubit`, theme, and route paths stay.

## Key NFR Goals

- `flutter analyze` in `mobile/` exits 0.
- The existing mobile test suite passes.
- The same owner action still reaches the same use case with the same arguments and the same failure text.

---
intent: 009-mobile-flavors
phase: inception
status: context-defined
updated: "2026-12-03T09:28:00Z"
---

# Mobile Flavors - System Context

## System Overview

Brown-field change to the Flutter app only. The app gains three build flavors: development, staging, and production. Each flavor has its own launcher name, application id, and default API host. Production keeps application id `com.farmmanager.mobile` and API host `http://10.0.2.2:8000`. Its launcher name becomes `FMS` on Android and iOS. The API and the web app stay unchanged.

## Actors

- **Farm owner** (Human): Installs and opens the mobile app. The production install keeps the existing application id, so a development or staging install does not replace it
- **Developer** (Human): Builds and runs a chosen flavor. Does not add keystores, encrypted env files, deep links, or extra flavors

## External Systems

- **Farm API** (Outbound): The existing FastAPI backend. Each flavor calls its own default host. Production calls `http://10.0.2.2:8000`. Development and staging call different hosts, which are not defined in the repo yet
- **Kirin WellWa app** (Reference only): The flavor shape to follow. It is not a runtime dependency, and its keystores, encrypted env files, deep links, and extra flavors are not copied

## Data Flows

### Inbound

- The flavor is chosen at build time: `development`, `staging`, or `production`
- An optional `API_BASE_URL` dart-define can override that flavor's default host. The default itself stays as specified for the flavor
- No new user input and no new API request body

### Outbound

- The mobile API client sends existing requests to the flavor's default host
- Production requests go to `http://10.0.2.2:8000` when no override is set
- Development and staging requests do not go to that host
- The launcher shows `FMS Dev`, `FMS Stag`, or `FMS`

## Context Diagram

```mermaid
C4Context
    title System Context - Mobile Flavors

    Person(owner, "Farm Owner", "Opens the installed mobile app")
    Person(dev, "Developer", "Builds one of three flavors")

    System_Boundary(fms, "Farm Management System") {
        System(mobile, "Flutter Mobile App", "development, staging, and production flavors")
        System(api, "FastAPI Backend", "Unchanged")
        System(web, "React Web App", "Unchanged")
    }

    Rel(owner, mobile, "Launches FMS, FMS Dev, or FMS Stag")
    Rel(dev, mobile, "Builds a flavor")
    Rel(mobile, api, "Existing JSON requests to the flavor host")
```

## High-Level Constraints

- Mobile only. No API unit and no web unit
- Flavor names are `development`, `staging`, and `production`
- Production application id stays `com.farmmanager.mobile` on Android and iOS
- Production API host stays `http://10.0.2.2:8000`
- Development application id is `com.farmmanager.mobile.development`. Staging is `com.farmmanager.mobile.staging`
- Launcher names are `FMS Dev`, `FMS Stag`, and `FMS` on both platforms
- No new package, no new keystore, and no per-flavor signing config
- Development and staging API hosts are still unnamed

## Key NFR Goals

- No flavor package is added
- Signing stays on the existing debug keystore
- A non-production flavor does not replace the production install and does not call the production host

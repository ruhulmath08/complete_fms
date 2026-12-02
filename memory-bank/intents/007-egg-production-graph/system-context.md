---
intent: 007-egg-production-graph
phase: inception
status: context-defined
updated: "2026-12-02T12:09:00Z"
---

# Egg Production Graph - System Context

## System Overview

Brown-field change to the Farm Management System Dashboard. The Egg production graph on web and mobile plots laying-bird quantity and egg totals on one axis pair. The API keeps the existing dashboard aggregates call and changes `hen_headcount` so it counts non-archived layer, local, and duck birds only. The separate Hen headcount graph is removed. Milk, cow production, expenses/cost, income, and the ledger graph stay as they are.

## Actors

- **Farm owner** (Human): Selects a Dashboard period on web or mobile and reads quantity against eggs
- **Developer** (Human): Changes the aggregate rule, the web chart, and the mobile chart without widening owner scope

## External Systems

- **PostgreSQL** (Outbound): Existing poultry groups and egg production rows. No new store
- **Syncfusion Flutter Charts** (Library, mobile only): Draws the Egg production graph on device. No network call to Syncfusion. Web does not take this dependency

## Data Flows

### Inbound

- Owner JWT on `GET` dashboard aggregates, same query as today (`from`, `to`, `grain`)
- Period selection stays on the client: day, week, month, year, or a custom range. Future dates stay rejected in the farm local timezone
- No new request body and no second aggregates call

### Outbound

- The same aggregates JSON. `series.egg_production` is unchanged. `series.hen_headcount` is the current laying-bird snapshot repeated on each bucket
- `series.milk`, `series.cow_production`, `series.expenses_cost`, and `series.income` stay present
- Clients format bucket dates into axis labels. The API does not add a display label

## Context Diagram

```mermaid
C4Context
    title System Context - Egg Production Graph

    Person(owner, "Farm Owner", "Reads the Dashboard egg graph")
    Person(dev, "Developer", "Changes the aggregate and both clients")

    System_Boundary(fms, "Farm Management System") {
        System(api, "FastAPI Backend", "Laying-bird quantity on hen_headcount")
        System(web, "React Web App", "Egg graph without a new chart package")
        System(mobile, "Flutter Mobile App", "Syncfusion egg graph only")
    }

    System_Ext(pg, "PostgreSQL", "Poultry groups and egg rows")
    System_Ext(sync, "Syncfusion Flutter Charts", "On-device chart library")

    Rel(owner, web, "Selects a period")
    Rel(owner, mobile, "Selects a period")
    Rel(web, api, "HTTPS/JSON JWT")
    Rel(mobile, api, "HTTPS/JSON JWT")
    Rel(api, pg, "SQLAlchemy")
    Rel(mobile, sync, "In-process chart widget")
    Rel(dev, api, "Quantity rule and contract")
    Rel(dev, web, "Chart look")
    Rel(dev, mobile, "Chart look")
```

## High-Level Constraints

- Extends sealed intents `001`–`006`. Does not reopen them
- One aggregates response. No new endpoint and no renamed series key
- Quantity is layer + local + duck, current snapshot, archived groups excluded, broilers excluded
- Y-axis padding is ±10 around the plotted values, floored at 0
- Year labels use `Jan`, `Feb`, `March`, `Apr`, and the same style through `Dec`
- Syncfusion is limited to the mobile Egg production graph

## Key NFR Goals

- No extra network round-trip
- Owner scope unchanged
- Empty series show the existing empty state
- New mobile strings exist in English and Bengali

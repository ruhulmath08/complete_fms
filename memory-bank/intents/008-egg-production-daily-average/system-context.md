---
intent: 008-egg-production-daily-average
phase: inception
status: context-defined
updated: "2026-12-03T06:33:00Z"
---

# Egg Production Daily Average - System Context

## System Overview

Brown-field change to the Farm Management System Dashboard. The aggregate returns the egg graph as `egg_production`: a list of `{ date, hen_count, egg_count }`. `hen_count` is the intent `007` laying-bird quantity. `egg_count` is eggs per day, and a month bucket carries the average so the year view does not plot a monthly total. Week, month, and year end today and cover the preceding period. Web and mobile plot the API fields on an integer Y-axis. Milk, cow production, expenses, and income keep their current formulas and point shape.

## Actors

- **Farm owner** (Human): Selects Week, Month, or Year on web or mobile and reads laying-bird quantity against eggs per day
- **Developer** (Human): Changes the aggregate point shape, the daily average, and the client windows without widening owner scope

## External Systems

- **PostgreSQL** (Outbound): Existing poultry groups and egg production rows. No new store
- **Syncfusion Flutter Charts** (Library, mobile only): Already draws the Egg production graph on device. This intent adds no network call and no new chart package

## Data Flows

### Inbound

- Owner JWT on the existing `GET` dashboard aggregates
- Query stays `from`, `to`, and `grain`
- Web and mobile choose the window: Week is the past 7 days, Month is the past month, Year is the past 12 months, each ending today. Day stays today through today
- Future dates stay rejected in the farm-local timezone
- No new request body and no second aggregates call

### Outbound

- `series.egg_production` is a list of `{ date, hen_count, egg_count }`
- `date` is the bucket start as `YYYY-MM-DD`
- `hen_count` and `egg_count` are JSON integers
- `series.hen_headcount` is absent
- `series.milk`, `series.cow_production`, `series.expenses_cost`, and `series.income` stay lists of `{ bucket_start, value }`
- Clients plot `hen_count` and `egg_count`. The API calculates the month-bucket average

## Context Diagram

```mermaid
C4Context
    title System Context - Egg Production Daily Average

    Person(owner, "Farm Owner", "Reads eggs per day against laying-bird quantity")
    Person(dev, "Developer", "Changes the aggregate and both client windows")

    System_Boundary(fms, "Farm Management System") {
        System(api, "FastAPI Backend", "egg_production points and the daily average")
        System(web, "React Web App", "Rolling windows and integer Y-axis")
        System(mobile, "Flutter Mobile App", "Same windows and the same axis")
    }

    System_Ext(pg, "PostgreSQL", "Poultry groups and egg rows")
    System_Ext(sync, "Syncfusion Flutter Charts", "Existing on-device egg graph")

    Rel(owner, web, "Selects Week, Month, or Year")
    Rel(owner, mobile, "Selects Week, Month, or Year")
    Rel(web, api, "HTTPS/JSON JWT")
    Rel(mobile, api, "HTTPS/JSON JWT")
    Rel(api, pg, "SQLAlchemy")
    Rel(mobile, sync, "In-process chart widget")
    Rel(dev, api, "Point list and average")
    Rel(dev, web, "Window and axis")
    Rel(dev, mobile, "Window and axis")
```

## High-Level Constraints

- Follows intent `007-egg-production-graph`. Does not reopen sealed intents `001`–`006`
- One aggregates response. No new endpoint
- `hen_count` is layer + local + duck, current snapshot, archived groups excluded, broilers excluded
- Month-grain `egg_count` is the average eggs per day, rounded half up, using days in the selected range through today
- Y-axis padding stays smallest plotted value − 10 through largest + 10, floored at 0, with integer minimum, maximum, and tick labels
- Milk, cow production, expenses, and income keep their formulas and `{ bucket_start, value }` shape

## Key NFR Goals

- No extra network round-trip
- Owner scope unchanged
- Empty buckets and a zero hen count show 0
- Web and mobile request the same window and plot the same integers

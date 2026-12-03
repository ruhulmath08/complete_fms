---
intent: 008-egg-production-daily-average
phase: inception
status: units-decomposed
updated: "2026-12-03T06:33:00Z"
---

# Egg Production Daily Average - Unit Decomposition

## Units Overview

Layered API → web → mobile, matching intents `002`–`007`. The aggregate point list and the daily average land first. Web and mobile then request the rolling windows and plot those fields. The two clients can be built in parallel after the API bolt.

Project type `full-product` enables backend (domain-driven, DDD bolt), web (feature-based, simple bolt), and mobile (feature-based, simple bolt).

### Unit 1: `001-egg-average-api`

**Description**: Return `egg_production` as `{ date, hen_count, egg_count }`, with the laying-bird snapshot and an eggs-per-day count. A month bucket uses the integer daily average.

**Assigned FRs**: FR-1, FR-2, FR-3, FR-6 (series formulas and point shapes)

**Dependencies**:

- Depends on: None
- Depended by: `002-egg-average-web`, `003-egg-average-mobile`

**Unit Type**: backend
**Default Bolt Type**: ddd-construction-bolt
**Estimated Complexity**: M

### Unit 2: `002-egg-average-web`

**Description**: Request the rolling Week, Month, and Year windows and plot `hen_count` and `egg_count` on an integer Y-axis. The client does not calculate the average.

**Assigned FRs**: FR-4 (web), FR-5 (web), FR-6 (web request and custom grain)

**Dependencies**:

- Depends on: `001-egg-average-api`
- Depended by: None

**Unit Type**: web
**Default Bolt Type**: simple-construction-bolt
**Estimated Complexity**: M

### Unit 3: `003-egg-average-mobile`

**Description**: Request the same windows and plot the same fields on the existing Syncfusion egg graph, with the same integer Y-axis.

**Assigned FRs**: FR-4 (mobile), FR-5 (mobile), FR-6 (mobile request)

**Dependencies**:

- Depends on: `001-egg-average-api`
- Depended by: None

**Unit Type**: mobile
**Default Bolt Type**: simple-construction-bolt
**Estimated Complexity**: M

## Requirement-to-Unit Mapping

- **FR-1** Egg graph points → `001-egg-average-api`
- **FR-2** Laying-bird quantity → `001-egg-average-api`
- **FR-3** Eggs per day, including the month-bucket average → `001-egg-average-api`
- **FR-4** Windows that end today → `002-egg-average-web` and `003-egg-average-mobile`
- **FR-5** Plot API values on an integer axis → `002-egg-average-web` and `003-egg-average-mobile`
- **FR-6** Other series unchanged; one shared window → `001-egg-average-api` for formulas and point shape, plus both clients for the request window and custom grain
- **NFR-1** No second request → `002-egg-average-web` and `003-egg-average-mobile`
- **NFR-2** Whole numbers → `001-egg-average-api` for counts, both clients for axis labels
- **NFR-3** Owner scope → `001-egg-average-api`
- **NFR-4** Empty buckets show 0 → `001-egg-average-api` for the payload, both clients for plotting zeros
- **NFR-5** Web and mobile agree → `002-egg-average-web` and `003-egg-average-mobile`

## Unit Dependency Graph

```text
001-egg-average-api
      │
      ├──► 002-egg-average-web
      └──► 003-egg-average-mobile
```

---
intent: 007-egg-production-graph
phase: inception
status: units-decomposed
updated: "2026-12-02T12:09:00Z"
---

# Egg Production Graph - Unit Decomposition

## Units Overview

Layered API → web → mobile, matching intents `002`–`005`. The aggregate rule lands first. Web and mobile then draw the same graph from that response and can be built in parallel after the API bolt.

### Unit 1: `001-egg-graph-api`

**Description**: Change dashboard `hen_headcount` to the current laying-bird snapshot and keep `egg_production`, the other series, and owner scope.

**Assigned FRs**: FR-1, FR-6 (contract and owner scope)

**Dependencies**:

- Depends on: None
- Depended by: `002-egg-graph-web`, `003-egg-graph-mobile`

**Unit Type**: backend
**Default Bolt Type**: ddd-construction-bolt
**Estimated Complexity**: S

### Unit 2: `002-egg-graph-web`

**Description**: Replace the web Egg production line with the Quantity-and-Eggs graph, apply the axis rules, and remove the Hen headcount chart. No new chart package.

**Assigned FRs**: FR-2, FR-3, FR-4, FR-5 (web constraint), FR-6 (English legend)

**Dependencies**:

- Depends on: `001-egg-graph-api`
- Depended by: None

**Unit Type**: web
**Default Bolt Type**: simple-construction-bolt
**Estimated Complexity**: M

### Unit 3: `003-egg-graph-mobile`

**Description**: Draw the same Egg production graph with Syncfusion, remove the Hen headcount chart, and add English and Bengali chart copy. Other mobile charts keep the current painter.

**Assigned FRs**: FR-2, FR-3, FR-4, FR-5, FR-6 (mobile copy), NFR-5

**Dependencies**:

- Depends on: `001-egg-graph-api`
- Depended by: None

**Unit Type**: mobile
**Default Bolt Type**: simple-construction-bolt
**Estimated Complexity**: M

## Requirement-to-Unit Mapping

- **FR-1** Laying-bird quantity → `001-egg-graph-api`
- **FR-2** Y-axis ±10 → `002-egg-graph-web` + `003-egg-graph-mobile`
- **FR-3** One egg graph, no Hen headcount chart → `002-egg-graph-web` + `003-egg-graph-mobile`
- **FR-4** X-axis dates by period → `002-egg-graph-web` + `003-egg-graph-mobile`
- **FR-5** Syncfusion on mobile only → `003-egg-graph-mobile`, with the web "no new package" check on `002-egg-graph-web`
- **FR-6** Contract and copy → `001-egg-graph-api` + `002-egg-graph-web` + `003-egg-graph-mobile`
- **NFR-1** No second request → `002-egg-graph-web` + `003-egg-graph-mobile`
- **NFR-3** Owner scope → `001-egg-graph-api`
- **NFR-4** Empty data → `002-egg-graph-web` + `003-egg-graph-mobile`
- **NFR-5** Mobile EN/BN → `003-egg-graph-mobile`

## Unit Dependency Graph

```text
001-egg-graph-api
      │
      ├──► 002-egg-graph-web
      └──► 003-egg-graph-mobile
```

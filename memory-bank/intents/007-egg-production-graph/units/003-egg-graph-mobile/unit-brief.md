---
unit: 003-egg-graph-mobile
intent: 007-egg-production-graph
phase: inception
status: complete
created: '2026-12-02T12:09:00Z'
updated: '2026-12-02T12:09:00Z'
unit_type: mobile
default_bolt_type: simple-construction-bolt
---

# Unit Brief: 003-egg-graph-mobile

## Purpose

Show the same Egg production graph on Flutter with Syncfusion, and add the English and Bengali labels for it.

## Scope

### In Scope

- Add `syncfusion_flutter_charts` and use it for the Egg production graph
- Green Quantity area with markers, red Eggs line with markers, legend under the plot
- Same Y-axis and X-axis rules as web
- Remove the Hen headcount chart
- English and Bengali strings for Quantity and Eggs
- Locale-aware day and month labels
- Leave the ledger chart and the other Dashboard charts on the current painter

### Out of Scope

- The aggregate calculation
- Web
- Redesign of the dashboard Bloc or routes
- Syncfusion on any chart other than Egg production

## Assigned Requirements

| FR | Requirement | Priority |
|----|-------------|----------|
| FR-2 | Y-axis ±10 | Must |
| FR-3 | Quantity and Eggs; no Hen headcount chart | Must |
| FR-4 | X-axis dates by period | Must |
| FR-5 | Syncfusion for this graph only | Must |
| FR-6 | EN and BN chart copy | Must |
| NFR-5 | Locale-aware date labels | Must |

## Domain Concepts

### Key Entities

| Entity | Description | Attributes |
|--------|-------------|------------|
| Chart point | One aggregates bucket | bucket start, value |
| Egg chart | Syncfusion cartesian chart | Quantity area, Eggs line |

### Key Operations

| Operation | Description | Inputs | Outputs |
|-----------|-------------|--------|---------|
| Plot egg graph | Draw both series | egg and headcount points | one chart |
| Format axis | Labels and Y range | period, points, locale | tick labels and min/max |

## Story Summary

| Metric | Count |
|--------|-------|
| Total Stories | 4 |
| Must Have | 4 |
| Should Have | 0 |
| Could Have | 0 |

### Stories

| Story ID | Title | Priority | Status |
|----------|-------|----------|--------|
| 001-mobile-syncfusion-egg-graph | Syncfusion egg graph | Must | Draft |
| 002-mobile-egg-graph-series | Mobile egg graph series | Must | Draft |
| 003-mobile-axes | Mobile axes | Must | Draft |
| 004-mobile-chart-copy | Mobile chart copy | Must | Draft |

## Dependencies

### Depends On

| Unit | Reason |
|------|--------|
| 001-egg-graph-api | Quantity values come from `hen_headcount` |

### Depended By

| Unit | Reason |
|------|--------|
| None | |

### External Dependencies

| System | Purpose | Risk |
|--------|---------|------|
| syncfusion_flutter_charts | Egg graph widget | Medium: new dependency and license terms |
| Dashboard aggregates | Series JSON | Low |

## Technical Context

### Suggested Technology

Flutter presentation widget using Syncfusion Cartesian chart, fed by the existing dashboard Bloc. Follow the sign-in architecture from intent `006` and `memory-bank/standards`. The supplied sample is the structure reference: category X-axis, numeric Y-axis, area series, markers, legend. Ignore its second axis and its 50 percent maximum.

### Integration Points

| Integration | Type | Protocol |
|-------------|------|----------|
| Dashboard aggregates | Existing query | HTTPS JSON |

### Data Storage

| Data | Type | Volume | Retention |
|------|------|--------|-----------|
| None | Client state only | One range | Request lifetime |

## Constraints

- Do not route ledger or the other Dashboard charts through Syncfusion
- Do not add a second aggregates call
- Keep the page's Bloc boundary from intent `006`

## Success Criteria

### Functional

- [ ] Egg chart uses Syncfusion and the other charts still use `SeriesChart`
- [ ] Axis examples match web: 100 → 90 to 110, year months use the approved names
- [ ] English and Bengali Quantity and Eggs strings exist

### Non-Functional

- [ ] Empty data shows the existing empty message
- [ ] Date labels follow the active locale

### Quality

- [ ] Widget or page tests cover the removed Hen headcount chart and the year labels
- [ ] `flutter analyze` stays clean for the touched files

## Bolt Suggestions

| Bolt | Type | Stories | Objective |
|------|------|---------|-----------|
| 043-egg-graph-mobile | simple-construction-bolt | 001, 002 | Syncfusion graph and series |
| 044-egg-graph-mobile | simple-construction-bolt | 003, 004 | Axes and copy |

## Notes

`043` starts after `041`. `044` starts after `043`. Mobile does not wait for the web bolt.

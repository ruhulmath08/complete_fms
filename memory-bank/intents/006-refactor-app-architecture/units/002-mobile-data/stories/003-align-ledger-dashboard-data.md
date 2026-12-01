---
id: 003-align-ledger-dashboard-data
unit: 002-mobile-data
intent: 006-refactor-app-architecture
status: complete
priority: must
created: '2026-12-01T09:09:00Z'
assigned_bolt: 037-mobile-data
implemented: true
---

# Story: 003-align-ledger-dashboard-data

## User Story

**As a** developer
**I want** ledger and dashboard models and datasources confirmed or fixed to the auth file shape
**So that** money and dashboard data follow the same file rule as auth

## Acceptance Criteria

- [ ] **Given** a model file under `data/models/ledger` or `data/models/dashboard`, **When** it is checked, **Then** it has one public model and `fromJson`
- [ ] **Given** ledger and dashboard datasources, **When** they are checked, **Then** each is an abstract class plus Impl and does not return entities
- [ ] **Given** those domains, **When** the check finishes, **Then** they still have no local datasource and the same API paths

## Technical Notes

Series and period-total models stay separate files if they already are.

## Dependencies

### Requires
- 002-align-crop-inventory-data

### Enables
- 007-ledger-pages-bloc
- 008-dashboard-page-bloc

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Dashboard has a single datasource | Do not split it into local and remote |

## Out of Scope

- New analytics fields

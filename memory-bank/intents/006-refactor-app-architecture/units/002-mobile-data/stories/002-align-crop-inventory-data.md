---
id: 002-align-crop-inventory-data
unit: 002-mobile-data
intent: 006-refactor-app-architecture
status: complete
priority: must
created: '2026-12-01T09:09:00Z'
assigned_bolt: 037-mobile-data
implemented: true
---

# Story: 002-align-crop-inventory-data

## User Story

**As a** developer
**I want** crop and inventory models and datasources confirmed or fixed to the auth file shape
**So that** those features keep one model per file and an abstract datasource plus Impl

## Acceptance Criteria

- [ ] **Given** a model file under `data/models/crop` or `data/models/inventory`, **When** it is checked, **Then** it has one public model and `fromJson`
- [ ] **Given** crop and inventory datasources, **When** they are checked, **Then** each is an abstract class plus Impl and does not return entities
- [ ] **Given** those domains, **When** the check finishes, **Then** they still have no local datasource and the same API paths

## Technical Notes

Include fertilizer stock models. Do not add endpoints.

## Dependencies

### Requires
- 001-align-auth-cow-poultry-data

### Enables
- 004-crop-name-pages-bloc
- 005-crop-cycle-pages-bloc
- 006-inventory-pages-bloc

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Datasource already returns Map | Leave the method signature |

## Out of Scope

- Repository-wide Result conversion

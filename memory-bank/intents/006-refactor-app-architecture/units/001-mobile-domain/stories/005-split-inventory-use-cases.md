---
id: 005-split-inventory-use-cases
unit: 001-mobile-domain
intent: 006-refactor-app-architecture
status: complete
priority: must
created: '2026-12-01T09:09:00Z'
assigned_bolt: 036-mobile-domain
implemented: true
---

# Story: 005-split-inventory-use-cases

## User Story

**As a** developer
**I want** every class in `inventory_usecases.dart` moved to its own Result-returning use case
**So that** inventory screens call one use case per operation

## Acceptance Criteria

- [ ] **Given** `inventory_usecases.dart` exists, **When** the split finishes, **Then** the file is deleted
- [ ] **Given** ListInventoryItems, GetInventoryItem, CreateInventoryItem, UpdateInventoryItem, ArchiveInventoryItem, ListStockUpdates, AddStockUpdate, and ListFertilizerStockUpdates, **When** each is moved, **Then** each is one public `*UseCase` returning Result

## Technical Notes

Fertilizer stock listing stays an inventory use case. Do not invent a new query.

## Dependencies

### Requires
- 004-split-crop-use-cases

### Enables
- 006-inventory-pages-bloc

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Archive | Return `Result` of the same entity the repository returns today |

## Out of Scope

- Inventory pages

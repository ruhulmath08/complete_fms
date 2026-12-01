---
id: 006-split-ledger-and-dashboard-use-cases
unit: 001-mobile-domain
intent: 006-refactor-app-architecture
status: complete
priority: must
created: '2026-12-01T09:09:00Z'
assigned_bolt: 036-mobile-domain
implemented: true
---

# Story: 006-split-ledger-and-dashboard-use-cases

## User Story

**As a** developer
**I want** ledger and dashboard bundled classes moved to their own Result-returning use cases
**So that** those screens stop importing a multi-class use-case file

## Acceptance Criteria

- [ ] **Given** `ledger_usecases.dart` and `dashboard_usecases.dart` exist, **When** the split finishes, **Then** both files are deleted
- [ ] **Given** ListLedgerEntries, GetLedgerEntry, CreateLedgerEntry, UpdateLedgerEntry, ArchiveLedgerEntry, GetPeriodTotals, GetLedgerSeries, and GetDashboardAggregates, **When** each is moved, **Then** each is one public `*UseCase` returning Result

## Technical Notes

Dashboard has a single class today. It still gets its own file and the UseCase suffix.

## Dependencies

### Requires
- 005-split-inventory-use-cases

### Enables
- 007-ledger-pages-bloc
- 008-dashboard-page-bloc

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Period totals and series | Return Result of the current entity types |

## Out of Scope

- Ledger and dashboard pages

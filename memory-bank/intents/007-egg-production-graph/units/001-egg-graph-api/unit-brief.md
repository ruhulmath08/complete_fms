---
unit: 001-egg-graph-api
intent: 007-egg-production-graph
phase: inception
status: complete
created: '2026-12-02T12:09:00Z'
updated: '2026-12-02T12:09:00Z'
unit_type: backend
default_bolt_type: ddd-construction-bolt
---

# Unit Brief: 001-egg-graph-api

## Purpose

Make dashboard `hen_headcount` the current number of hens and ducks so both clients can plot Quantity without a new endpoint.

## Scope

### In Scope

- Sum `bird_count` for non-archived `layer`, `local`, and `duck` groups
- Repeat that snapshot on every bucket in the requested range
- Keep `egg_production` as the existing per-bucket egg sum
- Keep the aggregates route, series keys, owner scope, and the other series
- Regression test that broilers and archived groups are excluded

### Out of Scope

- Chart rendering
- Historical headcount
- Renaming `hen_headcount`
- A second aggregates request or a new grain

## Assigned Requirements

| FR | Requirement | Priority |
|----|-------------|----------|
| FR-1 | Quantity is layer + local + duck, snapshot, broilers excluded | Must |
| FR-6 | Same keys and owner scope; egg series unchanged | Must |

## Domain Concepts

### Key Entities

| Entity | Description | Attributes |
|--------|-------------|------------|
| Poultry group | A flock owned by one farm | type, bird_count, is_archived, owner_id |
| Egg production | An egg record | produced_at, quantity, owner_id |
| Dashboard bucket | One point in the requested grain | bucket_start, value |

### Key Operations

| Operation | Description | Inputs | Outputs |
|-----------|-------------|--------|---------|
| Laying-bird quantity | Sum current laying birds | owner id, bucket starts | decimal per bucket |
| Egg sum | Existing bucket sum | owner id, range, grain | decimal per bucket |

## Story Summary

| Metric | Count |
|--------|-------|
| Total Stories | 2 |
| Must Have | 2 |
| Should Have | 0 |
| Could Have | 0 |

### Stories

| Story ID | Title | Priority | Status |
|----------|-------|----------|--------|
| 001-laying-bird-quantity | Laying-bird quantity | Must | Draft |
| 002-egg-series-and-owner-scope | Egg series and owner scope | Must | Draft |

## Dependencies

### Depends On

| Unit | Reason |
|------|--------|
| None | Extends the existing dashboard aggregate |

### Depended By

| Unit | Reason |
|------|--------|
| 002-egg-graph-web | Reads `hen_headcount` as Quantity |
| 003-egg-graph-mobile | Reads `hen_headcount` as Quantity |

### External Dependencies

| System | Purpose | Risk |
|--------|---------|------|
| PostgreSQL | Poultry groups and egg rows | Low |

## Technical Context

### Suggested Technology

FastAPI dashboard module already in `backend/app/modules/dashboard`. Change `_hen_headcount` in the aggregate service. Follow `memory-bank/standards`.

### Integration Points

| Integration | Type | Protocol |
|-------------|------|----------|
| Web and mobile Dashboard | Existing aggregates query | HTTPS JSON |

### Data Storage

| Data | Type | Volume | Retention |
|------|------|--------|-----------|
| Poultry groups, egg rows | SQL | Unchanged | Unchanged |

## Constraints

- Types that count: `layer`, `local`, `duck`
- Archived groups do not count
- Do not add a second headcount field
- Do not change egg bucketing

## Success Criteria

### Functional

- [ ] 40 layer + 10 local + 25 duck + 30 broiler, all active, yields 75 on every bucket
- [ ] Archived laying groups and all broilers are excluded
- [ ] `egg_production` still sums egg quantity by local date and bucket

### Non-Functional

- [ ] Response shape and owner filter are unchanged
- [ ] No new request is required to draw the graph

### Quality

- [ ] Integration test covers the broiler exclusion and owner isolation
- [ ] Existing dashboard aggregate tests are updated for the new sum

## Bolt Suggestions

| Bolt | Type | Stories | Objective |
|------|------|---------|-----------|
| 041-egg-graph-api | ddd-construction-bolt | 001, 002 | Laying-bird quantity on the existing aggregate |

## Notes

The series key stays `hen_headcount` even though the chart label becomes Quantity. Clients must not treat the key name as the chart title.

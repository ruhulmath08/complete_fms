---
unit: 001-egg-average-api
intent: 008-egg-production-daily-average
phase: inception
status: complete
created: '2026-12-03T06:33:00Z'
updated: '2026-12-03T06:33:00Z'
unit_type: backend
default_bolt_type: ddd-construction-bolt
---

# Unit Brief: 001-egg-average-api

## Purpose

Return the dashboard egg graph as integer `{ date, hen_count, egg_count }` points so both clients can plot eggs per day without calculating the average.

## Scope

### In Scope

- `series.egg_production` as `{ date, hen_count, egg_count }`
- `hen_count` as the intent `007` laying-bird snapshot, repeated on every bucket
- Day-grain `egg_count` as that farm-local day's eggs
- Month-grain `egg_count` as the half-up average of eggs per day for days inside the selected range through today
- Empty buckets present with `egg_count` 0, and `hen_count` 0 when there are no laying birds
- Owner scope unchanged
- Milk, cow production, expenses, and income keep their formulas and `{ bucket_start, value }` shape
- Remove `series.hen_headcount`

### Out of Scope

- Choosing Week, Month, and Year windows
- Drawing the chart or the Y-axis
- Changing X-axis label wording
- A new endpoint or a second request

## Assigned Requirements

| FR | Requirement | Priority |
|----|-------------|----------|
| FR-1 | Egg graph points `{ date, hen_count, egg_count }` | Must |
| FR-2 | `hen_count` is the laying-bird snapshot | Must |
| FR-3 | `egg_count` is eggs per day, with the month-bucket average | Must |
| FR-6 | Other series keep their formulas and point shape | Must |

## Domain Concepts

### Key Entities

| Entity | Description | Attributes |
|--------|-------------|------------|
| Poultry group | A flock owned by one farm | type, bird_count, is_archived, owner_id |
| Egg production | An egg record | produced_at, quantity, owner_id |
| Egg graph point | One bucket of the egg graph | date, hen_count, egg_count |

### Key Operations

| Operation | Description | Inputs | Outputs |
|-----------|-------------|--------|---------|
| Laying-bird quantity | Current layer + local + duck birds | owner id | integer repeated on each point |
| Day egg count | Eggs on one farm-local day | owner id, day | integer |
| Month daily average | Eggs in the clipped month ÷ days in that clip, half up | owner id, bucket, from, to, today | integer |

## Story Summary

| Metric | Count |
|--------|-------|
| Total Stories | 3 |
| Must Have | 3 |
| Should Have | 0 |
| Could Have | 0 |

### Stories

| Story ID | Title | Priority | Status |
|----------|-------|----------|--------|
| 001-egg-production-points | Egg production points | Must | Draft |
| 002-laying-bird-hen-count | Laying-bird hen count | Must | Draft |
| 003-eggs-per-day | Eggs per day | Must | Draft |

## Dependencies

### Depends On

| Unit | Reason |
|------|--------|
| None | The aggregate already exists |

### Depended By

| Unit | Reason |
|------|--------|
| 002-egg-average-web | Plots `hen_count` and `egg_count` |
| 003-egg-average-mobile | Plots the same fields |

### External Dependencies

| System | Purpose | Risk |
|--------|---------|------|
| PostgreSQL | Existing groups and egg rows | Low |

## Technical Context

### Suggested Technology

FastAPI dashboard aggregate service and the existing PostgreSQL models. No new table.

### Integration Points

| Integration | Type | Protocol |
|-------------|------|----------|
| Web and mobile | API | HTTPS JSON, existing aggregates route |

### Data Storage

| Data | Type | Volume | Retention |
|------|------|--------|-----------|
| Poultry groups and egg rows | SQL | Existing | Unchanged |

## Constraints

- `hen_count` counts non-archived `layer`, `local`, and `duck` only
- Half-up rounding: a remainder of 0.5 rounds up
- The divisor is the farm-local days of the bucket that fall in `[from, to]` through today, including days with no eggs
- Do not change milk, cow production, expenses, or income formulas

## Success Criteria

### Functional

- [ ] `egg_production` points are `{ date, hen_count, egg_count }` integers
- [ ] 300 eggs over 30 days return `egg_count` 10
- [ ] A partial December 2026 bucket of three days with 10 eggs returns `egg_count` 3
- [ ] The other four series still use `{ bucket_start, value }`

### Non-Functional

- [ ] The response stays on the existing aggregates request
- [ ] Another owner's birds and eggs are absent

### Quality

- [ ] All acceptance criteria met
- [ ] Integration tests cover the worked examples

## Bolt Suggestions

| Bolt | Type | Stories | Objective |
|------|------|---------|-----------|
| 045-egg-average-api | ddd-construction-bolt | 001, 002, 003 | Point list, hen count, and eggs per day |

## Notes

Intent `007` stored quantity on `series.hen_headcount` and egg totals on `series.egg_production` as `{ bucket_start, value }`. This unit replaces that egg-graph contract.

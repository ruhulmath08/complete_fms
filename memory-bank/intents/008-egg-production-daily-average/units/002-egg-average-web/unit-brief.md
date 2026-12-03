---
unit: 002-egg-average-web
intent: 008-egg-production-daily-average
phase: inception
status: complete
created: '2026-12-03T06:33:00Z'
updated: '2026-12-03T06:33:00Z'
unit_type: web
default_bolt_type: simple-construction-bolt
---

# Unit Brief: 002-egg-average-web

## Purpose

Make the web Dashboard request rolling windows that end today, and plot the API egg points on an integer Y-axis.

## Scope

### In Scope

- Week, Month, and Year windows from FR-4, including the short-month and leap-day clamps
- Day stays today through today
- Named grains: week and month are `day`, year is `month`
- Plot `hen_count` as Quantity and `egg_count` as Eggs
- Integer Y-axis minimum, maximum, and tick labels with the intent `007` padding
- Intent `007` X-axis labels stay
- Custom ranges keep the existing length-based grain
- One aggregates request for the selected window

### Out of Scope

- Calculating the month-bucket average
- Changing milk, cow production, expenses, or income chart series
- Adding a chart package
- Mobile windows

## Assigned Requirements

| FR | Requirement | Priority |
|----|-------------|----------|
| FR-4 | Windows that end today | Must |
| FR-5 | Plot API values on an integer axis | Must |
| FR-6 | Shared window and unchanged custom grain | Must |

## Domain Concepts

### Key Entities

| Entity | Description | Attributes |
|--------|-------------|------------|
| Period range | The window the Dashboard requests | from, to, grain |
| Egg point | One API egg-graph element | date, hen_count, egg_count |

### Key Operations

| Operation | Description | Inputs | Outputs |
|-----------|-------------|--------|---------|
| Period window | Past 7 days, past month, or past 12 months ending today | period, today | from, to, grain |
| Plot egg graph | Draw Quantity and Eggs from the API list | egg_production points | chart |
| Integer axis | Pad plotted values by 10 and label ticks as integers | plotted integers | min, max, ticks |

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
| 001-web-rolling-windows | Web rolling windows | Must | Draft |
| 002-web-plot-api-points | Web plot API points | Must | Draft |
| 003-web-integer-y-axis | Web integer Y-axis | Must | Draft |

## Dependencies

### Depends On

| Unit | Reason |
|------|--------|
| 001-egg-average-api | Supplies `date`, `hen_count`, and `egg_count` |

### Depended By

| Unit | Reason |
|------|--------|
| None | Mobile has its own window and chart |

### External Dependencies

| System | Purpose | Risk |
|--------|---------|------|
| Dashboard aggregates API | Egg points and the other series | Low |

## Technical Context

### Suggested Technology

Existing React Dashboard, `periodRange` in the web date helper, and the existing egg chart. No new chart package.

### Integration Points

| Integration | Type | Protocol |
|-------------|------|----------|
| 001-egg-average-api | API | HTTPS JSON |

### Data Storage

| Data | Type | Volume | Retention |
|------|------|--------|-----------|
| None | Client request state | One range | Session |

## Constraints

- The client plots `egg_count` as returned
- A rolling month longer than 31 days still uses day grain
- X-axis labels stay on the intent `007` rules

## Success Criteria

### Functional

- [ ] On 2026-12-03, Week, Month, and Year request the FR-4 windows
- [ ] The egg graph reads `hen_count` and `egg_count`
- [ ] Plotted values of 100 draw an axis from 90 to 110 with integer ticks

### Non-Functional

- [ ] The egg graph uses the single aggregates response
- [ ] Web and mobile request the same window for the same today

### Quality

- [ ] All acceptance criteria met
- [ ] Existing chart tests cover the new windows and the integer axis

## Bolt Suggestions

| Bolt | Type | Stories | Objective |
|------|------|---------|-----------|
| 046-egg-average-web | simple-construction-bolt | 001, 002, 003 | Windows, plotted points, integer axis |

## Notes

The period control is shared. Milk, cow production, expenses, and income are fetched for the new window and keep their current charts.

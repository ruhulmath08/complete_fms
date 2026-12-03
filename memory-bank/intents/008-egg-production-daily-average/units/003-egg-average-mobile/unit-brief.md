---
unit: 003-egg-average-mobile
intent: 008-egg-production-daily-average
phase: inception
status: complete
created: '2026-12-03T06:33:00Z'
updated: '2026-12-03T06:33:00Z'
unit_type: mobile
default_bolt_type: simple-construction-bolt
---

# Unit Brief: 003-egg-average-mobile

## Purpose

Make the mobile Dashboard request the same rolling windows as web, and plot the API egg points on the existing Syncfusion egg graph with an integer Y-axis.

## Scope

### In Scope

- The same Week, Month, Year, and Day windows as web
- Plot `hen_count` as Quantity and `egg_count` as Eggs
- Integer Y-axis minimum, maximum, and tick labels with the intent `007` padding
- Intent `007` X-axis labels stay, including Bengali locale for calendar dates
- One aggregates request for the selected window
- Existing Syncfusion egg graph only

### Out of Scope

- Calculating the month-bucket average
- Changing milk, cow production, expenses, or income charts
- A new chart package or Syncfusion on any other chart
- New English or Bengali strings beyond the labels already shipped in intent `007`

## Assigned Requirements

| FR | Requirement | Priority |
|----|-------------|----------|
| FR-4 | Windows that end today | Must |
| FR-5 | Plot API values on an integer axis | Must |
| FR-6 | Shared window | Must |

## Domain Concepts

### Key Entities

| Entity | Description | Attributes |
|--------|-------------|------------|
| Period range | The window the Dashboard requests | from, to, grain |
| Egg point | One API egg-graph element | date, hen_count, egg_count |

### Key Operations

| Operation | Description | Inputs | Outputs |
|-----------|-------------|--------|---------|
| Period window | Same dates and grain as web | period, today | from, to, grain |
| Plot egg graph | Draw Quantity and Eggs in Syncfusion | egg_production points | chart |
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
| 001-mobile-rolling-windows | Mobile rolling windows | Must | Draft |
| 002-mobile-plot-api-points | Mobile plot API points | Must | Draft |
| 003-mobile-integer-y-axis | Mobile integer Y-axis | Must | Draft |

## Dependencies

### Depends On

| Unit | Reason |
|------|--------|
| 001-egg-average-api | Supplies `date`, `hen_count`, and `egg_count` |

### Depended By

| Unit | Reason |
|------|--------|
| None | Web does not wait on mobile |

### External Dependencies

| System | Purpose | Risk |
|--------|---------|------|
| Dashboard aggregates API | Egg points and the other series | Low |
| Syncfusion Flutter Charts | Existing egg graph widget | Low |

## Technical Context

### Suggested Technology

Existing Flutter Dashboard, `periodRange` in the mobile date helper, and the Syncfusion egg chart from intent `007`.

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
- Named-period grains match web
- Other mobile charts keep their current painter

## Success Criteria

### Functional

- [ ] On 2026-12-03, Week, Month, and Year request the same windows as web
- [ ] The egg graph reads `hen_count` and `egg_count`
- [ ] Plotted values of 100 draw an axis from 90 to 110 with integer ticks

### Non-Functional

- [ ] The egg graph uses the single aggregates response
- [ ] English and Bengali date labels from intent `007` still apply

### Quality

- [ ] All acceptance criteria met
- [ ] Widget or unit tests cover the windows and the integer axis

## Bolt Suggestions

| Bolt | Type | Stories | Objective |
|------|------|---------|-----------|
| 047-egg-average-mobile | simple-construction-bolt | 001, 002, 003 | Windows, plotted points, integer axis |

## Notes

Mobile already has Day, Week, Month, and Year. Day stays a single day. Quantity and Eggs copy from intent `007` stays.

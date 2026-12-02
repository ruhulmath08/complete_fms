---
id: 003-mobile-axes
unit: 003-egg-graph-mobile
intent: 007-egg-production-graph
status: complete
priority: must
created: '2026-12-02T12:09:00Z'
assigned_bolt: 044-egg-graph-mobile
implemented: true
---

# Story: 003-mobile-axes

## User Story

**As a** farm owner
**I want** the mobile egg graph axes to match the web graph
**So that** the same range reads the same way on the phone

## Acceptance Criteria

- [ ] **Given** every plotted Quantity and Eggs value is 100, **When** the axis is drawn, **Then** it runs from 90 to 110 and shows ticks at 90, 100, and 110
- [ ] **Given** plotted values include 20 and 100, **When** the axis is drawn, **Then** it runs from 10 to 110
- [ ] **Given** the smallest plotted value is 0, **When** the axis is drawn, **Then** the minimum is 0 rather than -10
- [ ] **Given** the day or week period in English, **When** the graph renders, **Then** each shown bucket is a calendar date in the form `2 Dec`
- [ ] **Given** the month period, **When** the graph renders, **Then** labels are the day of the month and only every other day is labeled
- [ ] **Given** the year period in English, **When** the graph renders, **Then** month buckets use `Jan`, `Feb`, `March`, `Apr`, `May`, `Jun`, `Jul`, `Aug`, `Sep`, `Oct`, `Nov`, `Dec`, and only for months in the response
- [ ] **Given** a custom month grain, **When** the graph renders, **Then** it uses those month names; **Given** a custom day grain, **When** the graph renders, **Then** it uses calendar dates
- [ ] **Given** Bengali is the active locale, **When** day or month labels render, **Then** they use the Bengali locale rather than the English examples

## Technical Notes

Use one numeric axis. Do not add the sample's opposed axis. A custom week grain labels the bucket start as a calendar date in the active locale. Future dates stay blocked by the existing period control.

## Dependencies

### Requires

- 001-mobile-syncfusion-egg-graph
- 004-mobile-chart-copy

### Enables

- None

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Year ending in February | Labels are January and February in the active locale's approved names; English is `Jan` and `Feb` |
| Month range that does not start on day 1 | Interval 2 applies to the buckets that exist |

## Out of Scope

- API quantity rule
- Web labels

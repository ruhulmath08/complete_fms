---
id: 003-web-x-axis-labels
unit: 002-egg-graph-web
intent: 007-egg-production-graph
status: complete
priority: must
created: '2026-12-02T12:09:00Z'
assigned_bolt: 042-egg-graph-web
implemented: true
---

# Story: 003-web-x-axis-labels

## User Story

**As a** farm owner
**I want** the web egg graph dates to match the period I picked
**So that** a year reads as months and a month reads as days

## Acceptance Criteria

- [ ] **Given** the day or week period, **When** the egg graph renders, **Then** each shown bucket is a calendar date in the form `2 Dec`
- [ ] **Given** the month period, **When** the egg graph renders, **Then** labels are the day of the month and only every other day is labeled, such as 1, 3, 5
- [ ] **Given** the year period, **When** the egg graph renders, **Then** each month bucket is labeled, in order, from this set and only when that month is in the response: `Jan`, `Feb`, `March`, `Apr`, `May`, `Jun`, `Jul`, `Aug`, `Sep`, `Oct`, `Nov`, `Dec`
- [ ] **Given** a custom range whose grain is month, **When** the graph renders, **Then** it uses those month names
- [ ] **Given** a custom range whose grain is day, **When** the graph renders, **Then** it uses calendar dates
- [ ] **Given** a date after today in the farm timezone, **When** a period is selected, **Then** that date is still excluded

## Technical Notes

Format labels on the client from `bucket_start`. The year period already requests month grain. A custom week grain labels the bucket start as a calendar date.

## Dependencies

### Requires

- 001-web-egg-graph-series

### Enables

- None

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Year-to-date ending in February | Labels are `Jan` and `Feb` only |
| Month range that does not start on day 1 | The interval of 2 still applies to the buckets that exist, and each label is that bucket's day of month |
| Single-day period | That one date is labeled |

## Out of Scope

- Bengali labels
- Changing grain selection

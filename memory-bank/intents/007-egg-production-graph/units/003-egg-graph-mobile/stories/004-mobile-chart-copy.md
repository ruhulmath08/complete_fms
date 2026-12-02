---
id: 004-mobile-chart-copy
unit: 003-egg-graph-mobile
intent: 007-egg-production-graph
status: complete
priority: must
created: '2026-12-02T12:09:00Z'
assigned_bolt: 044-egg-graph-mobile
implemented: true
---

# Story: 004-mobile-chart-copy

## User Story

**As a** farm owner
**I want** the egg graph labels in my language
**So that** English and Bengali both name quantity and eggs

## Acceptance Criteria

- [ ] **Given** English, **When** the egg graph legend renders, **Then** it shows Quantity and Eggs
- [ ] **Given** Bengali, **When** the egg graph legend renders, **Then** it shows the Bengali labels for quantity and eggs
- [ ] **Given** the ARB files, **When** this story is done, **Then** every new or changed chart string has both an English value and a Bengali value
- [ ] **Given** the old Hen headcount chart strings, **When** the chart is removed, **Then** unused chart title strings are removed only if nothing else references them

## Technical Notes

Follow the existing `app_en.arb` and `app_bn.arb` flow. Suggested Bengali: Quantity → পরিমাণ, Eggs → ডিম. Construction may adjust the wording to match nearby poultry copy. Do not hard-code the legend in the widget.

## Dependencies

### Requires

- 002-mobile-egg-graph-series

### Enables

- 003-mobile-axes

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| A string used by the poultry detail "Egg production" heading | That heading stays. This story changes chart chrome only |

## Out of Scope

- Web copy
- Axis arithmetic

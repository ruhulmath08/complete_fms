---
unit: 001-egg-graph-api
bolt: 041-egg-graph-api
stage: implement
status: complete
updated: "2026-12-02T12:26:00Z"
---

# Implementation Walkthrough - 041-egg-graph-api

## Summary

`GET /api/v1/dashboard/aggregates` still returns `series.hen_headcount`. The value is now the current count of non-archived duck, layer, and local birds, copied onto every bucket. Broilers are excluded. Egg totals and the other series are unchanged.

## Changes

- `DashboardAggregateService._laying_bird_quantity` replaces `_hen_headcount`
- The sum filters `poultry_type` to `EGG_ELIGIBLE_TYPES` (`duck`, `layer`, `local`) and `is_archived` is false
- `func.coalesce(..., 0)` still turns a missing sum into 0
- The JSON key in the response remains `hen_headcount`
- No route, schema, or migration change

## Out of this stage

- Integration tests for the 75 example, archive exclusion, broiler-only, snapshot repeat, and owner scope are stage 5
- Web and mobile charts are later bolts

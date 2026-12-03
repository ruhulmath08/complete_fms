---
unit: 001-egg-average-api
bolt: 045-egg-average-api
stage: test
status: complete
updated: "2026-12-03T06:45:00Z"
---

# Test Report - 045-egg-average-api

## Test Summary

| Category    | Passed | Failed | Skipped | Coverage     |
| ----------- | ------ | ------ | ------- | ------------ |
| Unit        | 35     | 0      | 0       | not measured |
| Integration | 22     | 0      | 0       | not measured |
| Security    | 13     | 0      | 0       | —            |
| Performance | 0      | 0      | 1       | —            |
| **Total**   | 70     | 0      | 1       | not measured |

`./.venv/bin/pytest` in `backend/` passed 70 tests in 4.14s. `pytest-cov` is not installed, so no coverage percentage was produced. The performance row is skipped because this bolt adds no request and no latency target beyond the existing aggregates call.

## Acceptance Criteria Validation

| Story                       | Criteria                                                                                          | Status |
| --------------------------- | ------------------------------------------------------------------------------------------------- | ------ |
| 001-egg-production-points   | Each egg point has `date`, `hen_count`, and `egg_count`                                           | ✅     |
| 001-egg-production-points   | `series.hen_headcount` is absent                                                                  | ✅     |
| 001-egg-production-points   | Milk, cow production, expenses, and income still use `bucket_start` and `value`                   | ✅     |
| 001-egg-production-points   | Another owner's birds and eggs are absent                                                         | ✅     |
| 002-laying-bird-hen-count   | 40 layer + 10 local + 25 duck, with 30 broilers and an archived layer group, is 75 on every point | ✅     |
| 002-laying-bird-hen-count   | A day with no eggs keeps `hen_count` at 75 and sets `egg_count` to 0                              | ✅     |
| 002-laying-bird-hen-count   | An owner with only broilers has `hen_count` 0                                                     | ✅     |
| 003-eggs-per-day            | A day with 12 eggs has `egg_count` 12                                                             | ✅     |
| 003-eggs-per-day            | 300/30 is 10, 1/2 is 1, 2/3 is 1, and 10/3 is 3                                                   | ✅     |
| 003-eggs-per-day            | December 2026 in the sample year range is 3 days, December 2025 is 29, January 2026 is 31         | ✅     |
| 003-eggs-per-day            | A month request through today returns the half-up daily average, not the raw egg total            | ✅     |
| Existing dashboard behavior | A future `to` is still 422 `FUTURE_DATE_NOT_ALLOWED`                                              | ✅     |
| Existing dashboard behavior | An aggregates request without a token is still 401 `UNAUTHORIZED`                                 | ✅     |

## Unit Tests

`tests/unit/test_dashboard_egg_average.py` covers half-up rounding and the clipped month days for 2025-12-03 through 2026-12-03. A one-day bucket returns that day's eggs. A divisor of zero returns 0.

## Integration Tests

`tests/integration/test_dashboard_api.py` checks the response shape, the laying-bird snapshot, yesterday's zero, owner isolation, and a month bucket whose `egg_count` is the daily average of 12 eggs. Income and expense values on the other series still match the ledger entries. The full backend suite passed 70 tests.

## Security Tests

`tests/security/test_income_expenses_authz.py` still requires a token for `GET /api/v1/dashboard/aggregates` and returns 401 `UNAUTHORIZED`. The second-owner dashboard case shows `hen_count` 0 and `egg_count` 0, with no first-owner eggs.

## Performance Tests

| Metric             | Target       | Actual           | Status |
| ------------------ | ------------ | ---------------- | ------ |
| Extra network call | none         | one existing GET | ✅     |
| Load test          | not required | skipped          | —      |

## Coverage Report

Not measured. The project test run does not include `pytest-cov`.

## Issues Found

| Issue | Severity | Status |
| ----- | -------- | ------ |
| None  | —        | —      |

## Ready for Operations

- [x] All acceptance criteria met
- [ ] Code coverage > 80% (tooling not installed; not measured)
- [x] No critical or high severity issues open
- [x] Performance target for this bolt met
- [x] Security tests passing

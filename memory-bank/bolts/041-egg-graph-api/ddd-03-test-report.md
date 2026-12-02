---
unit: 001-egg-graph-api
bolt: 041-egg-graph-api
stage: test
status: complete
updated: "2026-12-02T12:27:00Z"
---

# Test Report - 041-egg-graph-api

## Test Summary

| Category | Passed | Failed | Skipped | Coverage |
|----------|--------|--------|---------|----------|
| Unit | 0 | 0 | 0 | not measured |
| Integration | 65 | 0 | 0 | not measured |
| Security | 1 | 0 | 0 | — |
| Performance | 0 | 0 | 1 | — |
| **Total** | 65 | 0 | 1 | not measured |

`python3 -m pytest` in `backend/` passed 65 tests in 4.07s. `pytest-cov` is not installed, so no coverage percentage was produced. The security row is the second-owner case inside the new dashboard test. A load test was skipped because this bolt adds no request and no latency target beyond the existing aggregates call.

## Acceptance Criteria Validation

| Story | Criteria | Status |
|-------|----------|--------|
| 001-laying-bird-quantity | 40 layer + 10 local + 25 duck + 30 broiler = 75 on every bucket | ✅ |
| 001-laying-bird-quantity | Archived layer birds are excluded | ✅ |
| 001-laying-bird-quantity | The same 75 is repeated on yesterday and today | ✅ |
| 002-egg-series-and-owner-scope | Today's eggs are 12.00 and yesterday's eggs are 0.00 | ✅ |
| 002-egg-series-and-owner-scope | All six series keys are present | ✅ |
| 002-egg-series-and-owner-scope | Another owner with only broilers sees 0 headcount and 0 eggs | ✅ |
| Existing dashboard behavior | Future `to` is still 422 `FUTURE_DATE_NOT_ALLOWED` | ✅ |

## Unit Tests

The laying-bird rule is a SQL filter, not a pure function. It is covered by the integration test rather than a separate unit test.

## Integration Tests

`tests/integration/test_dashboard_api.py::test_dashboard_hen_headcount_is_laying_bird_snapshot` creates the worked example, archives a 15-bird layer group, records 12 eggs today, and reads two day buckets. The existing dashboard and ledger tests still pass.

## Security Tests

The second owner is a different farm. Their aggregates response does not include the first owner's birds or eggs, and their own broilers contribute 0.

## Performance Tests

| Metric | Target | Actual | Status |
|--------|--------|--------|--------|
| Extra network call | none | one existing GET | ✅ |
| Load test | not required | skipped | — |

## Coverage Report

Not measured. The project test run does not include `pytest-cov`.

## Issues Found

| Issue | Severity | Status |
|-------|----------|--------|
| None | — | — |

## Ready for Operations

- [x] All acceptance criteria met
- [ ] Code coverage > 80% (tooling not installed; not measured)
- [x] No critical or high severity issues open
- [x] Performance target for this bolt met
- [x] Security case for owner isolation passing

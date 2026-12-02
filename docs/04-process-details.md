# Process Details

This note records Inception for intent `007-egg-production-graph`, then Construction through the API, web, and mobile bolts. Each approved construction stage is committed and pushed before the next stage starts.

## 1. Intent creation

Open a fresh chat and run:

```text
/specsmd-inception-agent intent-create
```

Paste the goal in the same message. Ask for the next intent after the latest sealed intent. For this work the latest sealed intent was `006-refactor-app-architecture`, so the agent created `007-egg-production-graph`. Do not pass the folder name as a command argument. The agent assigns `{NNN}-{kebab-case-name}`.

That step creates a draft only:

```text
memory-bank/
    intents/
        007-egg-production-graph/
            inception-log.md    # Progress, decisions, and the construction checklist
            requirements.md     # Goal and scope, status draft
```

`inception-log.md` has these sections:

1. Overview
2. Artifacts Created
3. Summary
4. Units Breakdown
5. Decision Log
6. Scope Changes
7. Ready for Construction
8. Next Steps
9. Dependencies

`requirements.md` has these sections:

1. Intent Overview
2. Business Goals
3. Beneficiaries
4. Key Outcomes
5. Success Measurement
6. Concerns
7. Scope, including Out of Scope
8. Functional Requirements
9. Non-Functional Requirements
10. Constraints
11. Assumptions
12. Open Questions
13. Reference

The agent then stops and asks for a number. `1` continues to requirements.

## 2. Requirements

Reply `1`. This is Checkpoint 1. The agent asks the questions that change the requirements, then waits. For this intent the answers were:

1. Quantity counts layer, local, and duck birds. Broilers are excluded.
2. The egg graph shows Quantity and Eggs together. The separate Hen headcount graph is removed.
3. Day and week labels are calendar dates (`2 Dec`). Month labels are every other day number. Year labels are `Jan`, `Feb`, `March`, `Apr`, and the same style through `Dec`.
4. The Y-axis is the plotted value minus 10 through the plotted value plus 10. A value of 100 draws 90 to 110.
5. Mobile may use Syncfusion for this graph. Web matches the look with no new chart package.

The agent writes those answers into `requirements.md` and shows every functional and non-functional requirement. This is Checkpoint 2. Reply `1` to approve them. The requirements status becomes approved. No code is written in this step.

## 3. Generate the remaining artifacts

After the requirements approval, the agent continues on its own through system context, units, stories, and the bolt plan. It does not stop between those skills.

```text
memory-bank/
    intents/
        007-egg-production-graph/
            inception-log.md
            requirements.md
            system-context.md
            units.md
            units/
                001-egg-graph-api/
                    unit-brief.md
                    stories/
                        001-laying-bird-quantity.md
                        002-egg-series-and-owner-scope.md
                002-egg-graph-web/
                    unit-brief.md
                    stories/
                        001-web-egg-graph-series.md
                        002-web-y-axis-range.md
                        003-web-x-axis-labels.md
                003-egg-graph-mobile/
                    unit-brief.md
                    stories/
                        001-mobile-syncfusion-egg-graph.md
                        002-mobile-egg-graph-series.md
                        003-mobile-axes.md
                        004-mobile-chart-copy.md
    bolts/
        041-egg-graph-api/bolt.md
        042-egg-graph-web/bolt.md
        043-egg-graph-mobile/bolt.md
        044-egg-graph-mobile/bolt.md
    story-index.md          # Each new story is marked GENERATED
```

Units follow the existing order: API, then web, then mobile. Bolt numbers continue after `040`.

```text
041-egg-graph-api
      ├──► 042-egg-graph-web
      └──► 043-egg-graph-mobile ──► 044-egg-graph-mobile
```

`041` is a DDD bolt because it changes the dashboard aggregate. `042`, `043`, and `044` are simple construction bolts because they are client charts. Web and the first mobile bolt both wait on the API bolt, then they can run in parallel. `044` waits on `043`.

## 4. Artifact review

The agent stops at Checkpoint 3 and lists the context, units, stories, and bolts. Reply `1` to approve them.

Approval marks the inception log complete, checks the Ready for Construction list, and sets `requirements.md` to `inception-complete`.

Construction starts with:

```text
/specsmd-construction-agent --unit="001-egg-graph-api" --bolt-id="041-egg-graph-api"
```

The bolt type is `ddd-construction-bolt`. Its stages are domain model, technical design, ADR analysis, implement, and test. The agent stops after each stage. Reply `1` to approve. After each approval, update this note, commit, and push before the next stage.

## 5. Domain model

Stage 1 writes only `memory-bank/bolts/041-egg-graph-api/ddd-01-domain-model.md`. It does not read or change application code.

The model says `hen_headcount` keeps its key and means the current laying-bird quantity: non-archived duck, layer, and local birds. Broilers and archived groups are excluded. That total is copied onto every bucket. `egg_production` and the other series stay unchanged. The worked example is 40 layer + 10 local + 25 duck + 30 broiler = 75.

The bolt file moves to `in-progress`, and `units/001-egg-graph-api/construction-log.md` records the start. Reply `1` to approve the model.

## 6. Technical design

Stage 2 writes only `memory-bank/bolts/041-egg-graph-api/ddd-02-technical-design.md`. It does not change application code.

The design keeps `GET /api/v1/dashboard/aggregates`. There is no new field, no migration, and no second request. The laying-bird filter is applied inside the existing aggregate service. Owner scope and the future-date rejection stay as they are. No ADR is required for that filter.

Reply `1` to approve the design. That approval is the commit that records stages 1 and 2.

## 7. ADR analysis

Stage 3 compared the design with the project standards. The change is a filter on the existing dashboard aggregate: same route, same series key, no new library, and no change to owner scope. No ADR file was created, and the decision index was left unchanged.

Reply `1` to accept the skip. That approval is committed before implementation starts.

## 8. Implement

Stage 4 changes `DashboardAggregateService` in `backend/app/modules/dashboard/application/services.py`. `series.hen_headcount` is the current count of non-archived duck, layer, and local birds, copied onto every bucket. Broilers and archived groups are excluded. The route, the series key, and the egg sum stay the same.

The walkthrough is `memory-bank/bolts/041-egg-graph-api/implementation-walkthrough.md`. Reply `1` to approve the code. That approval is committed before the tests run.

## 9. Test

Stage 5 adds `tests/integration/test_dashboard_api.py::test_dashboard_hen_headcount_is_laying_bird_snapshot`. It checks the 75 example, the archived layer group, the repeated snapshot, today's eggs at 12.00, yesterday's eggs at 0.00, the six series keys, and a second owner who sees only their own zeros.

`python3 -m pytest` in `backend/` passed 65 tests. Coverage was not measured because `pytest-cov` is not installed. The report is `memory-bank/bolts/041-egg-graph-api/ddd-03-test-report.md`.

The completion script marked bolt `041-egg-graph-api` and unit `001-egg-graph-api` complete. The web and mobile bolts were still planned at that point.

## 10. Web egg graph

Bolt `042-egg-graph-web` is a simple construction bolt: plan, implement, test.

The Dashboard keeps one request. Egg production is now one graph: a green Quantity area from `hen_headcount` and a red Eggs line from `egg_production`, with markers, a legend, and dashed vertical grid lines. The Hen headcount chart is gone. Milk, cow production, expenses, income, and the ledger stay on the shared line chart. No chart package was added.

The shared Y-axis is the smallest plotted value minus 10, floored at 0, through the largest plus 10. A flat 100 is 90 to 110. Day and week labels are calendar dates such as `2 Dec`. The month period labels every other day of the month. The year period, and a custom range on month grain, uses `Jan`, `Feb`, `March`, `Apr`, and the rest of that set.

`npm test -- --run src/features/dashboard` passed 7 tests. The completion script marks bolt `042-egg-graph-web` and unit `002-egg-graph-web` complete.

## 11. Mobile egg graph

Bolts `043-egg-graph-mobile` and `044-egg-graph-mobile` are simple construction bolts. Copy and axes landed with the chart.

`syncfusion_flutter_charts` 35.2.15 draws only this graph. Quantity is a green area, Eggs is a red line, the legend sits under the plot, the vertical grid is dashed, and there is no horizontal major grid. The other Dashboard charts and the ledger stay on `SeriesChart`. The page still loads aggregates through the dashboard Bloc.

English labels match the web rules, including `March`. Bengali day and month labels use the Bengali locale. The legend is Quantity / Eggs and পরিমাণ / ডিম. The Hen headcount strings are removed.

`flutter test test/presentation/dashboard test/l10n/ops_calc_l10n_test.dart` passed. The test app now uses the same Material and Cupertino localization delegates as the running app, so Bangla screens can resolve those widgets. The completion script marks bolts `043-egg-graph-mobile` and `044-egg-graph-mobile`, unit `003-egg-graph-mobile`, and intent `007-egg-production-graph` complete.

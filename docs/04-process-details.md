# Process Details

This note records the Inception path used for intent `007-egg-production-graph`. Construction has not started. Each step below is what the Inception agent actually did, in order.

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

Approval marks the inception log complete, checks the Ready for Construction list, and sets `requirements.md` to `inception-complete`. Construction still does not start in this chat.

The next chat is:

```text
/specsmd-construction-agent --unit="001-egg-graph-api" --bolt-id="041-egg-graph-api"
```

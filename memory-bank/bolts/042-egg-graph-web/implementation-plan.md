# Implementation plan: 042-egg-graph-web

Keep the shared `SeriesChart` for milk, cow production, expenses, income, and the ledger. Add a dedicated egg graph on the Dashboard.

- One Egg production figure with a green Quantity area and a red Eggs line, markers, a legend, and dashed vertical grid lines.
- Quantity reads `hen_headcount`. Eggs reads `egg_production`.
- Shared Y-axis: smallest plotted value minus 10, floored at 0, through the largest plus 10. A flat 100 is 90 to 110.
- X labels: calendar dates for day and week, every other day-of-month for the month period, and `Jan` through `Dec` with `March` spelled out for the year period and for a custom month grain.
- Remove the Hen headcount chart. Do not add a chart package.

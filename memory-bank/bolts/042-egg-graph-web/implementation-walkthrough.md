# Implementation walkthrough: 042-egg-graph-web

`web/src/features/dashboard/eggAxis.ts` holds the axis rules. `components/EggProductionChart.tsx` draws the SVG. `DashboardPage` renders that graph first and keeps the other four series on `SeriesChart`.

No web dependency was added.

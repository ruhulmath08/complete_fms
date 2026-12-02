# Test walkthrough: 042-egg-graph-web

`npm test -- --run src/features/dashboard` passed 7 tests.

- The page loads the week range and renders the egg graph plus milk, cow production, expenses, and income.
- Hen headcount is absent. The legend shows Quantity and Eggs, and the week labels include `2 Nov`.
- `eggAxis.test.ts` checks 90–110 for a flat 100, the floor at 0, and the calendar, day-of-month, and `March` labels.

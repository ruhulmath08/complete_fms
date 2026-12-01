---
stage: implement
bolt: 039-mobile-presentation
created: "2026-12-01T11:01:00Z"
---

## Implementation Walkthrough: 003-mobile-presentation

### Summary

Crop-name, crop-cycle, and inventory pages now follow the sign-in presentation shape. Each page lives in its own flow folder, provides a Bloc from GetIt, and lets that Bloc call the use cases and fold Result. The screens still collect the same fields and show the same success and failure outcomes.

### Structure Overview

Nine flow folders each contain a page and a `bloc/` folder whose event and state files are parts of the bloc file. The page widget is stateless when it only provides the Bloc. It stays stateful when it still owns text controllers or edit mode. GetIt on a page resolves only that page's Bloc.

Crop name and crop cycle form fields stay in the shared crops widget folder. Inventory item form fields stay in the inventory widget folder. The fertilizer stock table moved under the inventory list flow and no longer loads rows itself. The inventory list Bloc loads that page, including the reload that pull-to-refresh and returning from create or detail already performed. The archived switch still reloads items only.

### Completed Work

- [x] `mobile/lib/presentation/crops/names/list/` - Crop name list page and Bloc, including the archived switch and refresh.
- [x] `mobile/lib/presentation/crops/names/create/` - Crop name create page and Bloc. Success still opens the new crop name.
- [x] `mobile/lib/presentation/crops/names/detail/` - Crop name detail page and Bloc for load, save, and archive. Save still leaves edit mode without a full reload.
- [x] `mobile/lib/presentation/crops/cycles/list/` - Crop cycle list page and Bloc. Crop names load first, and a name failure does not request cycles.
- [x] `mobile/lib/presentation/crops/cycles/create/` - Crop cycle create page and Bloc. Active names load first, and an empty list still shows the existing empty message.
- [x] `mobile/lib/presentation/crops/cycles/detail/` - Crop cycle detail page and Bloc for the cycle, summary, expenses, harvests, and archive. The five loads still stop on the first failure.
- [x] `mobile/lib/presentation/inventory/list/` - Inventory list page, Bloc, and the fertilizer stock table. Item and fertilizer loads stay independent.
- [x] `mobile/lib/presentation/inventory/create/` - Inventory create page and Bloc. Success still opens the new item.
- [x] `mobile/lib/presentation/inventory/detail/` - Inventory detail page and Bloc for the item, stock history, archive, and a new stock row. Item load still runs before stock history.
- [x] `mobile/lib/infrastructure/di/injection.dart` - Factory registration for the nine Blocs, added after the auth, cow, and poultry factories.
- [x] `mobile/lib/infrastructure/router/app_router.dart` - Import paths for the moved pages. Route paths and arguments are unchanged.
- [x] `mobile/test/presentation/crops/crop_cycle_detail_page_test.dart` - Import follows the moved page, and the test registers the detail Bloc from the same mocked use cases.
- [x] `mobile/test/presentation/inventory/fertilizer_stock_table_test.dart` - The table is presentational, and the test drives pagination through the inventory list Bloc.

### Key Decisions

- **Controllers stay on the page**: Create and detail screens already own text fields, dropdowns, and edit mode. Those widgets remain stateful. The Bloc owns the use-case call.
- **Detail screens keep their layout**: The existing detail markup stayed in place. The Bloc holds loaded records, errors, and one-shot signals for form hydration, leaving edit mode, and resetting an expense, harvest, or stock form after a successful write.
- **Fertilizer history moved with the use case**: The table only displays rows, the error, and pagination. The list Bloc requests the fertilizer page. Changing the archived switch does not reload that table.
- **Chained loads stop on the first failure**: Cycle list still skips cycles when names fail. Cycle detail still applies the cycle, names, summary, expenses, and harvests only after all five succeed. Inventory detail still skips stock history when the item fails.

### Deviations from Plan

None.

### Dependencies Added

None.

### Developer Notes

`flutter analyze` in `mobile/` still exits 1 with the same four pre-existing infos. This bolt added no analyzer issues. The crop-cycle detail and fertilizer table tests were run while checking the move; the full suite is the next stage. Sign-in, localization, and the app-wide cubits were not edited. The previous `crops/pages` and `inventory/pages` files are removed.

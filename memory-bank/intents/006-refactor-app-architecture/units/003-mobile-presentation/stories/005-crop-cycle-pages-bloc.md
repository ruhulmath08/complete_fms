---
id: 005-crop-cycle-pages-bloc
unit: 003-mobile-presentation
intent: 006-refactor-app-architecture
status: complete
priority: must
created: '2026-12-01T09:09:00Z'
assigned_bolt: 039-mobile-presentation
implemented: true
---

# Story: 005-crop-cycle-pages-bloc

## User Story

**As a** developer
**I want** the crop-cycle list, create, and detail pages moved onto a sign-in-shaped Bloc
**So that** those screens stop calling use cases from the widget

## Acceptance Criteria

- [ ] **Given** the pages crop-cycle list, crop-cycle create, crop-cycle detail exist, **When** the story finishes, **Then** each has a flow folder with a page file and a bloc folder of event, state, and bloc
- [ ] **Given** a page widget is created, **When** it is built, **Then** it is a StatelessWidget or a StatefulWidget
- [ ] **Given** the page file, **When** it is searched, **Then** it does not call getIt for a use case or a repository
- [ ] **Given** a user action that today calls a use case, **When** it runs, **Then** the Bloc handles that call with the same arguments and folds Result
- [ ] **Given** each new Bloc, **When** GetIt is updated, **Then** it is registered with registerFactory
- [ ] **Given** a widget under presentation/shared/widgets, **When** the pages are updated, **Then** they import it and do not copy it

## Technical Notes

Pages: crop-cycle list, crop-cycle create, crop-cycle detail. Feature widgets used by more than one of these pages stay in the feature widgets folder. Sign-in is not a page in this story.

## Dependencies

### Requires
- 004-split-crop-use-cases
- 004-crop-name-pages-bloc

### Enables
- 006-inventory-pages-bloc

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Page needs a text controller | StatefulWidget is allowed; the Bloc still owns the use-case call |
| Widget used by one page only | It may live in that flow's widgets folder |

## Out of Scope

- Sign-in
- New screens
- Copy or layout changes
- Shared widget relocation

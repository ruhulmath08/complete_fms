---
id: 001-align-auth-cow-poultry-data
unit: 002-mobile-data
intent: 006-refactor-app-architecture
status: complete
priority: must
created: '2026-12-01T09:09:00Z'
assigned_bolt: 037-mobile-data
implemented: true
---

# Story: 001-align-auth-cow-poultry-data

## User Story

**As a** developer
**I want** auth, cow, and poultry models and datasources confirmed or fixed to the auth file shape
**So that** those features match sign-in data layout without a new local store

## Acceptance Criteria

- [ ] **Given** a model file in `data/models/auth`, `data/models/cow`, or `data/models/poultry`, **When** it is checked, **Then** it has one public model type and a `fromJson` constructor
- [ ] **Given** cow and poultry datasources, **When** they are checked, **Then** each has an abstract class and a separate Impl that returns decoded JSON, bytes, or void, not entities
- [ ] **Given** cow and poultry, **When** the check finishes, **Then** neither domain has a local datasource
- [ ] **Given** auth remote and local datasources, **When** the check finishes, **Then** their sign-in methods and API paths are unchanged

## Technical Notes

Fix a file only when it diverges. Do not rename JSON keys.

## Dependencies

### Requires
- 003-split-poultry-use-cases

### Enables
- 002-cow-pages-bloc
- 003-poultry-pages-bloc

## Edge Cases

| Scenario | Expected Behavior |
|----------|-------------------|
| Model already matches | Do not rewrite it for style |

## Out of Scope

- Use-case class splits
- Page Blocs

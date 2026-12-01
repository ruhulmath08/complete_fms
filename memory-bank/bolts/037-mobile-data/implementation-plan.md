---
stage: plan
bolt: 037-mobile-data
created: "2026-12-01T09:42:51Z"
---

# Implementation Plan: 002-mobile-data

## Objective

Confirm that in-scope models and datasources already match the auth file shape, and leave repositories and mappers unchanged unless a file actually diverges or the app does not compile. This bolt does not restyle the data layer.

## Stories In Scope

- `001-align-auth-cow-poultry-data`
- `002-align-crop-inventory-data`
- `003-align-ledger-dashboard-data`
- `004-limit-repository-and-mapper-edits`

## Deliverables

- A conformance check of every model file under `mobile/lib/data/models/{auth,cow,poultry,crop,inventory,ledger,dashboard}`. A file is conforming when it has one public type and a `fromJson` constructor. A pre-plan scan found 0 nonconforming files.
- A conformance check of every datasource under `mobile/lib/data/datasources/{auth,cow,poultry,crop,inventory,ledger,dashboard}`. A file is conforming when the domain has an abstract class and a separate Impl, and methods return decoded JSON, bytes, or void rather than entities. The same scan found an abstract class plus Impl in each domain, no entity imports, and no local datasource outside auth.
- An edit only for a file that fails that check. A conforming file is not rewritten for style. JSON keys and API paths stay as they are. Auth remote and local datasources keep their current sign-in methods.
- No repository or mapper diff unless the re-check or `flutter analyze` shows a type or import break that a use case cannot absorb. Use cases from bolts 035 and 036 already return Result by forwarding auth results or wrapping a thrown failure, so the expected repository and mapper diff is empty.
- A record of the check in the implementation walkthrough, including any file that had to change and why.

## Dependencies

- Bolt `036-mobile-domain` is complete. Every in-scope use case already returns Result.
- `AuthRepository` already returns Result. Cow, poultry, crop, inventory, ledger, and dashboard repositories still return entities or void and throw `Failure`. The use cases already catch that.
- No new package. No API change.

## Technical Approach

1. Re-run the model and datasource check at the start of implement. Split a model only if it declares more than one public type. Add `fromJson` only if a model file lacks it. Move an Impl into its own file only if it shares a file with the abstract class. Change a return type only if a datasource method returns an entity.
2. Leave auth local and remote datasource behavior, method lists, and paths unchanged.
3. Do not add a local datasource to cow, poultry, crop, inventory, ledger, or dashboard.
4. Review repositories and mappers only after the check. If the use case can still wrap `Failure` and analyze reports no new break, do not edit them.
5. Do not edit use cases, pages, Blocs, l10n, routes, or the app-wide cubits.
6. Run `flutter analyze` in `mobile/` and the existing mobile test suite. No new tests are required unless a file change breaks one.

## Acceptance Criteria

- [ ] Every in-scope model file has one public type and `fromJson`
- [ ] Every in-scope domain has an abstract datasource and a separate Impl that returns decoded JSON, bytes, or void
- [ ] Cow, poultry, crop, inventory, ledger, and dashboard still have no local datasource
- [ ] Auth remote and local sign-in methods and API paths are unchanged
- [ ] A repository or mapper file changes only when a use case cannot return Result without that change, or when analyze reports a type or import break
- [ ] `flutter analyze` in `mobile/` reports no new issues in files this bolt changes
- [ ] Existing mobile tests that this bolt changes still pass
- [ ] No file under `web/` or `backend/` changes

## Out of Scope

- Use-case splits and page Blocs
- Rewriting repository method lists or mapper field mappings for style
- New local datasources, new endpoints, new JSON keys, and new analytics fields
- The pre-existing analyzer infos and the Bangla localization and dashboard chart failures recorded on bolts 035 and 036

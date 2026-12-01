---
stage: implement
bolt: 037-mobile-data
created: 2026-12-01T09:44:00Z
---

## Implementation Walkthrough: 002-mobile-data

### Summary

The in-scope models and datasources already match the auth file shape. No model, datasource, repository, or mapper file was edited. Auth sign-in datasources, API paths, and JSON keys stay as they were.

### Structure Overview

Each in-scope domain keeps one public model per file and an abstract datasource with a separate implementation. Only auth has a local datasource. Repositories still throw for farm records, and the use cases from the domain unit already turn that into Result.

### Completed Work

- [x] 24 model files under `mobile/lib/data/models/{auth,cow,poultry,crop,inventory,ledger,dashboard}` — each has one public type and `fromJson`
- [x] Auth local and remote datasources — abstract class and Impl stay in separate files, and sign-in behavior was not edited
- [x] Cow, poultry, crop, inventory, ledger, and dashboard datasources — each pair is an abstract class plus a separate Impl returning decoded JSON, bytes, or void
- [x] No local datasource was added outside auth
- [x] Repositories and mappers — left unchanged because the use cases already return Result and the check found no type or import break

### Key Decisions

- **Leave conforming files**: The check found no missing `fromJson`, no extra public type, no shared abstract-and-Impl file, and no datasource that returns an entity.
- **Do not restyle the ledger datasource**: Two existing analyzer infos sit in `ledger_datasource_impl.dart`. They are style hints on a file that already returns decoded JSON, so they were not rewritten.
- **No repository diff**: Auth already returns Result. The other repositories still throw, and the use cases already catch that.

### Deviations from Plan

None.

### Dependencies Added

None.

### Developer Notes

`flutter analyze` in `mobile/` still exits 1 with the same four infos: two in the ledger datasource and two in generated localizations. The mobile suite finished 74 passed and 8 failed. The failures are the existing Bangla localization tests and the two dashboard chart and Bangla label tests. No source file changed in this stage. Formal test stage is still waiting on approval of this implement stage.

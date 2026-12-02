# Add or Update Work with AI-DLC

This guide is how to add a feature or change existing behavior after [02-start-working.md](./02-start-working.md). Spaces (`specsmd`) and AI-DLC are already installed. Standards exist. Intents `001`–`006` are sealed. Bolts `001`–`040` are complete. Intent `006` (`006-refactor-app-architecture`, bolts `035`–`040`) moved the Flutter app onto the sign-in architecture and did not change the API or the web app.

Use this path for any new or changed work: a feature, an enhancement, a bug fix, a refactor, or a small platform change. A mobile architecture change is one example. The same steps apply to the API, the web app, or all three.

Do not rerun install or `project-init`. Do not reopen a sealed intent. Do not edit code in the chat that plans the work.

Package runbooks: [root README](../README.md), [backend](../backend/README.md), [web](../web/README.md), [mobile](../mobile/README.md).

## Table of contents

1. [When to open a new intent](#1-when-to-open-a-new-intent)
2. [Start the intent](#2-start-the-intent)
3. [Finish Inception before any code](#3-finish-inception-before-any-code)
4. [Build only after approval](#4-build-only-after-approval)
5. [What stays with other agents](#5-what-stays-with-other-agents)

---

## 1. When to open a new intent

Each add or update is the next numbered intent (`007-…`, then `008-…`). Leave earlier intents sealed.

| Kind               | Examples                                                                               |
| ------------------ | -------------------------------------------------------------------------------------- |
| **New feature**    | A workflow the product does not have yet                                               |
| **Enhancement**    | A change to cows, poultry, crops, inventory, ledger, Dashboard, or auth                |
| **Bug fix**        | A wrong total, a failed edit/delete, a broken chart                                    |
| **Refactor**       | Mobile layer boundaries, shared table behavior, API structure                          |
| **Infrastructure** | CI, hosting, or storage — usually deferred to Operations unless you explicitly plan it |

Keep one goal per intent. Name the surfaces it touches (API, web, mobile) and what must stay the same.

---

## 2. Start the intent

Open a **fresh chat**. Agents are stateless; context comes from `memory-bank/`.

```text
/specsmd-inception-agent intent-create
```

Paste the goal in the same message. Point at the specs and standards that already describe the area, and tell the agent to stay in Inception.

```text
Create the next intent after the latest sealed intent. I want to <add or change X>.
Review the relevant files under specs/ and memory-bank/standards/, plus the package README for each surface this touches.
Capture what should change and why. Stay in Inception: requirements, system context, units, stories, and a bolt plan.
Do not change code yet.
```

The agent classifies the intent, assigns `{NNN}-{kebab-case-name}`, and creates:

```text
memory-bank/intents/{NNN}-{name}/
├── requirements.md      # draft
└── inception-log.md
```

---

## 3. Finish Inception before any code

Approve each checkpoint before the agent continues.

| Step                  | What you decide                                                                                            |
| --------------------- | ---------------------------------------------------------------------------------------------------------- |
| **Requirements**      | The behavior you want, and what stays unchanged.                                                           |
| **System context**    | Which surfaces change: API, web, mobile, or a subset.                                                      |
| **Units and stories** | One unit per surface that must change. Skip a surface the intent does not touch.                           |
| **Bolt plan**         | DDD bolts for API and domain rules. Simple construction bolts for web and mobile UI. Keep each bolt small. |
| **Review**            | Explicit approval to enter Construction.                                                                   |

When an intent spans clients, order the units **API → web → mobile**, as intents `002`–`005` did. A mobile-only or web-only change skips the other units. Intent `006` did that: three mobile units (domain, data, presentation) and no API or web unit.

Update `memory-bank/standards/` only when the approved intent changes a project rule (architecture, API conventions, UX, coding standards). Artifacts stay under `memory-bank/intents/{NNN}-{name}/`.

---

## 4. Build only after approval

Open another fresh chat:

```text
/specsmd-construction-agent --unit="<unit-from-the-plan>"
```

Pass `--bolt-id` when resuming a specific bolt. Approve each stage before the agent advances.

| Bolt type                  | When                              | Stages                                                              |
| -------------------------- | --------------------------------- | ------------------------------------------------------------------- |
| `ddd-construction-bolt`    | API modules and domain rules      | Domain model → Technical design → ADR (optional) → Implement → Test |
| `simple-construction-bolt` | Web and mobile UI, wiring, polish | Plan → Implement → Test                                             |

Run the checks for the surfaces that bolt touched:

```bash
# Backend
cd backend && python -m pytest

# Web
cd web && npm test && npm run build

# Mobile
cd mobile && flutter test && flutter analyze
```

Apply Alembic migrations before client checks against a real Postgres database. Commit completed bolts as you go so progress is durable.

---

## 5. What stays with other agents

| Agent        | Command                                  | Use it for                                                                                                                    |
| ------------ | ---------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| Master       | `/specsmd-master-agent`                  | Routing only: “which agent?”, “are we ready for Construction?”. It does not implement the change.                             |
| Inception    | `/specsmd-inception-agent intent-create` | Every add or update, from capture through the bolt plan.                                                                      |
| Construction | `/specsmd-construction-agent --unit="…"` | Implementing approved bolts.                                                                                                  |
| Operations   | `/specsmd-operations-agent`              | Production build, deploy, verify, and monitor. That phase is still open for the product and is separate from feature intents. |

Install notes: [01-install-spaces.md](./01-install-spaces.md). The path already taken for intents `001`–`005`: [02-start-working.md](./02-start-working.md). Intent `006` is sealed under `memory-bank/intents/006-refactor-app-architecture/`.

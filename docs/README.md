# MB Constructions ERP — Build Documentation

Field app (Flutter, Android) + Admin web & Vendor portal (Next.js) + Backend (NestJS, PostgreSQL/PostGIS) for MB Constructions, a telecom tower construction company in Odisha.

Version 1.0 · 26 Nov 2026 · Status: ready for build on client confirmation.

| # | Document | What's inside |
|---|---|---|
| 00 | [Business analysis](00-business-analysis.md) | How they work today, evidence from vouchers and Excel, problems → solutions |
| 01 | [PRD](01-PRD.md) | Goals, personas, scope, 33 features with user stories and acceptance criteria |
| 02 | [Technical architecture](02-technical-architecture.md) | System diagram, stack, monorepo layout, module design, environments, dev conventions |
| 03 | [Data model](03-data-model.md) | ER diagram, every table and column, enums, indexes |
| 04 | [API spec](04-api-spec.md) | Conventions, all endpoints by module with roles, example payloads, errors |
| 05 | [Backend flows](05-backend-flows.md) | Auth, offline sync, media pipeline, state machines, attendance & wages, cash ledger, labour bills, three-way match, events, scheduled jobs, error codes |
| 06 | [Field app spec](06-mobile-app-spec.md) | Flutter packages, navigation, every screen, local DB, sync engine, release |
| 07 | [Web app spec](07-web-app-spec.md) | Next.js routes, every screen, vendor portal, components |
| 08 | [Bill-check rules](08-bill-checks-rules.md) | 19 red-flag rules with thresholds, worked examples, lifecycle |
| 09 | [Data import plan](09-data-import-plan.md) | Parsing their Excel, mapping, reconciliation, commit |
| 10 | [Security & NFR](10-security-and-nfr.md) | Security controls, privacy (DPDP), performance, backups, observability, testing |
| 11 | [Roadmap & sprints](11-roadmap-and-sprints.md) | Phases, gates, sprint-by-sprint scope, definition of done |
| 12 | [Decisions & open questions](12-open-questions.md) | What the client confirmed, what's still open, risks |
| 13 | [Diagrams](13-diagrams.md) | 29 Mermaid diagrams: system context, containers, modules, deployment, sync, photo pipeline; field app UI flows; web UI flows; state machines. Rendered page: https://claude.ai/artifact/ARdYq1GigcZGrFynBauXqF (also `diagrams.html`) |

## Key decisions
- Business name MB Constructions; single company.
- Owner is the only approver of money.
- Up to 5 active tower sites (stores and office extra).
- Android only; offline-first field app; in-app camera only.
- Attendance = one record per worker per day (place + activity), face-matched and geofenced; wage = days × rate (as in their Excel).
- Money in integer paise; ledgers insert-only; corrections by reversal.
- Hosted in AWS Mumbai.

## Still open (blocking items marked)
1. **Actual .xlsx files** for import (blocks Phase 0 import).
2. **Half-day / overtime pay** (blocks wage rules, Sprint 3).
3. **Dismantling stages** (blocks stage templates, Sprint 2).
See `12-open-questions.md` for the full list.

The earlier design doc (Claude Doc) remains the summary view; these files are the build reference.

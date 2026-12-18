# Architecture Readiness Report — MB Constructions ERP

> **Audit Date:** 28 Nov 2026  
> **Scope:** Cross-document inspection of `00-business-analysis.md` through `13-diagrams.md`, `README.md`, and Phase 2 validation artifacts (`CLIENT_CLARIFICATION_QUESTIONNAIRE.md`, `DECISION_REGISTER.md`, `RISK_REGISTER.md`, `REQUIREMENT_TRACEABILITY.md`).  
> **Status:** **Conditional Go (Ready for Phase 0 Foundation; NOT ready for Sprint 1–4 Business Logic Coding until blocking decisions are signed off).**

---

## 1. Overall Readiness Verdict

The documentation suite is unusually thorough for a pre-build project: it already defines a coherent modular monolith (`NestJS` + `PostgreSQL/PostGIS` + `Redis/BullMQ`), an offline-first Android client (`Flutter` + `Drift/SQLCipher`), a unified web/portal frontend (`Next.js`), 19 red-flag rules, and 29 Mermaid diagrams.

However, **architecture finalization and Sprint 1+ implementation should NOT begin** until:
1. **8 blocking client questions** (`Q1`–`Q4`, `Q7`, `Q9`–`Q11`) and **4 Phase-1 ambiguities** (`AMB-01`–`AMB-04`) are formally signed off.
2. **6 minor technical inconsistencies** across `02`–`05` are resolved so the OpenAPI contract and Prisma schema have a single source of truth.
3. **3 external/infrastructure choices** (Web hosting region, Redis provider, and validation library) are locked.

---

## 2. Readiness Scorecard by Area

| Audit Area | Status | Summary |
|---|---|---|
| **Business & Functional Scope** | **90% Ready** | Core Phase 1–3 workflows are well-defined (`01-PRD.md`), but `HALF_DAY`/overtime (`Q2`), `DISMANTLING` stages (`Q3`), rate model (`Q4`), and cash > ₹5k flow (`AMB-01`) are open. |
| **System & Container Architecture** | **85% Ready** | Clear 3-client + 1-API + BullMQ worker topology in AWS `ap-south-1`. Needs finalization of Web hosting (Vercel vs. ECS) and Redis (ElastiCache vs. Upstash) for DPDP residency. |
| **Database & Data Model** | **85% Ready** | Comprehensive schema (`03-data-model.md`) with UUIDv7, integer paise, PostGIS, and insert-only ledgers. Needs FK clarification on `estimates` (`place_id` vs `project_id`) and `HALF_DAY` enum status. |
| **API Contract** | **80% Ready** | ~80+ REST endpoints defined (`04-api-spec.md`). Minor path/param mismatches with `05-backend-flows.md` need cleanup before OpenAPI generation. |
| **RBAC & Data Isolation** | **90% Ready** | 7 roles + `AuthGuard`/`RolesGuard`/`ScopeGuard` clearly specified. Needs sign-off on optional `PM` write scope (`AMB-02`) and `OWNER`/`PM` mobile device binding. |
| **Offline-First & Sync** | **95% Ready** | Outbox pattern, presigned S3 media upload, `Idempotency-Key`, clock-offset tracking, and cursor pull are fully specified (`05-backend-flows.md` §2, `06-mobile-app-spec.md` §6). |
| **Security, Backup & Deployment** | **90% Ready** | TLS 1.2+, TOTP, SQLCipher, S3 Object Lock, DPDP 30-day face deletion, PITR 35 days, and Terraform IaC are specified (`10-security-and-nfr.md`). Needs cloud budget approval (`Q9`) and DLT SMS lead time (`R9`). |
| **Historical Data Migration** | **40% Ready** | Parser logic and reconciliation rules are designed (`09-data-import-plan.md`), but blocked on receiving actual `.xlsx` files (`Q1`). |

---

## 3. Detected Technical Inconsistencies & Missing Decisions

| ID | Category | Finding Across Documents | Action Required Before Coding |
|---|---|---|---|
| **INC-01** | API Path Mismatch | `04-api-spec.md` specifies `POST /ledgers/{entryId}/reverse` (plural), while `05-backend-flows.md` §7.5 writes `POST /ledger/{id}/reverse` (singular). | Standardize on `/ledgers/{entryId}/reverse` in OpenAPI. |
| **INC-02** | Sync Query Param | `04-api-spec.md` specifies `GET /sync/pull?cursor=`, while `05-backend-flows.md` §2.2 writes `GET /sync/pull?since=<cursor>`. | Standardize on `cursor` in OpenAPI and Flutter sync engine. |
| **INC-03** | Report Endpoint Pattern | `04-api-spec.md` uses async `POST /reports` → `GET /reports/{jobId}`, whereas `05-backend-flows.md` §8 references `GET /reports/wage-sheet?month=2026-11`. | Clarify whether all exports use the async job pattern or if small Excel exports stream synchronously. |
| **INC-04** | Estimate Foreign Key | `03-data-model.md` §5 lists `estimates.project_id (or place_id)`, while `04-api-spec.md` `POST /estimates` sends `placeId` (allowing estimates for `STORE`/`OFFICE` too). | Standardize on `place_id` (required) + `project_id` (nullable FK) so stores/office and tower sites both work cleanly. |
| **INC-05** | Post-Lock Attendance Request Flow | `04-api-spec.md` allows `O` (Owner) to `PATCH /attendance-records/{id}` after lock, and `05-backend-flows.md` §5.1 says *"Changes after lock → approval request to owner"*, but no endpoint exists for a Supervisor to *request* a post-lock change. | Add a post-lock change request endpoint/payload or clarify if Supervisor calls Owner verbally/in-app and Owner edits directly. |
| **INC-06** | Validation & Schema Stack | `02-technical-architecture.md` §2 says `class-validator or zod pipes` for NestJS, while `packages/shared` uses `zod`. | Standardize on **Zod pipes** (`nestjs-zod`) so `packages/shared` schemas are reused across API and Next.js without duplication. |
| **INC-07** | Hosting & Provider Choices | `02-technical-architecture.md` §2 leaves open: Web on **Vercel vs. ECS**, Redis on **ElastiCache vs. Upstash**, OCR on **AWS Textract vs. Google Document AI**. | Lock Phase 1 hosting (keep all compute/data in `ap-south-1` Mumbai for DPDP compliance) and defer OCR provider selection to Phase 2. |
| **INC-08** | Device Binding for Owner/PM | `03-data-model.md` `user_devices` enforces 1 active device per *field user*, and `OWNER`/`PM` can also use the Field App (`06-mobile-app-spec.md` §3). | Confirm whether `OWNER` and `PM` are exempt from single-device binding or bound like Supervisors. |

---

## 4. Final Recommendation

- **Is the project ready for full development?** **Not yet.** It is ready for **Phase 0 (Setup, Clickable Prototypes, DLT SMS registration, and Infrastructure Scaffolding)**, but **not** for Sprint 1–4 production business logic until the blocking client decisions are confirmed.
- **Recommended Immediate Sequence:**
  1. Conduct Client Sign-Off Workshop using `CLIENT_CLARIFICATION_QUESTIONNAIRE.md` and `DECISION_REGISTER.md` (target: resolve `Q1`–`Q4`, `Q7`, `Q9`–`Q11`, `AMB-01`–`AMB-04`).
  2. Execute **Phase 0** (Weeks 1–2): Collect `.xlsx` files, run import dry-run, register MSG91 DLT templates, validate Flutter + ML Kit + SQLCipher on a 2 GB RAM Android phone, and sign off Figma wireframes.
  3. Lock `INC-01`–`INC-08`, finalize Prisma schema v1 + OpenAPI spec, and begin **Phase 1 (Sprints S1–S5)**.

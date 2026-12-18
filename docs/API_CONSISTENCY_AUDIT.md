# API Consistency Audit & Resolution (`INC-01` to `INC-08`)

> **Primary Sources:** `03-data-model.md`, `04-api-spec.md`, `05-backend-flows.md`, `06-mobile-app-spec.md`, `ARCHITECTURE_READINESS_REPORT.md`  
> **Purpose:** Resolve all 8 cross-document API, schema, and workflow inconsistencies before generating `apps/api/openapi.json`.

---

## 1. Resolution of `INC-01` through `INC-08`

| ID | Issue | Conflicting Sources | Locked Resolution |
|---|---|---|---|
| **INC-01** | Ledger reversal path | `04-api-spec.md`: `POST /ledgers/{entryId}/reverse`<br>`05-backend-flows.md` §7.5: `POST /ledger/{id}/reverse` | Lock **`POST /ledgers/{entryId}/reverse`** (plural `ledgers`, matching `/ledgers/{supervisorId}` and `/ledgers/balances`). |
| **INC-02** | Sync pull query param | `04-api-spec.md`: `GET /sync/pull?cursor=`<br>`05-backend-flows.md` §2.2: `GET /sync/pull?since=<cursor>` | Lock **`GET /sync/pull?cursor=`** (matches pagination convention `?cursor=<opaque>`). |
| **INC-03** | Report generation pattern | `04-api-spec.md`: `POST /reports` → `GET /reports/{jobId}`<br>`05-backend-flows.md` §8: `GET /reports/wage-sheet?month=2026-11` | Lock **async job pattern (`POST /reports` → `GET /reports/{jobId}`)** for all heavy PDF/Excel exports (`WAGE_SHEET`, `SURVEY_PDF`, `LEDGER`, etc.) so API p95 stays < 300 ms. |
| **INC-04** | `estimates` foreign key | `03-data-model.md` §5: `project_id (or place_id)`<br>`04-api-spec.md`: `POST /estimates` sends `placeId` | Lock **`place_id uuid NOT NULL`** + **`project_id uuid NULL`** on `estimates`. Server auto-populates `project_id` if `place_id` has an active project. |
| **INC-05** | Post-lock attendance edit flow | `04-api-spec.md`: `PATCH /attendance-records/{id}` (`O` after lock)<br>`05-backend-flows.md` §5.1: *"Changes after lock → approval request to owner"* | Add **`POST /attendance-records/{id}/change-request`** (`S, P`) creating an `approvals` record (`ATTENDANCE_CHANGE`). Owner approves/rejects via `/approvals/{id}/approve\|reject`, updating the locked record + recalculating wages/allowance. |
| **INC-06** | NestJS validation library | `02-technical-architecture.md` §2: `class-validator or zod pipes` | Lock **`zod` pipes (`nestjs-zod`)** backed by `packages/shared`. |
| **INC-07** | Hosting & provider choices | `02-technical-architecture.md` §2: Vercel vs ECS, ElastiCache vs Upstash, Textract vs Document AI | Lock **AWS ECS Fargate (`ap-south-1`)** for Web (`TD-01`), **AWS ElastiCache (`t4g.micro`)** for Redis (`TD-02`), and defer OCR provider choice to Phase 2 (`ocr.enabled` feature flag). |
| **INC-08** | Device binding for Owner/PM | `03-data-model.md` `user_devices`: 1 active device per field user | Enforce strict **1-device binding** for `SUPERVISOR` and `OFFICE_STAFF`. Exempt `OWNER` and `PM` from single-device mobile lock (or allow multi-session) so Owner can use Web + phone seamlessly. |

---

## 2. Additional Payload Alignment Checks

- **`POST /auth/otp/verify` (`04-api-spec.md` vs `05-backend-flows.md`):** Use `04-api-spec.md` payload `{ phone, code, deviceId, deviceModel, appVersion, fcmToken }` so `user_devices` metadata (`model`, `app_version`) is populated on login.
- **`POST /advances` (`AMB-01`):** Pending client sign-off on `AMB-01`; API payload remains `{ supervisorId, estimateIds, amountPaise, mode, reference, paidOn }` with server-side `status` (`APPROVED` vs `PENDING_APPROVAL` if `mode === 'CASH'` and `amountPaise > petty.cashLimitPaise`).

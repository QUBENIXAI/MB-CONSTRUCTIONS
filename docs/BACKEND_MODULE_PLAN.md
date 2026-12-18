# Backend Module Plan — NestJS API & BullMQ Workers

> **Primary Sources:** `02-technical-architecture.md` §3–4, `04-api-spec.md`, `05-backend-flows.md`, `08-bill-checks-rules.md`, `13-diagrams.md` A3  
> **Note:** No code is written here. This defines module boundaries, cross-cutting middleware, and async worker jobs.

---

## 1. Cross-Cutting Infrastructure (`apps/api/src/common/`)

1. **Guards:** `AuthGuard` (JWT validation + 15-min expiry check on deactivated users), `RolesGuard` (`@Roles(...)`), and `ScopeGuard` (enforces `user_places`, `vendorId`, `contractorId` ownership).
2. **Interceptors:**
   - `IdempotencyInterceptor`: Caches `Idempotency-Key` responses in Redis for 7 days (`04-api-spec.md` §1).
   - `AuditInterceptor`: Automatically writes before/after snapshots to `audit_log` on all mutations (`02-technical-architecture.md` §4).
3. **Validation & Errors:** Standardized **Zod** validation pipes (reusing `packages/shared`) and RFC 7807 Problem Details error formatter with 17 stable error codes (`05-backend-flows.md` §13).

---

## 2. Backend Modules & Dependency Order

Modules communicate exclusively via exported NestJS services or `EventEmitter2` domain events (never querying another module's Prisma tables directly).

| Layer | Module | Responsibilities | Direct Dependencies |
|---|---|---|---|
| **Foundation** | `auth`, `users`, `audit` | OTP/TOTP auth, device binding, RBAC, `settings`, append-only `audit_log` | Prisma, Redis, `notifications` |
| **Foundation** | `media`, `sync`, `notifications` | Presigned S3 URLs, SHA-256/`pHash`/PostGIS verification, `/sync/push` & `/sync/pull`, FCM/MSG91/SES | S3, BullMQ, `places` (geofence) |
| **Site Ops** | `places`, `surveys`, `progress` | Places/projects, Day-0 setup, stage templates, delay checks, survey PDFs, daily progress | `users`, `media`, `reports`, `notifications` |
| **Workforce** | `workers`, `attendance`, `staff-log` | Worker registry, Rekognition face enrolment/search, 23:59 IST day lock, wage snapshot, staff log | `places`, `media`, BullMQ, Rekognition |
| **Financials** | `rate-cards`, `estimates`, `cash`, `allowance`, `labour-bills` | Rate cards, estimates, advances, expenses, insert-only `ledger_entries`, allowance draws, contractor bills | `places`, `attendance`, `approvals`, `flags` |
| **Control** | `approvals`, `flags`, `analytics`, `reports`, `imports` | Unified Owner inbox + bulk approve, 19-rule `RulesRegistry`, P&L/dashboard, Puppeteer/exceljs exports, Excel import | All domain modules, BullMQ |
| **Procurement (P2)** | `vendors`, `purchase`, `invoices` | Vendor master, material requests, locked-rate POs, deliveries, OCR invoices, 3-way match, payments | `places`, `media`, `flags`, `approvals`, OCR |

---

## 3. Background Workers & Scheduled Jobs (`apps/worker`)

The worker process shares the same NestJS codebase with a dedicated BullMQ entrypoint:
- **Event-Driven Queues:** `media.process` (concurrency 4), `attendance.match` (Rekognition), `flags.evaluate` (async rules), `invoice.ocr` + `invoice.match` (Phase 2), `report.surveyPdf` / `report.export`, `notifications.dispatch`.
- **7 Cron Jobs (IST):** `attendance.dayLock` (23:59), `projects.delayCheck` (00:30), `flags.benchmarkRefresh` (01:00), `ledger.reconcile` (02:00), `reports.weeklySummary` (Mon 08:00), `media.orphanCleanup` (Sun 03:00), `backups.verify` (1st of month).

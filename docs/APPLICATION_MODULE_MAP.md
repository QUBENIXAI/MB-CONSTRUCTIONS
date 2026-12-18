# Application Module Map — Cross-Layer Traceability

> **Primary Sources:** `02-technical-architecture.md` §3, `04-api-spec.md`, `06-mobile-app-spec.md`, `07-web-app-spec.md`, `13-diagrams.md` A3

---

## 1. Module-to-API-to-Client Mapping

| Domain | Backend Module (`apps/api/src/`) | Primary API Endpoints (`04-api-spec.md`) | Field App Feature (`apps/mobile`) | Admin Web / Portal Route (`apps/web`) | Phase |
|---|---|---|---|---|---|
| **Core** | `auth`, `users` | `/auth/*`, `/me`, `/users/*`, `/settings` | `auth/`, `more/` | `(auth)/login`, `settings/users`, `settings/roles-places` | P0 |
| **Core** | `media` | `/media/upload-url`, `/media/{id}/complete`, `/media/{id}` | `core/camera/` | Shared `PhotoViewer` | P0 |
| **Core** | `sync` | `/sync/pull`, `/sync/push` | `core/sync/`, `features/sync/` | — | P0 |
| **Core** | `notifications`, `audit` | `/notifications/*`, `/audit` | `core/` (FCM), `home/` | Header bell, `sites/[id]` History | P0 |
| **Site Ops** | `places` | `/places/*`, `/projects/*`, `/districts`, `/operators`, `/tower-types`, `/activities`, `/stage-templates` | `sites/` | `sites/`, `sites/[projectId]`, `settings/*` | P0 |
| **Site Ops** | `surveys` | `/projects/{id}/surveys`, `/surveys/{id}/submit`, `/decision`, `/pdf` | `survey/` | `survey/[surveyId]`, `approvals/` | P0 |
| **Site Ops** | `progress` | `/projects/{id}/progress` | `progress/` | `sites/[projectId]` Timeline tab | P0 |
| **Workforce** | `workers` | `/workers/*`, `/workers/{id}/faces`, `/rates`, `/contractors` | `workers/` | `workers/`, `contractors/` | P0 |
| **Workforce** | `attendance`, `staff-log` | `/places/{id}/attendance-sessions`, `/attendance-records/*`, `/attendance/grid`, `/staff-log` | `attendance/`, `staff_log/` | `attendance/`, `sites/[projectId]` Attendance tab | P0 |
| **Money** | `rate-cards` | `/rate-cards/*` | Cached in Drift for estimates | `settings/rate-cards` | P0 |
| **Money** | `estimates` | `/estimates/*` | `estimates/` | `sites/[projectId]` Estimates, `approvals/` | P0 |
| **Money** | `cash` (advances, expenses, ledger) | `/advances`, `/expenses`, `/ledgers/*` | `expenses/`, `ledger/` | `cash/`, `sites/[projectId]` Expenses & Ledger | P0 |
| **Money** | `allowance` | `/projects/{id}/allowance` | — (view in site overview) | `sites/[projectId]` Allowance tab | P0 |
| **Money** | `labour-bills` | `/labour-bills/*`, `/contractors/{id}/account`, `/entries` | — | `labour-bills/`, `contractors/[id]`, `contractor/` (P1) | P0 |
| **Control** | `approvals` | `/approvals/inbox`, `/approve`, `/reject`, `/bulk-approve` | `approvals/` (Owner, PM view) | `approvals/` | P0 |
| **Control** | `flags` | `/red-flags/*` | Flag badges on approvals | `flags/`, inline in `approvals/` | P0–P2 |
| **Control** | `analytics`, `reports` | `/dashboard/*`, `/analytics/*`, `/reports/*` | — (Share ledger PDF) | `/` (Dashboard), `analysis/`, `reports/` | P0–P2 |
| **Control** | `imports` | `/imports/*` | — | `imports/` | P0 (Ph0) |
| **Procurement** | `vendors`, `purchase` | `/vendors/*`, `/items`, `/material-requests/*`, `/purchase-orders/*`, `/deliveries` | `material/` | `purchase/*`, `settings/vendors`, `vendor/` | P1 (Ph2) |
| **Procurement** | `invoices` | `/invoices/*`, `/payments` | `material/` (photo invoice) | `invoices/*`, `payments/`, `vendor/` | P1 (Ph2) |

---

## 2. Shared Monorepo Packages (`02-technical-architecture.md` §3)

- `packages/shared`: Shared `zod` validation schemas, TypeScript enums (`user_role`, `project_status`, `expense_category`, etc.), and Indian money (`paise` ↔ `₹`) / IST date utilities used by both `apps/api` and `apps/web`.
- `packages/api-client`: Auto-generated TypeScript client from `apps/api/openapi.json` (plus separate `openapi-generator` Dart-Dio client for `apps/mobile`).

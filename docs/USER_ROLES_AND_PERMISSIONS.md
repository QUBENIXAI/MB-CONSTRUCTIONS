# User Roles and Permissions Matrix

> **Primary Sources:** `01-PRD.md` §3–4 & F1, `03-data-model.md` §1, `04-api-spec.md`, `06-mobile-app-spec.md`, `07-web-app-spec.md`

---

## 1. Identified User Roles

The documentation defines **7 authenticated system roles** (`user_role` enum in `03-data-model.md`) plus **1 external non-authenticated stakeholder**:

| Role Code | Role Name | Primary App / Channel | Auth Method | Data Scope | Status |
|---|---|---|---|---|---|
| `OWNER` | Owner | Admin Web + Field App (Approvals) | Email + Password + TOTP MFA (Web); Phone + OTP (App) | Global (all sites, ledgers, financials, audit logs) | Confirmed (`01-PRD.md` §3–4) |
| `ACCOUNTS` | Accounts | Admin Web | Email + Password + TOTP MFA | Global read on sites/attendance/bills; writes advances, payments, settlements, labour bills | Confirmed (`01-PRD.md` §4) |
| `PM` | Project Manager | Admin Web + Field App | Email + Password + TOTP MFA (Web); Phone + OTP (App) | Assigned or all operational sites (cannot approve money) | **Optional** (`01-PRD.md` §4) |
| `SUPERVISOR` | Site Supervisor | Field App (Android) | Phone + OTP + Single-Device Binding | Assigned places/projects only (`user_places`) | Confirmed (`01-PRD.md` §4) |
| `OFFICE_STAFF` | Office Staff | Field App (Android) | Phone + OTP + Single-Device Binding | Assigned places + Office (`user_places`); own daily log | Confirmed (`01-PRD.md` §4) |
| `VENDOR` | Material Vendor | Vendor Portal (`/vendor`) | Phone + OTP | Own POs, deliveries, invoices, and payments only | Phase 2 / P1 (`01-PRD.md` F18) |
| `CONTRACTOR` | Labour Contractor | Contractor Portal (`/contractor`) | Phone + OTP | Read-only: own workers' attendance grid, bills, payments | Phase 2 / P1, **Optional** (`01-PRD.md` F21) |
| *External* | Telecom Operator | None (receives PDFs externally) | N/A (Out of Scope for login) | Survey & progress PDFs shared via email/WhatsApp | Confirmed Out of Scope (`01-PRD.md` §5) |

---

## 2. Role-Permission Matrix

Legend: **V** = View, **C** = Create, **E** = Edit, **A** = Approve/Decide, **D** = Delete/Reverse/Deactivate, **—** = No Access.  
*(Note: "Scoped" means restricted to assigned `placeId`, `vendorId`, or `contractorId` enforced server-side by `ScopeGuard`.)*

| Module / Resource | OWNER | ACCOUNTS | PM (Optional) | SUPERVISOR | OFFICE_STAFF | VENDOR (P1) | CONTRACTOR (P1, Opt) |
|---|---|---|---|---|---|---|---|
| **Users & Device Reset** | V, C, E, D | — | — | — | — | — | — |
| **Settings & Masters** (Rate Cards, Activities, Templates, Items, BOQ, Thresholds) | V, C, E | V (settings, rate cards, masters) | V (settings, rate cards, masters) | V (masters, rate cards) | V (masters) | — | — |
| **Places & Projects** | V, C, E, A (Complete/Close), Day-0 | V | V, C, E, Day-0, Stage override | V (scoped), C (`TOWER_SITE` + project via survey) | V (scoped) | — | — |
| **Site Surveys** | V, C, A (Approve/Rework/Drop), PDF | — | V, C, PDF | V (scoped), C, Submit | — | — | — |
| **Workers & Contractors** | V, C, E, Rates, Face Enrol | V (contractors) | V, C, E, Face Enrol | V (scoped), C (worker + face enrol) | — | — | — |
| **Labour Attendance** | V, E (post-lock), A (post-lock changes) | V (grid) | V (grid/session) | V (scoped), C (session/manual), E (pre-lock) | — | — | V (own workers grid) |
| **Office Staff Daily Log** | V | V | V | V (scoped), C | V (own), C | — | — |
| **Daily Progress** | V, Comment | V (scoped) | V, C | V (scoped), C | — | — | — |
| **Estimates** | V, A (Approve/Edit Qty/Reject) | V | V | V (own/scoped), C, E (Draft), Submit/Cancel | — | — | — |
| **Advances** | V, A (Cash > petty limit) | V, C (record advance) | — | V (own) | — | — | — |
| **Expenses** | V, A (Approve/Reject) | V | V | V (own/scoped), C | — | — | — |
| **Supervisor Cash Ledger** | V, D (Reverse entry) | V, C (Settlements) | — | V (own) | — | — | — |
| **Allowance Budgets** | V, E (rate/crew) | V | V | V (scoped) | — | — | — |
| **Labour Bills & Contractor Accounts** | V, C (generate), A | V, C (generate, claim, entries) | — | — | — | — | V (own account & bills) |
| **Vendors Master** | V, C, E | V | V | V | — | — | — |
| **Material Requests & POs** | V, A (Convert to PO) | V | V, C (request) | V (scoped), C (request) | — | V (own POs) | — |
| **Delivery Proof** | V | V | V | V (scoped), C | — | V (own PO deliveries) | — |
| **Vendor Invoices & 3-Way Match** | V, A (Accept/Reject Held), Rematch | V, C (upload), Rematch | V | C (photo upload if vendor can't) | — | V (own), C (upload + new version) | — |
| **Payments** | V, A (if cash > petty) | V, C (record payment) | — | — | — | V (own) | V (own) |
| **Approval Inbox** | V, A (Single & Bulk) | — | V (view-only in app) | — | — | — | — |
| **Red Flags** | V, A (Accept/Reject) | V | V | — | — | — | — |
| **Dashboard & Analytics** | V (Full + P&L) | V (Dashboard) | V (Dashboard) | — | — | — | — |
| **Reports & Exports** | V, C (all reports) | V, C (all reports) | V (Survey PDF) | V (own ledger PDF) | — | — | — |
| **Historical Excel Imports** | V, C, Map, Commit | V (review) | — | — | — | — | — |
| **Audit Trail** | V | — | — | — | — | — | — |

---

## 3. Critical Access Control Rules & Edge Cases

1. **Owner-Only Money Approval (`approval.ownerOnly = true`):** Enforced server-side by `@Roles('OWNER')` and `ScopeGuard`. Even if a PM or Accounts user is active, they cannot approve estimates, expenses, labour bills, held invoices, or cash > petty limit (`01-PRD.md` §3, `10-security-and-nfr.md` §1).
2. **No Hard Deletes on Financial/Operational Records:** Master data uses soft deletes (`deleted_at`); financial ledgers (`ledger_entries`, `invoice_versions`, `audit_log`) are strictly append-only/insert-only. Corrections are performed via Owner-approved reversals or new immutable invoice versions (`03-data-model.md`, `05-backend-flows.md`).
3. **Dual-Role Mapping for Supervisors/Staff:** `users.worker_id` links `SUPERVISOR` and `OFFICE_STAFF` accounts to `workers` records so their own daily attendance/activity and wages can be tracked (`03-data-model.md` §1).
4. **Device Binding:** Field users (`SUPERVISOR`, `OFFICE_STAFF`) are bound to one Android device (`user_devices`). Logging in from a new phone returns `403 DEVICE_NOT_BOUND` until the Owner resets the binding (`04-api-spec.md`, `05-backend-flows.md` §1.1).
5. **Ambiguity Note on PM & Advances `[Needs Confirmation]`:** `01-PRD.md` §4 lists PM as optional and unable to approve money, while `04-api-spec.md` grants PM write access for Day-0 setup, places, workers, and material requests. Confirm whether PM will be used at launch.

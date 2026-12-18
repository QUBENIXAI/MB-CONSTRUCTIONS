# Consolidated Business Requirements — MB Constructions

> **Purpose:** Consolidated business objectives, rules, and constraints traced directly to the source documentation.  
> **Primary Sources:** `00-business-analysis.md`, `01-PRD.md`, `05-backend-flows.md`, `08-bill-checks-rules.md`, `09-data-import-plan.md`, `12-open-questions.md`

---

## 1. Business Objectives & Success Metrics

Derived from `01-PRD.md` §2:

| ID | Business Objective | Success Metric | Pilot Target | Source |
|---|---|---|---|---|
| BR-OBJ-01 | Eliminate billing for absent/ghost labour | % of contractor labour bills generated from verified attendance | 100% of contractor bills | `01-PRD.md` §2 |
| BR-OBJ-02 | Ensure every site spend has verifiable proof | % of expenses with bill photo + approved estimate line | ≥ 95% | `01-PRD.md` §2 |
| BR-OBJ-03 | Eliminate hand-carried cash balances | % of supervisor cash balances computed automatically by system | 100% | `01-PRD.md` §2 |
| BR-OBJ-04 | Provide real-time operational visibility to Owner | Owner checks live dashboard instead of phone/WhatsApp calls | Daily active use by Owner | `01-PRD.md` §2 |
| BR-OBJ-05 | Achieve high field adoption on low-end phones | Supervisor daily actions (attendance, progress, expense) | ≤ 3 taps per action; daily use on all active sites | `01-PRD.md` §2, `06-mobile-app-spec.md` |
| BR-OBJ-06 | Detect and hold back inflated/duplicate bills | Red flags raised, reviewed, and money held back | Reported monthly | `01-PRD.md` §2, `08-bill-checks-rules.md` |
| BR-OBJ-07 | Accelerate month-end payroll/wage closing | Monthly wage sheet generation time | Same day as month-end | `01-PRD.md` §2 |

---

## 2. Core Business Rules

### 2.1 Governance & Approval Rules
- **BR-GOV-01 (Single Money Approver):** Only the **Owner** can approve financial transactions (estimates, expenses, cash advances over petty limit, labour bills, held vendor invoices, post-lock attendance changes, ledger reversals), regardless of amount (`01-PRD.md` §3, `12-open-questions.md` D2).
- **BR-GOV-02 (No Self-Approval):** Users cannot approve their own requests (`05-backend-flows.md` §13, `10-security-and-nfr.md` §1).
- **BR-GOV-03 (Flagged Items Cannot Be Bulk Approved):** Any item with an open red flag is excluded from bulk approval and must be individually reviewed by the Owner with evidence (`01-PRD.md` F26, `08-bill-checks-rules.md`).
- **BR-GOV-04 (Non-Blocking Flagging):** Red flags never block submission by field users or vendors; they surface evidence, block bulk approval, and track `amount_at_risk_paise` (`08-bill-checks-rules.md`).

### 2.2 Site & Project Rules
- **BR-SITE-01 (Place Classification):** Places are categorized as `TOWER_SITE`, `STORE`, or `OFFICE`. Only `TOWER_SITE` places count toward the 5-active-site limit (`01-PRD.md` F2, `12-open-questions.md` D3).
- **BR-SITE-02 (Active Site Soft Limit):** Activating a 6th `TOWER_SITE` triggers a warning (`MAX_ACTIVE_SITES_WARNING`), not a hard block (`01-PRD.md` F2, `05-backend-flows.md` §4).
- **BR-SITE-03 (Project Types & Timelines):** Projects are either `NEW_TOWER` (default 25 planned days) or `DISMANTLING`. Nightly delay checks mark a project `DELAYED` when actual days exceed planned days (`01-PRD.md` F2, `05-backend-flows.md` §4).
- **BR-SITE-04 (Survey Proof):** Site surveys require GPS accuracy ≤ 50 m, 4–6 in-app camera photos, and a completed checklist before submission (`01-PRD.md` F3, `05-backend-flows.md` §4).

### 2.3 Workforce, Attendance & Wage Rules
- **BR-ATT-01 (One Record Per Worker Per Day):** A worker can have at most one attendance record per business date (IST). Marking the same worker `PRESENT` at two different places on the same day keeps the first record and raises `ATTENDANCE_DUPLICATE_PLACE` (`01-PRD.md` F5, `03-data-model.md`, `05-backend-flows.md` §5.1).
- **BR-ATT-02 (In-App Camera & Geofence):** Attendance and site photos must be captured via the in-app camera (no gallery). Photos outside the place's geofence (default 200 m) are blocked or flagged (`PHOTO_OFF_SITE`); mock GPS is blocked/flagged (`MOCK_LOCATION`) (`01-PRD.md` F5, `06-mobile-app-spec.md` §4.3).
- **BR-ATT-03 (Daily Lock):** Attendance locks automatically at **23:59 IST** daily. Registered crew not seen in any photo are marked `ABSENT`. Post-lock edits require Owner approval (`01-PRD.md` F5, `05-backend-flows.md` §5.1).
- **BR-ATT-04 (Wage Calculation):** `Wage = Σ (days_present × effective_day_rate)` using the worker's rate effective on each business date (matching existing Excel `=days*540`). Rate changes apply from an `effective_from` date without altering historical wages (`01-PRD.md` F4/F14, `05-backend-flows.md` §5.3).
- **BR-ATT-05 (DPDP Consent & Deletion):** Worker face enrollment requires recorded consent (Odia/Hindi/English). Face data must be deleted within 30 days of worker deactivation unless tied to an open dispute (`01-PRD.md` F4, `10-security-and-nfr.md` §2).

### 2.4 Financial, Ledger & Allowance Rules
- **BR-FIN-01 (Estimate-First Spend):** Supervisors submit next-day estimates using rate card items; approved estimates unlock advance requests (`suggested = Σ approved estimates − positive supervisor balance`). Unplanned expenses require a mandatory reason and raise `NO_ESTIMATE` (`01-PRD.md` F9/F11, `05-backend-flows.md` §7).
- **BR-FIN-02 (Insert-Only Ledger):** Supervisor cash ledger (`ledger_entries`) is strictly insert-only. Approved entries cannot be edited or deleted; corrections must be made via an Owner-approved `REVERSAL` entry (`01-PRD.md` F12, `03-data-model.md`, `05-backend-flows.md` §7.5).
- **BR-FIN-03 (Server-Side Money Math):** All monetary amounts are stored in integer paise (`bigint`) and recomputed server-side; client-submitted totals are never trusted (`02-technical-architecture.md` §4, `10-security-and-nfr.md` §3).
- **BR-FIN-04 (Non-Work Separation):** Non-work transactions (e.g., rod sale, puja, personal) must be tagged `NON_WORK`, are excluded from labour/project work costs, and raise an informational flag `NON_WORK_IN_WORK_ACCOUNT` (`01-PRD.md` F11/F14, `08-bill-checks-rules.md`).
- **BR-FIN-05 (Petty Cash Limit):** Cash advances or vendor payments above the configurable petty-cash limit (default ₹5,000) raise `CASH_OVER_PETTY` / require Owner approval (`01-PRD.md` F10/F20, `08-bill-checks-rules.md`).
- **BR-FIN-06 (Allowance Draw-Down):** Food/transport allowance budgets (`crew_size × planned_days × rate`) are drawn down daily based on actual `PRESENT` attendance count, with over-budget forecasting alerts (`01-PRD.md` F13, `05-backend-flows.md` §6).

### 2.5 Procurement, Three-Way Match & Benchmarks (Phases 2–3)
- **BR-PRO-01 (Locked PO Rates):** Purchase Orders lock item rates from the approved Vendor Master (`01-PRD.md` F15–F16).
- **BR-PRO-02 (Three-Way Match):** Vendor invoices are matched per line against PO and Delivery Proof with **0% rate tolerance** and **2% quantity tolerance** (configurable). Failures move the invoice to `HELD` for Owner decision (`01-PRD.md` F19, `05-backend-flows.md` §9).
- **BR-PRO-03 (Immutable Invoice Versions):** Duplicate invoice numbers per vendor are rejected. Invoices cannot be edited after upload; corrections require a new immutable version with a reason (`01-PRD.md` F18, `03-data-model.md`).
- **BR-PRO-04 (BOQ & District Benchmarks):** Site material quantities exceeding tower-type BOQ standards by >10% (`QTY_ABOVE_BOQ`) and local material rates exceeding the district's last-10 median by >15% (`RATE_ABOVE_DISTRICT_MEDIAN`) trigger red flags (`01-PRD.md` F22–F23, `08-bill-checks-rules.md`).

---

## 3. Historical Data & Migration Requirements

- Historical attendance and office staff data from **Apr–Nov 2026** must be imported from Excel (`Staff Attendance details 26-27.xlsx` and Office Staff sheet) prior to go-live (`09-data-import-plan.md`).
- Imported records must be tagged `source = IMPORTED`, marked as lacking photo proof, and reconciled 100% against Excel `days` and `wage` cells before production commit (`09-data-import-plan.md` §4–5).

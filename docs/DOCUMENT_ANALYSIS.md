# Document Analysis — Uploaded Reference Materials

> **Purpose:** Complete inventory, purpose, key contents, dependencies, and detected gaps/conflicts across all uploaded documents in `/Users/suvrasamir/Downloads/mb-constructions-docs`.  
> **Total Files Analyzed:** 16 files (14 numbered specification documents `00`–`13`, `README.md`, and `diagrams.html`).

---

## 1. Document Inventory & Summary

| # | File | Purpose & Context | Key Extracted Information |
|---|---|---|---|
| — | [README.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/README.md) | Master index and quick-reference summary of the build documentation (v1.0, 26 Nov 2026). | Summarizes 14 docs, key client decisions (MB Constructions, owner-only money approval, 5 active sites, Android only, integer paise, AWS Mumbai), and 3 top blocking open questions. |
| 00 | [00-business-analysis.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/00-business-analysis.md) | Current-state operational analysis and evidence audit from client artifacts. | Documents current telecom tower lifecycle (survey → 20–25 day build / dismantling), evidence from 5 scanned vouchers/estimates (Soumya Sahoo estimate ₹10,150; Vouchers 11082, 11083, 15225, 15235) and 2 Excel screens (Sep-26 labour, Oct-26 office staff), and problem-to-solution mapping across Phases 1–3. |
| 01 | [01-PRD.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/01-PRD.md) | Product Requirements Document defining goals, personas, scope, and 33 features (F1–F33). | Defines 7 KPI targets, confirmed client facts (26 Nov 2026), 8 personas (Owner, Accounts, PM, Supervisor, Office Staff, Vendor, Labour Contractor, Telecom Operator), P0/P1/P2 feature priorities with user stories and acceptance criteria, NFR summary, and assumptions. |
| 02 | [02-technical-architecture.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/02-technical-architecture.md) | Proposed system architecture, tech stack, monorepo structure, and engineering conventions. | Proposes NestJS + PostgreSQL 16/PostGIS + Redis/BullMQ + S3 (`ap-south-1`), Flutter Android app, Next.js 15 web/portals, AWS Rekognition, Textract/Document AI, FCM/MSG91/SES, and cross-cutting guards/interceptors (Idempotency, Audit, Money in paise, IST dates). |
| 03 | [03-data-model.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/03-data-model.md) | Logical/physical relational database schema design (PostgreSQL 16 + PostGIS). | Defines UUIDv7 client-generated IDs, optimistic locking (`version`), insert-only ledger/money tables, 40+ tables across 8 domains (Identity, Places/Projects, Media, Workers/Labour, Estimates/Cash, Vendors/Purchase/Invoices, Controls, Workflow/Audit), 11 enums, and key indexes. |
| 04 | [04-api-spec.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/04-api-spec.md) | REST API contract (`/api/v1`) organized by domain module. | Defines JSON conventions, `Idempotency-Key`, optimistic concurrency (`409 VERSION_CONFLICT`), RFC 7807 errors, rate limits, ~80+ endpoints with role-based access (`O, A, P, S, F, V, C`), and sample request/error payloads. |
| 05 | [05-backend-flows.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/05-backend-flows.md) | Detailed backend workflows, state machines, algorithms, jobs, and domain events. | Covers OTP & MFA auth flows, offline sync push/pull protocol, media SHA-256/pHash/geofence pipeline, survey-to-project state machine, face-match attendance & wage math, allowance budget/draw/forecast, estimate-advance-expense-ledger flow, 3-way match algorithm, 15 notification events, 7 cron jobs, and 17 error codes. |
| 06 | [06-mobile-app-spec.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/06-mobile-app-spec.md) | Flutter Android Field App functional and UI specification. | Specifies offline-first principles, ≤3-tap flows, in-app camera with watermarking & mock-GPS blocking, navigation map (`Today`, `Sites`, `Cash`, `More`, `Approvals`), 14 screen specs, Drift + SQLCipher local DB, sync engine backoff, Odia/Hindi/English l10n, and testing checklist. |
| 07 | [07-web-app-spec.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/07-web-app-spec.md) | Next.js Web App & Portals functional and UI specification. | Defines route map for `/(admin)`, `/vendor`, `/contractor`, and `/api/session/*` cookie proxy; detailed specs for Dashboard, Approvals (keyboard shortcuts, bulk approve), Site 11-tab page, Attendance Grid, Cash, Labour Bills, Purchase/Invoices, Flags, Analysis, Reports, Imports, Settings, and Vendor/Contractor portals. |
| 08 | [08-bill-checks-rules.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/08-bill-checks-rules.md) | Red-flag rules engine specification (19 rules across Phases 1–3). | Details 19 rules (`NO_ESTIMATE`, `OVER_ESTIMATE`, `NO_BILL_PHOTO`, `CASH_OVER_PETTY`, `DUPLICATE_EXPENSE`, `NON_WORK_IN_WORK_ACCOUNT`, `LABOUR_ABOVE_ATTENDANCE`, `ATTENDANCE_DUPLICATE_PLACE`, `HIGH_MANUAL_ATTENDANCE`, `PHOTO_OFF_SITE`, `PHOTO_REUSED`, `MOCK_LOCATION`, `LATE_UPLOAD`, `DUPLICATE_INVOICE`, `THREE_WAY_MISMATCH`, `RATE_ABOVE_AGREED`, `QTY_ABOVE_BOQ`, `RATE_ABOVE_DISTRICT_MEDIAN`, `COST_OUTLIER`), 6 worked math examples, flag lifecycle, and shadow mode. |
| 09 | [09-data-import-plan.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/09-data-import-plan.md) | Historical Excel data migration plan (Apr–Nov 2026). | Defines parsing rules for `Staff Attendance details 26-27.xlsx` and the Office Staff sheet, normalization/fuzzy matching for places/workers/activities, mandatory wage reconciliation (`days × rate`), commit rules (`IMPORTED`, no photo proof), and 6-step onboarding plan. |
| 10 | [10-security-and-nfr.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/10-security-and-nfr.md) | Security, DPDP Act 2023 privacy, data integrity, performance, and testing NFRs. | Specifies TLS 1.2+, cert pinning, device binding, RBAC, S3 Object Lock, SQLCipher, DPDP face consent & 30-day deletion on exit, capacity targets (500 photos/day, <300ms API reads, <30s face match, <30MB APK), 99.5% uptime, RPO ≤5m / RTO ≤4h, observability, and testing pyramid. |
| 11 | [11-roadmap-and-sprints.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/11-roadmap-and-sprints.md) | Phased delivery roadmap and 12 two-week sprint plan (30 weeks). | Breaks delivery into Phase 0 (Wks 1–2), Phase 1 Core Control (Sprints S1–S5, Wks 3–12), Pilot (Wks 13–16), Rollout (Wks 16–17), Phase 2 Material/Vendors (Sprints S6–S9, Wks 17–24), and Phase 3 Intelligence (Sprints S10–S12, Wks 25–30), with exit gates and DoD. |
| 12 | [12-open-questions.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/12-open-questions.md) | Confirmed client decisions (D1–D6), open questions (Q1–Q11), and project risks. | Records 6 confirmed facts, 11 unanswered questions (Excel files, half-day/overtime, dismantling stages, ₹540 vs ₹600 rates, BOQ data, pilot sites, user counts, Tally export, service budgets, petty cash limit, contractor-as-worker), and 7 risks with mitigations. |
| 13 | [13-diagrams.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/13-diagrams.md) | 29 Mermaid diagrams covering architecture, mobile UI, web UI, and state machines. | Visualizes system context, containers, backend modules, AWS deployment, offline sync, photo pipeline, 10 mobile UI flows, 8 web UI flows, and 5 entity state machines. |
| — | [diagrams.html](file:///Users/suvrasamir/Downloads/mb-constructions-docs/diagrams.html) | Standalone HTML page rendering the 29 Mermaid diagrams from `13-diagrams.md`. | Contains identical Mermaid diagram definitions styled for browser viewing; no unique functional requirements. |

---

## 2. Cross-Document Traceability & Dependencies

```mermaid
flowchart LR
  D00[00-business-analysis] --> D01[01-PRD]
  D01 --> D03[03-data-model]
  D01 --> D04[04-api-spec]
  D01 --> D06[06-mobile-app-spec]
  D01 --> D07[07-web-app-spec]
  D01 --> D08[08-bill-checks-rules]
  D03 & D04 --> D05[05-backend-flows]
  D00 & D03 --> D09[09-data-import-plan]
  D01 & D02 --> D10[10-security-and-nfr]
  D01 & D08 & D09 --> D11[11-roadmap-and-sprints]
  D00 & D01 --> D12[12-open-questions]
  D02 & D05 & D06 & D07 --> D13[13-diagrams]
```

---

## 3. Detected Conflicts, Ambiguities & Incomplete Areas

1. **Company Name Spelling:** User prompt refers to "MB Construction", whereas `README.md`, `01-PRD.md`, and `12-open-questions.md` (D1) explicitly confirm **MB Constructions** (plural).
2. **PM Role Scope vs. Optionality:** `01-PRD.md` §4 marks Project Manager as `(optional)` and states PM "cannot approve money". However, `04-api-spec.md` grants PM (`P`) write access to create places, projects, Day-0 setup, surveys, contractors, workers, progress, and material requests. Confirmation is needed on whether a PM will actually be hired/used at launch.
3. **Cash Advance > Petty Limit Workflow Ambiguity:** `01-PRD.md` F10 states Accounts *records* an advance paid, while `05-backend-flows.md` §7.2 states *"CASH and amount > petty limit → needs owner approval first."* It is unclear whether Accounts submits a *request* for cash advance before handing over cash, or records it and holds posting until Owner approves.
4. **Pending Client Confirmations Blocking Design:**
   - **Half-day & Overtime (`01-PRD.md` F5, `05-backend-flows.md` §5.3, `12-open-questions.md` Q2):** `HALF_DAY` is in the DB enum and wage formula (`0.5`), but explicitly marked pending confirmation; overtime is unmodelled.
   - **Dismantling Stages (`01-PRD.md` F2, `12-open-questions.md` Q3):** Tentative stages listed, but actual workflow and removed-material store/sale handling are unconfirmed.
   - **Day Rate Discrepancy (`00-business-analysis.md`, `12-open-questions.md` Q4):** ₹540/day in Excel vs. ₹600/day in Soumya Sahoo's estimate sheet.
   - **Contractor as Worker (`12-open-questions.md` Q11):** Contractor Gouranga Ojha appears in the labour attendance Excel; unclear if contractors also work on-site as daily-wage labourers.
5. **Supervisor Ledger "Provisional" Balance:** `06-mobile-app-spec.md` §4.10 states the supervisor's balance card updates immediately (provisional) upon submitting an expense and is confirmed on approval, whereas `05-backend-flows.md` §7.3 states ledger entries are only posted on Owner approval. The UI must clearly separate *provisional/pending* spend from *posted* ledger balance.
6. **Vendor Invoice Uploader:** `07-web-app-spec.md` §4.13 focuses on Vendor uploading invoices via `/vendor`, while `04-api-spec.md` (`POST /invoices`) and `06-mobile-app-spec.md` §4.12 also allow Supervisors (`S`) and Accounts (`A`) to upload/photograph vendor invoices if the vendor does not use the portal.
7. **Missing Source Data for Phase 0:** Actual `.xlsx` files, vendor master list, rate sheets, and engineer BOQ quantities have not yet been provided (only photos of 5 vouchers and 2 Excel screens were reviewed).

# Development Phases & Execution Sequence

> **Primary Sources:** `11-roadmap-and-sprints.md`, `09-data-import-plan.md`, `OPEN_QUESTIONS.md`, `DECISION_REGISTER.md`

---

## 1. Phase-by-Phase Roadmap & Gate Criteria

| Phase | Timeline | Scope & Key Deliverables | Entry / Exit Gate |
|---|---|---|---|
| **Phase 0: Discovery, Setup & Import Prep** | Weeks 1–2 | • Resolve `Q1`–`Q4`, `Q7`, `Q9`–`Q11`, `AMB-01`–`AMB-04`.<br>• Collect `.xlsx` files & run import parser dry-run.<br>• Clickable Figma (Field App + Web Dashboard/Approvals).<br>• Monorepo, CI, Terraform staging infra (`ap-south-1`), MSG91 DLT registration, Prisma schema v1 + OpenAPI lock.<br>• Validate Flutter + ML Kit + SQLCipher on 2 GB RAM Android device. | **Exit:** Owner signs off Figma screens, `DECISION_REGISTER.md`, and schema v1; `.xlsx` files received. |
| **Phase 1: Core Control (Sprints S1–S5)** | Weeks 3–12 | • **S1 (Wks 3–4):** Auth (OTP, TOTP, device binding), users, places/projects, media presign/pipeline, sync skeleton, Flutter shell + l10n (`or/hi/en`).<br>• **S2 (Wks 5–6):** Surveys + PDF, workers + face enrolment, rate cards, stage templates, Day-0 setup.<br>• **S3 (Wks 7–8):** Attendance sessions + Rekognition job, 23:59 day lock, wages, staff log, allowance, daily progress.<br>• **S4 (Wks 9–10):** Estimates, Approval Inbox, advances, expenses (≤ 3 taps), insert-only ledger, Phase-1 red flags, notifications, Dashboard v1.<br>• **S5 (Wks 11–12):** Labour bills + contractor accounts, Excel/PDF exports, Phase 0 Excel import commit, low-end phone optimization, UAT. | **Exit:** UAT passed on staging with Owner + 2 supervisors; historical data reconciled 100%. |
| **Pilot & Full Rollout** | Weeks 13–17 | • 4-week live pilot on 1–2 sites (`Q6`) with in-person Odia training & 1-page guides.<br>• Parallel Excel run for 1 month-end to verify wage sheet parity.<br>• Tune face threshold (0.90), geofence (200 m), GPS accuracy (50 m).<br>• Rollout to all active sites; Owner stops paying WhatsApp bills. | **Exit:** Attendance accuracy ≥ 95%; daily field use on all active tower sites. |
| **Phase 2: Materials & Vendors (Sprints S6–S9)** | Weeks 17–24 | • **S6:** Vendor master, items, material requests, locked-rate POs + PDF.<br>• **S7:** Site delivery proof (app) + Vendor Portal (`/vendor` POs & invoice upload).<br>• **S8:** OCR integration, immutable invoice versions, 3-way match, payments, optional Contractor Portal (`/contractor`), Tally export (`Q8`).<br>• **S9:** Phase-2 red flags, vendor statements, UAT. | **Exit:** 1 month of vendor invoices paid exclusively via 3-way match. |
| **Phase 3: Intelligence (Sprints S10–S12)** | Weeks 25–30 | • **S10:** BOQ standards (`Q5` or derived), `QTY_ABOVE_BOQ`, district price observations & medians.<br>• **S11:** Full P&L analytics, site/vendor/contractor comparisons, money-held-back reporting, weekly Mon 8 AM summary.<br>• **S12:** Performance polish, handover docs, admin training. | **Exit:** BOQ + district benchmarks live; full analysis used by Owner. |

---

## 2. Recommended First Implementation Sequence (Sprint 1–2 Priority)

Once Phase 0 gates are cleared, implementation should proceed strictly in dependency order:
1. **Core Platform & Auth (`S1`):** Monorepo + `packages/shared` Zod schemas → Prisma v1 migrations → `auth` (OTP + TOTP + device binding) + `users` + `audit` → `media` (S3 presign + `media.process`) → `sync` skeleton + Flutter Drift/SQLCipher shell.
2. **Site & Workforce Foundations (`S2`):** `places` + `projects` + `surveys` (with operator PDF) → `workers` (with DPDP consent + Rekognition face enrolment) → `rate-cards`.
3. **Daily Field Loop (`S3`–`S4`):** `attendance` + `staff-log` + `allowance` + `progress` → `estimates` + `cash` (advances, expenses, insert-only ledger) + `approvals` + Phase-1 `flags`.
4. **Closing & Migration (`S5`):** `labour-bills` + `reports` (Excel wage sheet) + `imports` commit.

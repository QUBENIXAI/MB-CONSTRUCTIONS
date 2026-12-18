# Requirement Traceability Matrix — MB Constructions ERP

> **Purpose:** Maps every documented Business Requirement (`BR-*`), Functional Requirement (`FR-*` / `F1`–`F33`), and Non-Functional Requirement (`NFR-*`) to its source document(s), module(s), priority, and **current validation status**.  
> **Classification:** Strictly separated into **(1) Confirmed Requirements**, **(2) Recommended Requirements**, **(3) Pending Client Decisions**, and **(4) Future-Phase Requirements**.

---

## 1. Confirmed Requirements (Phase 0 & Phase 1 — P0)

These requirements are explicitly documented and supported by confirmed client decisions (`D1`–`D6` in `12-open-questions.md`, `01-PRD.md` §3).

| Req ID | Feature / Requirement Summary | Module(s) | Priority | Source Document(s) | Status |
|---|---|---|---|---|---|
| **BR-GOV-01 / FR-AUTH-05** | Owner is the sole approver of money at any amount; server-side RBAC + no self-approval | `auth`, `approvals` | P0 | `01-PRD.md` §3 & F1, `12-open-questions.md` D2 | Confirmed |
| **FR-AUTH-01 / 02** | Field app Phone + 6-digit OTP login with single-device binding & Owner reset | `auth`, `users` | P0 | `01-PRD.md` F1, `05-backend-flows.md` §1.1 | Confirmed |
| **FR-AUTH-03 / 04** | Web Email + Password (`argon2id`) + TOTP MFA; httpOnly cookies; rotating refresh tokens | `auth` | P0 | `01-PRD.md` F1, `05-backend-flows.md` §1.2, `10-security-and-nfr.md` | Confirmed |
| **BR-SITE-01 / 02 / FR-PROJ-01** | Places (`TOWER_SITE`, `STORE`, `OFFICE`); soft warning on 6th active tower site | `places` | P0 | `01-PRD.md` F2, `12-open-questions.md` D3 | Confirmed |
| **FR-PROJ-02** | `NEW_TOWER` projects (~20–25 days, 11 stages), Day-0 setup, nightly delay check | `places` | P0 | `01-PRD.md` F2, `05-backend-flows.md` §4 | Confirmed |
| **FR-PROJ-03** | Offline Site Survey (GPS ≤ 50 m, 4–6 in-app photos, checklist), Owner decision, operator PDF | `surveys`, `reports` | P0 | `01-PRD.md` F3, `06-mobile-app-spec.md` §4.4 | Confirmed |
| **FR-PROJ-04** | Daily progress (stage, 2–3 photos, voice/text note), planned vs. actual timeline | `progress` | P0 | `01-PRD.md` F7, `06-mobile-app-spec.md` §4.8 | Confirmed |
| **FR-SYNC-01 / 02 / 03** | Android offline-first app (Drift/SQLCipher, outbox, UUIDv7, Idempotency-Key), in-app watermarked camera, SHA-256 + pHash + geofence pipeline | `media`, `sync`, `flags` | P0 | `02-technical-architecture.md`, `05-backend-flows.md` §2–3, `06-mobile-app-spec.md` §4.3/5/6 | Confirmed |
| **FR-ATT-01** | Worker & staff registry (`LABOUR`, `OFFICE_STAFF`), DPDP consent, 3 face photos, duplicate check, effective-dated rate history | `workers` | P0 | `01-PRD.md` F4, `06-mobile-app-spec.md` §4.5, `10-security-and-nfr.md` §2 | Confirmed |
| **FR-ATT-02** | ≤ 3-tap group-photo labour attendance inside geofence, server face match (0.90), manual tick with reason, 1 record/worker/day, 23:59 IST lock | `attendance` | P0 | `01-PRD.md` F5, `05-backend-flows.md` §5.1, `06-mobile-app-spec.md` §4.6 | Confirmed |
| **FR-ATT-03** | Office staff daily log ("My Day": place + activity + photo at tower site) | `staff-log`, `attendance` | P0 | `01-PRD.md` F6, `05-backend-flows.md` §5.2 | Confirmed |
| **FR-ATT-04** | Base wage math (`Σ present days × effective rate`) + Excel-layout monthly grid & wage sheet export | `attendance`, `labour-bills`, `reports` | P0 | `01-PRD.md` F5 & F14, `05-backend-flows.md` §5.3 | Confirmed |
| **FR-FIN-01** | Company/site Rate Cards + Supervisor next-day Estimates + Owner approve/edit/reject | `rate-cards`, `estimates` | P0 | `01-PRD.md` F8–F9, `05-backend-flows.md` §7.1 | Confirmed |
| **FR-FIN-02** | Accounts records advances (UPI/Bank/Cash) against approved estimates; push + SMS to supervisor | `cash`, `notifications` | P0 | `01-PRD.md` F10, `05-backend-flows.md` §7.2 | Confirmed |
| **FR-FIN-03** | ≤ 3-tap Expenses against estimate line (or unplanned + reason), bill photo, `NON_WORK` category | `cash`, `flags` | P0 | `01-PRD.md` F11, `06-mobile-app-spec.md` §4.10 | Confirmed |
| **FR-FIN-04** | Insert-only Supervisor Cash Ledger (`ledger_entries`), settlements, Owner-only reversals, nightly reconciliation | `cash`, `audit` | P0 | `01-PRD.md` F12, `03-data-model.md` §5, `05-backend-flows.md` §7.4–7.5 | Confirmed |
| **FR-FIN-05** | Day-0 Food & Transport Allowance budgets + daily attendance-driven draws + over-budget alert | `allowance`, `attendance` | P0 | `01-PRD.md` F13, `05-backend-flows.md` §6 | Confirmed |
| **FR-FIN-06** | Contractor Labour Bills (generated vs. claimed), `LABOUR_ABOVE_ATTENDANCE`, typed contractor entries (`NON_WORK` isolated) | `labour-bills`, `flags` | P0 | `01-PRD.md` F14, `05-backend-flows.md` §8 | Confirmed |
| **FR-CTL-01 (P1 rules)** | 13 Phase-1 Red-Flag rules (`NO_ESTIMATE`, `OVER_ESTIMATE`, `NO_BILL_PHOTO`, `DUPLICATE_EXPENSE`, `NON_WORK_IN_WORK_ACCOUNT`, `LABOUR_ABOVE_ATTENDANCE`, `ATTENDANCE_DUPLICATE_PLACE`, `HIGH_MANUAL_ATTENDANCE`, `PHOTO_OFF_SITE`, `PHOTO_REUSED`, `MOCK_LOCATION`, `LATE_UPLOAD`, plus `CASH_OVER_PETTY`) | `flags`, `approvals` | P0 | `01-PRD.md` F24, `08-bill-checks-rules.md` | Confirmed (threshold `CASH_OVER_PETTY` pending `Q10`) |
| **FR-CTL-02** | Owner Dashboard + Map, Approval Inbox (bulk approve unflagged), 11-tab Project Page, Basic Analysis & Reports, Audit Trail (`F32`), Odia/Hindi/English Field App (`F33`) | `analytics`, `approvals`, `reports`, `audit`, `notifications` | P0 | `01-PRD.md` F25–F33, `07-web-app-spec.md` | Confirmed |
| **NFR-SEC / DPDP / PERF / AVAIL** | TLS 1.2+, AWS `ap-south-1` residency, S3 Object Lock, DPDP 30-day face deletion, API p95 < 300ms/600ms, face match < 30s, Android 8+ 2GB RAM, APK < 30MB, 99.5% uptime, PITR 35d (RPO ≤ 5m, RTO ≤ 4h) | Cross-cutting | P0 | `10-security-and-nfr.md` §1–6 | Confirmed |

---

## 2. Recommended Requirements (`[Recommendation]`)

These items are **not** yet approved business requirements; they are proposed resolutions to ambiguities (`DECISION_REGISTER.md`) or architectural safeguards (`TECHNICAL_CONSIDERATIONS.md`).

| Req ID | Recommended Requirement | Related Module(s) | Priority | Source | Status |
|---|---|---|---|---|---|
| **REC-01** | Route `CASH` advances > petty-cash limit through `PENDING_APPROVAL` before posting to `ledger_entries` (`AMB-01`) | `cash`, `approvals` | P0 | `DECISION_REGISTER.md` AMB-01 | Recommended (awaiting sign-off) |
| **REC-02** | Keep `PM` role optional, scoped to `user_places`, with operational write access and zero financial approval (`AMB-02`) | `auth`, `places`, `workers` | P0 | `DECISION_REGISTER.md` AMB-02 | Recommended (awaiting sign-off) |
| **REC-03** | Show **Official Balance** and **Pending Approval** separately on Supervisor mobile Cash card (`AMB-03`) | `cash` (Mobile UI) | P0 | `DECISION_REGISTER.md` AMB-03 | Recommended (awaiting sign-off) |
| **REC-04** | Standardize company name as **MB Constructions** on all PDF letterheads and PO headers (`AMB-04`) | `reports`, `purchase` | P0 | `DECISION_REGISTER.md` AMB-04 | Recommended (awaiting sign-off) |
| **REC-05** | Defer `/contractor` portal UI decision to Phase 1 Pilot while keeping API scoping ready (`AMB-05`) | `contractor` portal | P1 | `DECISION_REGISTER.md` AMB-05 | Recommended (awaiting sign-off) |
| **REC-06** | Route field-photographed vendor invoices to Accounts on Web for OCR line verification (`AMB-06`) | `invoices` | P1 | `DECISION_REGISTER.md` AMB-06 | Recommended (awaiting sign-off) |
| **REC-07** | Validate Flutter + ML Kit + SQLCipher on a 2 GB RAM Android device and start MSG91 DLT registration in Phase 0 | `mobile`, `notifications` | P0 | `RISK_REGISTER.md` R8/R9, `TECHNICAL_CONSIDERATIONS.md` §4 | Recommended |

---

## 3. Pending Client Decisions

These requirements cannot be finalized or built until the client answers the corresponding questionnaire items (`CLIENT_CLARIFICATION_QUESTIONNAIRE.md`).

| Req ID | Requirement / Decision Area | Module(s) | Priority | Blocking Question | Source |
|---|---|---|---|---|---|
| **PND-01** | Historical Excel Import (Apr–Nov 2026) parsing, mapping, and wage reconciliation | `imports` | P0 (Phase 0) | `Q1` (Actual `.xlsx` files needed) | `09-data-import-plan.md`, `12-open-questions.md` |
| **PND-02** | `HALF_DAY` (0.5×) and Overtime wage calculation rules | `attendance`, `labour-bills` | P0 (Sprint 3) | `Q2` (Half-day / overtime confirmation) | `01-PRD.md` F5, `05-backend-flows.md` §5.3 |
| **PND-03** | `DISMANTLING` project stage template & removed-material store/sale flow | `places`, `cash` | P0 (Sprint 2) | `Q3` (Dismantling stages & materials) | `01-PRD.md` F2, `12-open-questions.md` |
| **PND-04** | Labour day-rate model (₹540 vs. ₹600 — worker vs. skill vs. site vs. time) | `workers`, `rate-cards` | P0 (Sprint 2) | `Q4` (Reason for rate difference) | `00-business-analysis.md`, `12-open-questions.md` |
| **PND-05** | User headcount & device binding count | `users`, `auth` | P0 (Phase 0) | `Q7` (Office & field user counts) | `12-open-questions.md` |
| **PND-06** | External paid services budget sign-off (Rekognition, OCR, SMS, Maps) | `media`, `notifications` | P0 (Phase 0) | `Q9` (Budget confirmation) | `10-security-and-nfr.md` §7, `12-open-questions.md` |
| **PND-07** | Petty-cash limit threshold (assumed ₹5,000) | `cash`, `flags`, `settings` | P0 (Sprint 4) | `Q10` (Confirm limit) | `08-bill-checks-rules.md`, `12-open-questions.md` |
| **PND-08** | Contractor-as-worker dual linkage (e.g., Gouranga Ojha in attendance sheet) | `workers`, `contractors` | P0 (Sprint 2) | `Q11` (Confirm contractor on-site work) | `12-open-questions.md` |
| **PND-09** | Pilot site & supervisor selection | Rollout | P0 (Pilot) | `Q6` (1–2 sites + supervisors) | `11-roadmap-and-sprints.md`, `12-open-questions.md` |

---

## 4. Future-Phase Requirements (Phase 2 — P1 & Phase 3 — P2)

These requirements are scoped for post-Pilot phases (`01-PRD.md` §6, `11-roadmap-and-sprints.md`).

| Req ID | Feature / Requirement Summary | Module(s) | Priority / Phase | Source Document(s) | Validation Status |
|---|---|---|---|---|---|
| **FR-PRO-01 (F15–F16)** | Vendor Master (GSTIN, PAN, encrypted bank, agreed rates), Material Requests, Locked-Rate POs (`MB/PO/YYYY-YY/NNNN`) + PO PDF | `vendors`, `purchase`, `reports` | P1 (Phase 2, S6) | `01-PRD.md` F15–F16, `03-data-model.md` §6 | Scoped for Phase 2 |
| **FR-PRO-02 (F17)** | Site Delivery Proof (partial/full `qty_received`, challan no., geotagged challan + material photos) | `purchase`, `media` | P1 (Phase 2, S7) | `01-PRD.md` F17, `06-mobile-app-spec.md` §4.12 | Scoped for Phase 2 |
| **FR-PRO-03 (F18)** | Vendor Portal (`/vendor` OTP login, POs, OCR-prefilled invoice upload, duplicate block, immutable versions) | `invoices`, `auth` | P1 (Phase 2, S7–S8) | `01-PRD.md` F18, `07-web-app-spec.md` §4.13 | Scoped for Phase 2 |
| **FR-PRO-04 (F19)** | Automated Three-Way Match (PO vs. Delivery vs. Invoice; 0% rate, 2% qty tolerance) + `THREE_WAY_MISMATCH`, `DUPLICATE_INVOICE`, `RATE_ABOVE_AGREED` flags | `invoices`, `flags` | P1 (Phase 2, S8–S9) | `01-PRD.md` F19, `05-backend-flows.md` §9, `08-bill-checks-rules.md` | Scoped for Phase 2 |
| **FR-PRO-05 (F20)** | Accounts Payment Recording (Bank/UPI + UTR allocations) & Vendor payment status | `invoices`, `labour-bills` | P1 (Phase 2, S8) | `01-PRD.md` F20, `04-api-spec.md` | Scoped for Phase 2 |
| **F21** | Contractor Read-Only Portal (`/contractor` OTP login, own workers' attendance grid & bills) | `attendance`, `labour-bills` | P1 (Phase 2, S8 — Optional) | `01-PRD.md` F21, `07-web-app-spec.md` §4.14 | Optional (`AMB-05`) |
| **Q8** | Accounting software export (e.g., Tally export format) | `reports` | P1 (Phase 2) | `12-open-questions.md` Q8 | Pending `Q8` |
| **F22** | BOQ Standards per tower type + `QTY_ABOVE_BOQ` (>10%) flag | `flags`, `analytics` | P2 (Phase 3, S10) | `01-PRD.md` F22, `08-bill-checks-rules.md` | Pending `Q5` (or derived) |
| **F23** | District Rate Benchmarks (price observations, nightly medians) + `RATE_ABOVE_DISTRICT_MEDIAN` (>15%) & `COST_OUTLIER` flags | `flags`, `analytics` | P2 (Phase 3, S10–S11) | `01-PRD.md` F23, `08-bill-checks-rules.md` | Scoped for Phase 3 |
| **F28–F29 (Full)** | Full P&L / Profit per tower, cross-site/vendor/contractor comparisons, money-held-back reporting, Weekly Mon 8 AM IST summary | `analytics`, `reports` | P2 (Phase 3, S11) | `01-PRD.md` F28–F29, `07-web-app-spec.md` §4.9 | Scoped for Phase 3 |

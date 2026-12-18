# Open Questions, Ambiguities & Risks

> **Purpose:** Consolidated register of unanswered client questions, conflicting/ambiguous requirements, and operational risks identified across all 16 documents.  
> **Primary Sources:** `12-open-questions.md`, `00-business-analysis.md`, `01-PRD.md`, `04-api-spec.md`, `05-backend-flows.md`, `09-data-import-plan.md`

---

## 1. Documented Open Questions from Client (`12-open-questions.md`)

| ID | Question | Impact / Why It Matters | Blocks |
|---|---|---|---|
| **Q1** | Provide the actual `.xlsx` files (`Staff Attendance details 26-27.xlsx`, office staff sheet), plus vendor list and rate sheets. | Import parser and wage reconciliation cannot run from screen photos. | Phase 0 Import |
| **Q2** | Is there **half-day or overtime** pay, or is it always `full days × rate`? | Determines whether `HALF_DAY` (0.5×) and overtime fields are active in attendance and wage math. | Sprint 3 (Wages) |
| **Q3** | How do **dismantling** jobs run (stages, typical days, and do removed materials go to store and get sold)? | Defines `DISMANTLING` stage template and material return/sale workflow. | Sprint 2 (Stage Templates) |
| **Q4** | Why do labour day rates differ (`₹540` in Excel vs. `₹600` on Soumya Sahoo's estimate sheet)? | Clarifies if rates vary by worker, skill, site, or changed over time. | Sprint 2 (Rate Cards / Workers) |
| **Q5** | Provide standard material quantities (BOQ) per tower type from company engineer. | Enables `QTY_ABOVE_BOQ` red-flag checks from day one of Phase 3 (otherwise derived from completed sites). | Phase 3 (BOQ Checks) |
| **Q6** | Which 1–2 sites and supervisors will participate in the 4-week pilot? | Required for training schedule, Odia onboarding, and rollout planning. | Pilot (Weeks 13–16) |
| **Q7** | Exact headcount of office users (Owner, Accounts, any PM) and supervisors? | Determines user setup, device binding count, and TOTP onboarding. | Phase 0 |
| **Q8** | Which accounting software is used (Tally?) and what export format is expected? | Defines Phase 2/accounting export format. | Phase 2 |
| **Q9** | Confirm budget approval for paid cloud/external services (AWS Rekognition, OCR, MSG91 SMS, Google Maps). | Needed before provisioning production external service accounts. | Phase 0 |
| **Q10** | Confirm the petty-cash limit for cash advances (currently assumed `₹5,000`). | Governs `CASH_OVER_PETTY` red-flag threshold and Owner approval trigger. | Sprint 4 |
| **Q11** | Is the labour contractor (e.g., Gouranga Ojha) also a daily-wage worker on site? (He appears in the attendance Excel). | Determines whether a contractor user can also be linked to a `workers` record. | Sprint 2 |

---

## 2. Additional Conflicts & Ambiguities Detected During Analysis

| ID | Finding | Source Conflict / Gap | Clarification Needed |
|---|---|---|---|
| **AMB-01** | **Cash Advance > Petty Limit Workflow** | `01-PRD.md` F10 says Accounts *records advance paid*, whereas `05-backend-flows.md` §7.2 says *"CASH and amount > petty limit → needs owner approval first."* | Should Accounts submit a *request* for Owner approval before paying cash > ₹5,000, or record it as `PENDING` until Owner approves? |
| **AMB-02** | **PM Role Necessity & Write Scope** | `01-PRD.md` §4 lists PM as `(optional)`, while `04-api-spec.md` grants PM write access for Day-0 setup, places, workers, and material requests. | Confirm if a PM role will exist at launch, and whether PM has global or site-scoped access. |
| **AMB-03** | **Provisional Balance on Supervisor App** | `06-mobile-app-spec.md` §4.10 says the balance card updates immediately (provisional) on expense save, while `05-backend-flows.md` §7.3 posts to `ledger_entries` only after Owner approval. | `[Recommendation]` Display **Posted Balance** and **Pending Approval** separately so supervisors never confuse unapproved spend with settled cash. |
| **AMB-04** | **Company Name Formatting** | Prompt states `MB Construction`, while `README.md` and `12-open-questions.md` D1 confirm `MB Constructions`. | Confirm exact legal name for PDF letterheads and PO headers (`MB Constructions`). |
| **AMB-05** | **Contractor Portal Adoption** | `01-PRD.md` F21 & `07-web-app-spec.md` §4.14 mark Contractor Portal as `(optional)`. | Confirm whether contractors will actually use `/contractor` in Phase 2 or rely on Accounts-printed PDFs. |
| **AMB-06** | **Vendor Invoice Upload by Supervisors** | `07-web-app-spec.md` §4.13 focuses on Vendors uploading via `/vendor`, while `04-api-spec.md` and `06-mobile-app-spec.md` §4.12 allow Supervisors/Accounts to upload vendor invoices. | Confirm who handles OCR line verification when a Supervisor photographs a vendor invoice in the field. |

---

## 3. Identified Risks & Mitigations (`12-open-questions.md`)

| Risk | Impact | Documented Mitigation |
|---|---|---|
| **Face match weak in harsh light, helmets, or group photos** | Incorrect or missed attendance | Individual-shot fallback, manual tick with mandatory reason, tune similarity threshold (0.90) during pilot. |
| **Supervisor resistance to new app** | Continued use of WhatsApp & paper | Odia UI, ≤ 3-tap daily flows, in-person training + printed 1-page guide, Owner stops paying WhatsApp bills after pilot. |
| **Multi-day cellular network dead zones** | Delayed server visibility | Offline-first Drift DB + outbox; SMS fallback for critical alerts. |
| **GPS spoofing / photo reuse** | Fake attendance or expense proof | In-app camera only (no gallery), `isMocked` block, PostGIS geofence check, SHA-256 + perceptual hash (`pHash`) duplicate detection. |
| **Biometric (face) data privacy** | DPDP Act 2023 non-compliance | Recorded consent in local language, templates only, 30-day deletion on worker deactivation. |
| **Missing engineer BOQ data** | Phase 3 BOQ checks delayed | Derive baseline BOQ standards from completed sites' actual consumption. |
| **Messy historical Excel data** | Delayed Phase 0 import | Interactive mapping UI (`/imports`), alias memory, and mandatory wage reconciliation with Owner before commit. |

# Decision Register — Ambiguities & Conflicts

> **Purpose:** Documents all 6 ambiguities/conflicts (`AMB-01`–`AMB-06`) uncovered during cross-document analysis.  
> **Important:** Recommended resolutions are explicitly labeled as `[Recommendation]` and **must not** be treated as approved requirements until signed off by the Client.

---

## AMB-01: Cash Advance Above Petty-Cash Limit Workflow

| Attribute | Details |
|---|---|
| **Conflicting Sources** | • [01-PRD.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/01-PRD.md) (F10): *"Accounts records advance paid (amount, mode UPI/bank/cash, reference/UTR, date)... Cash advances above the petty-cash limit (setting, default ₹5,000) are flagged."*<br>• [05-backend-flows.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/05-backend-flows.md) (§7.2): *"Accounts POST /advances... CASH and amount > petty limit → needs owner approval first."*<br>• [13-diagrams.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/13-diagrams.md) (C6): *"Cash above ₹5,000? → yes → Needs owner approval → Advance posted."* |
| **Description of Conflict** | It is ambiguous whether Accounts records a cash advance > ₹5,000 *after* physically handing over cash (and it sits pending/flagged in the ledger), or whether Accounts must submit a *request* for Owner approval *before* paying out cash > ₹5,000. |
| **`[Recommendation]` Proposed Resolution** | `[Recommendation]` When Accounts selects `mode = CASH` and `amount > petty_limit`, the system creates the advance in `PENDING_APPROVAL` status (does **not** post to `ledger_entries` yet), raises `CASH_OVER_PETTY`, and routes it to the Owner's Approval Inbox. Once Owner approves, it posts to `ledger_entries` and notifies the Supervisor. *(Alternative: encourage UPI/Bank for > ₹5,000, which posts immediately against approved estimates without extra approval).* |
| **Client Approval** | `[ ] Approved` &nbsp; `[ ] Rejected` &nbsp; `[ ] Modified` <br>**Approved By:** `________________` &nbsp; **Date:** `__________` <br>**Client Notes:** `________________________________________` |

---

## AMB-02: Project Manager (PM) Role Necessity & Write Permissions

| Attribute | Details |
|---|---|
| **Conflicting Sources** | • [01-PRD.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/01-PRD.md) (§4): Lists Project Manager as `Project manager (optional)` — *"Review and recommend; cannot approve money."*<br>• [04-api-spec.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/04-api-spec.md): Grants `PM` (`P`) write permissions on `POST/PATCH /places`, `POST /projects`, `POST /projects/{id}/day0`, `PATCH /projects/{id}/stages/{stageId}`, `POST /contractors`, `POST /workers`, `POST /projects/{id}/progress`, and `POST /material-requests`.<br>• [06-mobile-app-spec.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/06-mobile-app-spec.md) (§4.13): Gives PM a view-only `Approvals` tab. |
| **Description of Conflict** | The PRD treats PM as an optional, review-only role, whereas the API spec grants PM broad operational write access (including Day-0 setup and contractor/worker creation). Additionally, it is unclear if PM is scoped to specific sites (`user_places`) or global. |
| **`[Recommendation]` Proposed Resolution** | `[Recommendation]` Keep the `PM` role in RBAC as optional (only created if/when MB Constructions hires or designates a PM). Scope PM to assigned `user_places` (or all sites if designated), retain operational write access (Day-0, progress, material requests) as specified in `04-api-spec.md`, and strictly block all financial approvals (`OWNER` only). |
| **Client Approval** | `[ ] Approved` &nbsp; `[ ] Rejected` &nbsp; `[ ] Modified` <br>**Approved By:** `________________` &nbsp; **Date:** `__________` <br>**Client Notes:** `________________________________________` |

---

## AMB-03: Provisional vs. Posted Supervisor Cash Balance Display

| Attribute | Details |
|---|---|
| **Conflicting Sources** | • [06-mobile-app-spec.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/06-mobile-app-spec.md) (§4.10): *"Balance card updates immediately (provisional) and is confirmed when approved."*<br>• [05-backend-flows.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/05-backend-flows.md) (§7.3): *"Nothing posts to a ledger without approval... on approve: ledger_entries(type=EXPENSE, -amount)."* |
| **Description of Conflict** | Showing a single "provisional" balance on the mobile app when expenses are submitted could confuse supervisors into thinking unapproved or rejected expenses have already been deducted from their official cash-in-hand balance. |
| **`[Recommendation]` Proposed Resolution** | `[Recommendation]` Display **two distinct figures** on the Supervisor Cash card: (1) **Official Balance** (computed strictly from approved `ledger_entries`), and (2) **Pending Approval** (sum of `SUBMITTED` expenses not yet decided by Owner), with a clear label. Never deduct unapproved expenses from the official ledger balance. |
| **Client Approval** | `[ ] Approved` &nbsp; `[ ] Rejected` &nbsp; `[ ] Modified` <br>**Approved By:** `________________` &nbsp; **Date:** `__________` <br>**Client Notes:** `________________________________________` |

---

## AMB-04: Legal Company Name Formatting ("MB Construction" vs. "MB Constructions")

| Attribute | Details |
|---|---|
| **Conflicting Sources** | • Project Brief / Prompt: Refers to **MB Construction**.<br>• [README.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/README.md), [01-PRD.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/01-PRD.md) (§3), [12-open-questions.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/12-open-questions.md) (D1): Confirm **MB Constructions** (plural), noting old stationery printed "S.B Construction" is not used. |
| **Description of Conflict** | Minor naming inconsistency between singular and plural forms; exact legal name is needed for PDF letterheads (Site Survey PDF, PO PDF, Wage Sheets). |
| **`[Recommendation]` Proposed Resolution** | `[Recommendation]` Standardize on **MB Constructions** across all UI, PDF letterheads, and PO numbering (`MB/PO/YYYY-YY/NNNN`), per client decision `D1` in `12-open-questions.md`. |
| **Client Approval** | `[ ] Approved` &nbsp; `[ ] Rejected` &nbsp; `[ ] Modified` <br>**Approved By:** `________________` &nbsp; **Date:** `__________` <br>**Client Notes:** `________________________________________` |

---

## AMB-05: Contractor Portal Adoption (Phase 2)

| Attribute | Details |
|---|---|
| **Conflicting Sources** | • [01-PRD.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/01-PRD.md) (§4 & F21) and [07-web-app-spec.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/07-web-app-spec.md) (§4.14): Mark the Contractor Portal (`/contractor`) as `(optional)`.<br>• [04-api-spec.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/04-api-spec.md) & [11-roadmap-and-sprints.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/11-roadmap-and-sprints.md) (Sprint 8): Include `/contractor` endpoints and build scope in Phase 2. |
| **Description of Conflict** | Unclear whether labour contractors will actually log into a web portal in Phase 2, or whether Accounts exporting/sharing PDF labour bills and attendance grids is sufficient. |
| **`[Recommendation]` Proposed Resolution** | `[Recommendation]` Defer final build of the `/contractor` UI until Phase 2 kickoff (Week 17). Keep `CONTRACTOR` role/scoping in the API design, and confirm during the Phase 1 Pilot whether contractors want self-service portal access. |
| **Client Approval** | `[ ] Approved` &nbsp; `[ ] Rejected` &nbsp; `[ ] Modified` <br>**Approved By:** `________________` &nbsp; **Date:** `__________` <br>**Client Notes:** `________________________________________` |

---

## AMB-06: Field-Uploaded Vendor Invoices (Phase 2)

| Attribute | Details |
|---|---|
| **Conflicting Sources** | • [07-web-app-spec.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/07-web-app-spec.md) (§4.13): Describes Vendors uploading invoices via `/vendor`, with OCR prefill and line confirmation.<br>• [04-api-spec.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/04-api-spec.md) (`POST /invoices`) & [06-mobile-app-spec.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/06-mobile-app-spec.md) (§4.12): Also allow Supervisors (`S`) and Accounts (`A`) to photograph/upload vendor invoices if the vendor does not use the portal. |
| **Description of Conflict** | When a Supervisor photographs a vendor invoice in the field app (`06-mobile-app-spec.md` §4.12), it is unclear whether the Supervisor is expected to verify OCR-extracted line items on a small phone screen or if Accounts reviews/confirms the lines on Web before running the 3-way match. |
| **`[Recommendation]` Proposed Resolution** | `[Recommendation]` Allow Supervisors to capture and submit the invoice photo with minimal fields (PO + photo + invoice no./total if visible), and route OCR line-item verification to **Accounts** on the Web App before triggering the 3-way match. |
| **Client Approval** | `[ ] Approved` &nbsp; `[ ] Rejected` &nbsp; `[ ] Modified` <br>**Approved By:** `________________` &nbsp; **Date:** `__________` <br>**Client Notes:** `________________________________________` |

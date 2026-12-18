# Business Workflows — MB Constructions ERP

> **Primary Sources:** `00-business-analysis.md`, `01-PRD.md`, `05-backend-flows.md`, `06-mobile-app-spec.md`, `07-web-app-spec.md`, `08-bill-checks-rules.md`, `13-diagrams.md`

---

## Workflow 1: Site Survey → Project Activation (Day-0 Setup)

- **Starting Point:** Telecom operator (e.g., Airtel) awards a tower location; Supervisor visits the proposed site (`00-business-analysis.md`, `01-PRD.md` F2–F3).
- **Responsible Person:** Supervisor (capture & submit) → Owner (decision) → Owner or PM (Day-0 setup).
- **Actions Performed & Data Recorded:**
  1. Supervisor opens Field App (`Sites → + New site`), enters operator, district, block, village, tower type, operator site ID (`place` + `project` created in `SURVEY` status).
  2. Supervisor stands at proposed tower point and captures GPS (must have accuracy ≤ 50 m).
  3. Supervisor captures 4–6 in-app photos (N, E, S, W, access road, other) and completes checklist (road access, soil type, power line distance, water source, nearby structures, dos/don'ts, risks).
  4. Supervisor submits (queued offline if no signal).
  5. Owner reviews survey with map pin and photos; decides `APPROVE`, `REWORK` (with comment), or `DROP`.
  6. On `APPROVE`, Owner/PM performs **Day-0 Setup**: sets `day0_date`, planned days (default 25), crew size, allowance rates, stage template, and assigned supervisors. System checks active `TOWER_SITE` count (warns on 6th).
- **Status Changes:** `SURVEY` → `SURVEY_SUBMITTED` → (`REWORK` ↔ `SURVEY_SUBMITTED` | `DROPPED` | `APPROVED`) → `IN_PROGRESS` → `COMPLETED` → `CLOSED`.
- **Notifications & Reports:** Push + in-app alert to Owner on submit; push to Supervisor on decision; `report.surveyPdf` worker generates operator-ready PDF on approval.

```mermaid
flowchart LR
  A["Supervisor: Survey<br/>GPS <= 50m, 4-6 photos, checklist"] -->|Submit| B["SURVEY_SUBMITTED"]
  B -->|Owner: Rework| C["REWORK (to Supervisor)"]
  C -->|Resubmit| B
  B -->|Owner: Drop| D["DROPPED"]
  B -->|Owner: Approve| E["APPROVED + Survey PDF"]
  E -->|Owner/PM: Day-0 Setup| F["IN_PROGRESS<br/>(Stages + Allowance Budget)"]
```

---

## Workflow 2: Daily Labour Attendance, Wage Calculation & Allowance Draw

- **Starting Point:** Morning muster at an active site (`01-PRD.md` F5, `05-backend-flows.md` §5, `06-mobile-app-spec.md` §4.6).
- **Responsible Person:** Supervisor (photo capture & unmatched resolution) → System/Worker (face match & 23:59 IST lock) → Owner (post-lock edits only).
- **Actions Performed & Data Recorded:**
  1. Supervisor taps `Attendance` (Tap 1), stands inside site geofence (default 200 m), takes 1–n group/individual photos (Tap 2, ML Kit counts faces), taps `Done` (Tap 3).
  2. Session queues offline as `PROVISIONAL`; on sync, `attendance.match` job calls AWS Rekognition `SearchFacesByImage`.
  3. Faces ≥ threshold (default 0.90) are marked `PRESENT` with `source = FACE`, activity (defaulting to today's stage), and effective `day_rate_paise` snapshot.
  4. Unmatched faces are pushed back to Supervisor to manually tick a worker with a mandatory reason (`MANUAL`), or mark "not our worker".
  5. If a worker is already `PRESENT` at another place that day, first record is kept and `ATTENDANCE_DUPLICATE_PLACE` flag is raised.
  6. At **23:59 IST**, `attendance.dayLock` job marks unseen registered crew `ABSENT`, sets `locked = true`, computes `wage = rate × factor`, and inserts `allowance_draws` (`present_count × allowance_rate`).
- **Approval Process:** No approval needed before 23:59 IST lock (though `HIGH_MANUAL_ATTENDANCE` >20% flags for visibility); any edit after 23:59 IST lock requires Owner approval.
- **Status Changes:** `PROVISIONAL` → `MATCHING` → `PRESENT` / `UNMATCHED` (→ `PRESENT` or `ABSENT`) → `LOCKED`.
- **Notifications & Reports:** Push to Supervisor ("14 present, 2 unmatched"); alert to Owner at 12:00 IST if an active site has no attendance; `allowance.overBudget` alert if 7-day forecast exceeds budget; feeds Monthly Wage Sheet & Attendance Grid exports.

```mermaid
flowchart TB
  S1["Supervisor: Group Photo<br/>(In-app, inside geofence)"] --> S2["Session Queued (PROVISIONAL)"]
  S2 --> S3["BullMQ + Rekognition Face Match"]
  S3 -->|Score >= 0.90| P["PRESENT (FACE)"]
  S3 -->|Unmatched| U["Supervisor Manual Tick + Reason"]
  U --> PM["PRESENT (MANUAL)"]
  P & PM --> L["23:59 IST Day Lock<br/>Unseen -> ABSENT | Wages + Allowance Draw"]
  L -->|Edit Needed| OA["Owner Approval Required"]
```

---

## Workflow 3: Estimate → Advance → Expense → Supervisor Cash Ledger

- **Starting Point:** Supervisor plans next day's site spend (`01-PRD.md` F9–F12, `05-backend-flows.md` §7, `13-diagrams.md` B6–B7).
- **Responsible Person:** Supervisor (estimate & expenses) → Owner (approvals & reversals) → Accounts (advances & settlements).
- **Actions Performed & Data Recorded:**
  1. **Estimate:** Supervisor creates next-day estimate from Rate Card items (auto-calculated total) and submits (`DRAFT` → `SUBMITTED`).
  2. **Estimate Approval:** Owner approves or edits line quantities (`APPROVED` / `PARTLY_APPROVED` / `REJECTED`).
  3. **Advance:** Accounts records advance paid (UPI/Bank/Cash + UTR/ref) against approved estimates (`suggested = Σ approved estimates − positive supervisor balance`). *(Note: Cash > ₹5,000 petty limit requires Owner approval).* Posts `+amount` (`ADVANCE`) to `ledger_entries`.
  4. **Expense:** Supervisor records spend in ≤ 3 taps: selects approved estimate line (or `UNPLANNED` + reason), enters amount & payee, takes bill photo (or "no bill" reason), plus material photo if variable material.
  5. **Rules Check & Approval:** Sync rules (`NO_ESTIMATE`, `OVER_ESTIMATE`, `NO_BILL_PHOTO`, `DUPLICATE_EXPENSE`, `NON_WORK_IN_WORK_ACCOUNT`) and async media rules (`PHOTO_REUSED`, `PHOTO_OFF_SITE`, `MOCK_LOCATION`) evaluate the expense. Unflagged items can be bulk-approved by Owner; flagged items require individual Owner review.
  6. **Ledger & Settlement:** On Owner approval, `ledger_entries` records `−amount` (`EXPENSE`), `estimate_lines.spent_paise` increments, and material items log a `price_observations` row. Positive balance reduces next advance; negative balance ("owed to supervisor") queues for Accounts `SETTLEMENT_TO_SUPERVISOR`. Corrections are only via Owner `REVERSAL`.
- **Notifications & Reports:** Push to Owner on estimate/flagged expense; push + SMS to Supervisor on advance paid or estimate/expense rejection; Ledger Statement PDF/Excel.

```mermaid
flowchart LR
  E1["Supervisor: Estimate"] -->|Submit| E2["Owner: Approve/Edit"]
  E2 -->|Unlocks Advance| A1["Accounts: Record Advance<br/>(+Ledger Credit)"]
  A1 --> EX1["Supervisor: Expense + Bill Photo"]
  EX1 --> R1["Rules Engine<br/>(Sync + Async Flags)"]
  R1 -->|No Flags| O1["Owner: Bulk/Single Approve"]
  R1 -->|Flagged| O2["Owner: Individual Review"]
  O1 & O2 -->|Approved| L1["Insert-Only Ledger Debit<br/>(-Amount)"]
```

---

## Workflow 4: Contractor Labour Bills & Monthly Wage Sheet

- **Starting Point:** End of billing period or month-end (`01-PRD.md` F14, `05-backend-flows.md` §8, `13-diagrams.md` C5).
- **Responsible Person:** Accounts (generate, enter claims, pay) → Owner (approve).
- **Actions Performed & Data Recorded:**
  1. Accounts generates a labour bill for a contractor (or direct workers) and date range (`POST /labour-bills/generate`). System sums `present days × effective rate` per worker per site.
  2. Accounts optionally enters the contractor's claimed bill amount (`claimed_paise`) and photo.
  3. If `claimed_paise > generated_paise` (or per-worker days claimed > attended), system raises `LABOUR_ABOVE_ATTENDANCE` (HIGH) with per-worker diff.
  4. Separate contractor entries (`ADVANCE`, `DEDUCTION`, `NON_WORK` like rod sale/puja) are recorded; `NON_WORK` is excluded from labour cost and raises info flag `NON_WORK_IN_WORK_ACCOUNT`.
  5. Accounts submits bill to Owner. Owner approves (or rejects).
  6. Accounts records payment (Bank/UPI + UTR) → bill status becomes `PAID`, visible in Contractor Portal (Phase 2).
- **Outputs:** Approved `labour_bills`, `contractor_entries`, Monthly Wage Sheet Excel export matching existing layout.

---

## Workflow 5: Procurement, Delivery, Invoice & Three-Way Match (Phase 2)

- **Starting Point:** Site needs fixed/vendor-supplied materials (`01-PRD.md` F16–F20, `05-backend-flows.md` §9, `13-diagrams.md` C7).
- **Responsible Person:** Supervisor/PM (request & delivery) → Owner (PO & held invoice decision) → Vendor (invoice upload) → Accounts (payment).
- **Actions Performed & Data Recorded:**
  1. **Material Request → PO:** Supervisor/PM submits `material_requests` (vendor + items + qty). Owner approves & converts to `purchase_orders` (`MB/PO/YYYY-YY/NNNN`) with rates locked from Vendor Master.
  2. **Delivery Proof:** Supervisor receives material on site, records `qty_received`, challan number, and geotagged photos of challan + material inside geofence (`ISSUED` → `PARTLY_DELIVERED` / `DELIVERED`).
  3. **Invoice Upload:** Vendor logs into `/vendor` (OTP) and uploads invoice PDF/photo (or Supervisor/Accounts uploads). OCR prefills invoice no., date, GSTIN, and lines. Duplicate invoice numbers per vendor are blocked (`DUPLICATE_INVOICE`).
  4. **Three-Way Match:** System compares PO vs. Delivery vs. Invoice per line (`rate tolerance = 0%`, `qty tolerance = 2%`).
     - Pass → `READY_TO_PAY`.
     - Fail → `HELD` + `THREE_WAY_MISMATCH` flag → Owner accepts (→ `READY_TO_PAY`) or rejects (→ `REJECTED`, vendor may upload new immutable version).
  5. **Payment:** Accounts records Bank/UPI payment with UTR → `PAID` (PO moves to `CLOSED` when all delivered & paid).
- **Notifications:** Push/email on PO issued, invoice uploaded/held/paid.

```mermaid
flowchart LR
  MR["Supervisor/PM:<br/>Material Request"] -->|Owner Approves| PO["PO Issued<br/>(Rate Locked)"]
  PO --> DEL["Supervisor:<br/>Delivery Proof + Challan"]
  PO --> INV["Vendor:<br/>Upload Invoice (OCR)"]
  DEL & INV --> M3["3-Way Match<br/>(0% Rate, 2% Qty)"]
  M3 -->|Pass| RTP["READY_TO_PAY"]
  M3 -->|Fail| HLD["HELD + Flag -> Owner"]
  HLD -->|Accept| RTP
  HLD -->|Reject| REJ["REJECTED (New Version)"]
  RTP -->|Accounts Pays UTR| PAID["PAID"]
```

---

## Workflow 6: Red-Flag Lifecycle & Resolution

- **Starting Point:** Any expense, media, attendance session, labour bill, or invoice triggers a sync/async/batch rule (`08-bill-checks-rules.md`, `13-diagrams.md` D5).
- **Responsible Person:** System (raises flag with evidence & `amount_at_risk_paise`) → Owner (resolves).
- **Status Changes:**
  - `OPEN` → `ACCEPTED` (Owner pays anyway, with mandatory note).
  - `OPEN` → `REJECTED` (Owner refuses to pay; counts toward "money held back").
  - `OPEN` → `AUTO_CLEARED` (source record corrected or deleted before approval).
- **Outcome:** Prevents bulk approval while `OPEN`; feeds monthly Money Held Back analytics and Flags Report.

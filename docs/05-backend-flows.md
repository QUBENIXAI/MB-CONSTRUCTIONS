# 05 — Backend Flows, State Machines and Jobs

Every money flow follows the same pattern: **record with proof → rules check → owner approves → ledger entry**. Nothing posts to a ledger without approval, and nothing approved is edited — only reversed.

---

## 1. Authentication flows

### 1.1 Field user (OTP)
```mermaid
sequenceDiagram
  participant App as Field app
  participant API
  participant SMS
  App->>API: POST /auth/otp/request {phone}
  API->>API: rate limit (3 / 15 min), user exists & active?
  API->>SMS: send 6-digit OTP (DLT template)
  App->>API: POST /auth/otp/verify {phone, code, deviceId, fcmToken}
  API->>API: check hash, attempts ≤ 5, expiry 5 min
  API->>API: device binding: same device or none bound? else 403 DEVICE_NOT_BOUND
  API-->>App: {accessToken 15m, refreshToken 30d, user, places}
```
Refresh: `POST /auth/refresh` rotates the refresh token (family-based reuse detection: a reused old token revokes the family).

### 1.2 Office user (web)
Email + password (argon2id) → TOTP code → tokens set as httpOnly cookies by Next.js route handler. 5 failed logins → 15 min lock.

---

## 2. Offline sync

### 2.1 Push (device → server)
1. Device writes record to local Drift table + `outbox` row `{id, entity, op, payload, mediaIds, attempts, createdAt}`.
2. Sync worker (workmanager, every 15 min when online + on app open + on connectivity regained):
   1. Upload pending media first: `POST /media/upload-url` → PUT to S3 → `POST /media/{id}/complete {sha256, lat, lng, accuracy, capturedAt, isMock}`.
   2. Then `POST /sync/push` with up to 50 outbox items, each with its client `id` and an `idempotencyKey`.
3. Server processes each item in its own transaction; returns per-item result `{id, status: OK|CONFLICT|REJECTED, serverVersion, error}`.
4. Device marks OK items done; REJECTED shown to the user with reason; CONFLICT → pull latest and show.

### 2.2 Pull (server → device)
`GET /sync/pull?since=<cursor>` returns changed rows for: my places, projects, stages, workers at my places, rates, rate cards, activities, my estimates/expenses/ledger, approvals decided, notifications. Cursor = server timestamp + id. Pages of 500.

### 2.3 Rules
- Most field records are **create-only** (attendance session, expense, progress, delivery) → no conflicts.
- Edits allowed only while status is DRAFT/SUBMITTED; server wins on conflict.
- Device time is never trusted alone: server stores `received_at` and an estimated capture time using the device's clock offset measured at each sync.

---

## 3. Media pipeline

```mermaid
flowchart LR
  A[complete media] --> B[compute sha256 server-side<br/>compare with device hash]
  B --> C[thumbnail + strip EXIF to separate column]
  C --> D[perceptual hash pHash]
  D --> E{duplicate?<br/>sha256 equal or<br/>pHash distance ≤ 6}
  E -- yes --> F[flag PHOTO_REUSED]
  E -- no --> G[distance to place<br/>PostGIS ST_Distance]
  G --> H{> geofence?}
  H -- yes --> I[flag PHOTO_OFF_SITE]
  H -- no --> J[status VERIFIED]
  F --> J
  I --> J
```
Job: `media.process` (BullMQ, concurrency 4).

---

## 4. Site survey → project

State machine (`projects.status`):
```
SURVEY --submit--> SURVEY_SUBMITTED --approve--> APPROVED --day0--> IN_PROGRESS --complete--> COMPLETED --close--> CLOSED
                     |--rework--> REWORK --submit--> SURVEY_SUBMITTED
                     |--drop--> DROPPED
```
- `submit`: needs geotag (accuracy ≤ 50 m), 4–6 photos, checklist complete. Emits `survey.submitted` → notify owner (push + in-app with map pin).
- `approve`: owner only. Emits `survey.approved` → job `report.surveyPdf` generates PDF.
- `day0` (owner/PM): sets day0_date, crew size, allowance, stages from template, supervisors. Check active tower sites < `sites.maxActiveTower` (warn on 6th).
- `complete`: all stages DONE or owner override. `close`: all bills paid, ledger for project settled.
- Nightly job `projects.delayCheck` (00:30 IST): sets `is_delayed`, emits `project.delayed` once per stage.

---

## 5. Attendance

### 5.1 Daily labour attendance
```mermaid
sequenceDiagram
  participant S as Supervisor app
  participant API
  participant W as Worker (job)
  participant R as Rekognition
  S->>S: capture 1..n photos in-app, inside geofence, ML Kit counts faces
  S->>API: POST /places/{id}/attendance-sessions {id, date, mediaIds} (via sync)
  API->>API: create session QUEUED, provisional records if supervisor ticked
  API->>W: enqueue attendance.match(sessionId)
  W->>R: SearchFacesByImage per detected face (collection = company)
  R-->>W: faceId + similarity
  W->>W: map faceId→worker, ≥ threshold → PRESENT, else UNMATCHED
  W->>API: upsert attendance_records (one per worker/day), snapshot day_rate
  W->>API: emit attendance.matched → push to supervisor "14 present, 2 unmatched"
  S->>API: PATCH /attendance-records/{id} {status, reason} for unmatched (MANUAL)
```
Rules:
- Unique (worker, date): if a worker is already PRESENT at another place that day → keep first, raise `ATTENDANCE_DUPLICATE_PLACE` flag.
- Registered crew at the place not seen in any photo by day lock → ABSENT.
- `attendance.dayLock` job at 23:59 IST: sets `locked=true`, computes wages (`wage = rate × factor`), creates `allowance_draws`, emits `attendance.closed`.
- Changes after lock → approval request to owner.

### 5.2 Office staff log
`POST /staff-log {date, placeId, activityId, note, mediaId?}` → attendance_record with source STAFF_LOG, status OFFICE or PRESENT (site) or NO_WORK. Photo required when at a tower site.

### 5.3 Wage calculation (matches their Excel `=days*540`)
```
wage(worker, period) = Σ over days in period of rate_effective(worker, day) × factor(status)
factor: PRESENT = 1, HALF_DAY = 0.5 (pending confirmation), others = 0
```
Overtime: not modelled until client confirms.

---

## 6. Allowance

On `day0`: `budget = crew_size × planned_days × rate` per allowance type.
On `attendance.closed(place, date)`: `draw = present_count × rate`; insert `allowance_draws`.
Forecast: `spent_so_far + (avg_present_last_7 × rate × remaining_days)` > budget → `allowance.overBudget` alert (once per 3 days).

Test fixtures: 20 × 25 × ₹200 = ₹1,00,000; day 4 with 18 present = ₹3,600 drawn, ₹400 saved.

---

## 7. Estimate → advance → expense → ledger

### 7.1 Estimate
```
DRAFT --submit--> SUBMITTED --approve--> APPROVED
                           \--approve with edits--> PARTLY_APPROVED
                           \--reject--> REJECTED
DRAFT/SUBMITTED --cancel--> CANCELLED
```
- Submit: totals recomputed server-side from lines (never trust client totals). Emits `estimate.submitted` → approval created → owner notified.
- Approve: owner only (`approval.ownerOnly`). Sets approved_qty/amount per line.

### 7.2 Advance
Accounts `POST /advances {supervisorId, estimateIds, amount, mode, reference, paidOn}`.
- Suggested amount = Σ approved estimate totals − current supervisor balance (if positive).
- CASH and amount > petty limit → needs owner approval first.
- Posts `ledger_entries(type=ADVANCE, +amount)`; push to supervisor.

### 7.3 Expense
Supervisor `POST /expenses` (via sync) → rules engine (sync checks) → approval → on approve: `ledger_entries(type=EXPENSE, −amount)`, `estimate_lines.spent_paise += amount`, `price_observations` insert for material categories.
Reject → no ledger entry; supervisor notified with reason.

### 7.4 Settlement
- Balance > 0 (supervisor holds company cash): next advance is reduced, or `RETURN_BY_SUPERVISOR` entry.
- Balance < 0 (company owes supervisor, e.g. voucher 11083 "to be received"): appears in accounts queue; payment records `SETTLEMENT_TO_SUPERVISOR`.

### 7.5 Corrections
Approved entries are never updated. `POST /ledger/{id}/reverse {reason}` (owner) inserts an opposite entry with `reverses_id`.

---

## 8. Labour bills and contractor accounts

1. `POST /labour-bills/generate {contractorId|null, from, to}` → for each worker of contractor: days present per place, rate snapshot, amount → bill DRAFT.
2. Accounts can attach contractor's claimed amount (`claimed_paise`) + photo. If claimed > generated → flag `LABOUR_ABOVE_ATTENDANCE` with per-worker diff.
3. Owner approves → `contractor_entries(BILL_GENERATED)`.
4. Advances, deductions and NON_WORK items (rod sale, puja) are separate typed entries; NON_WORK never adds to labour cost and raises `NON_WORK_IN_WORK_ACCOUNT` (info level) for visibility.
5. Payment → `payments` + allocation → bill PAID.

Monthly wage sheet: `GET /reports/wage-sheet?month=2026-11` → Excel in their layout.

---

## 9. Purchase → delivery → invoice → match → payment (Phase 2)

```
material_request: SUBMITTED --approve--> APPROVED --convert--> CONVERTED (PO created)
purchase_order:   ISSUED --delivery--> PARTLY_DELIVERED --all delivered--> DELIVERED --invoices paid--> CLOSED
invoice:          RECEIVED --OCR+match--> READY_TO_PAY | HELD --owner accepts--> READY_TO_PAY --payment--> PAID
                  HELD --owner rejects--> REJECTED   (vendor may upload new version → RECEIVED)
```
Match algorithm per invoice line:
```
po_line = linked PO line (by item)
delivered = Σ delivery_lines.qty_received for po_line
invoiced_total = Σ invoiced qty for po_line across all non-rejected invoices
rate_ok  = invoice.rate ≤ po_line.rate × (1 + tol_rate)          # tol_rate = 0
qty_ok   = invoiced_total ≤ delivered × (1 + tol_qty)              # tol_qty = 0.02
            and invoiced_total ≤ po_line.qty × (1 + tol_qty)
PASS if all lines rate_ok and qty_ok, else FAIL with per-line details
```
Duplicate check: unique (vendor, invoice_no) + same vendor/amount/date fuzzy check.

---

## 10. Rules engine (bill checks)

- Interface: `Rule { code; appliesTo: EntityType[]; mode: 'SYNC'|'ASYNC'; evaluate(ctx): FlagResult[] }`.
- SYNC rules run inside the submit transaction (cheap: estimate, duplicates, category). ASYNC rules run in job `flags.evaluate` after media processing (photo, BOQ, benchmark).
- Each flag stores evidence + `amount_at_risk_paise`.
- Any open flag forces the item to the owner (already owner-only) and blocks bulk approve.
- Full rule list: `08-bill-checks-rules.md`.

---

## 11. Domain events and notifications

| Event | Notifies | Channel |
|---|---|---|
| survey.submitted | Owner | push + in-app |
| survey.decided | Supervisor | push |
| estimate.submitted | Owner | push + in-app |
| estimate.decided | Supervisor | push (+SMS if rejected) |
| advance.recorded | Supervisor | push + SMS |
| expense.submitted (flagged) | Owner | push |
| expense.decided | Supervisor | push |
| attendance.matched | Supervisor | push |
| attendance.closed | — | triggers allowance + wages |
| flag.raised (HIGH) | Owner | push |
| project.delayed | Owner, PM | push |
| allowance.overBudget | Owner | push |
| invoice.uploaded / held / paid | Owner / Vendor | push / email |
| report.ready | Requester | in-app + email |
| weekly.summary | Owner | email + push (Mon 08:00 IST) |

## 12. Scheduled jobs

| Job | Schedule (IST) | Does |
|---|---|---|
| attendance.dayLock | 23:59 daily | lock day, wages, allowance draws, mark absentees |
| projects.delayCheck | 00:30 daily | delay flags |
| flags.benchmarkRefresh | 01:00 daily | recompute district medians |
| ledger.reconcile | 02:00 daily | verify balances = Σ entries; alert on mismatch |
| reports.weeklySummary | Mon 08:00 | owner summary |
| media.orphanCleanup | Sun 03:00 | delete uploaded-but-never-linked media > 7 days (not locked) |
| backups.verify | 1st of month | restore test to staging |

## 13. Error codes (stable, used by apps)

`OUTSIDE_GEOFENCE`, `GPS_INACCURATE`, `MOCK_LOCATION`, `ESTIMATE_REQUIRED`, `OVER_ESTIMATE_REASON_REQUIRED`, `BILL_PHOTO_REQUIRED`, `DUPLICATE_INVOICE`, `ATTENDANCE_LOCKED`, `WORKER_ALREADY_PRESENT`, `DEVICE_NOT_BOUND`, `OTP_INVALID`, `OTP_EXPIRED`, `RATE_LIMITED`, `FORBIDDEN_SCOPE`, `VERSION_CONFLICT`, `MAX_ACTIVE_SITES_WARNING`, `SELF_APPROVAL_NOT_ALLOWED`.

# Complete Feature Inventory — MB Constructions ERP

> **Purpose:** Structured inventory of every module and feature (F1–F33 + Bill Checks) identified across the 16 uploaded documents, organized into the 10 requested categories.  
> **Priorities:** **P0** = Phase 1 (Pilot), **P1** = Phase 2 (Material & Vendors), **P2** = Phase 3 (Intelligence).  
> **Primary Sources:** `01-PRD.md` §6, `04-api-spec.md`, `05-backend-flows.md`, `06-mobile-app-spec.md`, `07-web-app-spec.md`, `08-bill-checks-rules.md`, `09-data-import-plan.md`

---

## 1. Core Modules

### F1. Authentication & User Management (P0)
- **Description:** Passwordless phone + OTP login with single-device binding for field users and portals; email + password + TOTP MFA login for office web users; user/role/site assignment management.
- **Business Purpose:** Prevent unauthorized access, account sharing on field phones, and unauthorized financial approvals.
- **Intended User/Role:** All roles (`OWNER`, `ACCOUNTS`, `PM`, `SUPERVISOR`, `OFFICE_STAFF`, `VENDOR`, `CONTRACTOR`); Owner manages users & device resets.
- **Required Inputs:** Phone number + 6-digit OTP + `deviceId`/`fcmToken` (mobile/portal); Email + password + TOTP code (web); User profile, role, assigned places (admin).
- **Expected Outputs:** Short-lived access token (15m) + rotating refresh token (30d) or httpOnly cookies; device binding record; session revocation within 15m on deactivation.
- **Related Modules:** `auth`, `users`, `places`, `notifications`, `audit`.
- **Dependencies:** SMS Gateway (MSG91 with DLT templates) for OTP; Authenticator app for TOTP.
- **Source Document:** `01-PRD.md` F1, `04-api-spec.md`, `05-backend-flows.md` §1, `10-security-and-nfr.md` §1.

### F32. Audit Trail (P0)
- **Description:** Append-only, monthly-partitioned audit log capturing every create, update, approve, reject, delete, login, and export event with before/after JSON snapshots.
- **Business Purpose:** Ensure non-repudiation, forensic traceability, and accountability for all operational and financial actions.
- **Intended User/Role:** `OWNER` (views audit history per record); system-captured for all roles.
- **Required Inputs:** Actor ID, device ID, IP address, action type, entity type/ID, before/after state.
- **Expected Outputs:** Immutable `audit_log` records; per-record history timeline in Web UI (`/sites/[id]` History tab, `/audit`).
- **Related Modules:** `audit`, all domain modules.
- **Dependencies:** Prisma/API AuditInterceptor.
- **Source Document:** `01-PRD.md` F32, `02-technical-architecture.md` §4, `03-data-model.md` §8.

### F33. Multi-Language & Field Accessibility (P0)
- **Description:** Switchable Odia, Hindi, and English UI in the Android field app with ≥ 56 dp touch targets, high-contrast theme, icons on every action, and Indian currency formatting (`₹1,00,000`). Web app in English (Odia later if requested).
- **Business Purpose:** Enable fast, error-free adoption by Odia/Hindi-speaking supervisors on low-end Android phones in harsh outdoor sunlight.
- **Intended User/Role:** `SUPERVISOR`, `OFFICE_STAFF` (field app); `OWNER`, `ACCOUNTS`, `PM` (Indian formatting on web).
- **Required Inputs:** User language preference (`or`, `hi`, `en`), localized activity/stage names (`name_en`, `name_or`, `name_hi`).
- **Expected Outputs:** Localized UI strings, bundled Noto Sans Oriya font, `en_IN` currency formatting.
- **Related Modules:** `users`, `places`/`activities`, Field App (`l10n`).
- **Dependencies:** `flutter_localizations`, `intl`, ARB translation files.
- **Source Document:** `01-PRD.md` F33, `06-mobile-app-spec.md` §1 & §8.

### Media Capture, Proof & Offline Sync Engine (P0 — Cross-Cutting Core)
- **Description:** In-app-only camera (no gallery) with GPS accuracy check (≤ 50 m), mock-location blocking, EXIF stripping, server SHA-256 + perceptual hashing (`pHash`), PostGIS geofence distance check, and Drift/SQLCipher local outbox sync.
- **Business Purpose:** Guarantee photo authenticity (prevent reused/off-site/fake-GPS photos) and uninterrupted field operation without cellular signal.
- **Intended User/Role:** `SUPERVISOR`, `OFFICE_STAFF`, `OWNER`, `PM` (field app); `VENDOR` (invoice upload).
- **Required Inputs:** Camera capture, device GPS coordinates + accuracy + `isMocked`, client-generated UUIDv7, `Idempotency-Key`.
- **Expected Outputs:** Watermarked ~300 KB JPEG + 320 px thumbnail in S3 (Object Lock), `media` verification status, `PHOTO_REUSED`/`PHOTO_OFF_SITE`/`MOCK_LOCATION` flags, synced local/server records.
- **Related Modules:** `media`, `sync`, `flags`, `surveys`, `attendance`, `progress`, `cash`, `purchase`.
- **Dependencies:** AWS S3 presigned URLs, Redis/BullMQ (`media.process`), PostGIS.
- **Source Document:** `02-technical-architecture.md`, `03-data-model.md` §3, `05-backend-flows.md` §2–3, `06-mobile-app-spec.md` §4.3 & §6.

---

## 2. Project Management

### F2. Places, Sites & Projects (P0)
- **Description:** Master registry of places (`TOWER_SITE`, `STORE`, `OFFICE`) and projects (`NEW_TOWER` default 25 days, `DISMANTLING`), including Day-0 setup, editable stage templates, and automatic nightly delay detection.
- **Business Purpose:** Track active tower sites (enforcing the 5-active-site soft limit), project lifecycle, and schedule adherence (`Day X of N`).
- **Intended User/Role:** `OWNER`, `PM` (create/Day-0/override stages), `SUPERVISOR` (create `TOWER_SITE` + project during survey), `ACCOUNTS`/`OFFICE_STAFF` (view scoped places).
- **Required Inputs:** Place code, name, type, district, block, village, GPS point, geofence radius (default 200 m), operator, tower type, contract value, planned days, Day-0 setup (`day0Date`, crew size, allowance, supervisors, stage template).
- **Expected Outputs:** Project status flow (`SURVEY` → `SURVEY_SUBMITTED` → `APPROVED` → `IN_PROGRESS` → `COMPLETED` → `CLOSED`, or `REWORK`/`DROPPED`), `is_delayed` flag, `MAX_ACTIVE_SITES_WARNING` on 6th active site.
- **Related Modules:** `places`, `surveys`, `progress`, `allowance`, `dashboard`.
- **Dependencies:** Districts, Operators, Tower Types, Activities, Stage Templates masters.
- **Source Document:** `01-PRD.md` F2, `03-data-model.md` §2, `04-api-spec.md`, `05-backend-flows.md` §4.

### F3. Site Survey (P0)
- **Description:** Offline-capable structured site survey with GPS tower-point capture (≤ 50 m accuracy), 4–6 directional/access photos, and a site checklist, routed to Owner for decision and generating an operator-ready PDF.
- **Business Purpose:** Replace WhatsApp survey messages with standardized, geotagged site feasibility reports for Owner approval and Telecom Operator submission.
- **Intended User/Role:** `SUPERVISOR` (captures & submits), `OWNER` (approves, requests rework, or drops), `PM` (can create/view PDF), `TELECOM OPERATOR` (receives PDF externally).
- **Required Inputs:** Site details, GPS lat/lng (accuracy ≤ 50 m), 4–6 in-app photos, checklist (road access, soil type, power line distance, water source, nearby structures, dos & don'ts, risks).
- **Expected Outputs:** Survey decision (`APPROVE` / `REWORK` / `DROP`), branded survey PDF with letterhead, map snapshot, geotagged photos, and checklist.
- **Related Modules:** `surveys`, `places`, `media`, `reports`, `notifications`.
- **Dependencies:** `places`, `media` (in-app camera), Puppeteer PDF worker, Google Maps.
- **Source Document:** `01-PRD.md` F3, `05-backend-flows.md` §4, `06-mobile-app-spec.md` §4.4.

### F7. Daily Progress Tracking (P0)
- **Description:** Daily stage/activity progress updates with 2–3 geotagged photos and a one-line note (voice-to-text supported), updating a planned vs. actual timeline.
- **Business Purpose:** Give Owner live visual proof of construction stage progress and early warning when stages slip (>0% amber, >20% red).
- **Intended User/Role:** `SUPERVISOR`, `PM` (create), `OWNER` (views timeline, comments on entries).
- **Required Inputs:** Project, business date, activity/stage, 2–3 geotagged photos, text/voice note.
- **Expected Outputs:** `progress_entries` record, updated stage timeline bars, amber/red delay indicators, Owner comments.
- **Related Modules:** `progress`, `places`, `media`, `comments`, `dashboard`.
- **Dependencies:** `places`/`project_stages`, `media`.
- **Source Document:** `01-PRD.md` F7, `04-api-spec.md`, `06-mobile-app-spec.md` §4.8.

---

## 3. Supervisor Operations

*(Note: Surveys F3, Daily Progress F7, Photo Attendance F5, Estimates F9, Expenses F11, and Delivery Proof F17 are also daily supervisor operations; cross-referenced in their respective functional categories.)*

### F6. Office Staff Daily Log ("My Day") (P0)
- **Description:** Daily activity log for office staff (and supervisors) recording place (`TOWER_SITE`, `STORE`, `HO`), activity (e.g., Survey, Layout, Office, No Work), optional note, and a geotagged photo when at a tower site.
- **Business Purpose:** Replace the manual Office Staff Excel sheet, standardize activity naming, and feed actual stage dates per site.
- **Intended User/Role:** `OFFICE_STAFF`, `SUPERVISOR` (create/edit until daily lock); `OWNER`, `ACCOUNTS`, `PM` (view monthly grid).
- **Required Inputs:** Business date, place, activity, note, geotagged photo (required if `place.type == TOWER_SITE`).
- **Expected Outputs:** `attendance_records` row (`source = STAFF_LOG`, no face match), monthly staff grid.
- **Related Modules:** `staff-log`, `attendance`, `places`, `media`.
- **Dependencies:** `places`, `activities`, `media`.
- **Source Document:** `01-PRD.md` F6, `04-api-spec.md`, `05-backend-flows.md` §5.2, `06-mobile-app-spec.md` §4.7.

---

## 4. Administration

### F8. Rate Card Management (P0)
- **Description:** Company-wide and site-level rate cards for standard items (Labour/day, Food/worker/day, Transport/worker/day, Water tanker/day, Bike petrol/day cap) with effective dates and audit history.
- **Business Purpose:** Standardize unit rates used in supervisor estimates and prevent arbitrary rate inflation.
- **Intended User/Role:** `OWNER` (create/edit), all internal roles (read).
- **Required Inputs:** Scope (`COMPANY` or `placeId`), item code, name, UOM, rate (paise), expense category, optional daily cap, effective date.
- **Expected Outputs:** `rate_cards` and `rate_card_items` used to prefill supervisor estimates and worker registration rates.
- **Related Modules:** `rate-cards`, `estimates`, `workers`.
- **Dependencies:** `places`, `audit`.
- **Source Document:** `01-PRD.md` F8, `03-data-model.md` §5, `04-api-spec.md`.

### F26. Approval Inbox (P0)
- **Description:** Unified Owner approval queue aggregating surveys, estimates, expenses, cash advances over petty limit, post-lock attendance changes, labour bills, POs/material requests, and held vendor invoices, with inline proof photos and red-flag evidence.
- **Business Purpose:** Enforce the "Owner is the only approver of money" rule with fast mobile/web triage and bulk approval for clean (unflagged) items.
- **Intended User/Role:** `OWNER` (approve/edit/reject/bulk-approve); `PM` (view-only in mobile app per `06-mobile-app-spec.md` §4.13).
- **Required Inputs:** Decision (`APPROVE`, `EDIT_AND_APPROVE`, `REJECT`), mandatory rejection note, optional line quantity edits.
- **Expected Outputs:** Updated entity status, ledger/bill posting on approval, notifications to requester. Bulk approve blocked if any selected item has open flags.
- **Related Modules:** `approvals`, `flags`, `surveys`, `estimates`, `cash`, `attendance`, `labour-bills`, `purchase`, `invoices`.
- **Dependencies:** All approvable domain modules and `flags`.
- **Source Document:** `01-PRD.md` F26, `04-api-spec.md`, `07-web-app-spec.md` §4.2.

### F31. Historical Excel Data Import (P0 — Phase 0)
- **Description:** Wizard to upload historical Excel workbooks (Apr–Nov 2026 labour attendance and office staff sheets), normalize/fuzzy-match places, workers, and activities, reconcile days & wages against Excel formula cells, and commit as historical records.
- **Business Purpose:** Populate day-one dashboards, worker rate history, and site labour costs while validating system wage math against historical Excel records.
- **Intended User/Role:** `OWNER` (uploads, maps, reconciles, commits), `ACCOUNTS` (assists reconciliation).
- **Required Inputs:** `.xlsx` files, manual mappings for unmatched names/aliases, mismatch acknowledgments.
- **Expected Outputs:** `attendance_records` (`source = IMPORTED`, `locked = true`, labelled "no photo proof"), `worker_rates`, derived `project_stages` actual dates.
- **Related Modules:** `imports`, `workers`, `places`, `attendance`.
- **Dependencies:** `exceljs` parser, actual `.xlsx` files from client (Q1).
- **Source Document:** `01-PRD.md` F31, `07-web-app-spec.md` §4.11, `09-data-import-plan.md`.

---

## 5. Employee / Workforce Management

### F4. Worker & Staff Registry (P0)
- **Description:** Master registry for `LABOUR` and `OFFICE_STAFF` workers with 3 face-enrolment photos, DPDP consent capture, optional contractor/phone/Aadhaar last-4, duplicate face/name warning, and effective-dated rate history.
- **Business Purpose:** Maintain an accurate, consent-backed workforce directory with immutable historical wage rates.
- **Intended User/Role:** `SUPERVISOR`, `PM`, `OWNER` (register workers & upload 3 face photos); `OWNER` (manage day rates); `OWNER`, `PM` (edit status/contractor).
- **Required Inputs:** Name, type, contractor (optional), day rate, phone (optional), Aadhaar last 4 (optional), consent confirmation, 3 face photos (front, left, right with single-face ML Kit check).
- **Expected Outputs:** `workers` record (`W-0001`), Rekognition `face_external_id`, `worker_rates` history, duplicate warning if similar face/name exists.
- **Related Modules:** `workers`, `contractors`, `media`, `attendance`.
- **Dependencies:** AWS Rekognition Collections, Google ML Kit Face Detection (on-device).
- **Source Document:** `01-PRD.md` F4, `03-data-model.md` §4, `06-mobile-app-spec.md` §4.5, `10-security-and-nfr.md` §2.

### F5. Photo Attendance (Labour) (P0)
- **Description:** ≤3-tap group-photo (or individual-photo) attendance inside site geofence, queued offline as provisional, matched server-side against enrolled worker faces, with reasoned manual fallback for unmatched faces, 23:59 IST daily lock, and Excel-layout monthly grid.
- **Business Purpose:** Prove physical presence on site, stop contractors from billing for absent workers, and track workers moving between sites daily.
- **Intended User/Role:** `SUPERVISOR` (captures photos, assigns unmatched faces, edits before lock); `OWNER` (approves post-lock changes); `ACCOUNTS`, `PM`, `CONTRACTOR` (view grid).
- **Required Inputs:** Place ID, business date, 1–n in-app geofenced photos, manual tick reason (for unmatched faces), activity (defaults to today's stage).
- **Expected Outputs:** One `attendance_records` row per worker/day (`PRESENT`, `ABSENT`, `NO_WORK`, `OFFICE`, `HALF_DAY*`, `LEAVE`), wage snapshot, `ATTENDANCE_DUPLICATE_PLACE` / `HIGH_MANUAL_ATTENDANCE` flags, monthly grid.
- **Related Modules:** `attendance`, `workers`, `media`, `allowance`, `labour-bills`, `flags`.
- **Dependencies:** `workers` (face enrolment), AWS Rekognition, `attendance.dayLock` cron job.
- **Source Document:** `01-PRD.md` F5, `05-backend-flows.md` §5, `06-mobile-app-spec.md` §4.6.

---

## 6. Materials & Inventory

### F15. Vendor Master (P1 — Phase 2)
- **Description:** Registry of approved material vendors with GSTIN (format-validated), PAN, address, encrypted bank account/IFSC, UPI, contact details, and effective-dated agreed item rates + GST rates.
- **Business Purpose:** Restrict procurement to vetted vendors and lock agreed unit prices for fixed materials (e.g., steel).
- **Intended User/Role:** `OWNER` (creates/approves/edits vendors & items); `SUPERVISOR`, `PM`, `ACCOUNTS` (read/select approved vendors).
- **Required Inputs:** Vendor KYC/bank details, item master mappings, agreed `rate_paise`, `gst_rate`, effective dates.
- **Expected Outputs:** Approved `vendors` and `vendor_items` catalog.
- **Related Modules:** `vendors`, `purchase`, `invoices`, `flags`.
- **Dependencies:** Material `items` master.
- **Source Document:** `01-PRD.md` F15, `03-data-model.md` §6, `04-api-spec.md`.

### F16. Material Requests & Purchase Orders (P1 — Phase 2)
- **Description:** Workflow where supervisors/PMs request materials from approved vendors, and Owner converts approved requests into auto-numbered Purchase Orders (`MB/PO/2026-27/0001`) with locked rates and generated PO PDFs.
- **Business Purpose:** Control material ordering and lock vendor rates before delivery.
- **Intended User/Role:** `SUPERVISOR`, `PM` (create material request); `OWNER` (approves & converts to PO); `VENDOR` (views PO in portal).
- **Required Inputs:** Project ID, vendor ID, requested items + quantities.
- **Expected Outputs:** `material_requests`, `purchase_orders` (`ISSUED` → `PARTLY_DELIVERED` → `DELIVERED` → `CLOSED`), PO PDF.
- **Related Modules:** `purchase`, `vendors`, `reports`, `notifications`.
- **Dependencies:** `vendors`, `places`/`projects`.
- **Source Document:** `01-PRD.md` F16, `03-data-model.md` §6, `05-backend-flows.md` §9.

### F17. Delivery Proof (P1 — Phase 2)
- **Description:** Site-level recording of material deliveries against an open PO (supporting partial deliveries) with received quantities, challan number, and geotagged photos of both material and challan inside the site geofence.
- **Business Purpose:** Establish independent physical proof of what arrived on site for three-way invoice matching.
- **Intended User/Role:** `SUPERVISOR` (records delivery); `OWNER`, `ACCOUNTS`, `PM`, `VENDOR` (view).
- **Required Inputs:** PO ID, challan number, challan photo, material photos, `qty_received` per PO line.
- **Expected Outputs:** `deliveries` and `delivery_lines` records, updated PO status (`PARTLY_DELIVERED` / `DELIVERED`).
- **Related Modules:** `purchase`, `media`, `invoices`.
- **Dependencies:** `purchase_orders`, `media`.
- **Source Document:** `01-PRD.md` F17, `06-mobile-app-spec.md` §4.12.

### F22. BOQ Standards (P2 — Phase 3)
- **Description:** Standard material quantities (cement bags, chips m³, sand m³, steel kg, water kL) per tower type, seeded by engineers or derived from completed sites, flagging sites exceeding standard by >10%.
- **Business Purpose:** Detect material overconsumption, waste, or pilferage on variable local purchases and fixed materials.
- **Intended User/Role:** `OWNER` (configures BOQ standards, reviews `QTY_ABOVE_BOQ` flags).
- **Required Inputs:** Tower type, item, standard quantity, UOM, tolerance % (default 10%).
- **Expected Outputs:** `boq_standards`, `QTY_ABOVE_BOQ` red flags, BOQ vs. actual bullet charts.
- **Related Modules:** `flags`, `analytics`, `purchase`, `cash`.
- **Dependencies:** Engineer BOQ data (Q5) or completed site actuals; tower types & items masters.
- **Source Document:** `01-PRD.md` F22, `08-bill-checks-rules.md`, `12-open-questions.md` Q5.

---

## 7. Financial Management

### F9. Site Estimates (P0)
- **Description:** Supervisor-created next-day (or site) cost estimates built from rate card items with auto-calculated totals, routed to Owner for approval (with optional per-line quantity edits).
- **Business Purpose:** Replace overwritten/unsigned paper estimate sheets and enforce pre-approval before cash advances and spending.
- **Intended User/Role:** `SUPERVISOR` (creates/submits/cancels), `OWNER` (approves, partly approves with qty edits, or rejects).
- **Required Inputs:** Place/project, `for_date`, lines (rate item or description, category, qty, UOM, rate), notes.
- **Expected Outputs:** `estimates` (`DRAFT` → `SUBMITTED` → `APPROVED` / `PARTLY_APPROVED` / `REJECTED`), unlocked advance capacity.
- **Related Modules:** `estimates`, `rate-cards`, `approvals`, `cash`.
- **Dependencies:** `rate-cards`, `places`.
- **Source Document:** `01-PRD.md` F9, `05-backend-flows.md` §7.1, `06-mobile-app-spec.md` §4.9.

### F10. Advances (P0)
- **Description:** Recording of cash/UPI/bank advances paid to supervisors against approved estimates (suggesting `Σ approved estimates − positive balance`), flagging cash advances above the petty-cash limit (default ₹5,000).
- **Business Purpose:** Track every rupee advanced to field supervisors and eliminate unrecorded or disputed cash handovers.
- **Intended User/Role:** `ACCOUNTS` (records advance), `OWNER` (approves cash advances > petty limit; views all), `SUPERVISOR` (receives push/SMS, views own).
- **Required Inputs:** Supervisor ID, linked approved estimate IDs, amount, mode (`UPI`, `BANK`, `CASH`), UTR/reference, `paid_on` date.
- **Expected Outputs:** `advances` record, `ADVANCE` credit in `ledger_entries`, `CASH_OVER_PETTY` flag if applicable, push + SMS to supervisor.
- **Related Modules:** `cash`, `estimates`, `flags`, `notifications`.
- **Dependencies:** `estimates` (approved), `ledger_entries`.
- **Source Document:** `01-PRD.md` F10, `05-backend-flows.md` §7.2.

### F11. Expenses (P0)
- **Description:** ≤3-tap recording of site expenses against approved estimate lines (or marked `UNPLANNED` with reason), requiring bill photo (or flagged "no bill" reason) and material photo for variable materials, plus dedicated `NON_WORK` category.
- **Business Purpose:** Tie every spend to a site, date, person, receipt photo, and estimate line, while isolating non-work items.
- **Intended User/Role:** `SUPERVISOR` (records expenses), `OWNER` (approves/rejects), `ACCOUNTS`/`PM` (view scoped).
- **Required Inputs:** Place, date, estimate line ID (or unplanned reason), category, amount, qty/UOM/rate (optional), payee name, bill photo (or no-bill reason), material photos (if variable material).
- **Expected Outputs:** `expenses` record, sync/async red flags (`NO_ESTIMATE`, `OVER_ESTIMATE`, `NO_BILL_PHOTO`, `DUPLICATE_EXPENSE`, `NON_WORK_IN_WORK_ACCOUNT`), ledger debit upon Owner approval, `price_observations` entry.
- **Related Modules:** `cash`, `estimates`, `media`, `flags`, `approvals`.
- **Dependencies:** `estimates`, `media`, `flags`.
- **Source Document:** `01-PRD.md` F11, `05-backend-flows.md` §7.3, `06-mobile-app-spec.md` §4.10.

### F12. Supervisor Cash Ledger (P0)
- **Description:** Insert-only running cash ledger per supervisor (`ADVANCE`, `EXPENSE`, `SETTLEMENT_TO_SUPERVISOR`, `RETURN_BY_SUPERVISOR`, `REVERSAL`, `OPENING`) with computed balances and PDF/Excel statement exports.
- **Business Purpose:** Automatically compute cash held by each supervisor (positive) or owed to supervisor (negative) with zero manual carry-forward errors.
- **Intended User/Role:** `SUPERVISOR` (views own), `ACCOUNTS` (views all, records settlements), `OWNER` (views all, executes reversals).
- **Required Inputs:** Approved advances/expenses, settlement details, or Owner reversal reason.
- **Expected Outputs:** `ledger_entries`, `supervisor_balances` view, settlement queue for negative balances, PDF/Excel statements.
- **Related Modules:** `cash`, `approvals`, `reports`, `audit`.
- **Dependencies:** `advances`, `expenses`, `ledger.reconcile` nightly job.
- **Source Document:** `01-PRD.md` F12, `03-data-model.md` §5, `05-backend-flows.md` §7.4–7.5.

### F13. Food & Transport Allowance (P0)
- **Description:** Day-0 allowance budget setup (`crew_size × planned_days × rate`) with automated daily draw-down based on verified `PRESENT` attendance counts and over-budget forecasting.
- **Business Purpose:** Prevent manual over-claiming of food (₹80/day) and transport allowances by tying daily draw directly to physical attendance.
- **Intended User/Role:** `OWNER`/`PM` (Day-0 setup; Owner edits rates), `SUPERVISOR`/`ACCOUNTS` (view).
- **Required Inputs:** Project ID, crew size, planned days, allowance type (`FOOD`/`TRANSPORT`), rate per worker/day.
- **Expected Outputs:** `allowance_budgets`, daily `allowance_draws`, saved vs. drawn metrics, `allowance.overBudget` alert.
- **Related Modules:** `allowance`, `places`, `attendance`, `notifications`.
- **Dependencies:** `attendance.dayLock` job, Day-0 project setup.
- **Source Document:** `01-PRD.md` F13, `05-backend-flows.md` §6.

### F14. Contractor Labour Bills & Monthly Wage Sheet (P0)
- **Description:** Automated generation of contractor (or direct) labour bills from verified attendance (`Σ days × effective rate`), comparison against contractor-claimed bills, typed contractor accounts (`BILL_GENERATED`, `ADVANCE`, `DEDUCTION`, `NON_WORK`), and Excel-layout monthly wage sheet export.
- **Business Purpose:** Stop paying contractors for unworked days, separate non-work items (rod sale, puja) from labour costs, and produce same-day month-end wage sheets.
- **Intended User/Role:** `ACCOUNTS` (generates bills, enters claimed amount + photo, records contractor entries), `OWNER` (approves bills), `CONTRACTOR` (views own in Phase 2).
- **Required Inputs:** Contractor ID (or null for direct), date range, optional claimed amount + bill photo, advances/deductions/non-work entries.
- **Expected Outputs:** `labour_bills` + `labour_bill_lines`, `LABOUR_ABOVE_ATTENDANCE` flag if claimed > generated, `contractor_entries`, Excel wage sheet.
- **Related Modules:** `labour-bills`, `attendance`, `workers`, `flags`, `reports`, `payments`.
- **Dependencies:** `attendance_records`, `worker_rates`.
- **Source Document:** `01-PRD.md` F14, `05-backend-flows.md` §8, `09-data-import-plan.md`.

### F18. Vendor Portal (P1 — Phase 2)
- **Description:** Lightweight, OTP-authenticated web portal (`/vendor`) for vendors to view their POs, deliveries, payment status, and upload invoices (with OCR prefill, duplicate blocking, and immutable versioning).
- **Business Purpose:** Shift invoice digitization to vendors, enforce PO-linked billing, and eliminate duplicate/edited invoices.
- **Intended User/Role:** `VENDOR` (own records only); `SUPERVISOR`/`ACCOUNTS` can also upload invoices on vendor's behalf if needed.
- **Required Inputs:** Vendor phone + OTP; PO selection, invoice PDF/photo, confirmed OCR-prefilled lines, correction reason (for new versions).
- **Expected Outputs:** `invoices`, `invoice_versions`, `invoice_lines`, duplicate rejection (`DUPLICATE_INVOICE`), status timeline.
- **Related Modules:** `invoices`, `purchase`, `media`, `auth`.
- **Dependencies:** `vendors`, `purchase_orders`, OCR provider (Textract/Document AI).
- **Source Document:** `01-PRD.md` F18, `04-api-spec.md`, `07-web-app-spec.md` §4.13.

### F19. Invoices & Three-Way Match (P1 — Phase 2)
- **Description:** Automated line-by-line comparison of Purchase Order (qty, locked rate) vs. Delivery Proof (received qty) vs. Vendor Invoice (qty, rate) with 0% rate tolerance and 2% qty tolerance.
- **Business Purpose:** Catch vendor overbilling (rate hikes or billing for undelivered quantities) before payment.
- **Intended User/Role:** System (automated match), `OWNER` (accepts or rejects `HELD` invoices), `ACCOUNTS`/`PM` (view match details).
- **Required Inputs:** `invoice_version_id`, linked `purchase_orders` and `deliveries`.
- **Expected Outputs:** `matches` record (`PASS` → `READY_TO_PAY`; `FAIL` → `HELD` + `THREE_WAY_MISMATCH` flag).
- **Related Modules:** `invoices`, `purchase`, `flags`, `approvals`.
- **Dependencies:** `purchase_orders`, `deliveries`, OCR.
- **Source Document:** `01-PRD.md` F19, `05-backend-flows.md` §9, `08-bill-checks-rules.md`.

### F20. Payments Recording (P1 — Phase 2)
- **Description:** Recording of external bank/UPI payments (and petty cash within limit) by Accounts against approved vendor invoices or labour bills, updating statuses to `PAID`.
- **Business Purpose:** Maintain a complete payment audit trail (UTR, date, mode) and surface payment status in Vendor/Contractor portals without integrating a live payment gateway.
- **Intended User/Role:** `ACCOUNTS` (records payment), `OWNER` (views all; approves if cash > petty limit), `VENDOR`/`CONTRACTOR` (views own).
- **Required Inputs:** Payee type & ID, amount, mode (`BANK`/`UPI`/`CASH`), UTR reference, `paid_on` date, allocations to invoice/bill IDs.
- **Expected Outputs:** `payments` and `payment_allocations`, invoice/bill status → `PAID`, vendor/contractor notification.
- **Related Modules:** `invoices`, `labour-bills`, `flags`, `notifications`.
- **Dependencies:** Approved `READY_TO_PAY` invoices or `APPROVED` labour bills.
- **Source Document:** `01-PRD.md` F20, `03-data-model.md` §6, `04-api-spec.md`.

### F21. Contractor Read-Only Portal (P1 — Phase 2, Optional)
- **Description:** OTP-authenticated web portal (`/contractor`) allowing labour contractors to view their workers' monthly attendance grid, generated/approved labour bills, and payment status.
- **Business Purpose:** Provide transparency to contractors on verified attendance and deductions to reduce billing disputes.
- **Intended User/Role:** `CONTRACTOR` (read-only, scoped to own workers/bills).
- **Required Inputs:** Phone + OTP.
- **Expected Outputs:** Read-only attendance grid, contractor account statement, labour bill & payment views.
- **Related Modules:** `attendance`, `labour-bills`, `payments`, `auth`.
- **Dependencies:** `contractors`, `attendance_records`, `labour_bills`.
- **Source Document:** `01-PRD.md` F21, `07-web-app-spec.md` §4.14.

---

## 8. Reports & Analytics

### F23. District Rate Benchmark (P2 — Phase 3)
- **Description:** Captures price observations from every approved material expense/invoice by item and district, recomputing nightly medians and flagging new rates >15% above the last-10 district median.
- **Business Purpose:** Prevent overpaying for variable local materials (cement, sand, chips, water) across different Odisha districts.
- **Intended User/Role:** System (nightly batch + sync/async rule), `OWNER` (reviews `RATE_ABOVE_DISTRICT_MEDIAN` flags).
- **Required Inputs:** Approved material expense/invoice lines (item/category, district, rate, date).
- **Expected Outputs:** `price_observations`, nightly district medians, `RATE_ABOVE_DISTRICT_MEDIAN` flags.
- **Related Modules:** `flags`, `cash`, `invoices`, `analytics`.
- **Dependencies:** `districts`, `items`, `flags.benchmarkRefresh` nightly job.
- **Source Document:** `01-PRD.md` F23, `05-backend-flows.md` §12, `08-bill-checks-rules.md`.

### F24. Red-Flag Engine (P0 Basic / P1–P2 Full)
- **Description:** Rule-based anomaly detection engine running 19 sync/async/batch checks across expenses, media, attendance, advances, labour bills, invoices, BOQ, and district rates.
- **Business Purpose:** Automatically surface potential fraud, leakage, or policy violations with quantitative `amount_at_risk_paise` and evidence.
- **Intended User/Role:** `OWNER` (views inline in Approvals & `/flags`, resolves as `ACCEPTED` or `REJECTED`), `ACCOUNTS`/`PM` (view).
- **Required Inputs:** Submitted entities, media metadata, historical observations, configurable `settings` thresholds.
- **Expected Outputs:** `red_flags` records (`OPEN`, `ACCEPTED`, `REJECTED`, `AUTO_CLEARED`), money-held-back metrics.
- **Related Modules:** `flags`, `approvals`, `cash`, `attendance`, `labour-bills`, `invoices`, `media`.
- **Dependencies:** Domain events, `settings` thresholds.
- **Source Document:** `01-PRD.md` F24, `05-backend-flows.md` §10, `08-bill-checks-rules.md`.

### F25. Owner Dashboard (P0)
- **Description:** Real-time command center with status-colored site map, KPI tiles (active sites x/5, workers present today, spent today, waiting approval count + ₹, open flags count + ₹ at risk, net supervisor cash), active sites table (`Day X of N`), and alerts feed.
- **Business Purpose:** Give the Owner complete operational and financial visibility across all sites on one screen without calling supervisors.
- **Intended User/Role:** `OWNER`, `ACCOUNTS`, `PM`.
- **Required Inputs:** Live aggregated data from places, attendance, expenses, approvals, flags, and ledgers.
- **Expected Outputs:** Auto-refreshing (60s) web dashboard and map side-panel with today's photos.
- **Related Modules:** `analytics`, `places`, `attendance`, `cash`, `approvals`, `flags`.
- **Dependencies:** Google Maps API, all Phase 1 operational modules.
- **Source Document:** `01-PRD.md` F25, `07-web-app-spec.md` §4.1.

### F27. Project 11-Tab Page (P0)
- **Description:** Comprehensive per-project workspace (`/sites/[projectId]`) containing Overview, Timeline, Attendance, Allowance, Estimates, Expenses, Ledger, Materials, Bills, Flags, and History tabs.
- **Business Purpose:** Consolidate all operational, photo, financial, and audit records for a single tower site in one place.
- **Intended User/Role:** `OWNER`, `ACCOUNTS`, `PM` (web); `SUPERVISOR` (scoped mobile site detail).
- **Required Inputs:** `projectId` and user scope.
- **Expected Outputs:** Tabbed views with drill-downs to photos, ledgers, and audit logs.
- **Related Modules:** All project-linked modules.
- **Dependencies:** `places`/`projects` and child modules.
- **Source Document:** `01-PRD.md` F27, `07-web-app-spec.md` §4.3.

### F28. Analysis & P&L Analytics (P0 Basic / P2 Full)
- **Description:** Cross-project and per-project financial/operational analytics (contract vs. sanctioned vs. spent vs. paid, profit per tower, category split, labour days per stage, material vs. BOQ, site/supervisor/vendor/contractor comparisons, money held back).
- **Business Purpose:** Identify profitable vs. loss-making sites, outlier vendors/contractors, and cost trends by district or operator.
- **Intended User/Role:** `OWNER`.
- **Required Inputs:** Date range, district, operator, project type, supervisor filters.
- **Expected Outputs:** Interactive ECharts visualizations and comparison tables (`/analysis`).
- **Related Modules:** `analytics`, `flags`, `cash`, `invoices`, `labour-bills`, `places`.
- **Dependencies:** Historical & live financial/operational data; Phase 3 BOQ/benchmarks for full view.
- **Source Document:** `01-PRD.md` F28, `07-web-app-spec.md` §4.9.

### F29. Reports & Exports (P0 Basic)
- **Description:** Asynchronous generation of PDF and Excel exports (Survey PDF, Site Summary, Supervisor Ledger, Labour Bill, Monthly Wage Sheet in Excel layout, Attendance Grid, Vendor Statement, Flags Report) plus automated Monday 8 AM IST Weekly Owner Summary.
- **Business Purpose:** Provide shareable reports for telecom operators, Tally/auditors, and same-day month-end wage processing.
- **Intended User/Role:** `OWNER`, `ACCOUNTS` (and `PM` for survey PDF).
- **Required Inputs:** Report type and filter parameters (month, site, contractor, date range).
- **Expected Outputs:** Background job (`report.*`), signed download URL, weekly email + push summary.
- **Related Modules:** `reports`, `notifications`, `surveys`, `attendance`, `cash`, `labour-bills`, `flags`.
- **Dependencies:** Puppeteer (PDF), `exceljs` (Excel), BullMQ, AWS S3 & SES.
- **Source Document:** `01-PRD.md` F29, `04-api-spec.md`, `05-backend-flows.md` §11–12.

---

## 9. Communication & Notifications

### F30. Notifications & Alerts (P0)
- **Description:** Multi-channel event notifications via FCM push, in-app feed, SMS (OTP, advance paid, estimate rejected, critical offline alerts), and Email (reports, weekly summary, invoice updates), with user mute controls for non-critical alerts.
- **Business Purpose:** Keep supervisors informed of approvals/rejections/advances and alert the Owner immediately on surveys, flagged spends, delays, and missing attendance (by 12:00 IST).
- **Intended User/Role:** All roles (per event matrix in `05-backend-flows.md` §11).
- **Required Inputs:** Domain events (`survey.submitted`, `advance.recorded`, `flag.raised`, `project.delayed`, etc.), user FCM tokens/phone/email.
- **Expected Outputs:** `notifications` rows, FCM push, MSG91 DLT SMS, SES email.
- **Related Modules:** `notifications`, `auth`, all event-emitting modules.
- **Dependencies:** Firebase Cloud Messaging, MSG91 (DLT), AWS SES.
- **Source Document:** `01-PRD.md` F30, `05-backend-flows.md` §11, `10-security-and-nfr.md` §6.

---

## 10. Other Requirements Identified in Documents

### Scheduled Maintenance & Reconciliation Jobs (P0 — System)
- **Description:** 7 automated IST-scheduled BullMQ cron jobs: `attendance.dayLock` (23:59 daily), `projects.delayCheck` (00:30 daily), `flags.benchmarkRefresh` (01:00 daily), `ledger.reconcile` (02:00 daily), `reports.weeklySummary` (Mon 08:00), `media.orphanCleanup` (Sun 03:00), and `backups.verify` (1st of month).
- **Business Purpose:** Automate daily attendance closing, delay detection, ledger integrity verification, and disaster recovery testing.
- **Intended User/Role:** System automated; alerts `OWNER` / dev on-call on anomalies.
- **Source Document:** `05-backend-flows.md` §12.

### Forced App Version Update & Device Clock Drift Check (P0 — Field App)
- **Description:** `/me` returns `minAppVersion` to force critical Android updates via `in_app_update`; sync engine tracks `serverTime − deviceTime` offset and warns if device clock differs by > 10 minutes.
- **Business Purpose:** Prevent outdated field apps from breaking sync contracts and prevent timestamp manipulation on offline devices.
- **Intended User/Role:** `SUPERVISOR`, `OFFICE_STAFF`, `OWNER` (field app).
- **Source Document:** `05-backend-flows.md` §2.3, `06-mobile-app-spec.md` §6 & §9.

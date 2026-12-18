# Functional Requirements — MB Constructions ERP

> **Purpose:** Testable, traceable functional requirements consolidated from `01-PRD.md`, `04-api-spec.md`, `05-backend-flows.md`, `06-mobile-app-spec.md`, `07-web-app-spec.md`, `08-bill-checks-rules.md`, and `09-data-import-plan.md`.

---

## 1. Authentication, Authorization & Device Security (FR-AUTH)
- **FR-AUTH-01:** Field users (`SUPERVISOR`, `OFFICE_STAFF`) and portal users (`VENDOR`, `CONTRACTOR`) shall authenticate via 6-digit SMS OTP (valid 5 min, max 5 attempts, rate-limited to 3 requests/15 min per phone and 10/hour per IP). (`01-PRD.md` F1, `10-security-and-nfr.md`)
- **FR-AUTH-02:** Field users shall be bound to a single active Android device (`user_devices`); login from an unbound device shall fail with `403 DEVICE_NOT_BOUND` until reset by Owner. (`01-PRD.md` F1, `05-backend-flows.md` §1.1)
- **FR-AUTH-03:** Web admin users (`OWNER`, `ACCOUNTS`, `PM`) shall authenticate via email + password (`argon2id`) + TOTP MFA; 5 consecutive failed logins shall lock the account for 15 minutes. (`01-PRD.md` F1, `05-backend-flows.md` §1.2)
- **FR-AUTH-04:** Access tokens (JWT, 15 min) and rotating refresh tokens (30 days with family reuse detection) shall be used; web tokens shall be stored in `httpOnly`, `Secure`, `SameSite=Lax` cookies. (`02-technical-architecture.md` §6, `05-backend-flows.md` §1.1)
- **FR-AUTH-05:** RBAC and entity-scoping (`ScopeGuard`) shall enforce role permissions and restrict Supervisors to assigned places, Vendors to own POs/invoices, and Contractors to own workers/bills. (`01-PRD.md` F1, `02-technical-architecture.md` §4)

## 2. Places, Projects & Surveys (FR-PROJ)
- **FR-PROJ-01:** System shall support `TOWER_SITE`, `STORE`, and `OFFICE` place types; activating >5 `TOWER_SITE` projects shall emit `MAX_ACTIVE_SITES_WARNING` without blocking. (`01-PRD.md` F2, `05-backend-flows.md` §4)
- **FR-PROJ-02:** Projects shall support `NEW_TOWER` (default 25 planned days) and `DISMANTLING` types with editable stage templates and automatic nightly delay flagging (`projects.delayCheck` at 00:30 IST). (`01-PRD.md` F2, `05-backend-flows.md` §4)
- **FR-PROJ-03:** Site surveys shall capture GPS point (accuracy ≤ 50 m), 4–6 in-app photos, and structured checklist offline; Owner approval shall trigger `report.surveyPdf` generation. (`01-PRD.md` F3, `05-backend-flows.md` §4)
- **FR-PROJ-04:** Daily progress entries shall record stage/activity, 2–3 geotagged photos, and text/voice note, updating planned vs. actual stage timelines (amber >0% over plan, red >20% over plan). (`01-PRD.md` F7)

## 3. Media Proof & Offline Sync (FR-SYNC)
- **FR-SYNC-01:** Field app shall capture photos exclusively via the in-app camera (no gallery), resize to 1600 px JPEG (~300 KB) + 320 px thumbnail, burn watermark (place, lat/lng, IST time, user), and block capture if GPS is off, accuracy > limit, or `isMocked == true`. (`06-mobile-app-spec.md` §4.3)
- **FR-SYNC-02:** Backend media pipeline (`media.process`) shall verify SHA-256 hash, compute 64-bit `pHash`, strip EXIF, check PostGIS distance to place geofence (flag `PHOTO_OFF_SITE`), and check duplicate/near-duplicate hashes (flag `PHOTO_REUSED`, pHash distance ≤ 6). (`05-backend-flows.md` §3, `08-bill-checks-rules.md`)
- **FR-SYNC-03:** Field app shall store all actions in encrypted local Drift/SQLCipher DB with an outbox, syncing automatically on app open, connectivity regain, and every 15 minutes using client UUIDv7s and `Idempotency-Key` headers. (`05-backend-flows.md` §2, `06-mobile-app-spec.md` §5–6)

## 4. Workforce, Attendance & Wages (FR-ATT)
- **FR-ATT-01:** Worker registry shall store `LABOUR` and `OFFICE_STAFF`, contractor link, optional phone/Aadhaar last 4, DPDP consent timestamp, 3 face photos (single-face validated on-device), duplicate face/name check, and effective-dated rate history. (`01-PRD.md` F4, `06-mobile-app-spec.md` §4.5)
- **FR-ATT-02:** Daily labour attendance shall complete in ≤ 3 taps via geofenced group/individual photos, match faces via AWS Rekognition (`≥ 0.90` threshold), allow reasoned manual ticks for unmatched faces, enforce unique `(worker_id, business_date)`, and lock at 23:59 IST. (`01-PRD.md` F5, `05-backend-flows.md` §5.1)
- **FR-ATT-03:** Office staff (and supervisors) shall log one daily `staff-log` record (place + activity + geotagged photo if at tower site). (`01-PRD.md` F6, `05-backend-flows.md` §5.2)
- **FR-ATT-04:** System shall compute wages as `Σ (effective_day_rate × factor)` and export monthly attendance grids and wage sheets in the client's Excel layout. (`01-PRD.md` F5 & F14, `05-backend-flows.md` §5.3)

## 5. Estimates, Cash, Allowances & Labour Bills (FR-FIN)
- **FR-FIN-01:** Rate cards (company and site-override) shall prefill supervisor estimates; totals shall be computed server-side. Owner may approve, edit line quantities, or reject. (`01-PRD.md` F8–F9, `05-backend-flows.md` §7.1)
- **FR-FIN-02:** Accounts shall record advances against approved estimates; cash advances > petty-cash limit (default ₹5,000) shall require Owner approval and trigger `CASH_OVER_PETTY`. (`01-PRD.md` F10, `05-backend-flows.md` §7.2)
- **FR-FIN-03:** Supervisors shall record expenses in ≤ 3 taps against estimate lines (or `UNPLANNED` + reason), with bill photo (or flagged `NO_BILL_PHOTO`), material photo for variable materials, and `NON_WORK` tagging. (`01-PRD.md` F11, `06-mobile-app-spec.md` §4.10)
- **FR-FIN-04:** Supervisor cash ledger (`ledger_entries`) shall be strictly insert-only; corrections shall be made exclusively via Owner-approved `REVERSAL` entries. Nightly `ledger.reconcile` job shall verify balance sums. (`01-PRD.md` F12, `05-backend-flows.md` §7.5 & §12)
- **FR-FIN-05:** Allowance budgets (`crew_size × planned_days × rate`) shall draw down automatically on daily `attendance.closed` events and alert Owner if 7-day forecast exceeds budget. (`01-PRD.md` F13, `05-backend-flows.md` §6)
- **FR-FIN-06:** Labour bills shall be generated from verified attendance per contractor/period, compared against contractor-claimed amounts (`LABOUR_ABOVE_ATTENDANCE`), and track `ADVANCE`, `DEDUCTION`, and `NON_WORK` entries separately. (`01-PRD.md` F14, `05-backend-flows.md` §8)

## 6. Procurement, Portals & Three-Way Match — Phase 2 (FR-PRO)
- **FR-PRO-01:** System shall maintain approved Vendor Master (validated GSTIN/PAN, encrypted bank, agreed rates) and convert Owner-approved Material Requests into numbered POs (`MB/PO/YYYY-YY/NNNN`) with locked rates. (`01-PRD.md` F15–F16)
- **FR-PRO-02:** Supervisors shall record partial/full deliveries against POs with challan no. and geotagged challan + material photos inside geofence. (`01-PRD.md` F17)
- **FR-PRO-03:** Vendor Portal (`/vendor`) shall allow OTP login, PO viewing, OCR-prefilled invoice upload, duplicate invoice rejection, and immutable invoice versioning. (`01-PRD.md` F18, `07-web-app-spec.md` §4.13)
- **FR-PRO-04:** Three-way match shall compare PO vs. Delivery vs. Invoice per line (0% rate, 2% qty tolerance), moving matches to `READY_TO_PAY` and mismatches to `HELD` for Owner decision. (`01-PRD.md` F19, `05-backend-flows.md` §9)
- **FR-PRO-05:** Accounts shall record external Bank/UPI payments with UTR allocations to invoices/bills; Contractor Portal (`/contractor`, optional) shall provide read-only attendance and bill visibility. (`01-PRD.md` F20–F21)

## 7. Controls, Dashboards, Analytics & Imports (FR-CTL)
- **FR-CTL-01:** Red-flag engine shall evaluate all 19 rules across Phases 1–3, storing `amount_at_risk_paise` and evidence JSON, blocking bulk approval on flagged items, and supporting shadow mode for new rules. (`08-bill-checks-rules.md`)
- **FR-CTL-02:** Owner Dashboard, Approval Inbox (with keyboard shortcuts & bulk approve), 11-tab Site Page, Analysis/P&L views, and PDF/Excel report exports (plus Mon 8 AM IST weekly summary) shall be provided on Web. (`01-PRD.md` F25–F29, `07-web-app-spec.md`)
- **FR-CTL-03:** Historical Import (`/imports`) shall parse Apr–Nov 2026 `.xlsx` files, map aliases, reconcile 100% against Excel days/wages, and commit labelled `IMPORTED` records. (`09-data-import-plan.md`)

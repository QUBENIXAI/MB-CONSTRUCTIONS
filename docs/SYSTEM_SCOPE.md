# System Scope, Exclusions & Assumptions

> **Primary Sources:** `01-PRD.md` §5 & §8, `11-roadmap-and-sprints.md`, `12-open-questions.md`

---

## 1. Confirmed In-Scope Capabilities (Phases 0–3)

### Phase 0: Discovery, Setup & Historical Import (Weeks 1–2)
- Collection and dry-run parsing of historical Excel files (Apr–Nov 2026), rate lists, vendor lists, and district/operator masters (`09-data-import-plan.md`, `11-roadmap-and-sprints.md`).
- Mapping and wage reconciliation UI (`/imports`) (`07-web-app-spec.md` §4.11).

### Phase 1: Core Field Control & Financials (P0 — Weeks 3–12 + Pilot Weeks 13–17)
- **Identity & Access:** Phone + OTP with single-device binding (field), Email + Password + TOTP MFA (web), RBAC + place/entity scoping (`01-PRD.md` F1).
- **Sites & Projects:** `TOWER_SITE`, `STORE`, `OFFICE` places; `NEW_TOWER` and `DISMANTLING` projects; Day-0 setup; stage templates; delay tracking (`01-PRD.md` F2).
- **Site Survey:** Offline-capable survey capture (GPS ≤ 50 m, 4–6 photos, checklist), Owner decision, operator-ready PDF export (`01-PRD.md` F3).
- **Workforce & Attendance:** Worker/staff registry with 3-photo face enrollment and DPDP consent; geofenced group-photo attendance with server face match, manual override with reason, 23:59 IST daily lock; Office Staff "My day" log; monthly Excel-layout grid (`01-PRD.md` F4–F6).
- **Daily Progress:** Stage/activity selection, 2–3 geotagged photos, voice-to-text note, planned vs. actual timeline (`01-PRD.md` F7).
- **Estimates, Advances, Expenses & Cash Ledger:** Company/site rate cards, supervisor estimates, Accounts advance recording, ≤3-tap expense capture with bill photos and `NON_WORK` tagging, insert-only supervisor cash ledger, settlements, and reversals (`01-PRD.md` F8–F12).
- **Allowances & Labour Bills:** Day-0 food/transport allowance budgets & daily attendance-driven draws; contractor labour bill generation vs. claimed bill comparison; monthly wage sheet Excel export (`01-PRD.md` F13–F14).
- **Controls, Dashboard & Reporting:** Phase 1 red-flag rules (13 rules), Owner dashboard + map, Approval Inbox (with bulk approve for unflagged items), Project 11-tab view, basic analysis, PDF/Excel exports, push/SMS/email notifications, append-only audit trail, Odia/Hindi/English field app (`01-PRD.md` F24–F33, `08-bill-checks-rules.md`).

### Phase 2: Materials, Vendors & Portals (P1 — Weeks 17–24)
- **Vendor & Material Management:** Vendor master (GSTIN/PAN/bank/agreed rates), material master, supervisor material requests, Owner-approved POs (`MB/PO/YYYY-YY/NNNN`) with locked rates (`01-PRD.md` F15–F16).
- **Delivery & Invoicing:** Site delivery proof (challan + material photos inside geofence), Vendor Portal (`/vendor`) with OTP login, invoice upload with OCR prefill, immutable invoice versions, automated 3-way match (`PO vs Delivery vs Invoice`), payment recording with UTR (`01-PRD.md` F17–F20).
- **Contractor Portal (Optional):** Read-only OTP portal (`/contractor`) for labour contractors to view worker attendance and bills (`01-PRD.md` F21).
- **Phase 2 Red Flags:** `DUPLICATE_INVOICE`, `THREE_WAY_MISMATCH`, `RATE_ABOVE_AGREED` (`08-bill-checks-rules.md`).

### Phase 3: Intelligence & Benchmarking (P2 — Weeks 25–30)
- **BOQ Standards & District Benchmarks:** Tower-type BOQ standards (`QTY_ABOVE_BOQ` >10%), district rate observations & medians (`RATE_ABOVE_DISTRICT_MEDIAN` >15%), statistical `COST_OUTLIER` detection (`01-PRD.md` F22–F23, `08-bill-checks-rules.md`).
- **Full Analytics & Reporting:** Profit per tower, cross-site/supervisor/vendor/contractor comparisons, money-held-back reporting, weekly Monday 8 AM IST Owner summary (`01-PRD.md` F28–F29).

---

## 2. Explicit Exclusions (Out of Scope)

Confirmed in `01-PRD.md` §5:
1. **Statutory Payroll Compliance:** PF (Provident Fund), ESI (Employee State Insurance), and statutory tax deductions.
2. **GST Filing:** No GST return generation or GSTN portal filing.
3. **Full Accounting / Bookkeeping:** Tally remains the company's accounting books; the ERP provides exports only (Tally export format TBD per Q8).
4. **iOS Mobile Application:** Supervisors and field staff use Android only (`12-open-questions.md` D4).
5. **In-App Money Transfers / Payment Gateway:** Actual bank/UPI payouts happen outside the ERP (via bank/UPI apps) and are **recorded** in the ERP with UTR/reference numbers.
6. **Telecom Operator Logins:** Operators (Airtel, etc.) do not log into the system; they receive exported PDF survey/progress reports via email/WhatsApp.
7. **HR Management:** Leave management, appraisals, and recruitment are excluded (though `LEAVE` exists as an attendance enum value in `03-data-model.md`).

---

## 3. Documented Assumptions

From `01-PRD.md` §8 and `10-security-and-nfr.md` §4:
1. **Single-Company Operation:** Only MB Constructions is active at launch (`company_id` column included for future extensibility).
2. **Operational Scale:** ≤ 5 active tower sites concurrently (plus stores/office), ~100–150 workers, ~10 office users, ~500 photos/day (~150 MB/day, ~55 GB/year).
3. **Connectivity:** Office users (Owner, Accounts) have reliable internet; field sites may be offline for hours or days.
4. **Parallel Run During Pilot:** Excel and the ERP will run in parallel for 1 month on 1–2 pilot sites to validate wage sheet parity before full cutover (`09-data-import-plan.md` §6, `11-roadmap-and-sprints.md`).
5. **Default Thresholds:** Configurable defaults assumed pending client confirmation: petty cash limit ₹5,000, geofence 200 m, GPS accuracy ≤ 50 m, face match threshold 0.90, rate tolerance 0%, qty tolerance 2%.

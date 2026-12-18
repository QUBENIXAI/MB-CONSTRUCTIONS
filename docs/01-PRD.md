# MB Constructions ERP — Product Requirements Document (PRD)

| | |
|---|---|
| Version | 1.0 (draft for build) |
| Date | 26 Nov 2026 |
| Client | MB Constructions, Odisha (telecom tower construction) |
| Products | Field app (Flutter, Android) · Admin web + Vendor portal (Next.js) · Backend API (NestJS + PostgreSQL) |
| Status | Design agreed in principle; build starts on confirmation |

---

## 1. Summary

MB Constructions builds and dismantles mobile towers for telecom operators (Airtel and others) across Odisha. Today every site runs on paper vouchers, WhatsApp and Excel. Bills cannot be checked against what was actually used, so inflated quantities, rates and labour counts get paid.

The ERP replaces WhatsApp, the voucher book and the attendance Excel with one system of record. Every rupee spent on a site is tied to **a site, a date, a person, a geotagged photo and an approved estimate**. The owner is the only approver of money and sees every site on one dashboard.

## 2. Goals and success metrics

| Goal | Metric | Target (after pilot) |
|---|---|---|
| Stop paying for labour that didn't work | Labour bills generated from attendance | 100% of contractor bills |
| Every spend has proof | Expenses with bill photo + estimate line | ≥ 95% |
| No hand-carried cash balances | Supervisor balances computed by system | 100% |
| Owner sees everything live | Owner checks dashboard instead of calling | Daily use by owner |
| Field adoption | Supervisor daily actions in ≤ 3 taps | Attendance + progress + expense daily on every active site |
| Catch inflated bills | Red flags raised and resolved; money held back | Reported monthly |
| Faster closing | Monthly wage sheet ready | Same day as month end (today: manual Excel) |

## 3. Confirmed business facts (from client, 26 Nov 2026)

- Business name: **MB Constructions** (vouchers printed "S.B Construction" are old stationery; not used).
- **Only the owner approves money**, at any amount.
- **Up to 5 tower sites active at a time.** Stores and the office are extra places and are not counted.
- Supervisors use **Android phones**. No iOS.
- Rates seen in records: labour ₹540/day (attendance Excel), ₹600/day (estimate sheet), food ₹80/worker/day, water tanker ₹2,500/day. Rates are per worker / per site and editable.
- Workers move between sites day to day. Attendance is kept per person per day with site and work description.
- Activities seen: Site Survey, Site Layout, Excavation, Breaking (breakering), Electrical Punch Point, Dismantling, Office, No Work.
- Project types: new tower build (~20–25 days) and tower dismantling.

## 4. Users and personas

| Persona | Device | Context | Needs |
|---|---|---|---|
| **Owner** | Phone + laptop | Travels, gets calls all day | One screen with all sites; approve fast; trust the numbers; see who is overcharging |
| **Accounts** | Laptop | Office | Pay approved items, keep ledgers, monthly wage sheet, exports for auditor |
| **Project manager (optional)** | Phone + laptop | Watches several sites | Review and recommend; cannot approve money |
| **Site supervisor** (e.g. Soumya Sahoo) | Low-end Android, weak signal | On site all day, Odia/Hindi speaker | Few taps, works offline, gets advance quickly, no arguments about balances |
| **Office staff** | Phone | Survey, layout, office work | Record daily site + activity (replaces office sheet) |
| **Vendor** | Phone/laptop | Supplies steel and fixed items | See PO, upload invoice, know when paid |
| **Labour contractor** (e.g. Gouranga Ojha) | Phone | Supplies workers | See attendance and bill for his workers (optional) |
| **Telecom operator** | Email/PDF | Receives survey report | A clean PDF with geotag and photos |

## 5. Scope

### In scope (Phases 1–3)
Sites and projects, site survey, worker registry, face + geofence photo attendance, office staff daily log, daily progress, estimates, advances, expenses, supervisor cash ledger, food/transport allowance, contractor labour bills, monthly wage sheet, vendor master, material requests, purchase orders, delivery proof, vendor portal, invoices with OCR, three-way match, payments recording, BOQ standards, district rate benchmarks, red-flag engine, owner dashboard, analysis, reports and exports, notifications, audit trail, historical Excel import.

### Out of scope (for now)
Payroll statutory compliance (PF/ESI), GST filing, full accounting (Tally remains the books; export only), iOS app, actual money transfer from the app (payments are made in the bank/UPI app and **recorded** in the ERP), operator-side logins, HR (leave, appraisal).

## 6. Feature requirements

Priority: **P0** = needed for pilot (Phase 1), **P1** = Phase 2, **P2** = Phase 3.
Each feature lists user stories and acceptance criteria (AC).

---

### F1. Authentication and user management — P0

**Stories**
- As a supervisor I log in with my phone number and an OTP, so I never manage a password.
- As the owner I log in to the web with email + password + authenticator code.
- As the owner I add users, assign a role and assign tower sites.

**AC**
1. OTP is 6 digits, valid 5 minutes, max 5 attempts, max 3 OTP requests per 15 minutes per number.
2. Field users are bound to one device; the owner can reset the binding.
3. Owner/accounts web login needs TOTP after password.
4. Roles: OWNER, ACCOUNTS, PM, SUPERVISOR, OFFICE_STAFF, VENDOR, CONTRACTOR.
5. Deactivating a user ends all sessions within 15 minutes (access token life).
6. Supervisors see only assigned sites; vendors only their records; contractors only their workers.

---

### F2. Places, sites and projects — P0

**Stories**
- As the owner I create a project when an operator awards a tower location.
- As the owner I see each site's day count (Day X of N), stage and status.

**AC**
1. Place types: TOWER_SITE, STORE, OFFICE. Only tower sites count toward the 5-active limit (warning, not a hard block, when a 6th is activated).
2. Project fields: code (e.g. BALIKUDA-04), name, operator, district, block, village, tower type, project type (NEW_TOWER / DISMANTLING), contract value, planned days (default 25), location (lat/lng), geofence radius (default 200 m), supervisor(s), status.
3. Status flow: SURVEY → SURVEY_SUBMITTED → APPROVED → IN_PROGRESS → (DELAYED, computed) → COMPLETED → CLOSED; or DROPPED / REWORK from survey.
4. Stages per project type are a template (editable list):
   - NEW_TOWER: Site Survey, Site Layout, Excavation, Breaking, Foundation/PCC, Cementing/Casting, Curing, Steel/Erection, Electrical Punch Point, Earthing, Handover.
   - DISMANTLING: Survey, Dismantling, Material Shifting to Store, Site Restoration, Handover (to confirm with client).
5. Day count starts from the Day-0 setup date; DELAYED is set automatically when actual day > planned day for the current stage or overall.

---

### F3. Site survey — P0

**Stories**
- As a supervisor I record the proposed tower point, photos and a checklist, and submit even without signal.
- As the owner I get an alert with a map pin and decide.

**AC**
1. Geotag captured from the device GPS at the tower point; accuracy must be ≤ 50 m.
2. 4–6 photos required (in-app camera only; no gallery).
3. Checklist: road access (Y/N + note), soil type (pick list), power line nearby (Y/N, distance), water source (pick list), nearby structures (text), dos and don'ts (text), risks (text).
4. Submit works offline; queued and sent when online.
5. Owner receives push + in-app alert; can Approve, Rework (with comment) or Drop.
6. A PDF (company letterhead, map snapshot, photos with coordinates, checklist) is generated and downloadable/shareable to the operator.

---

### F4. Worker and staff registry — P0

**Stories**
- As a supervisor I register a worker once with name, face photos, contractor and day rate.
- As the owner I change a worker's day rate from a date onward.

**AC**
1. Worker types: LABOUR (daily wage), OFFICE_STAFF (salaried/daily, task tracked).
2. Fields: name, phone (optional), contractor (optional), Aadhaar last 4 (optional), photo, 3 face photos, day rate with effective-from date, status (active/inactive).
3. Consent for face data captured at registration (checkbox + supervisor confirmation).
4. Duplicate check: same name + similar face → warning.
5. Rate history is kept; past attendance uses the rate effective on that day.

---

### F5. Photo attendance (labour) — P0

**Stories**
- As a supervisor I take one group photo (or quick individual photos) each morning at the site and the app marks who is present.
- As the owner I trust that present means physically present at that site that day.

**AC**
1. One attendance record per worker per day: status (PRESENT / ABSENT / NO_WORK / OFFICE / HALF_DAY*), place, activity, source (FACE / MANUAL / IMPORTED), match score, photo ids. (*half-day pending client confirmation.)
2. Photo must be taken in-app, inside the place's geofence; outside → blocked with message, and server flags if it still arrives outside.
3. Server face match against active workers; match ≥ threshold (start 0.90, tuned in pilot) → PRESENT.
4. Unmatched / low-confidence faces are shown to the supervisor to tick manually with a reason; manual ticks are counted and visible to the owner.
5. A worker can be PRESENT at only one place per day (second marking → conflict alert).
6. Attendance for a day locks at 23:59 IST; changes after that need owner approval.
7. Offline: photos queue; supervisor sees "provisional"; confirmed when the server matches.
8. Monthly grid view (names down, dates across, cell = site/activity or Absent) matching their Excel.

### F6. Office staff daily log — P0
**AC**: each office staff member records per day: place (site/office) + activity, with one geotagged photo when at a site. Replaces the office staff Excel. No face match. Monthly grid view like F5.

---

### F7. Daily progress — P0

**AC**
1. Supervisor picks today's stage/activity, adds 2–3 geotagged photos and a one-line note (voice-to-text allowed).
2. Timeline shows planned vs actual per stage; a stage over plan turns amber, over by 20% turns red.
3. Owner can comment on any progress entry.

---

### F8. Rate card — P0

**AC**
1. Company rate card items: Labour/day, Food/worker/day, Transport/worker/day, Water tanker/day, Bike petrol/day cap, etc.
2. Seed values: labour ₹540–600 (per worker), food ₹80, tanker ₹2,500.
3. Site-level overrides with effective date. All changes audited.

---

### F9. Estimates — P0

**Stories**
- As a supervisor I raise tomorrow's estimate the way I do on paper, picking lines from the rate card.

**AC**
1. Estimate = site, date (for), lines (item, qty, UOM, rate, amount), notes. Total auto-calculated; no manual totals.
2. Status: DRAFT → SUBMITTED → APPROVED / REJECTED / PARTLY_APPROVED (owner edited quantities).
3. Only the owner approves. Owner can edit quantity per line with a comment.
4. Approved estimate unlocks an advance request for its total minus current supervisor balance.

### F10. Advances — P0
**AC**: Accounts records advance paid (amount, mode UPI/bank/cash, reference/UTR, date) against approved estimate(s). Supervisor gets push "₹X received". Cash advances above the petty-cash limit (setting, default ₹5,000) are flagged.

### F11. Expenses — P0

**AC**
1. Expense = site, date, estimate line (or UNPLANNED + reason), category, amount, qty, vendor/payee name, bill photo (required unless "no bill" reason chosen, which flags it).
2. Categories: LABOUR, FOOD, TRANSPORT, FIXED_MATERIAL, VARIABLE_MATERIAL (cement, chips, sand, water), TOOLS, OTHER, **NON_WORK** (material sale, puja, personal) — non-work cannot sit in a work account silently.
3. Spend above the estimate line → requires reason; >10% over → red flag.
4. Owner approves; approved expense posts to the supervisor ledger.

### F12. Supervisor cash ledger — P0
**AC**: running ledger per supervisor: credits (advances), debits (approved expenses), settlements, reversals. Balance is always computed. Negative balance = owed to supervisor, shown in accounts queue. Statement export (PDF/Excel) per date range. No editing of entries; corrections via reversal.

### F13. Food and transport allowance — P0
**AC**
1. Day-0 setup: crew size, planned days, allowance type(s) and rate per worker per day.
2. Budget = workers × days × rate (e.g. 20 × 25 × ₹200 = ₹1,00,000).
3. Daily draw = present workers × rate, auto from attendance (e.g. 18 × ₹200 = ₹3,600).
4. Unspent shows separately; forecast over budget → owner alert.
5. Non-per-worker transport (bike petrol, vehicle hire) logged as expenses with a daily cap.

### F14. Contractor labour bills and monthly wage sheet — P0
**AC**
1. Wage = Σ (present days × day rate effective that day) per worker, per period — same as their Excel `=days*540`.
2. Labour bill per contractor for a date range: worker-wise days, rate, amount, less advances/deductions, net.
3. A contractor's own claimed bill can be entered; any excess over generated amount → red flag.
4. Contractor account entries typed: BILL, ADVANCE, DEDUCTION, NON_WORK (e.g. rod sale, puja) — non-work never counts as labour cost.
5. Monthly wage sheet export in their Excel layout (names down, dates across, days, rate, amount).

---

### F15. Vendor master — P1
**AC**: vendor name, GSTIN (validated format), PAN, address, bank (account, IFSC), UPI, contact, items supplied with agreed rate + effective date, status. Only approved vendors selectable.

### F16. Material requests and purchase orders — P1
**AC**: supervisor requests item + qty from vendor list → owner approves → PO auto-numbered (MB/PO/2026-27/0001), rate locked from vendor master, visible in vendor portal, PDF.

### F17. Delivery proof — P1
**AC**: per PO, supervisor records qty received per line, photo of material and challan (geotagged, in site geofence), challan number. Partial deliveries allowed.

### F18. Vendor portal — P1
**AC**: vendor OTP login; sees own POs, deliveries, invoices, payment status; uploads invoice PDF/photo + challan; OCR prefills fields; duplicate invoice number rejected; invoice can't be edited after upload — correction = new version with history.

### F19. Invoices and three-way match — P1
**AC**: per line compare PO (qty, rate) vs delivery (qty) vs invoice (qty, rate). Tolerance: rate 0%, qty 2% (settings). Pass → READY_TO_PAY; fail → HELD + flag + owner decides.

### F20. Payments — P1
**AC**: accounts records payment (mode bank/UPI, UTR, date, amount) against invoice(s)/bills; vendor portal shows PAID. No cash for vendor bills above petty limit.

### F21. Contractor read-only view — P1
**AC**: contractor OTP login; sees own workers' attendance grid and bills.

---

### F22. BOQ standards — P2
**AC**: per tower type × item standard quantity (cement bags, chips m³, sand m³, steel kg, water kL). Seeded from engineer's data or built from completed sites' actuals. Site's cumulative qty > standard + 10% → flag.

### F23. District rate benchmark — P2
**AC**: every approved purchase line adds a price observation (item, district, rate, date). New rate > median of last 10 in district + 15% → flag.

### F24. Red-flag engine — P0 (basic rules), P1/P2 (more rules)
See `08-bill-checks-rules.md`. Owner sees flags inline in approvals and in a Flags page; each flag shows evidence and money held back.

### F25. Owner dashboard — P0
**AC**: map of all places coloured by status; today's tiles (workers present, money spent today, items waiting for approval, open red flags, cash with supervisors); list of active tower sites with Day X of N, stage, spend vs budget; alerts.

### F26. Approval inbox — P0
**AC**: one list of everything waiting for the owner (survey decisions, estimates, expenses, advances over limit, attendance changes after lock, POs, held invoices), with proof photos and flags inline. Approve/reject with comment; bulk approve for items with no flags. Works on phone (web) and in the field app.

### F27. Project page — P0
**AC**: overview, timeline + stage photos, attendance grid, allowance, estimates vs actual, supervisor ledger, materials, bills, flags, audit history.

### F28. Analysis — P0 basic, P2 full
**AC**: per project and all projects: contract value vs sanctioned vs spent vs paid; cost per tower; profit per tower; spend by category; labour days per stage; material used vs BOQ; comparisons by site, supervisor, vendor, contractor; red-flag history and money held back. Filters by date, district, operator, project type.

### F29. Reports and exports — P0 basic
**AC**: PDF/Excel exports: survey report, site summary, supervisor ledger, contractor bill, monthly wage sheet, attendance grid, vendor statement, flags report. Weekly owner summary (Monday 8 AM IST) by email + push.

### F30. Notifications — P0
**AC**: push (FCM) + in-app; SMS for OTP and critical (advance paid, rejection); events listed in `05-backend-flows.md`. Users can mute non-critical ones.

### F31. Historical import — P0 (Phase 0)
See `09-data-import-plan.md`.

### F32. Audit trail — P0
**AC**: every create/update/approve/delete is logged with who, when, device, before/after. Owner can view history per record.

### F33. Languages and accessibility — P0
**AC**: field app in Odia, Hindi, English (switchable); big buttons (≥ 56 dp), icons; Indian number format (₹1,00,000); high-contrast theme. Web app in English (Odia later if asked).

---

## 7. Non-functional requirements (summary)
Offline-first field app; API p95 < 300 ms; attendance match < 30 s after upload; 99.5% API uptime; data in India (AWS Mumbai); daily backups + PITR; Android 8+ with 2 GB RAM; APK < 30 MB. Full list in `10-security-and-nfr.md`.

## 8. Assumptions
- One company; up to 5 active tower sites; ~100–150 workers; ~10 office users max.
- Payments happen outside the app and are recorded with a reference.
- Internet is available at the office; sites may be offline for hours or days.

## 9. Open questions
See `12-open-questions.md`. Unanswered: actual .xlsx files, half-day/overtime pay, dismantling stages.

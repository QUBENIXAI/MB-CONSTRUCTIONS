# 12 — Decisions Log and Open Questions

## Confirmed by client (26 Nov 2026)

| # | Decision |
|---|---|
| D1 | Business name is **MB Constructions**; "S.B Construction" stationery not used |
| D2 | **Owner approves all money**, any amount |
| D3 | Up to **5 tower sites** active at a time; stores and office not counted |
| D4 | Supervisors use **Android** phones; no iOS |
| D5 | Field app in Flutter, web in Next.js |
| D6 | Past records exist in Excel (labour attendance by month; office staff daily sheet) |

## Open — need client answers

| # | Question | Why it matters | Blocks |
|---|---|---|---|
| Q1 | Send the actual **.xlsx files** (labour attendance 26-27, office staff sheet), plus vendor/rate lists | Import and wage reconciliation can't run from photos | Phase 0 import |
| Q2 | Is there **half-day or overtime** pay, or always full days × rate? | Attendance statuses and wage formula | Sprint 3 (wages) |
| Q3 | How do **dismantling** jobs run: stages, typical days, do removed materials go to store and get sold? | Stage template and material flow for DISMANTLING projects | Sprint 2 (stage templates) |
| Q4 | Why do day rates differ (₹540 in Excel vs ₹600 on estimate)? Per worker, per skill, or changed over time? | Rate model and effective dates | Sprint 2 |
| Q5 | Standard material quantities per tower type from their engineer | BOQ checks | Phase 3 |
| Q6 | Which 1–2 sites and supervisors for the pilot? | Training and rollout plan | Pilot |
| Q7 | How many office users (owner, accounts, any PM) and supervisors? | Licences, training, device binding | Phase 0 |
| Q8 | Accounting software (Tally?) — want an export? | Later integration | Phase 2 |
| Q9 | Budget for paid services (face match, OCR, SMS, maps) | Running cost | Phase 0 |
| Q10 | Petty-cash limit for cash advances (we assumed ₹5,000) | CASH_OVER_PETTY rule | Sprint 4 |
| Q11 | Is the labour contractor (e.g. Gouranga Ojha) also a worker on site? He appears in the attendance sheet | Contractor vs worker modelling | Sprint 2 |

## Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Face match weak in harsh light, helmets, group photos | Wrong attendance | Individual-shot fallback, manual tick with reason, tune threshold in pilot |
| Supervisor resistance | WhatsApp continues | Odia UI, 3-tap flows, training, owner stops paying WhatsApp bills after pilot |
| No network for days | Late data | Offline-first; SMS fallback alerts |
| GPS spoofing | Fake proof | Mock-location check, server distance check, photo hashing |
| Face data privacy | Legal exposure | Consent, templates only, deletion on exit |
| No BOQ data | Phase 3 checks delayed | Derive from completed sites |
| Excel data messy | Import delays | Mapping screen, reconciliation, owner session |

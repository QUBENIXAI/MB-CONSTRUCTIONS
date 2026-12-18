# 00 — Business Analysis: MB Constructions

## How a project runs today
1. A telecom operator (e.g. Airtel) awards a tower location in Odisha.
2. A supervisor surveys the ground, records a geotag, writes dos and don'ts.
3. Report goes to the owner on WhatsApp, then to the operator.
4. If cleared, the build takes ~20–25 days: survey, layout, excavation, breaking, foundation, cementing, steel/erection, electrical punch point. They also dismantle towers.
5. Labour comes through contractors (e.g. Gouranga Ojha); steel from fixed vendors; cement, chips, sand, water from local suppliers at local prices.
6. Records: paper estimate sheets and expense vouchers, WhatsApp, and Excel (monthly labour attendance; office staff daily sheet).

## Evidence reviewed
- Proposal document (25 Nov 2026).
- Five scanned voucher/estimate pages (Jul–Oct 2026).
- Two Excel screens (labour attendance Sep-26; office staff Oct-26).

| Document | What it shows | Gap |
|---|---|---|
| Estimate 22 Oct 2026 (Soumya Sahoo) | ₹10,150 planned: labour 5 × ₹600, food 5 × ₹80, tanker ₹2,500, pending ₹3,250 | Overwritten amount; no approval signature |
| Voucher 11082, 22 Oct | Advance ₹10,500; spent ₹10,240; ₹260 left | Unestimated items (tiffin, "quality" food, water drum); no receipts |
| Voucher 11083, 23 Oct | Starts with ₹260; ~₹4,360 spent; ₹4,100 + ₹200 petrol "to be received" | Supervisor fronts own cash; hand-carried balance |
| Voucher 15225, contractor Gouranga Ojha, Jul–Oct | Running account ₹72,900 | Includes ₹23,900 rod sale and ₹25,000 puja; struck-out lines |
| Voucher 15235, Tolapara | 13 small cash items ₹3,698 | Header date ≠ entry dates; no site/person on lines |
| Labour attendance Excel | Per worker per day: site + work description or "Absent"; wage `=days*540` | Manual; workers move between sites daily; no proof |
| Office staff Excel | Per staff per day: "Site-Activity", "Office", "No Work" | Manual; activities spelled inconsistently |

## Problems → solutions

| Problem | Money at risk | Solution | Phase |
|---|---|---|---|
| Contractors bill for absent workers | Labour | Face + geofence attendance; bills generated from attendance | 1 |
| Spend without estimate or receipt | Site cash | Estimate first; bill photo against estimate line | 1 |
| Hand-carried balances | Advances | Automatic supervisor cash ledger | 1 |
| Food/transport typed by hand | Allowances | Day-0 budget drawn down by attendance | 1 |
| Non-work items in work accounts | Contractor accounts | NON_WORK category + flag | 1 |
| No live view | Delays, overruns | Dashboard, Day X of N, approvals inbox | 1 |
| Attendance & wages in Excel | Wage errors | Per-worker-day records; wage = days × rate; Excel export in their layout | 1 |
| Vendor invoice inflated | Fixed material | PO with locked rate + delivery proof + three-way match | 2 |
| Variable material overbilled | Local purchases | BOQ standard + district median + photo proof | 3 |

## Success looks like
- Every rupee tied to site, date, person, photo and approved estimate.
- Supervisor's daily work in ≤ 3 taps per action.
- Owner sees every site on one screen and approves from the phone.

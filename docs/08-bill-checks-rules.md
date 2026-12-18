# 08 — Bill Checks (Red-Flag Rules)

Every expense, labour bill and invoice runs through the rules engine before the owner sees it. A flag never blocks submission; it makes the item visible, stops bulk approval, and records the money at risk. Thresholds live in `settings` and the owner can change them.

## Rule catalogue

| Code | Applies to | Check | Default threshold | Severity | Mode | Phase |
|---|---|---|---|---|---|---|
| NO_ESTIMATE | expense | No approved estimate line | any | MEDIUM | sync | 1 |
| OVER_ESTIMATE | expense | Line spent + this > approved amount | > 0% needs reason; > 10% flag | MEDIUM/HIGH (>25%) | sync | 1 |
| NO_BILL_PHOTO | expense | "No bill" chosen | any | MEDIUM | sync | 1 |
| CASH_OVER_PETTY | advance, payment | Cash above petty limit | ₹5,000 | MEDIUM | sync | 1 |
| DUPLICATE_EXPENSE | expense | Same supervisor + payee + amount within 3 days | exact amount | HIGH | sync | 1 |
| NON_WORK_IN_WORK_ACCOUNT | expense, contractor entry | Category NON_WORK (material sale, puja, personal) | any | LOW (info) | sync | 1 |
| LABOUR_ABOVE_ATTENDANCE | labour bill | Claimed > generated from attendance; or per-worker days claimed > attended | any difference | HIGH | sync | 1 |
| ATTENDANCE_DUPLICATE_PLACE | attendance | Same worker present at two places same day | any | HIGH | async | 1 |
| HIGH_MANUAL_ATTENDANCE | attendance session | Manual ticks share of present | > 20% in a day | MEDIUM | async | 1 |
| PHOTO_OFF_SITE | any media | Distance from place > geofence | 200 m default | HIGH | async | 1 |
| PHOTO_REUSED | any media | sha256 equal or pHash distance ≤ 6 vs any earlier media | — | HIGH | async | 1 |
| MOCK_LOCATION | any media | Device reported mock GPS | any | HIGH | async | 1 |
| LATE_UPLOAD | any media | received − captured > 24 h with no offline gap recorded | 24 h | LOW | async | 1 |
| DUPLICATE_INVOICE | invoice | Same vendor + invoice no. (blocked) or same vendor + amount + date | exact | HIGH | sync | 2 |
| THREE_WAY_MISMATCH | invoice | PO vs delivery vs invoice qty/rate | rate 0%, qty 2% | HIGH | async | 2 |
| RATE_ABOVE_AGREED | expense with vendor | Rate > vendor agreed rate | > 0% | MEDIUM | sync | 2 |
| QTY_ABOVE_BOQ | expense/invoice (material) | Site cumulative qty > BOQ standard | > 10% | HIGH | async | 3 |
| RATE_ABOVE_DISTRICT_MEDIAN | expense/invoice (material) | Rate > median of last 10 approved in district | > 15% | MEDIUM | async | 3 |
| COST_OUTLIER | project (monthly) | Cost per category vs average of comparable sites | > 1.5 × IQR | LOW | batch | 3 |

## Worked examples (use as unit tests)

1. **Over estimate**: line approved ₹2,500 (tanker), spends ₹2,500 + ₹500 → 20% over → OVER_ESTIMATE MEDIUM, amount at risk ₹500.
2. **Labour above attendance**: contractor claims 20 workers × 5 days = 100 worker-days at ₹540 = ₹54,000; attendance shows 85 → generated ₹45,900 → flag, at risk ₹8,100.
3. **BOQ**: tower type standard 150 cement bags; site total after this bill 180 → +20% → QTY_ABOVE_BOQ HIGH, at risk = 30 bags × bill rate.
4. **District median**: last 10 sand rates in Koraput median ₹4,000/load; new bill ₹5,000 → +25% → flag, at risk ₹1,000/load × qty.
5. **Photo off site**: delivery photo 30 km from site → PHOTO_OFF_SITE HIGH.
6. **Non-work**: "Rod sale ₹23,900" or "Puja ₹25,000" in Gouranga Ojha's account → NON_WORK_IN_WORK_ACCOUNT info, excluded from labour cost.

## Flag lifecycle

```
OPEN --owner accepts (pay anyway, note)--> ACCEPTED
OPEN --owner rejects (don't pay)--------> REJECTED   → counts toward "money held back"
OPEN --source corrected / deleted-------> AUTO_CLEARED
```

## Implementation notes
- `flags` module exposes `RulesRegistry`; each rule is a class with unit tests.
- Evidence JSON contains everything needed to render the explanation without re-querying (numbers, media ids, comparisons).
- Rules are pure functions of a context loaded by the engine (no DB writes inside rules).
- New rules default to "shadow mode" (logged, not shown) for 2 weeks to tune thresholds.

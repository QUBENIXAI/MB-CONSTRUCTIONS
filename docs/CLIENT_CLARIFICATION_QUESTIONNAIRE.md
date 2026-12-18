# Client Clarification Questionnaire — MB Constructions ERP

> **Purpose:** Structured questionnaire for the Client (Owner & Accounts) to resolve the 11 open questions (`Q1`–`Q11`) identified during Project Discovery (`12-open-questions.md`, `OPEN_QUESTIONS.md`).  
> **Instructions for Client:** Please select one of the suggested options or provide a custom answer in the space provided. Your responses will lock the final requirements before architecture and development begin.

---

## Section A: Blocking Questions (Must Answer Before Phase 0 / Architecture Lock)

### Q1. Historical Excel Files & Master Lists (`Blocks: Phase 0 Import`)
**Question:** Can you share the actual `.xlsx` files for **Labour Attendance (`Staff Attendance details 26-27.xlsx`)** and the **Office Staff Daily Sheet** (Apr–Nov 2026), along with any existing vendor lists and rate sheets?  
**Why This Is Required:** Screen photos cannot be parsed or reconciled. We need the actual `.xlsx` files to test our import parser, extract exact formulas (e.g., `=BJ55*540`), map worker/site name variations, and reconcile wages 100% before go-live (`09-data-import-plan.md`).  
**Suggested Options:**
- [ ] Will share `.xlsx` files + vendor/rate lists by: `__________` (Date)
- [ ] Only partial months are available (specify months): `__________`
- [ ] Custom / Notes: `__________________________________________________`

---

### Q2. Half-Day & Overtime Pay Rules (`Blocks: Sprint 3 — Attendance & Wages`)
**Question:** How should **half-day** and **overtime** work be treated in daily attendance and wage calculation, or is pay always `full days × day rate`?  
**Why This Is Required:** Currently, `HALF_DAY` (0.5× factor) is included as a tentative status in the data model (`03-data-model.md`), while overtime is not modelled (`05-backend-flows.md` §5.3). We need to lock the exact wage formula so monthly wage sheets match your payroll rules.  
**Suggested Options:**
- [ ] Always full days only (`PRESENT = 1.0`, `ABSENT = 0`) — no half-day or overtime
- [ ] Support `HALF_DAY` (`0.5 × day rate`), no overtime
- [ ] Support both `HALF_DAY` and Overtime (specify overtime rule, e.g., hourly / 1.5× / fixed bonus): `__________`
- [ ] Custom Answer: `__________________________________________________`

---

### Q3. Tower Dismantling Project Workflow (`Blocks: Sprint 2 — Stage Templates`)
**Question:** How do **tower dismantling** jobs run from start to finish — what are the exact stages, typical duration (days), and what happens to removed materials (do they go to a store and/or get sold)?  
**Why This Is Required:** New tower builds are well-documented (~20–25 days, 11 stages), but dismantling stages (`Survey, Dismantling, Material Shifting to Store, Site Restoration, Handover`) are marked "to confirm with client" (`01-PRD.md` F2). We also need to know if removed material sales are tracked as `NON_WORK` or store inventory.  
**Suggested Options:**
- [ ] Confirm tentative 5 stages (`Survey → Dismantling → Material Shifting to Store → Site Restoration → Handover`); typical days: `____`
- [ ] Different stages (list stages & typical days): `__________________________________________________`
- [ ] Removed materials: `[ ] Tracked in Store` / `[ ] Sold (logged as NON_WORK or income)` / `[ ] Returned to Operator`
- [ ] Custom Answer: `__________________________________________________`

---

### Q4. Labour Day-Rate Differences (`Blocks: Sprint 2 — Rate Cards & Workers`)
**Question:** In the reviewed records, labour is billed at **₹540/day** in the attendance Excel sheet, while the paper estimate (Soumya Sahoo, 22 Oct 2026) shows **₹600/day**. Why do these rates differ?  
**Why This Is Required:** This determines whether rates are configured per worker, per skill/trade, per site, or as a company-wide rate card that changed over time (`00-business-analysis.md`, `01-PRD.md` §3).  
**Suggested Options:**
- [ ] Rate varies by worker / skill level (e.g., helper ₹540, mason/rigger ₹600)
- [ ] Rate varies by site / district
- [ ] Rate increased over time (₹540 earlier, ₹600 now)
- [ ] Estimate uses a higher buffer rate (₹600) while actual wage is ₹540
- [ ] Custom Answer: `__________________________________________________`

---

### Q7. Exact User Headcount (`Blocks: Phase 0 — Setup & Licensing`)
**Question:** How many **office users** (Owner, Accounts, Project Manager) and **field users** (Site Supervisors, Office Staff) will use the system at launch?  
**Why This Is Required:** Required to configure user accounts, TOTP MFA onboarding, Android device binding, and estimate SMS/cloud usage (`12-open-questions.md` Q7).  
**Suggested Options:**
- [ ] Owner: `1` | Accounts: `____` | PM (if any): `____` | Supervisors: `____` | Office Staff: `____`
- [ ] Custom Notes: `__________________________________________________`

---

### Q9. External Paid Services Budget Approval (`Blocks: Phase 0 — Cloud Provisioning`)
**Question:** Are you comfortable with the recurring monthly cost of third-party paid services required for automation — specifically **AWS Rekognition** (face matching), **OCR** (invoice scanning in Phase 2), **MSG91 SMS** (OTP + critical alerts), and **Google Maps**?  
**Why This Is Required:** These services carry per-use fees (e.g., ~150 face searches/day, OTP SMS, map loads). We need budget sign-off before provisioning production accounts (`10-security-and-nfr.md` §7, `12-open-questions.md` Q9).  
**Suggested Options:**
- [ ] Approved — proceed with standard pay-as-you-go cloud services (estimate to be shared in Phase 0)
- [ ] Approved for Phase 1 services (Rekognition, SMS, Maps); defer OCR decision to Phase 2
- [ ] Prefer to review itemized monthly cost estimate first before confirming
- [ ] Custom Answer: `__________________________________________________`

---

### Q10. Petty-Cash Limit for Cash Advances (`Blocks: Sprint 4 — Advances & Red-Flag Engine`)
**Question:** We have assumed a **₹5,000** petty-cash limit above which cash advances (or cash vendor payments) require Owner approval and trigger a `CASH_OVER_PETTY` flag. Is ₹5,000 the right threshold?  
**Why This Is Required:** Governs the `petty.cashLimitPaise` setting, the `CASH_OVER_PETTY` red-flag rule, and cash payment restrictions (`01-PRD.md` F10/F20, `08-bill-checks-rules.md`).  
**Suggested Options:**
- [ ] Keep **₹5,000**
- [ ] Change to **₹2,000** / **₹10,000** / Other: `₹__________`
- [ ] Require Owner approval for **all** cash advances regardless of amount
- [ ] Custom Answer: `__________________________________________________`

---

### Q11. Labour Contractor as On-Site Worker (`Blocks: Sprint 2 — Worker & Contractor Modelling`)
**Question:** Labour contractor **Gouranga Ojha** appears in the labour attendance Excel sheet. Do contractors also work on-site as daily-wage workers, or are they strictly contractor entities?  
**Why This Is Required:** Determines whether a `CONTRACTOR` user/entity can also be linked to a `workers` record for daily attendance and wage calculation (`03-data-model.md` §1, `12-open-questions.md` Q11).  
**Suggested Options:**
- [ ] Yes — some contractors also work on-site and earn a daily wage (linkable to a worker profile)
- [ ] No — contractors only supply workers (his appearance in the sheet was a data entry quirk)
- [ ] Custom Answer: `__________________________________________________`

---

## Section B: Questions That Can Be Answered During Phase 1 / Before Pilot & Phase 2–3

### Q5. Standard Material Quantities (BOQ) per Tower Type (`Blocks: Phase 3 — BOQ Checks`)
**Question:** Can your engineer provide standard Bill of Quantities (BOQ) material norms (cement bags, chips m³, sand m³, steel kg, water kL) per tower type (e.g., GBT 30m, RTT, Pole)?  
**Why This Is Required:** Enables the `QTY_ABOVE_BOQ` (>10%) red-flag rule in Phase 3 (`01-PRD.md` F22, `08-bill-checks-rules.md`). If unavailable, the system can derive baseline norms from completed sites' actual consumption.  
**Suggested Options:**
- [ ] Engineer will provide standard BOQ table by: `__________` (Date)
- [ ] No formal BOQ table exists — derive baselines from completed sites in Phase 3
- [ ] Custom Answer: `__________________________________________________`

---

### Q6. Pilot Site & Supervisor Selection (`Blocks: Pilot — Weeks 13–16`)
**Question:** Which **1–2 active tower sites** and **supervisors** should we select for the 4-week live pilot (parallel run with Excel)?  
**Why This Is Required:** Needed to plan in-person Odia training, printed quick-reference guides, and daily pilot monitoring (`11-roadmap-and-sprints.md`, `12-open-questions.md` Q6).  
**Suggested Options:**
- [ ] Site(s): `____________________` | Supervisor(s): `____________________`
- [ ] Will decide closer to Sprint 5 (Week 11)
- [ ] Custom Answer: `__________________________________________________`

---

### Q8. Accounting Software & Export Format (`Blocks: Phase 2 — Accounting Exports`)
**Question:** Which accounting software does Accounts use (**Tally** or another tool), and what export format (Tally XML, Excel/CSV ledger summary, etc.) is needed?  
**Why This Is Required:** Full accounting is out of scope, so the ERP must export clean data for your auditor/accounting books (`01-PRD.md` §5, `12-open-questions.md` Q8).  
**Suggested Options:**
- [ ] TallyPrime / Tally ERP 9 — Excel/CSV export is sufficient
- [ ] TallyPrime / Tally ERP 9 — native Tally XML voucher import desired
- [ ] Other software (specify): `____________________`
- [ ] Custom Answer: `__________________________________________________`

---

## Client Sign-Off

| Field | Value |
|---|---|
| **Completed By (Name & Role)** | |
| **Date** | |
| **Signature / Confirmation** | |

# Project Overview — MB Constructions ERP

> **Document Status:** Discovery & Requirements Analysis (Pre-Development)  
> **Company Name:** MB Constructions (confirmed in `12-open-questions.md` D1; old stationery printed "S.B Construction" is not used)  
> **Location / Region:** Odisha, India  
> **Primary Sources:** `README.md`, `00-business-analysis.md`, `01-PRD.md`, `12-open-questions.md`, `13-diagrams.md`

---

## 1. Executive Summary

MB Constructions is a telecom tower construction and dismantling company operating across Odisha, executing projects for telecom operators such as Airtel (and others like Jio, Vi, BSNL). Today, site operations, attendance, estimates, cash advances, expenses, and contractor accounts are managed through paper estimate sheets, physical expense voucher notebooks, WhatsApp messages, and manual Microsoft Excel spreadsheets.

Because records are fragmented and unverified, the company faces recurring financial leakage: bills cannot be cross-checked against actual site attendance, approved estimates, or delivered material quantities, resulting in inflated labour counts, unapproved/unreceipted expenses, hand-carried cash balances, and delayed financial visibility.

The **MB Constructions ERP** is proposed as a unified, offline-first system of record that replaces WhatsApp, paper voucher books, and manual attendance Excel sheets. Its core operating principle is:

> **Every rupee spent on a site is tied to a site, a date, a person, a geotagged photo, and an approved estimate.**  
> *(Source: `01-PRD.md` §1, `00-business-analysis.md`)*

---

## 2. How MB Constructions Operates Today

Based on `00-business-analysis.md`, `01-PRD.md`, and `09-data-import-plan.md`, current operations follow this lifecycle:

1. **Site Award & Survey:** A telecom operator (e.g., Airtel) awards a tower location in Odisha. A supervisor (or office staff) visits the ground, records a geotag, takes photos, and notes site conditions ("dos and don'ts"). The report is sent to the Owner via WhatsApp, and then forwarded to the operator.
2. **Project Execution:** Once cleared, a new tower build takes approximately **20–25 days** across sequential stages: Site Survey, Site Layout, Excavation, Breaking (breakering), Foundation/PCC, Cementing/Casting, Curing, Steel/Erection, Electrical Punch Point, Earthing, and Handover. The company also performs **tower dismantling** projects.
3. **Workforce & Contractors:**
   - **Daily-wage Labour (~60+ workers, ~100–150 total workforce):** Sourced through labour contractors (e.g., Gouranga Ojha) or directly. Workers move between sites and stores (e.g., Trisulia Store) day-to-day. Tracked in `Staff Attendance details 26-27.xlsx` (`=days*540` wage formula).
   - **Office Staff (~8–10 users):** Perform surveys, layouts, site supervision, or office work. Tracked in a separate daily Excel sheet (`Site-Activity`, `Office`, `No Work`).
4. **Materials & Procurement:**
   - **Fixed Materials (e.g., steel):** Sourced from fixed vendors.
   - **Variable Materials (cement, chips, sand, water):** Purchased locally at local market rates.
5. **Cash & Expense Tracking:**
   - Supervisors write paper estimates (e.g., labour, food at ₹80/worker/day, water tanker at ₹2,500/day), receive cash/UPI advances, spend on site, and record expenses in physical voucher books (e.g., Vouchers 11082, 11083, 15225, 15235).
   - Balances are carried forward by hand; supervisors sometimes front their own money (e.g., Voucher 11083 showing "to be received").
   - Non-work items (e.g., ₹23,900 rod sale, ₹25,000 puja in contractor Gouranga Ojha's running account) are mixed into contractor work accounts.

---

## 3. Core Business Problems & Proposed Solutions

| Pain Point / Problem (Today) | Risk / Impact | Documented Solution | Target Phase | Source |
|---|---|---|---|---|
| Contractors bill for absent workers | Paying for unworked labour | Face-matched + geofenced photo attendance; labour bills auto-generated from attendance | Phase 1 | `00-business-analysis.md`, `01-PRD.md` F5/F14 |
| Spend without estimate or receipt | Uncontrolled site cash leakage | Estimate-first workflow; bill photo required against approved estimate line | Phase 1 | `00-business-analysis.md`, `01-PRD.md` F9/F11 |
| Hand-carried supervisor cash balances | Disputes and lost advance tracking | Insert-only automatic supervisor cash ledger (advances vs. approved expenses) | Phase 1 | `00-business-analysis.md`, `01-PRD.md` F12 |
| Food/transport allowances typed manually | Over-claiming allowances | Day-0 allowance budget automatically drawn down by daily present headcount | Phase 1 | `00-business-analysis.md`, `01-PRD.md` F13 |
| Non-work items mixed into work accounts | Distorted project & labour costs | Dedicated `NON_WORK` category + automatic informational red flag | Phase 1 | `00-business-analysis.md`, `01-PRD.md` F11/F14 |
| No live visibility across sites | Delays and cost overruns | Live Owner dashboard (map, Day X of N, approval inbox, delay alerts) | Phase 1 | `00-business-analysis.md`, `01-PRD.md` F25/F26 |
| Manual Excel attendance & wage sheets | Wage calculation errors & slow closing | Per-worker-day records, automated `days × rate`, same-day Excel export in existing layout | Phase 1 | `00-business-analysis.md`, `01-PRD.md` F5/F14 |
| Inflated fixed-material vendor invoices | Overpaying vendors | Vendor master + locked-rate POs + delivery challan proof + 3-way match | Phase 2 | `00-business-analysis.md`, `01-PRD.md` F15–F19 |
| Variable local material overbilling | Above-market local rates / excess qty | BOQ standards per tower type + district median rate benchmarks + material photo proof | Phase 3 | `00-business-analysis.md`, `01-PRD.md` F22–F23 |

---

## 4. Operational Scale & Confirmed Business Facts

Confirmed by the client on **26 Nov 2026** (`01-PRD.md` §3, `10-security-and-nfr.md` §4, `12-open-questions.md`):

- **Single Company:** MB Constructions (multi-company `company_id` column reserved in data model for future-proofing only).
- **Active Sites:** Up to **5 active tower sites** at a time (warning on 6th, not a hard block). Stores and Head Office (HO) are tracked as separate place types and do not count toward the 5-site limit.
- **Workforce Size:** ~100–150 workers; ~10 office/admin users max.
- **Approval Authority:** **Only the Owner approves money, at any amount.** No self-approval; PM/Accounts cannot approve financial items.
- **Field Devices:** Supervisors and field staff use **Android phones** (Android 8+, 2 GB RAM, often weak/no cellular signal). **No iOS** app is required.
- **Languages:** Field app must support **Odia, Hindi, and English** (switchable, Odia-first usability with ≥ 56 dp buttons and icons). Web app is in English (Odia later if requested).
- **Currency & Timezone:** Indian Rupees formatted in Indian numbering (`₹1,00,000`), stored as integer paise; business dates in IST (`Asia/Kolkata`).

---

## 5. Application Structure Summary

The documented solution comprises **one centralized backend API** serving **three client interfaces** (`02-technical-architecture.md`, `06-mobile-app-spec.md`, `07-web-app-spec.md`):

1. **Field Mobile App (Android, Offline-First):**
   - Used primarily by **Site Supervisors** and **Office Staff** (and optionally **Owner** for mobile approvals and **PM** for view-only approvals).
   - Designed for ≤ 3 taps on daily actions (attendance, progress, expense), in-app camera only (no gallery uploads), GPS/geofence enforcement, and local encrypted storage with background sync.
2. **Admin Web Dashboard:**
   - Used by **Owner**, **Accounts**, and **Project Manager (optional)**.
   - Central command center for site map, Day X of N tracking, Approval Inbox (with inline red flags and photo proof), cash/advances/settlements, monthly attendance grid, labour bills, purchase/invoices, analytics, reports, Excel imports, and system settings.
3. **External Web Portals (Hosted within the Web App):**
   - **Vendor Portal (`/vendor`, Phase 2 / P1):** OTP-authenticated portal for material vendors to view Purchase Orders, upload invoices (with OCR prefill) and challans, and track payment status.
   - **Contractor Portal (`/contractor`, Phase 2 / P1, optional):** Read-only OTP-authenticated portal for labour contractors to view their workers' attendance grid, generated/approved labour bills, and payment status.

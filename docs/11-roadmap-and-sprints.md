# 11 — Roadmap and Sprint Plan

Estimated for a team of four (Flutter dev, Next.js dev, backend dev, QA/designer part-time), 2-week sprints. Weeks are estimates and will be firmed up after Phase 0.

## Overview

| Stage | Weeks | Exit gate |
|---|---|---|
| Phase 0 — Discovery, design, setup, import | 1–2 | Owner signs off screens and data model; Excel files received |
| Phase 1 — Core control | 3–12 | UAT passed on staging; supervisors trained |
| Pilot — 1–2 live sites | 13–16 | Attendance accuracy ≥ 95%; daily use on pilot sites; owner stops accepting WhatsApp bills there |
| Rollout — all sites | 16–17 | All active tower sites on the app |
| Phase 2 — Material and vendors | 17–24 | One month of vendor invoices paid only via three-way match |
| Phase 3 — Intelligence | 25–30 | BOQ + benchmarks live; full analysis view |

## Phase 0 (weeks 1–2)
- [ ] Collect .xlsx files, rate list, vendor list, operator/district list
- [ ] Clickable Figma: field app (Today, Attendance, Expense, Estimate, Survey) + web (Dashboard, Approvals, Site page)
- [ ] Monorepo, CI, staging infra (Terraform), Sentry, auth skeleton
- [ ] Prisma schema v1 + migrations; seed (activities, stage templates, rate card)
- [ ] Import parser dry run on their files; mapping session with owner

## Phase 1 sprints

| Sprint | Weeks | Backend | Field app | Web |
|---|---|---|---|---|
| S1 | 3–4 | Auth (OTP, password+TOTP, JWT, device binding), users, places/projects, media presign + processing, sync push/pull skeleton | App shell, l10n (or/hi/en), login, local DB, outbox, camera component with GPS + watermark | Login/MFA, layout, users & places settings |
| S2 | 5–6 | Surveys + PDF, workers + face enrolment, rate cards, stage templates, Day-0 | Survey flow, worker registration (faces), sites list/detail | Survey review, workers, rate cards, Day-0 setup, map |
| S3 | 7–8 | Attendance sessions + face match job, day lock, wages, staff log, allowance, progress | Attendance (group photo, results, manual ticks, grid), My day, progress | Attendance grid (Excel-like), allowance tab, timeline |
| S4 | 9–10 | Estimates, approvals, advances, expenses, ledger, Phase-1 rules, notifications | Estimate, expense (≤3 taps), cash/ledger, approvals (owner) | Approval inbox, cash page, flags page, dashboard v1 |
| S5 | 11–12 | Labour bills + contractor accounts, reports (wage sheet, ledger, site summary), import commit, hardening | Sync status, polish, performance on low-end phones | Labour bills, reports, imports UI, analysis v1; UAT |

## Pilot (weeks 13–16)
- In-person training (Odia), printed one-page guide per supervisor.
- Daily check of sync lag, unmatched faces, manual ticks; weekly review with owner.
- Tune face threshold, geofence radius, GPS accuracy limit.
- Parallel Excel for one month-end; compare wage sheet.

## Phase 2 sprints (weeks 17–24)
| Sprint | Scope |
|---|---|
| S6 | Vendor master, items, material requests, PO + PDF |
| S7 | Deliveries (app), vendor portal (login, POs, invoice upload) |
| S8 | OCR, invoice versions, three-way match, payments, contractor portal |
| S9 | Hardening, Phase-2 rules, reports (vendor statement), UAT |

## Phase 3 sprints (weeks 25–30)
| Sprint | Scope |
|---|---|
| S10 | BOQ standards (engineer data or derived), QTY_ABOVE_BOQ, price observations + district medians |
| S11 | Full analysis (profit per tower, comparisons, outliers), weekly summary, money-held-back reporting |
| S12 | Performance, polish, handover docs, admin training |

## Definition of done (every story)
- API endpoint + OpenAPI + tests; web/app UI with all three languages (app); role checks verified; audit entries created; works offline (field app stories); reviewed and merged; deployed to staging; QA checklist passed.

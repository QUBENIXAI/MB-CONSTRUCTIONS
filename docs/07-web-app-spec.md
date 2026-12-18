# 07 — Web App Spec (Next.js)

One Next.js app serves the owner, accounts, PM, vendors and contractors. It holds no business rules; every number comes from the API.

## 1. Tech
Next.js 15 App Router · TypeScript strict · Tailwind + shadcn/ui · TanStack Query (client data) · TanStack Table (grids) · react-hook-form + zod (schemas from `packages/shared`) · ECharts (analysis) · @vis.gl/react-google-maps · date-fns-tz (IST) · next-intl (English now, Odia later) · Sentry · Playwright (e2e).

## 2. Auth and access
- `/login` (email + password) → `/login/mfa` (TOTP). Vendors/contractors: `/vendor/login`, `/contractor/login` (OTP).
- Route handlers `app/api/session/*` exchange credentials with the API and set httpOnly cookies (`at`, `rt`).
- `middleware.ts`: refreshes tokens when expired; redirects by role: OWNER/ACCOUNTS/PM → `/(admin)`, VENDOR → `/vendor`, CONTRACTOR → `/contractor`.
- UI hides actions the role can't do, but the API is the enforcement point.

## 3. Route map

```
app/
├─ (auth)/login, login/mfa
├─ (admin)/
│  ├─ page.tsx                      # Dashboard
│  ├─ approvals/                    # Inbox + [id]
│  ├─ sites/                        # list + map
│  │  └─ [projectId]/               # tabs: overview, timeline, attendance, allowance,
│  │                                #       estimates, expenses, ledger, materials, bills, flags, history
│  ├─ survey/[surveyId]
│  ├─ attendance/                   # company grid by month (labour / office staff)
│  ├─ workers/  workers/[id]
│  ├─ contractors/  contractors/[id]       # account, bills
│  ├─ cash/                         # supervisor balances, advances, settlements
│  ├─ labour-bills/  labour-bills/[id]
│  ├─ purchase/requests, purchase/orders/[id], purchase/deliveries   (P2)
│  ├─ invoices/  invoices/[id]      (P2)
│  ├─ payments/
│  ├─ flags/
│  ├─ analysis/  analysis/[projectId]
│  ├─ reports/
│  ├─ imports/  imports/[batchId]
│  └─ settings/ users, roles-places, rate-cards, activities, stage-templates,
│               tower-types, items, vendors, boq, flags, approvals, company
├─ vendor/ (login, page=POs, pos/[id], invoices/new, invoices/[id], payments)
├─ contractor/ (login, page=attendance grid, bills/[id])
└─ api/session/[...]                # token cookie handlers
```

## 4. Screens

### 4.1 Dashboard (`/`)
- **Tiles:** active tower sites (x/5), workers present today, spent today, waiting for approval (count + ₹), open red flags (count + ₹ at risk), cash with supervisors (net).
- **Map:** all places; colour by status (survey = blue, in progress = green, delayed = amber, done = grey, store/office = neutral icon). Click → side panel with Day X of N, stage, today's photos.
- **Active sites table:** code, operator, Day X/N, stage, spend vs budget bar, flags, supervisor.
- **Alerts feed:** delays, over-budget allowance, high flags, unsynced supervisors (> 24 h).
- Auto refresh every 60 s; mobile-first layout (tiles stack, table → cards < 768 px).

### 4.2 Approvals (`/approvals`)
- Filters: type (survey, estimate, expense, advance, attendance change, labour bill, PO, invoice), site, flagged only.
- List row: type icon, site, requester, amount, age, flag chips.
- Detail drawer: proof photos (zoom, map pin, distance from site), estimate vs actual, flag evidence, history; buttons Approve / Edit & approve / Reject (reason required).
- Bulk approve: only rows with no open flags; confirm dialog with total.
- Keyboard: J/K move, A approve, R reject.

### 4.3 Site page (`/sites/[projectId]`)
| Tab | Content |
|---|---|
| Overview | contract value, Day X/N, stage, status, supervisors, map, key numbers (spent, paid, profit so far) |
| Timeline | Gantt of stages planned vs actual; photo strip by date |
| Attendance | month grid (names × dates), present counts per day, manual overrides highlighted |
| Allowance | budget, drawn, saved, forecast chart |
| Estimates | list with approved vs spent per line |
| Expenses | table with photo thumbnails, flags, status; filters by category |
| Ledger | per supervisor on this site |
| Materials | POs, deliveries, consumption vs BOQ (P2/P3) |
| Bills | labour bills, invoices |
| Flags | open/closed |
| History | audit log |

### 4.4 Attendance (`/attendance`)
- Month picker (Apr-26 … ), type toggle (Labour / Office staff), filters (place, contractor).
- Grid like their Excel: cell shows place short code + activity; colours: absent yellow, no work grey, office blue, manual dot.
- Footer row: present count per day; right columns: days present, rate, wage (`days × rate`).
- Export to Excel in their layout.

### 4.5 Cash (`/cash`)
- Supervisor balances table (positive/negative), last activity.
- Record advance form (from approved estimates; suggested amount).
- Settlement form; statement download.

### 4.6 Labour bills
- Generate (contractor, period) → preview per worker per place → save draft → enter claimed amount + photo → submit to owner → pay.
- Contractor account page: entries by type with running balance; NON_WORK entries clearly separated.

### 4.7 Purchase and invoices (Phase 2)
- Requests queue → convert to PO (vendor rate locked) → PO PDF.
- Invoice detail: side-by-side PO / delivery / invoice per line with diffs coloured; match result; actions.

### 4.8 Flags (`/flags`)
- Table: rule, site, entity, amount at risk, severity, age, status; detail with evidence; resolve (Accept = pay anyway / Reject = don't pay) with note.
- Summary: money held back this month.

### 4.9 Analysis (`/analysis`)
- Filters: period, district, operator, project type, supervisor.
- Charts: contract vs spent vs paid per site (bars), spend by category (stacked), cost per tower trend (line), labour days per stage (bars), material vs BOQ (bullet), outliers table (sites/vendors/contractors > average), red-flag money held back (bars).
- Per-project view: P&L (contract value − total cost), category breakdown, timeline.

### 4.10 Reports (`/reports`)
Pick type + params → job → download when ready (list of recent exports).

### 4.11 Imports (`/imports`)
Upload .xlsx → parse summary (sheets, rows, workers, places found) → mapping screen (unmatched names → choose existing / create new) → reconciliation (days and wages per worker per month vs Excel) → Commit.

### 4.12 Settings
Users (role, places, reset device) · rate cards · activities · stage templates · tower types · items · vendors · BOQ · flag thresholds · petty cash limit · face threshold · geofence default · company profile (letterhead for PDFs).

### 4.13 Vendor portal
- POs list (status, amount), PO detail with deliveries.
- Upload invoice: choose PO → upload PDF/photo → OCR prefill → confirm lines → submit. Duplicate invoice number blocked with message.
- Invoices: status timeline (received → matching → ready to pay / held → paid) with payment reference.
- Server-rendered pages, light JS, works on slow phones.

### 4.14 Contractor portal (optional)
Attendance grid for own workers, bills and payments, read-only.

## 5. Shared UI components
`MoneyText` (₹ en-IN), `DateIST`, `StatusChip`, `FlagChip`, `PhotoViewer` (zoom, metadata, map), `ApprovalActions`, `MonthGrid`, `DataTable` (TanStack), `MapPlaces`, `KpiTile`, `EmptyState`, `ConfirmDialog`.

## 6. Performance and quality
- Lighthouse ≥ 90 performance on dashboard (desktop), vendor portal LCP < 2.5 s on 4G.
- Images via signed URLs + Next `<Image>` with thumbnails.
- e2e (Playwright): login+MFA, approve expense with flag, generate labour bill, vendor uploads invoice.

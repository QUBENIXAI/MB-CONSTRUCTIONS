# 13 — Diagrams: System Architecture and UI Flows

All diagrams are Mermaid, so they render on GitHub, GitLab, VS Code and Notion. A rendered visual version is published as a page (see README).

---

## A. System architecture

### A1. System context
Who uses the system and what it talks to.

```mermaid
flowchart LR
  SUP["Site supervisor<br/>Android app"]
  STAFF["Office staff<br/>Android app"]
  OWN["Owner<br/>web + app"]
  ACC["Accounts<br/>web"]
  VEN["Vendor<br/>vendor portal"]
  CON["Labour contractor<br/>read-only portal"]
  OPR["Telecom operator<br/>gets PDF reports"]
  ERP(("MB Constructions ERP"))
  SUP -->|"survey, attendance, progress,<br/>estimates, expenses, deliveries"| ERP
  STAFF -->|"daily place + activity"| ERP
  OWN -->|"approves all money,<br/>watches dashboard"| ERP
  ACC -->|"advances, payments,<br/>wage sheets, exports"| ERP
  VEN -->|"invoices, challans"| ERP
  ERP -->|"POs, payment status"| VEN
  ERP -->|"attendance, bills"| CON
  ERP -->|"survey + progress PDFs"| OPR
```

### A2. Container architecture
Both apps call one API; slow work runs in workers.

```mermaid
flowchart LR
  subgraph Clients
    FA["Field app<br/>Flutter · Android<br/>Drift DB + outbox"]
    WA["Admin web<br/>Next.js"]
    VP["Vendor & contractor portal<br/>Next.js /vendor /contractor"]
  end
  subgraph Backend["AWS ap-south-1 (Mumbai)"]
    API["API · NestJS<br/>REST /api/v1 · OpenAPI<br/>auth · RBAC · rules · ledgers"]
    WK["Workers · BullMQ<br/>face match · OCR · hashing<br/>flags · PDF/Excel · alerts"]
    PG[("PostgreSQL 16<br/>+ PostGIS")]
    RD[("Redis<br/>queue + cache")]
    S3[("S3<br/>photos · PDFs")]
  end
  subgraph External["Outside services"]
    REK["AWS Rekognition<br/>face match"]
    OCR["Textract / Document AI<br/>OCR"]
    NOTI["FCM push · MSG91 SMS<br/>SES email"]
    GM["Google Maps"]
  end
  FA -->|"HTTPS + JWT"| API
  WA -->|"HTTPS (cookie → JWT)"| API
  VP -->|"HTTPS"| API
  FA -.->|"presigned PUT photos"| S3
  API -->|"SQL (Prisma)"| PG
  API -->|"enqueue jobs"| RD
  API -->|"presign URLs"| S3
  RD -->|"jobs"| WK
  WK --> PG
  WK --> S3
  WK --> REK
  WK --> OCR
  WK --> NOTI
  FA --> GM
  WA --> GM
```

### A3. Backend modules
NestJS modules and who depends on whom.

```mermaid
flowchart TB
  subgraph Core
    AUTH[auth] --- USERS[users]
    AUDIT[audit]
    MEDIA[media]
    SYNC[sync]
    NOTIF[notifications]
  end
  subgraph Field["Site operations"]
    PLACES["places / projects"] --> SURVEYS[surveys]
    PLACES --> PROGRESS[progress]
    WORKERS[workers] --> ATT[attendance]
    ATT --> ALLOW[allowance]
    ATT --> LB[labour-bills]
    STAFF[staff-log] --> ATT
  end
  subgraph Money
    RATES[rate-cards] --> EST[estimates]
    EST --> CASH["cash<br/>advances · expenses · ledger"]
    VEND[vendors] --> PUR["purchase<br/>requests · POs · deliveries"]
    PUR --> INV["invoices<br/>match · payments"]
  end
  subgraph Control
    APPR[approvals]
    FLAGS["flags / rules engine"]
    ANA[analytics]
    REP[reports]
    IMP[imports]
  end
  CASH --> APPR
  EST --> APPR
  LB --> APPR
  INV --> APPR
  CASH --> FLAGS
  LB --> FLAGS
  INV --> FLAGS
  MEDIA --> FLAGS
  IMP --> ATT
  ANA --> REP
```

### A4. Deployment
```mermaid
flowchart LR
  U["Users<br/>(phones, laptops)"] --> CF["CloudFront<br/>+ WAF"]
  U --> VER["Vercel / ECS<br/>Next.js web"]
  VER --> ALB
  CF --> ALB["Application<br/>Load Balancer"]
  subgraph VPC["VPC · ap-south-1"]
    ALB --> APIS["ECS Fargate<br/>api service"]
    APIS --> RDS[("RDS Postgres<br/>PITR 35 days")]
    APIS --> EC[("ElastiCache<br/>Redis")]
    EC --> WKS["ECS Fargate<br/>worker service"]
    WKS --> RDS
  end
  APIS --> S3B[("S3 media<br/>Object Lock")]
  WKS --> S3B
  CF --> S3B
  APIS --> SM["Secrets Manager"]
  APIS --> CW["CloudWatch + Sentry"]
  WKS --> CW
```

### A5. Offline sync (field app)
```mermaid
sequenceDiagram
  autonumber
  participant UI as App screen
  participant DB as Local DB (Drift)
  participant SW as Sync worker
  participant API
  participant S3
  UI->>DB: save record + outbox row (client UUID)
  UI-->>UI: shows saved, provisional
  Note over SW: runs on app open, network back, every 15 min
  SW->>API: POST /media/upload-url
  API-->>SW: presigned URL
  SW->>S3: PUT photo
  SW->>API: POST /media/{id}/complete (hash, GPS, time)
  SW->>API: POST /sync/push (≤50 items, idempotency keys)
  API-->>SW: per item OK / CONFLICT / REJECTED
  SW->>DB: mark done, store errors
  SW->>API: GET /sync/pull?cursor
  API-->>SW: changed rows (approvals, rates, workers)
  SW->>DB: upsert
  DB-->>UI: screens refresh
```

### A6. Photo proof pipeline
```mermaid
flowchart LR
  A["Photo uploaded"] --> B["Server SHA-256<br/>= device hash?"]
  B --> C["Thumbnail +<br/>perceptual hash"]
  C --> D{"Seen before?<br/>same hash or<br/>pHash ≤ 6"}
  D -- yes --> F1["Flag PHOTO_REUSED"]
  D -- no --> E{"Inside place<br/>geofence?"}
  F1 --> E
  E -- no --> F2["Flag PHOTO_OFF_SITE"]
  E -- yes --> G{"Mock GPS?"}
  F2 --> G
  G -- yes --> F3["Flag MOCK_LOCATION"]
  G -- no --> V["Verified"]
  F3 --> V
```

---

## B. Field app (Flutter) UI flows

### B1. App navigation map
```mermaid
flowchart TB
  SPL[Splash] --> LANG{"First run?"}
  LANG -- yes --> PICK["Pick language<br/>Odia · Hindi · English"] --> LOGIN
  LANG -- no --> AUTH{"Logged in?"}
  AUTH -- no --> LOGIN["Phone number"] --> OTP["Enter OTP"] --> HOME
  AUTH -- yes --> HOME
  HOME["Home tabs"] --> T1["Today"]
  HOME --> T2["Sites"]
  HOME --> T3["Cash"]
  HOME --> T4["More"]
  HOME -.owner only.-> T5["Approvals"]
  T1 --> ATT["Attendance"]
  T1 --> PRG["Progress"]
  T1 --> EXP["Expense"]
  T1 --> MAT["Material (P2)"]
  T1 --> PEND["Pending: drafts,<br/>rejected, unmatched faces"]
  T2 --> SD["Site detail"]
  SD --> SV["Survey"]
  SD --> WK["Workers"]
  SD --> GRID["Attendance grid"]
  SD --> TL["Timeline"]
  SD --> ESTL["Estimates"]
  SD --> EXPL["Expenses"]
  T3 --> BAL["Balance + ledger"]
  T3 --> NEWEST["New estimate"]
  T4 --> SYNC["Sync status"]
  T4 --> SET["Language · Profile · Logout"]
```

### B2. Login
```mermaid
flowchart LR
  A["Enter phone"] --> B["Send OTP"]
  B --> C{"Registered<br/>& active?"}
  C -- no --> E1["'Number not registered.<br/>Ask the owner.'"]
  C -- yes --> D["Enter 6-digit OTP<br/>(auto-read)"]
  D --> F{"Code OK?"}
  F -- no, under 5 tries --> D
  F -- no, 5 tries --> E2["Locked 15 min"]
  F -- yes --> G{"Same phone<br/>as bound?"}
  G -- no --> E3["'New phone. Ask owner<br/>to reset device.'"]
  G -- yes --> H["Download my sites,<br/>workers, rates"] --> I["Today screen"]
```

### B3. Site survey
```mermaid
flowchart TB
  S0["Sites → + New site"] --> S1["Site details<br/>operator · district · village · tower type"]
  S1 --> S2["Map: stand at tower point<br/>→ Capture point"]
  S2 --> Q1{"GPS accuracy<br/>≤ 50 m?"}
  Q1 -- no --> S2W["Wait / move to open sky"] --> S2
  Q1 -- yes --> S3["Photos 4–6<br/>N · E · S · W · road · other"]
  S3 --> S4["Checklist<br/>road · soil · power · water ·<br/>structures · dos & don'ts"]
  S4 --> S5["Review"]
  S5 --> S6{"Online?"}
  S6 -- yes --> S7["Sent → owner alerted<br/>with map pin"]
  S6 -- no --> S8["Queued: 'Will send<br/>when network returns'"] --> S7
  S7 --> S9{"Owner decision"}
  S9 -- approve --> S10["Site approved<br/>PDF for operator"]
  S9 -- rework --> S11["Back to supervisor<br/>with comment"] --> S5
  S9 -- drop --> S12["Dropped"]
```

### B4. Daily attendance (≤ 3 taps)
```mermaid
flowchart TB
  A["Today → Attendance<br/>(tap 1)"] --> B["Camera, group mode<br/>GPS + geofence check"]
  B --> C{"Inside site<br/>geofence?"}
  C -- no --> C1["Blocked: 'Go to the site'"]
  C -- yes --> D["Take photo(s)<br/>'14 faces found' (tap 2)"]
  D --> E["Done (tap 3)<br/>session queued"]
  E --> F["Crew list: provisional"]
  F --> G["Server face match"]
  G --> H["Results push:<br/>'14 present · 2 unmatched'"]
  H --> I["Present ✓ (green)"]
  H --> J["Unmatched faces"]
  J --> J1["Assign to worker<br/>+ reason"]
  J --> J2["Not our worker"]
  H --> K["Registered, not seen<br/>→ Absent at day lock"]
  I --> L["Set activity<br/>(defaults to today's stage)"]
  J1 --> L
  L --> M["23:59 day lock:<br/>wages + allowance"]
```

### B5. Register worker
```mermaid
flowchart LR
  A["Workers → + Add"] --> B["Name · type ·<br/>contractor · day rate"]
  B --> C["Read consent aloud<br/>(Odia/Hindi/English) → tick"]
  C --> D["3 face photos<br/>front · left · right"]
  D --> E{"Exactly one<br/>face each?"}
  E -- no --> D
  E -- yes --> F["Save → enrol face<br/>on server"]
  F --> G{"Looks like an<br/>existing worker?"}
  G -- yes --> H["Warn: possible duplicate"]
  G -- no --> I["Worker active"]
```

### B6. Estimate → advance → expense
```mermaid
sequenceDiagram
  autonumber
  actor S as Supervisor (app)
  participant API
  actor O as Owner
  actor A as Accounts
  S->>API: New estimate for tomorrow (lines from rate card)
  API->>O: Push: estimate ₹10,150 waiting
  O->>API: Approve (may edit qty)
  API->>S: Push: estimate approved
  A->>API: Record advance ₹X (UPI ref)
  API->>S: Push + SMS: ₹X received, balance updated
  S->>API: Expense: pick estimate line → amount → bill photo
  API->>API: Rules check (estimate, duplicate, photo)
  alt no flags
    API->>O: In inbox, bulk-approvable
  else flagged
    API->>O: Push: flagged expense with evidence
  end
  O->>API: Approve / Reject
  API->>S: Balance updated (ledger entry)
```

### B7. Expense entry (≤ 3 taps)
```mermaid
flowchart TB
  A["Today → Expense (tap 1)"] --> B["Today's approved lines<br/>with amount left"]
  B --> C{"Planned?"}
  C -- yes --> D["Tap a line (tap 2)"]
  C -- no --> U["Unplanned spend<br/>category + reason"]
  D --> E["Amount · payee · bill photo"]
  U --> E
  E --> F{"Variable material?<br/>cement · sand · chips · water"}
  F -- yes --> G["+ material photo at site"]
  F -- no --> H
  G --> H{"Have bill?"}
  H -- no --> H1["Reason → will be flagged"]
  H -- yes --> I["Save (tap 3)"]
  H1 --> I
  I --> J{"Over line amount?"}
  J -- yes --> J1["Reason required<br/>>10% flagged"]
  J -- no --> K["Submitted · balance<br/>shown provisional"]
  J1 --> K
```

### B8. Progress update
```mermaid
flowchart LR
  A["Today → Progress"] --> B["Stage<br/>(current preselected)"]
  B --> C["2–3 photos"]
  C --> D["One-line note<br/>(voice input)"]
  D --> E["Save"]
  E --> F["Timeline updates<br/>Day X of N"]
  F --> G{"Stage over plan?"}
  G -- yes --> H["Amber / red<br/>owner alerted"]
```

### B9. Office staff — My day
```mermaid
flowchart LR
  A["My day"] --> B["Where? site · store · office"]
  B --> C["Activity<br/>survey · layout · excavation ·<br/>office · no work"]
  C --> D{"Tower site?"}
  D -- yes --> E["Geotagged photo"]
  D -- no --> F["Save"]
  E --> F
  F --> G["Appears in monthly<br/>staff grid"]
```

### B10. Material delivery (Phase 2)
```mermaid
flowchart TB
  A["Material → Receive"] --> B["Pick open PO"]
  B --> C["Qty received per line"]
  C --> D["Photo of material + challan<br/>(in geofence)"]
  D --> E["Challan number"]
  E --> F["Save → delivery recorded"]
  F --> G["Vendor invoice later<br/>matched to PO + delivery"]
```

---

## C. Web app (Next.js) UI flows

### C1. Site map
```mermaid
flowchart TB
  LOGIN["/login → /login/mfa"] --> ROLE{"Role"}
  ROLE -- owner · accounts · PM --> DASH["/ Dashboard"]
  ROLE -- vendor --> VEN["/vendor"]
  ROLE -- contractor --> CON["/contractor"]
  DASH --> APR["/approvals"]
  DASH --> SITES["/sites"]
  SITES --> SITE["/sites/[id]<br/>overview · timeline · attendance ·<br/>allowance · estimates · expenses ·<br/>ledger · materials · bills · flags · history"]
  DASH --> ATTN["/attendance<br/>monthly grid"]
  DASH --> WRK["/workers · /contractors"]
  DASH --> CASH["/cash"]
  DASH --> LBL["/labour-bills"]
  DASH --> PURC["/purchase · /invoices (P2)"]
  DASH --> PAY["/payments"]
  DASH --> FLG["/flags"]
  DASH --> ANA["/analysis"]
  DASH --> RPT["/reports"]
  DASH --> IMP["/imports"]
  DASH --> SETT["/settings<br/>users · rates · activities · stages ·<br/>vendors · BOQ · thresholds"]
  VEN --> VPO["POs"] --> VINV["Upload invoice"] --> VPAY["Payment status"]
  CON --> CGRID["Attendance grid"] --> CBILL["Bills"]
```

### C2. Owner login (web)
```mermaid
flowchart LR
  A["Email + password"] --> B{"Correct?"}
  B -- no, under 5 --> A
  B -- no, 5 --> L["Locked 15 min"]
  B -- yes --> C["Authenticator code"]
  C --> D{"Valid?"}
  D -- no --> C
  D -- yes --> E["httpOnly cookies set"] --> F["Dashboard"]
```

### C3. Owner approval flow
```mermaid
flowchart TB
  A["Dashboard tile:<br/>12 waiting · ₹48,300"] --> B["/approvals"]
  B --> C["Filter: type · site · flagged"]
  C --> D{"Item has flags?"}
  D -- no --> E["Select many → Bulk approve<br/>confirm total"]
  D -- yes --> F["Open detail drawer"]
  F --> G["Photos with map pin<br/>+ distance from site"]
  F --> H["Estimate vs actual"]
  F --> I["Flag evidence"]
  G & H & I --> J{"Decision"}
  J -- approve --> K["Ledger / bill posted"]
  J -- edit & approve --> K
  J -- reject + reason --> L["Requester notified"]
  J -- accept flag --> K
```

### C4. Dashboard to site drill-down
```mermaid
flowchart LR
  A["Map: site pin<br/>amber = delayed"] --> B["Side panel<br/>Day 18 of 25 · Erection ·<br/>today's photos"]
  B --> C["Open site page"]
  C --> D["Timeline tab<br/>planned vs actual"]
  C --> E["Expenses tab<br/>filter category"]
  C --> F["Flags tab"]
  E --> G["Expense detail<br/>bill photo · ledger entry"]
```

### C5. Monthly wages and labour bill
```mermaid
flowchart TB
  A["/attendance · month Nov-26"] --> B["Grid: names × dates<br/>place · activity · Absent"]
  B --> C["Days present × rate = wage<br/>(as in their Excel)"]
  C --> D["Export wage sheet (Excel)"]
  A --> E["/labour-bills → Generate<br/>contractor + period"]
  E --> F["Preview per worker per site"]
  F --> G["Enter contractor's claimed bill<br/>+ photo"]
  G --> H{"Claimed ><br/>generated?"}
  H -- yes --> I["Flag LABOUR_ABOVE_ATTENDANCE"]
  H -- no --> J["Submit to owner"]
  I --> J
  J --> K["Owner approves"] --> L["Accounts records payment"] --> M["Bill PAID · contractor<br/>sees it in portal"]
```

### C6. Cash: advances and settlements
```mermaid
flowchart LR
  A["/cash · supervisor balances"] --> B{"Balance"}
  B -- positive --> C["Company cash with supervisor<br/>→ reduce next advance"]
  B -- negative --> D["Company owes supervisor<br/>→ record settlement"]
  A --> E["Record advance<br/>pick approved estimates →<br/>suggested amount"]
  E --> F{"Cash above<br/>₹5,000?"}
  F -- yes --> G["Needs owner approval"]
  F -- no --> H["Advance posted<br/>supervisor notified"]
  G --> H
```

### C7. Vendor portal: invoice to payment (Phase 2)
```mermaid
flowchart TB
  A["Vendor OTP login"] --> B["My POs"]
  B --> C["Upload invoice<br/>PDF or photo"]
  C --> D["OCR prefills<br/>no. · date · GSTIN · lines"]
  D --> E{"Invoice no.<br/>already used?"}
  E -- yes --> X["Blocked: duplicate"]
  E -- no --> F["Submit"]
  F --> G["Three-way match<br/>PO · delivery · invoice"]
  G --> H{"Match?"}
  H -- yes --> I["Ready to pay"]
  H -- no --> J["Held + flag → owner"]
  J --> K{"Owner"}
  K -- accept --> I
  K -- reject --> L["Rejected → vendor can<br/>upload a corrected version"]
  L --> C
  I --> M["Accounts pays (UTR)"] --> N["Vendor sees PAID"]
```

### C8. Excel import
```mermaid
flowchart LR
  A["/imports → upload .xlsx"] --> B["Parse sheets<br/>Apr-26 … Nov-26"]
  B --> C["Summary: workers,<br/>places, days found"]
  C --> D["Map unknown names<br/>place · worker · activity"]
  D --> E["Reconcile: days & wages<br/>vs Excel cells"]
  E --> F{"All match or<br/>acknowledged?"}
  F -- no --> D
  F -- yes --> G["Commit as history<br/>'Imported, no photo proof'"]
```

---

## D. State machines

### D1. Project
```mermaid
stateDiagram-v2
  [*] --> SURVEY
  SURVEY --> SURVEY_SUBMITTED: supervisor submits
  SURVEY_SUBMITTED --> APPROVED: owner approves
  SURVEY_SUBMITTED --> REWORK: owner asks rework
  REWORK --> SURVEY_SUBMITTED: resubmit
  SURVEY_SUBMITTED --> DROPPED: owner drops
  APPROVED --> IN_PROGRESS: Day-0 setup
  IN_PROGRESS --> COMPLETED: all stages done
  COMPLETED --> CLOSED: bills paid, ledger settled
  DROPPED --> [*]
  CLOSED --> [*]
```

### D2. Estimate
```mermaid
stateDiagram-v2
  [*] --> DRAFT
  DRAFT --> SUBMITTED: submit
  DRAFT --> CANCELLED: cancel
  SUBMITTED --> APPROVED: owner approves
  SUBMITTED --> PARTLY_APPROVED: owner edits qty
  SUBMITTED --> REJECTED: owner rejects
  SUBMITTED --> CANCELLED: supervisor cancels
  APPROVED --> [*]
  PARTLY_APPROVED --> [*]
  REJECTED --> [*]
  CANCELLED --> [*]
```

### D3. Attendance record (one worker, one day)
```mermaid
stateDiagram-v2
  [*] --> PROVISIONAL: photo taken offline
  [*] --> MATCHING: photo uploaded
  PROVISIONAL --> MATCHING: synced
  MATCHING --> PRESENT: face matched
  MATCHING --> UNMATCHED: low score
  UNMATCHED --> PRESENT: manual tick + reason
  UNMATCHED --> ABSENT: not assigned
  PRESENT --> LOCKED: day lock at 23.59
  ABSENT --> LOCKED: day lock at 23.59
  LOCKED --> CHANGED: owner-approved change
  CHANGED --> LOCKED
```

### D4. Vendor invoice
```mermaid
stateDiagram-v2
  [*] --> RECEIVED
  RECEIVED --> MATCHING: OCR done
  MATCHING --> READY_TO_PAY: three-way match passes
  MATCHING --> HELD: mismatch
  HELD --> READY_TO_PAY: owner accepts
  HELD --> REJECTED: owner rejects
  REJECTED --> RECEIVED: vendor uploads new version
  READY_TO_PAY --> PAID: payment recorded
  PAID --> [*]
```

### D5. Red flag
```mermaid
stateDiagram-v2
  [*] --> OPEN: rule fires
  OPEN --> ACCEPTED: owner pays anyway
  OPEN --> REJECTED: owner refuses (money held back)
  OPEN --> AUTO_CLEARED: source corrected
  ACCEPTED --> [*]
  REJECTED --> [*]
  AUTO_CLEARED --> [*]
```

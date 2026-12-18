# System Architecture — MB Constructions ERP

> **Primary Sources:** `02-technical-architecture.md`, `05-backend-flows.md`, `06-mobile-app-spec.md`, `07-web-app-spec.md`, `10-security-and-nfr.md`, `13-diagrams.md`  
> **Note:** No application code is written here. This document evaluates the proposed system architecture, client relationships, and technology choices (distinguishing **Specified** vs. **Needs Approval**).

---

## 1. High-Level System Topology & Client Relationships

The proposed architecture is a **centralized API-first modular monolith** with asynchronous background workers, serving **three client surfaces** (`02-technical-architecture.md` §1, `13-diagrams.md` A1–A2):

```mermaid
flowchart TB
  subgraph Clients
    FA["1. Field Mobile App (Flutter, Android)<br/>Supervisors, Office Staff, Owner/PM"]
    WEB["2. Admin Web Dashboard (Next.js /(admin))<br/>Owner, Accounts, PM"]
    PORTAL["3. External Web Portals (Next.js /vendor, /contractor)<br/>Material Vendors & Labour Contractors (Phase 2)"]
  end

  API["Central Backend API (NestJS REST /api/v1)<br/>Auth · RBAC · ScopeGuard · Rules Engine · Ledgers"]
  WK["Background Workers (BullMQ + Redis)<br/>Face Match · Media Hash/Geo · OCR · Flags · PDF/Excel · Alerts"]
  PG[("PostgreSQL 16 + PostGIS 3")]
  S3[("AWS S3 (ap-south-1)<br/>Object Lock Media & PDFs")]

  FA <-->|"HTTPS + JWT + Sync Outbox/Pull"| API
  WEB <-->|"HTTPS + httpOnly Cookie Proxy"| API
  PORTAL <-->|"HTTPS + httpOnly Cookie Proxy"| API
  FA -.->|"Direct Presigned PUT"| S3
  API <--> PG
  API --> WK
  WK <--> PG
  WK <--> S3
```

### Relationship Between the Three Client Applications
1. **Supervisor / Field Mobile App (`apps/mobile`):** Offline-first Android client for ground execution (surveys, face-photo attendance, office staff log, progress, estimates, expenses, delivery proof) plus mobile Owner approvals. Never talks to the DB directly; syncs via `/sync/push`, `/sync/pull`, and presigned S3 URLs.
2. **Admin Web Dashboard (`apps/web/(admin)`):** Central office command center for Owner, Accounts, and optional PM (map dashboard, approval inbox, 11-tab project view, monthly attendance grid, cash advances/settlements, labour bills, flags, analytics, reports, historical Excel imports, and settings).
3. **External Web Portals (`apps/web/vendor`, `apps/web/contractor`):** Lightweight, OTP-authenticated portals hosted inside the same Next.js app (using separate route groups and middleware role isolation) for Phase 2 vendor invoicing (`/vendor`) and optional contractor read-only visibility (`/contractor`).

---

## 2. Technology Evaluation (Appropriateness & Approval Status)

| Layer | Proposed Technology | Why It Is Appropriate | Status |
|---|---|---|---|
| **Mobile App** | **Flutter 3.x (Dart 3)**, Android only | Single high-performance native-compiled Android binary; strong offline SQLite (`Drift` + `SQLCipher`) and camera/ML Kit ecosystem; meets 2 GB RAM & < 30 MB APK targets (`10-security-and-nfr.md` §4). | **Specified & Confirmed** (`12-open-questions.md` D4–D5) |
| **Mobile Local DB** | **Drift (SQLite) + SQLCipher** | Type-safe reactive queries for offline screens + AES-256 encryption at rest for worker/ledger data on field phones (`06-mobile-app-spec.md` §5). | **Specified** (`02-technical-architecture.md` §2) |
| **On-Device Face/Geo** | **Google ML Kit Face Detection** + **Geolocator** | Counts faces offline before upload and detects mock GPS (`isMocked`) without network (`06-mobile-app-spec.md` §2). | **Specified** (`02-technical-architecture.md` §2) |
| **Web & Portals** | **Next.js 15 (App Router)**, React 19, TypeScript, Tailwind + shadcn/ui | Server-rendered lightweight pages for 4G Vendor/Contractor portals (< 2.5 s LCP) + rich TanStack Query/Table/ECharts dashboards in one codebase (`07-web-app-spec.md`). | **Specified & Confirmed** (`12-open-questions.md` D5) |
| **Backend API** | **NestJS 10+ (Node 22, TypeScript)** + **Prisma ORM** | Enforces clean modular boundaries, DI, OpenAPI generation (`@nestjs/swagger`), and shared `zod` validation with Next.js via `packages/shared` (`02-technical-architecture.md` §3). | **Specified** (`02-technical-architecture.md` §2; `zod` vs `class-validator` needs lock) |
| **Database** | **PostgreSQL 16 + PostGIS 3** (AWS RDS `ap-south-1`) | ACID transactions for insert-only financial ledgers + native `ST_Distance` geospatial geofence verification + `bigint` paise support (`03-data-model.md`). | **Specified** (`02-technical-architecture.md` §2) |
| **Queue & Cache** | **Redis 7 + BullMQ** | Reliable async job queues for slow/external work (Rekognition, OCR, pHash, Puppeteer PDF, cron jobs) + 7-day `Idempotency-Key` store (`05-backend-flows.md`). | **Specified** (Host: ElastiCache vs Upstash **Needs Approval**) |
| **Object Storage** | **AWS S3 (`ap-south-1`)** with Object Lock | Keeps all photos/PDFs in India (DPDP), scales cheaply (~55 GB/yr), supports direct presigned PUT/GET and immutability (`10-security-and-nfr.md`). | **Specified** (`02-technical-architecture.md` §2) |
| **Face Matching** | **AWS Rekognition Collections** (`ap-south-1`) | Zero ML-ops overhead for ~150 searches/day; behind `FaceMatchProvider` interface for future portability (`02-technical-architecture.md` §2). | **Specified** (Budget **Needs Approval** per `Q9`) |
| **Invoice OCR (P2)** | **AWS Textract (`AnalyzeExpense`)** or **Google Document AI** | Extracts Indian GST invoice tables/GSTINs cleanly behind `OcrProvider` interface (`02-technical-architecture.md` §2). | **Needs Approval** (Provider choice & `Q9` budget; Phase 2) |
| **Notifications** | **FCM** (Push), **MSG91** (DLT SMS), **AWS SES** (Email) | Standard India-compliant stack (MSG91 handles mandatory TRAI DLT templates for OTP/alerts) (`02-technical-architecture.md` §2). | **Specified** (Budget **Needs Approval** per `Q9`) |
| **Maps** | **Google Maps** (`google_maps_flutter`, `@vis.gl/react-google-maps`) | Accurate rural Odisha road/satellite coverage for site surveys and dashboard pins (`02-technical-architecture.md` §2). | **Specified** (API key budget **Needs Approval** per `Q9`) |
| **PDF & Excel** | **Puppeteer** (HTML → PDF) + **exceljs** | Pixel-accurate branded survey/PO PDFs and exact Excel formula/layout parity (`=BJ55*540`) (`09-data-import-plan.md`). | **Specified** (`02-technical-architecture.md` §2) |
| **Hosting & IaC** | **AWS ECS Fargate** (API/Worker), **Terraform**, **Vercel or ECS** (Web) | Low-ops serverless containers in `ap-south-1` with reproducible Terraform IaC (`02-technical-architecture.md` §2). | **Needs Approval** (Web: Vercel vs ECS for DPDP alignment) |

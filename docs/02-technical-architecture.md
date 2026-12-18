# 02 — Technical Architecture

## 1. Overview

One backend (NestJS + PostgreSQL) serves three clients. Clients never touch the database. All business rules live in the API. Photos go straight from phone to object storage with presigned URLs. Slow work runs in background workers.

```mermaid
flowchart LR
  subgraph Clients
    FA[Field app<br/>Flutter, Android<br/>offline store + outbox]
    WA[Admin web<br/>Next.js]
    VP[Vendor / contractor portal<br/>Next.js /vendor, /contractor]
  end
  subgraph Backend[AWS Mumbai]
    API[API - NestJS<br/>REST /api/v1 + OpenAPI<br/>auth, RBAC, rules, ledgers]
    WK[Workers - BullMQ<br/>face match, OCR, hashing,<br/>flags, PDF/Excel, alerts]
    PG[(PostgreSQL 16<br/>+ PostGIS)]
    RD[(Redis<br/>queue + cache)]
    S3[(S3<br/>photos, PDFs)]
  end
  subgraph External
    REK[Face match<br/>AWS Rekognition]
    OCR[OCR<br/>Textract / Document AI]
    FCM[FCM push]
    SMS[SMS gateway<br/>MSG91]
    SES[Email - SES]
    GM[Google Maps]
  end
  FA -->|HTTPS| API
  WA --> API
  VP --> API
  FA -.presigned PUT.-> S3
  API --> PG
  API --> RD
  API --> S3
  RD --> WK
  WK --> PG
  WK --> S3
  WK --> REK
  WK --> OCR
  WK --> FCM
  WK --> SMS
  WK --> SES
  FA --> GM
  WA --> GM
```

## 2. Stack

| Layer | Choice | Notes |
|---|---|---|
| Field app | Flutter 3.x (Dart 3), Android only | Riverpod, go_router, Drift (SQLite + SQLCipher), dio, camera, geolocator, google_mlkit_face_detection, workmanager, firebase_messaging, flutter_localizations + intl (or, hi, en) |
| Web | Next.js 15 (App Router), TypeScript, React 19 | Tailwind, shadcn/ui, TanStack Query + Table, react-hook-form + zod, ECharts, @vis.gl/react-google-maps |
| API | NestJS 10+, Node 22, TypeScript | Prisma ORM, class-validator or zod pipes, @nestjs/swagger, Passport JWT |
| DB | PostgreSQL 16 + PostGIS 3 | RDS, Multi-AZ optional (5 sites → single-AZ + PITR is enough at start) |
| Queue/cache | Redis 7 + BullMQ | ElastiCache or Upstash |
| Storage | S3 ap-south-1 | Object Lock (governance) on `media/` prefix; lifecycle to IA after 180 days |
| Face match | AWS Rekognition (Collections) in ap-south-1 | Behind `FaceMatchProvider` interface |
| OCR | AWS Textract AnalyzeExpense or Google Document AI | Behind `OcrProvider` interface; Phase 2 |
| Push/SMS/email | FCM, MSG91 (DLT-registered templates), SES | Behind `Notifier` interface |
| PDF | Puppeteer (HTML → PDF) in worker | Templates in `apps/api/src/reports/templates` |
| Excel | exceljs | Import + export |
| Hosting | ECS Fargate (api, worker), RDS, ElastiCache, S3, CloudFront; web on Vercel (or ECS) | Terraform in `infra/` |
| Observability | Sentry (all apps), pino logs → CloudWatch, OpenTelemetry traces | Uptime check on `/health` |
| CI/CD | GitHub Actions | lint, test, build; deploy on main; Flutter AAB to Play internal track |

## 3. Monorepo layout

```
mb-erp/
├─ apps/
│  ├─ api/                 # NestJS
│  │  ├─ src/
│  │  │  ├─ main.ts
│  │  │  ├─ common/        # guards, interceptors, filters, pagination, money utils
│  │  │  ├─ auth/          # OTP, password+TOTP, JWT, refresh, device binding
│  │  │  ├─ users/
│  │  │  ├─ places/        # places, projects, stages, Day-0 setup
│  │  │  ├─ surveys/
│  │  │  ├─ media/         # presign, complete, hashing
│  │  │  ├─ workers/       # registry, faces, rates
│  │  │  ├─ attendance/    # sessions, records, grid, lock
│  │  │  ├─ staff-log/
│  │  │  ├─ progress/
│  │  │  ├─ rate-cards/
│  │  │  ├─ estimates/
│  │  │  ├─ cash/          # advances, expenses, ledger
│  │  │  ├─ allowance/
│  │  │  ├─ labour-bills/  # contractor accounts, wage sheet
│  │  │  ├─ vendors/
│  │  │  ├─ purchase/      # material requests, POs, deliveries
│  │  │  ├─ invoices/      # invoices, versions, match, payments
│  │  │  ├─ approvals/
│  │  │  ├─ flags/         # rules engine
│  │  │  ├─ analytics/
│  │  │  ├─ reports/
│  │  │  ├─ notifications/
│  │  │  ├─ sync/
│  │  │  ├─ imports/       # Excel history import
│  │  │  └─ audit/
│  │  ├─ prisma/schema.prisma
│  │  └─ test/
│  ├─ worker/              # same codebase, different entrypoint (BullMQ processors)
│  ├─ web/                 # Next.js
│  └─ mobile/              # Flutter
├─ packages/
│  ├─ shared/              # zod schemas, enums, money/date utils (TS)
│  └─ api-client/          # generated TS client from OpenAPI
├─ infra/                  # Terraform
└─ docs/                   # these files
```

Tooling: pnpm workspaces + Turborepo for TS apps; Flutter app built separately; Dart client generated with `openapi-generator` (dart-dio).

## 4. Backend module design

Each NestJS module = controller (HTTP), service (rules), repository (Prisma), events (emit), dto (validation). Modules talk through services or domain events, never another module's tables directly.

Cross-cutting pieces:
- **AuthGuard** (JWT) + **RolesGuard** (`@Roles('OWNER')`) + **ScopeGuard** (checks `placeId` / `vendorId` / `contractorId` belongs to user).
- **IdempotencyInterceptor**: stores `Idempotency-Key` + response in Redis 7 days.
- **AuditInterceptor**: writes `audit_log` for mutating requests (before/after via Prisma middleware).
- **Money**: all amounts integer paise (`bigint` in DB, `number` safe up to ₹90 trillion in JS; use `bigint` only in ledger sums).
- **Time**: UTC in DB; IST (`Asia/Kolkata`) for "business date" fields stored as `date`.
- **Events**: `EventEmitter2` in-process → BullMQ for async jobs. Event list in `05-backend-flows.md`.

## 5. Field app architecture (Flutter)

```
lib/
├─ main.dart
├─ app/            # router, theme, l10n, DI (Riverpod providers)
├─ core/           # api client, auth, db (Drift), sync engine, camera, location, errors
├─ features/
│  ├─ auth/
│  ├─ home/
│  ├─ sites/
│  ├─ survey/
│  ├─ workers/
│  ├─ attendance/
│  ├─ staff_log/
│  ├─ progress/
│  ├─ estimates/
│  ├─ expenses/
│  ├─ ledger/
│  ├─ material/    # Phase 2
│  ├─ approvals/   # owner only
│  └─ sync/
└─ l10n/           # app_en.arb, app_hi.arb, app_or.arb
```
Each feature: `data/` (DAO, remote), `domain/` (models, use cases), `ui/` (screens, widgets, controllers). Details in `06-mobile-app-spec.md`.

## 6. Web architecture (Next.js)

- App Router with route groups: `(auth)`, `(admin)`, `vendor`, `contractor`.
- Server components for layout and first data load on vendor/contractor pages; client components + TanStack Query for dashboards.
- Auth: Next.js route handlers `/api/session/*` call the API, store access/refresh tokens in **httpOnly, Secure, SameSite=Lax** cookies; middleware refreshes tokens and enforces role per route group.
- Details in `07-web-app-spec.md`.

## 7. Environments

| Env | Purpose | Data |
|---|---|---|
| local | dev | docker-compose: postgres+postgis, redis, minio, mailpit |
| staging | QA, UAT, demo company | seeded demo data |
| production | live | real data, backups |

## 8. Dev conventions

- TypeScript strict; ESLint + Prettier; Dart `flutter_lints` + `very_good_analysis`.
- Conventional commits; PR per feature; at least one review; CI green required.
- DB changes only via Prisma migrations; never edit applied migrations.
- Feature flags in `settings` table for gradual rollout (e.g. `ocr.enabled`).
- Secrets in AWS Secrets Manager; `.env.example` in repo, never real values.
- API changes: update OpenAPI → regenerate TS and Dart clients in the same PR.
- Tests: rules/ledger/wage math must have unit tests with the examples from the PRD (e.g. 18 × ₹200 = ₹3,600; 20 × 25 × ₹200 = ₹1,00,000).

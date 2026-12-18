# Architecture Decision Records (ADRs) — MB Constructions ERP

> **Purpose:** Formal lock of the foundational architecture decisions for Phase 0.  
> **Constraint:** Preserves the modular monolith, PostgreSQL/PostGIS, Flutter + Drift/SQLCipher, Next.js, and NestJS without inventing business requirements or writing application code.

---

## ADR-001: Modular Monolith Backend (NestJS + BullMQ)
- **Status:** Confirmed (`02-technical-architecture.md`)
- **Decision:** Build `apps/api` (HTTP REST `/api/v1`) and `apps/worker` (BullMQ async jobs/cron) from a single NestJS 10+ TypeScript codebase. Modules communicate only via exported services or `EventEmitter2` domain events.
- **Rationale:** Avoids microservices overhead for a single-company, ≤ 5 active site workload while keeping clean domain boundaries.

## ADR-002: Primary Database (PostgreSQL 16 + PostGIS 3 + Prisma)
- **Status:** Confirmed DB (`03-data-model.md`) / Recommended Schema Structure (`TD-04`)
- **Decision:** Use PostgreSQL 16 with PostGIS 3 on AWS RDS (`ap-south-1`). Organize Prisma schema into domain files (`prismaSchemaFolder`) with custom SQL migrations for PostGIS `geography(Point,4326)`, GiST indexes, `supervisor_balances` view, and monthly `audit_log` partitioning. Enforce integer paise (`bigint`) and insert-only financial ledgers.

## ADR-003: Single-Region India Hosting (`ap-south-1` Mumbai)
- **Status:** Confirmed Residency (`10-security-and-nfr.md` §2) / Recommended Web & Redis (`TD-01`, `TD-02`)
- **Decision:** Host API, Workers, RDS, ElastiCache Redis, S3, Rekognition, and Next.js Web (`ECS Fargate`) inside AWS `ap-south-1` (Mumbai) VPC.
- **Rationale:** Guarantees DPDP Act 2023 data residency and eliminates Vercel seat/bandwidth fees.

## ADR-004: Offline-First Android Field App (Flutter + Drift/SQLCipher)
- **Status:** Confirmed (`12-open-questions.md` D4–D5, `06-mobile-app-spec.md`)
- **Decision:** Android-only Flutter 3.x app using `Drift` + `SQLCipher` (key in Android Keystore), `Riverpod`, `go_router`, `camera` (no gallery), `google_mlkit_face_detection`, `geolocator`, and `workmanager` outbox sync with client-generated UUIDv7 and `Idempotency-Key`.

## ADR-005: Unified Web App & Portals (Next.js 15 App Router)
- **Status:** Confirmed (`12-open-questions.md` D5, `07-web-app-spec.md`)
- **Decision:** Single Next.js 15 TypeScript app serving `/(admin)` (Owner, Accounts, PM), `/vendor` (Phase 2), and `/contractor` (Phase 2 optional), backed by `/api/session/*` `httpOnly` cookie proxy and `middleware.ts` role routing.

## ADR-006: Shared Validation & Contract-First OpenAPI (`Zod` + `nestjs-zod`)
- **Status:** Recommended (`TD-03`, `TD-05`)
- **Decision:** Define domain schemas once in `packages/shared` using `zod`, enforce them in NestJS via `nestjs-zod`, generate `apps/api/openapi.json`, and generate TypeScript (`packages/api-client`) and Dart (`dart-dio`) clients in CI.

## ADR-007: Direct-to-S3 Media & Async Verification Pipeline
- **Status:** Confirmed (`05-backend-flows.md` §3, `10-security-and-nfr.md`)
- **Decision:** Clients upload photos directly to private S3 (`ap-south-1`, Object Lock) via 10-minute presigned PUT URLs. Completion triggers BullMQ `media.process` for SHA-256 verification, EXIF stripping, 64-bit `pHash` duplicate detection, and PostGIS geofence distance calculation.

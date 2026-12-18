# Technical Decision Register — Phase 0.1

> **Status:** Conditional GO for Phase 0 Foundation  
> **Principle:** Preserve the confirmed modular monolith (`NestJS` + `PostgreSQL 16/PostGIS` + `Next.js 15` + `Flutter + Drift/SQLCipher`) while resolving the 10 outstanding technical decisions with cost-efficient, production-ready recommendations.  
> **Note:** Items marked `[Confirmed]` are already locked in `01-PRD.md` / `12-open-questions.md`; items marked `[Recommended]` await final sign-off.

---

## TD-01: Web Hosting — Vercel vs. AWS ECS (`ap-south-1`)

- **Status:** `[Recommended]`
- **Recommended Option:** **AWS ECS Fargate (`ap-south-1` Mumbai) behind CloudFront + ALB** (containerized Next.js standalone build).
- **Alternative Options:**
  1. **Vercel Pro** (with Mumbai `bom1` function region).
  2. **AWS Amplify / App Runner**.
- **Advantages & Disadvantages:**
  - *ECS Fargate (`ap-south-1`):* + Keeps 100% of compute, cookies, SSR logs, and API traffic inside India (`ap-south-1`) for strict DPDP Act 2023 residency; + Zero extra vendor billing; + Private VPC communication to NestJS ALB (no public internet hop for SSR). − Requires Terraform/ECS task definition maintenance.
  - *Vercel:* + Zero-ops deployments and preview URLs. − Edge middleware/CDN logs and control plane sit outside India; Pro plan adds per-seat cost ($20/dev/mo) + bandwidth overages.
- **Estimated Operating Cost:** **~$12–$18/month** (0.25 vCPU / 0.5 GB Fargate Spot/On-Demand task in `ap-south-1`, shared CloudFront/ALB).
- **Security Implications:** Keeps `httpOnly` cookie session proxy (`/api/session/*`) inside the same AWS VPC as the NestJS API; unified AWS WAF rules.
- **Scalability:** Auto-scales ECS tasks horizontally; CloudFront caches static Next.js assets globally/regionally.
- **Maintenance Complexity:** Low–Medium (one Terraform stack + GitHub Actions ECR deploy, same pattern as `apps/api`).
- **Integration Dependencies:** AWS ECR, CloudFront, ALB, Secrets Manager.
- **Reason for Final Recommendation:** At ≤ 10 office users + ~5–20 vendors/contractors, running Next.js on a small ECS Fargate task in `ap-south-1` guarantees strict Indian data residency (DPDP Act 2023), eliminates Vercel seat/bandwidth fees, and keeps all infra in one AWS account.

---

## TD-02: Redis Hosting — AWS ElastiCache vs. Upstash

- **Status:** `[Recommended]`
- **Recommended Option:** **AWS ElastiCache for Redis (`cache.t4g.micro`, Single-AZ, `ap-south-1`)**.
- **Alternative Options:**
  1. **Upstash Redis** (Serverless, Mumbai region).
  2. **Self-hosted Redis on EC2/ECS**.
- **Advantages & Disadvantages:**
  - *ElastiCache (`t4g.micro`):* + Sub-millisecond private VPC latency to NestJS and BullMQ workers; + Predictable flat pricing with no per-command surprises (BullMQ polls frequently, which can inflate serverless per-request bills); + VPC-isolated (no public endpoint). − Fixed monthly cost even when idle.
  - *Upstash:* + Pay-per-request, zero VPC config. − BullMQ polling/blocking commands (`BRPOPLPUSH`/`BZPOPMIN`) generate high command counts; public TLS hop outside VPC unless PrivateLink (expensive) is used.
- **Estimated Operating Cost:** **~$11–$13/month** (`cache.t4g.micro` in `ap-south-1`).
- **Security Implications:** Private subnet only, security group restricted to ECS API/Worker tasks, transit encryption enabled.
- **Scalability:** Vertical scaling (`t4g.small`+) or cluster mode via Terraform if queue volume grows.
- **Maintenance Complexity:** Very Low (fully managed by AWS).
- **Integration Dependencies:** BullMQ (`apps/api`, `apps/worker`), `IdempotencyInterceptor`, rate limiter.
- **Reason for Final Recommendation:** BullMQ workers continuously poll Redis. ElastiCache `t4g.micro` gives predictable ~$12/mo cost, private VPC security, and zero per-command billing risk.

---

## TD-03: NestJS Validation — Zod Pipes & Shared Validation Packages

- **Status:** `[Recommended]`
- **Recommended Option:** **Standardize on `zod` + `nestjs-zod`** using schemas defined in `packages/shared`.
- **Alternative Options:** `class-validator` + `class-transformer` (NestJS default) with separate `zod` schemas in `packages/shared`.
- **Advantages & Disadvantages:**
  - *Zod + `nestjs-zod`:* + Single source of truth for DTO validation across NestJS (`apps/api`), Next.js (`react-hook-form`), and TypeScript types (`z.infer`); + Eliminates drift between API and frontend forms; + Integrates with `@nestjs/swagger` for OpenAPI generation. − Slightly smaller NestJS community footprint than `class-validator`.
  - *`class-validator`:* − Requires duplicating every DTO/form rule in `packages/shared` for Next.js.
- **Estimated Operating Cost:** **$0** (OSS).
- **Security Implications:** Strict input validation (`safeParse`), strips unknown fields by default, prevents mass-assignment.
- **Scalability:** Negligible CPU overhead; easily scales with NestJS.
- **Maintenance Complexity:** Low (one schema file per domain entity).
- **Integration Dependencies:** `packages/shared`, `@nestjs/swagger`, `apps/web` (`react-hook-form`).
- **Reason for Final Recommendation:** Eliminates validation duplication between backend and frontend while keeping OpenAPI generation intact.

---

## TD-04: Prisma Schema Organization & Migration Strategy

- **Status:** `[Recommended]`
- **Recommended Option:** **Single `schema.prisma` (or Prisma `prismaSchemaFolder` multi-file feature in Prisma 5.15+/6) with strict `prisma migrate deploy` in CI/CD and separate DB roles (`migrator`, `app`, `readonly`)**.
- **Alternative Options:** Raw SQL migrations (Knex/Flyway) or TypeORM.
- **Advantages & Disadvantages:**
  - *Prisma + `prismaSchemaFolder`:* + Organizes 45+ tables cleanly by domain (`identity.prisma`, `places.prisma`, `workforce.prisma`, `cash.prisma`, `procurement.prisma`, `controls.prisma`) while compiling to one atomic Prisma Client; + Custom SQL migrations (`--create-only`) support PostGIS `geography(Point,4326)`, GiST indexes, `supervisor_balances` view, and monthly `audit_log` partitions. − PostGIS `geography` columns must use `Unsupported("geography(Point,4326)")` + raw SQL helpers.
- **Estimated Operating Cost:** **$0** (OSS).
- **Security Implications:** `migrator` role runs DDL in CI/CD only; runtime `app` role has DML-only privileges (`SELECT, INSERT, UPDATE`, no `DROP/ALTER`); `readonly` role for analytics/BI.
- **Scalability:** Supports connection pooling (`pgBouncer` or RDS Proxy if needed later) and monthly table partitioning on `audit_log`.
- **Maintenance Complexity:** Low–Medium (never edit applied migrations; `prisma migrate deploy` gated before ECS rolling deploy).
- **Integration Dependencies:** PostgreSQL 16 + PostGIS 3, GitHub Actions CI/CD.
- **Reason for Final Recommendation:** Preserves Prisma type-safety across NestJS modules while cleanly accommodating PostGIS, SQL views, and partitioned audit tables via custom migration SQL.

---

## TD-05: API Path & Parameter Consistency (`INC-01`–`INC-08`)

- **Status:** `[Recommended]`
- **Recommended Option:** Resolve all 8 inconsistencies in `openapi.json` (single source of truth) before generating TS/Dart clients. *(Full mapping in [API_CONSISTENCY_AUDIT.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/API_CONSISTENCY_AUDIT.md)).*
- **Summary of Locks:**
  - `INC-01`: Use `POST /ledgers/{entryId}/reverse` (plural).
  - `INC-02`: Use `GET /sync/pull?cursor=` (param `cursor`).
  - `INC-03`: Use async `POST /reports` → `GET /reports/{jobId}` for all PDF/Excel reports.
  - `INC-04`: `estimates.place_id` required + `project_id` nullable.
  - `INC-05`: Add `POST /attendance-records/{id}/change-request` for post-lock edits.
  - `INC-06`: Standardize on `zod` (`nestjs-zod`).
  - `INC-07`: Lock ECS (`ap-south-1`) + ElastiCache; defer OCR provider to Phase 2.
  - `INC-08`: Exempt `OWNER` and `PM` from single-device binding on mobile (or allow 1 web + 1 mobile); enforce strict 1-device binding on `SUPERVISOR` and `OFFICE_STAFF`.
- **Estimated Operating Cost / Security / Scalability:** $0; enforces strict contract-first API security and prevents client/server drift.

---

## TD-06: `estimates.place_id` Foreign-Key Requirement

- **Status:** `[Recommended]`
- **Recommended Option:** **`place_id uuid NOT NULL REFERENCES places(id)`** and **`project_id uuid NULL REFERENCES projects(id)`** on `estimates`.
- **Alternative Options:** `project_id NOT NULL` only (would block estimates for `STORE` or `OFFICE`).
- **Advantages & Disadvantages:** + Supports estimates for `TOWER_SITE` (auto-linking active `project_id`), `STORE` (e.g., Trisulia Store), and `OFFICE`; + Matches `POST /estimates` payload in `04-api-spec.md`.
- **Estimated Operating Cost / Security / Scalability:** $0; `ScopeGuard` validates `place_id` assignment for Supervisors; indexed on `(place_id, for_date)`.
- **Reason for Final Recommendation:** MB Constructions operates stores and an office alongside tower sites (`01-PRD.md` F2); requiring `place_id` with optional `project_id` supports all place types without schema workarounds.

---

## TD-07: Attendance Post-Lock Request & Approval Flow

- **Status:** `[Recommended]`
- **Recommended Option:** Add explicit **`POST /attendance-records/{id}/change-request`** (Supervisor) → creates an `approvals` item (`entity_type = ATTENDANCE_CHANGE`) → Owner approves/rejects via `POST /approvals/{id}/approve|reject` → updates `attendance_records` + recalculates `wage_paise` and `allowance_draws` (`05-backend-flows.md` §5.1).
- **Alternative Options:** Owner manually edits via `PATCH /attendance-records/{id}` without a formal request record.
- **Advantages & Disadvantages:** + Full audit trail of *who* requested the post-lock change and *why*; + Surfaces cleanly in Owner's Approval Inbox alongside expenses/estimates; + Offline-friendly (Supervisor can submit request from Field App).
- **Security Implications:** Prevents silent post-lock tampering; `attendance.dayLock` remains immutable without Owner approval.
- **Reason for Final Recommendation:** Satisfies `05-backend-flows.md` §5.1 (*"Changes after lock → approval request to owner"*) and `07-web-app-spec.md` §4.2 (*"attendance change"* filter in Approval Inbox).

---

## TD-08: Object Storage & Media Processing Architecture

- **Status:** `[Confirmed Core / Recommended Pipeline]`
- **Recommended Option:** **Private AWS S3 (`ap-south-1`) with Object Lock (Governance mode) on `media/` + Lifecycle to Standard-IA after 180 days + Presigned PUT (10m) / GET (5m) + BullMQ `media.process` worker (concurrency 4)**.
- **Alternative Options:** Upload multipart files through NestJS API (rejected: saturates API memory/bandwidth on 2G/3G uploads).
- **Estimated Operating Cost:** **~$1.50–$3.00/month** in Year 1 (~55 GB/year at ₹2/GB S3 + IA tiering).
- **Security Implications:** Zero public S3 access; SSE-S3/KMS encryption; file-type magic-byte sniffing; 10 MB max; EXIF stripped; SHA-256 + 64-bit `pHash` (Hamming ≤ 6) + PostGIS `ST_Distance` geofence verification.
- **Scalability:** Handles 500+ photos/day effortlessly; direct-to-S3 decouples API from binary transfers.
- **Reason for Final Recommendation:** Directly satisfies `02-technical-architecture.md`, `05-backend-flows.md` §3, and `10-security-and-nfr.md` §1 & §4.

---

## TD-09: CI/CD & Staging Deployment Architecture

- **Status:** `[Recommended]`
- **Recommended Option:** **GitHub Actions + AWS OIDC (no static IAM keys) → Staging auto-deploy on `main`, Production manual-approval gate + Flutter AAB to Google Play Internal Track**.
- **Alternative Options:** AWS CodePipeline or manual SSH/Docker deploys.
- **Advantages & Disadvantages:** + Zero-cost for private/public repos (within GitHub Free/Team minutes); + Runs `pnpm lint`, `tsc`, `jest` (Testcontainers), `playwright`, `flutter test`, and OpenAPI client-sync check on every PR; + Safe `prisma migrate deploy` step before ECS rolling update.
- **Estimated Operating Cost:** **$0–$10/month** (GitHub Actions free tier / minimal overage; Google Play Console one-time $25 fee).
- **Security Implications:** OIDC federation eliminates long-lived AWS keys in GitHub; `pnpm audit` + Dependabot enabled.
- **Reason for Final Recommendation:** Standard, auditable, low-cost pipeline matching `02-technical-architecture.md` §2 & §8.

---

## TD-10: Environment Variables & Secrets Management

- **Status:** `[Recommended]`
- **Recommended Option:** **AWS Secrets Manager (`ap-south-1`)** for sensitive secrets (DB credentials, JWT/TOTP keys, Rekognition/MSG91/Google Maps keys) injected into ECS Task Definitions at runtime + **AWS SSM Parameter Store** (or `.env` non-secret config) for non-sensitive flags.
- **Alternative Options:** Plain `.env` files in ECS or HashiCorp Vault (overkill for 1-company scale).
- **Estimated Operating Cost:** **~$2–$4/month** ($0.40/secret/month for ~5–8 secrets in Secrets Manager).
- **Security Implications:** Secrets never committed to Git; `.env.example` only in repo; yearly rotation policy (`10-security-and-nfr.md` §1); mobile secrets (`SQLCipher` key, JWTs) stored in Android Keystore via `flutter_secure_storage`.
- **Reason for Final Recommendation:** Native ECS integration, encrypted with KMS, and satisfies `02-technical-architecture.md` §8 and `10-security-and-nfr.md` §1.

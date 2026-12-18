# Phase 0 Execution Checklist (Weeks 1–2)

> **Objective:** Complete all client sign-offs, historical data dry-runs, infrastructure scaffolding, and technical validations **before** writing Phase 1 business module code.

---

## Step 1: Client Sign-Off & External Onboarding (Days 1–3)
- [ ] **1.1** Conduct client review of [CLIENT_CLARIFICATION_QUESTIONNAIRE.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/CLIENT_CLARIFICATION_QUESTIONNAIRE.md) and obtain answers for blocking questions (`Q1`–`Q4`, `Q7`, `Q9`–`Q11`).
- [ ] **1.2** Obtain Owner sign-off on [DECISION_REGISTER.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/DECISION_REGISTER.md) (`AMB-01`–`AMB-04`).
- [ ] **1.3** Collect actual historical `.xlsx` files (`Staff Attendance details 26-27.xlsx`, Office Staff sheet), vendor list, and rate sheets (`Q1`).
- [ ] **1.4** Confirm technical locks in [TECHNICAL_DECISION_REGISTER.md](file:///Users/suvrasamir/Downloads/mb-constructions-docs/TECHNICAL_DECISION_REGISTER.md) (`TD-01`–`TD-10`).
- [ ] **1.5** Register **MSG91** account and submit **TRAI DLT** sender ID & OTP/alert SMS templates (1–2 week telecom lead time; `R9`).

## Step 2: Monorepo, CI/CD & Infrastructure Scaffolding (Days 2–6)
- [ ] **2.1** Initialize `mb-erp` monorepo (`pnpm` + Turborepo): `apps/api`, `apps/worker`, `apps/web`, `apps/mobile`, `packages/shared`, `packages/api-client`, `infra/`.
- [ ] **2.2** Set up `docker-compose.yml` for local development (PostgreSQL 16 + PostGIS 3, Redis 7, MinIO, Mailpit).
- [ ] **2.3** Author Terraform modules in `infra/` for `ap-south-1` Staging environment (VPC, ECS Fargate, RDS PostgreSQL, ElastiCache Redis, S3 with Object Lock, CloudFront/ALB, Secrets Manager).
- [ ] **2.4** Configure GitHub Actions CI (`lint`, `test`, `build`, OIDC deploy to Staging) and Sentry projects (`api`, `web`, `mobile`).
- [ ] **2.5** Verify `/health` and `/health/ready` (DB, Redis, S3) on Staging.

## Step 3: Schema, Contract & Hardware Validation (Days 5–10)
- [ ] **3.1** Author Prisma schema v1 (`prismaSchemaFolder`) incorporating `INC-01`–`INC-08` fixes (`estimates.place_id`, post-lock attendance change request, `advances.status`) + custom SQL migration for PostGIS, `supervisor_balances` view, and `audit_log` partitioning.
- [ ] **3.2** Create seed script (activities in `en/or/hi`, `NEW_TOWER` & `DISMANTLING` stage templates, initial rate card, default `settings`).
- [ ] **3.3** Generate initial `apps/api/openapi.json` and verify TypeScript (`packages/api-client`) + Dart (`dart-dio`) client generation.
- [ ] **3.4** **Mobile Hardware Spike:** Build minimal Flutter shell (`Drift` + `SQLCipher` + `camera` + `google_mlkit_face_detection` + `geolocator` + `Noto Sans Oriya`) and benchmark on a **2 GB RAM Android 8/10** device (verify `< 3 s` cold start, `< 30 MB` APK, and mock-GPS detection).

## Step 4: Historical Import Dry-Run & Prototype Sign-Off (Days 8–14)
- [ ] **4.1** Run `exceljs` dry-run parser on the client's actual `.xlsx` files; identify unmatched place/worker/activity aliases.
- [ ] **4.2** Conduct 1-hour mapping & wage reconciliation review with Owner + Accounts (`09-data-import-plan.md` §6).
- [ ] **4.3** Deliver clickable Figma prototypes for Field App (`Today`, `Attendance`, `Expense`, `Estimate`, `Survey`) and Admin Web (`Dashboard`, `Approvals`, `Site 11-tab page`).
- [ ] **4.4** **Phase 0 Exit Gate:** Owner signs off Figma screens, reconciled Excel dry-run, and Staging health before Sprint 1 begins.

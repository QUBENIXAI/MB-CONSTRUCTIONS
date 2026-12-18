# Infrastructure Plan — AWS Mumbai (`ap-south-1`)

> **Primary Sources:** `02-technical-architecture.md` §2 & §7, `10-security-and-nfr.md`, `13-diagrams.md` A4, `TECHNICAL_DECISION_REGISTER.md`  
> **Data Residency:** 100% of compute, database, cache, and object storage hosted in **AWS `ap-south-1` (Mumbai)**.

---

## 1. Production & Staging Architecture

```mermaid
flowchart LR
  U["Users (Android App, Browsers)"] --> CF["CloudFront + AWS WAF"]
  CF --> ALB["Application Load Balancer"]
  subgraph VPC["VPC (ap-south-1)"]
    ALB --> WEB["ECS Fargate: web (Next.js)"]
    ALB --> API["ECS Fargate: api (NestJS)"]
    WEB -->|internal| ALB
    API --> RDS[("RDS PostgreSQL 16 + PostGIS<br/>db.t4g.small · PITR 35d")]
    API --> EC[("ElastiCache Redis 7<br/>cache.t4g.micro")]
    EC --> WRK["ECS Fargate: worker (BullMQ)"]
    WRK --> RDS
  end
  API & WRK --> S3[("S3 Private Bucket<br/>Object Lock · SSE-S3")]
  API & WRK --> SM["Secrets Manager"]
  API & WRK --> CW["CloudWatch + Sentry"]
```

---

## 2. Environment Matrix

| Environment | Purpose | Hosting / Infra | Data |
|---|---|---|---|
| **local** | Developer workstation | `docker-compose`: PostgreSQL 16 + PostGIS, Redis 7, MinIO (S3 mock), Mailpit (email mock) | Seeded dev fixtures |
| **staging** | QA, UAT, monthly DR restore drill | Terraform-managed ECS Fargate (`ap-south-1`), `db.t4g.micro`, `cache.t4g.micro`, S3 staging bucket | Seeded demo company + Excel dry-run |
| **production** | Live MB Constructions ERP | Terraform-managed ECS Fargate (`api`, `worker`, `web`), `db.t4g.small` (35d PITR), `cache.t4g.micro`, S3 with Object Lock | Real client data |

---

## 3. Estimated Monthly Running Cost (5 Active Sites, Production)

| Component | Sizing / Usage | Est. Monthly Cost (USD) |
|---|---|---|
| **ECS Fargate (`api`, `worker`, `web`)** | 3 small tasks (0.25–0.5 vCPU, 0.5–1 GB RAM) | ~$35–$45 |
| **RDS PostgreSQL 16 (`db.t4g.small`)** | Single-AZ + 20–50 GB gp3 + 35d PITR | ~$25–$35 |
| **ElastiCache Redis (`cache.t4g.micro`)** | Single node | ~$12 |
| **ALB + CloudFront + WAF** | Shared ALB, low traffic | ~$20–$25 |
| **AWS S3 + Rekognition + SES** | ~55 GB/yr S3 + ~150 face searches/day + SES | ~$5–$10 |
| **Secrets Manager + CloudWatch** | ~6–8 secrets + 30d pino logs | ~$5–$8 |
| **External APIs (MSG91 SMS, Google Maps)** | OTP/critical SMS (~₹500–₹1,500/mo) + Maps free tier/low usage | ~$10–$20 |
| **Total Estimated Production Opex** | *(Excludes Phase 2 OCR; Staging adds ~$35–$45 if left running 24/7, or ~$10 if scaled to 0 off-hours)* | **~$112–$155 / month** *(~₹9,500–₹13,000/mo)* |

---

## 4. CI/CD Pipeline (GitHub Actions + AWS OIDC)

1. **On Pull Request:**
   - `pnpm install --frozen-lockfile` → `pnpm lint` → `tsc --noEmit` → `jest` unit & Testcontainers integration tests → `playwright` smoke → `openapi.json` diff check (`packages/api-client` & Dart client must be in sync) → `pnpm audit`.
   - `flutter analyze` → `flutter test` → `flutter build apk --flavor dev`.
2. **On Merge to `main` (Auto-Deploy to Staging):**
   - Build & push Docker images (`api`, `worker`, `web`) to AWS ECR.
   - Run `prisma migrate deploy` (using `migrator` DB role) against Staging RDS.
   - Update ECS services (`api`, `worker`, `web`) with rolling deployment + `/health/ready` check.
   - Build Flutter AAB (`staging` flavor) → upload to Google Play Internal Testing track.
3. **Production Release:**
   - Tag-triggered (`v*.*.*`) workflow with **GitHub Environment Manual Approval Gate** (Owner/Tech Lead) → `prisma migrate deploy` → ECS rolling deploy → Flutter AAB promoted to Closed/Production track.

---

## 5. Environment Variables & Secrets Management (`TD-10`)

- **Repository:** `.env.example` committed with placeholder keys only; `.env*` gitignored.
- **AWS Secrets Manager (`ap-south-1`):** Stores `DATABASE_URL` (app role), `MIGRATOR_DATABASE_URL`, `REDIS_URL`, `JWT_PRIVATE_KEY` / `JWT_PUBLIC_KEY`, `TOTP_ENCRYPTION_KEY`, `BANK_ACCOUNT_ENC_KEY`, `MSG91_API_KEY`, `GOOGLE_MAPS_API_KEY`, `SENTRY_DSN`.
- **Injection:** ECS Task Definitions reference Secrets Manager ARNs directly (`secrets` block) so secrets never touch disk or CI logs.
- **Rotation:** Yearly rotation for API/encryption keys; quarterly review of IAM OIDC policies.

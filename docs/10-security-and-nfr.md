# 10 — Security, Privacy and Non-Functional Requirements

## 1. Security

| Area | Requirement |
|---|---|
| Transport | TLS 1.2+ everywhere; HSTS on web; certificate pinning in field app (prod flavor) |
| Auth | OTP (field, vendor, contractor); password (argon2id) + TOTP (owner, accounts, PM web); JWT access 15 min; refresh 30 days, rotating, reuse detection |
| Device binding | One active device per field user; reset by owner; new device login → owner notified |
| Authorisation | RBAC + scope guard on every endpoint; owner-only approvals enforced server-side; no self-approval |
| Rate limiting | Global 100 req/min/user; OTP 3/15 min/phone, 10/hour/IP; login lockout after 5 failures |
| Input | DTO validation (zod/class-validator); file type sniffing on upload; max 10 MB per file |
| Storage | S3 private bucket, presigned URLs (PUT 10 min, GET 5 min); Object Lock on media; SSE-S3/KMS |
| Database | RDS encrypted at rest; least-privilege DB users (app, readonly, migrator); no public access |
| Secrets | AWS Secrets Manager; rotated yearly; never in repo |
| Mobile | SQLCipher local DB; tokens in Android Keystore via flutter_secure_storage; obfuscated release builds; root detection warning |
| Web | httpOnly Secure cookies; CSRF protection on state-changing routes (SameSite + double-submit token); CSP; no tokens in localStorage |
| Audit | Append-only audit_log; owner-visible; exports logged |
| Dependency hygiene | Dependabot/Renovate; `pnpm audit` + `flutter pub outdated` in CI |

## 2. Privacy (DPDP Act 2023)

- Face data: collected only with recorded consent; stored as provider face templates + enrolment photos; deleted within 30 days when a worker is deactivated (owner action), except where needed for open disputes.
- Personal data minimised: Aadhaar only last 4 digits; bank details encrypted.
- Data stays in India (AWS ap-south-1).
- Privacy notice shown in app (Odia/Hindi/English).

## 3. Data integrity

- Money records insert-only; corrections by reversal.
- Invoice versions immutable.
- Nightly ledger reconciliation job; alert on any mismatch.
- All amounts recomputed server-side; client totals ignored.

## 4. Performance and capacity

| Item | Target |
|---|---|
| Scale (confirmed) | ≤ 5 active tower sites + stores + office; ~100–150 workers; ~10 office users |
| Photos | ~500/day, ~300 KB each → ~150 MB/day, ~55 GB/year |
| API p95 | < 300 ms reads, < 600 ms writes |
| Attendance match | < 30 s after upload completes |
| Dashboard load | < 3 s on 4G |
| Report generation | < 60 s for monthly exports |
| Field app cold start | < 3 s on 2 GB RAM phone |
| APK size | < 30 MB |

## 5. Availability and recovery

- API uptime 99.5% monthly. Field app fully usable offline during outages.
- RDS automated backups + PITR 35 days; S3 versioning; monthly restore drill on staging.
- RPO ≤ 5 min (PITR), RTO ≤ 4 h.

## 6. Observability

- Sentry: app crashes, web errors, API exceptions (PII scrubbed).
- Structured logs (pino) with request id, user id; 30-day retention.
- Metrics: queue depth, job failures, sync lag per device, OTP send failures.
- Alerts (email/Slack/WhatsApp to dev on-call): API 5xx > 2% for 5 min, queue backlog > 500, ledger mismatch, no attendance from an active site by 12:00 IST (business alert to owner).

## 7. Estimated running cost (to validate)

At ~5 sites: ECS Fargate (API + worker small), RDS db.t4g.small, ElastiCache small, S3 + CloudFront, Rekognition (~150 searches/day), SMS (OTP + alerts), Vercel/hosting. Expect a modest monthly cloud bill; exact figure once usage is measured in the pilot.

## 8. Testing strategy

| Level | Scope | Tools |
|---|---|---|
| Unit | rules, ledger, wages, allowance, match algorithm | Jest, Dart test |
| Integration | API + real Postgres/Redis (Testcontainers) | Jest + supertest |
| Contract | OpenAPI schema validation of responses | openapi-response-validator |
| Mobile | widget + integration (offline scenarios) | flutter_test, integration_test |
| Web e2e | key flows | Playwright |
| UAT | demo company on staging with owner and 2 supervisors | checklist |
| Pilot | 1–2 live sites, 4 weeks, parallel with Excel | weekly review |

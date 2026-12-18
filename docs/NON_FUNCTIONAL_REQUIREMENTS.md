# Non-Functional Requirements — MB Constructions ERP

> **Primary Sources:** `01-PRD.md` §7, `02-technical-architecture.md`, `06-mobile-app-spec.md`, `07-web-app-spec.md`, `10-security-and-nfr.md`

---

## 1. Security Requirements

| Area | Documented Requirement | Source |
|---|---|---|
| **Transport** | TLS 1.2+ everywhere; HSTS on web; certificate pinning in Field App (production flavor). | `10-security-and-nfr.md` §1 |
| **Authentication** | OTP (field, vendor, contractor); `argon2id` password + TOTP MFA (owner, accounts, PM web); 15-min JWT access token; 30-day rotating refresh token with reuse detection; 5-failure login lockout (15 min). | `05-backend-flows.md` §1, `10-security-and-nfr.md` §1 |
| **Device Binding** | One active Android device per field user; new-device login blocked until Owner resets; Owner notified on new device login. | `01-PRD.md` F1, `10-security-and-nfr.md` §1 |
| **Authorization** | Server-side RBAC + `ScopeGuard` on every endpoint; Owner-only money approval enforced server-side; self-approval blocked (`SELF_APPROVAL_NOT_ALLOWED`). | `02-technical-architecture.md` §4, `10-security-and-nfr.md` §1 |
| **Rate Limiting** | Global 100 req/min/user; OTP 3 req/15 min/phone and 10 req/hour/IP. | `04-api-spec.md` §1, `10-security-and-nfr.md` §1 |
| **Input & Media** | Strict schema validation; file-type sniffing on upload; max 10 MB/file; S3 private bucket with presigned URLs (PUT 10m, GET 5m), SSE-S3/KMS, and Object Lock (governance) on `media/`. | `02-technical-architecture.md` §2, `10-security-and-nfr.md` §1 |
| **Mobile Security** | Encrypted local DB (SQLCipher, key in Android Keystore via `flutter_secure_storage`); obfuscated release builds (R8); root detection warning. | `06-mobile-app-spec.md` §5 & §9, `10-security-and-nfr.md` §1 |
| **Web Security** | `httpOnly`, `Secure`, `SameSite=Lax` cookies (no tokens in `localStorage`); CSRF protection (SameSite + double-submit token); CSP headers. | `02-technical-architecture.md` §6, `10-security-and-nfr.md` §1 |
| **Database & Secrets** | Encrypted RDS at rest; no public DB access; least-privilege DB roles (`app`, `readonly`, `migrator`); secrets in AWS Secrets Manager rotated yearly. | `10-security-and-nfr.md` §1 |
| **Audit & Supply Chain** | Append-only `audit_log` (monthly partitioned); exports logged; Dependabot/Renovate + `pnpm audit` + `flutter pub outdated` in CI. | `03-data-model.md` §8, `10-security-and-nfr.md` §1 |

---

## 2. Privacy & Compliance (DPDP Act 2023)

- **Biometric / Face Data:** Collected only with explicit recorded consent (consent text read aloud in Odia/Hindi/English in Field App). Stored as face templates + enrolment photos. Must be deleted within **30 days** of worker deactivation (Owner action), except where retained for open disputes (`06-mobile-app-spec.md` §4.5, `10-security-and-nfr.md` §2).
- **Data Minimization:** Aadhaar restricted to last 4 digits only (`aadhaar_last4`); vendor bank account numbers encrypted at rest (`10-security-and-nfr.md` §2).
- **Data Residency:** All data stored in India (`AWS ap-south-1`, Mumbai) (`10-security-and-nfr.md` §2).
- **Privacy Notice:** Displayed in Odia, Hindi, and English inside the Field App (`10-security-and-nfr.md` §2).

---

## 3. Performance & Capacity Targets

| Metric | Target | Source |
|---|---|---|
| **Operational Scale** | ≤ 5 active tower sites + stores/office; ~100–150 workers; ~10 office users | `10-security-and-nfr.md` §4 |
| **Media Volume** | ~500 photos/day (~300 KB each) → ~150 MB/day, ~55 GB/year | `10-security-and-nfr.md` §4 |
| **API Latency (p95)** | < 300 ms (reads), < 600 ms (writes) | `10-security-and-nfr.md` §4 |
| **Attendance Face Match** | < 30 seconds after photo upload completes | `10-security-and-nfr.md` §4 |
| **Web Dashboard Load** | < 3 seconds on 4G; Lighthouse Performance ≥ 90 (desktop) | `07-web-app-spec.md` §6, `10-security-and-nfr.md` §4 |
| **Vendor Portal LCP** | < 2.5 seconds on 4G (light JS, server-rendered) | `07-web-app-spec.md` §6 |
| **Report Generation** | < 60 seconds for monthly exports | `10-security-and-nfr.md` §4 |
| **Field App Hardware & Size** | Android 8+ (Min SDK 26), 2 GB RAM; cold start < 3 seconds; APK size < 30 MB | `06-mobile-app-spec.md` §9, `10-security-and-nfr.md` §4 |

---

## 4. Availability, Reliability & Recovery

- **Uptime:** 99.5% monthly API uptime (`10-security-and-nfr.md` §5).
- **Offline Resilience:** Field App must be 100% usable offline during network/API outages (except initial login), with exponential backoff sync (`30s`, `2m`, `10m`, `1h`, max 20 attempts) (`06-mobile-app-spec.md` §1 & §6).
- **Backups & DR:** RDS automated backups + Point-In-Time Recovery (PITR, 35 days); S3 versioning; monthly automated restore drill to staging (`backups.verify`) (`05-backend-flows.md` §12, `10-security-and-nfr.md` §5).
- **RPO / RTO:** RPO ≤ 5 minutes (PITR); RTO ≤ 4 hours (`10-security-and-nfr.md` §5).
- **Data Integrity:** Insert-only money ledgers; immutable invoice versions; server-side recomputation of all totals; nightly `ledger.reconcile` job (`10-security-and-nfr.md` §3).

---

## 5. Usability, Accessibility & Observability

- **Field Accessibility:** Odia, Hindi, English; ≥ 56 dp touch targets; icons on all actions; high-contrast sunlight-readable theme; voice-to-text option for progress notes (`01-PRD.md` F33, `06-mobile-app-spec.md` §1 & §4.8).
- **Observability:** Sentry crash/error tracking (PII scrubbed) across mobile, web, and API; structured `pino` logs (30-day retention) with request/user IDs; OpenTelemetry traces; alerts for API 5xx > 2% (5m), queue backlog > 500, ledger mismatch, and missing site attendance by 12:00 IST (`02-technical-architecture.md` §2, `10-security-and-nfr.md` §6).

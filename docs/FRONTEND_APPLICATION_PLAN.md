# Frontend Application Plan — Field App, Admin Web & Portals

> **Primary Sources:** `02-technical-architecture.md` §5–6, `06-mobile-app-spec.md`, `07-web-app-spec.md`, `10-security-and-nfr.md` §4

---

## 1. Field Mobile App (`apps/mobile` — Flutter, Android Only)

- **Target Hardware & Constraints:** Android 8+ (Min SDK 26), 2 GB RAM, cold start < 3 s, APK < 30 MB (R8 + split per ABI), Odia / Hindi / English (`Noto Sans Oriya`), ≥ 56 dp touch targets (`06-mobile-app-spec.md` §1, §8–9).
- **Architecture:** Feature-first clean structure (`data/`, `domain/`, `ui/`) using `flutter_riverpod` + `go_router` + generated Dart-Dio OpenAPI client (`02-technical-architecture.md` §5).
- **Offline-First Storage & Sync:**
  - Encrypted SQLite via `Drift` + `SQLCipher` (key in Android Keystore via `flutter_secure_storage`), mirroring assigned places, projects, stages, workers, rate cards, estimates, expenses, 62 days of attendance, 30 days of progress, and `outbox`/`media_local`.
  - `workmanager` syncs on app open, connectivity regain, and every 15 min: (1) presigned S3 media upload (max 2 parallel) → (2) `/sync/push` (batches of 50 with `Idempotency-Key`, backoff `30s/2m/10m/1h`, max 20 attempts) → (3) `/sync/pull`.
- **Key UX Flows:**
  - **Shared Camera:** In-app only (no gallery), ~300 KB JPEG + 320 px thumb, watermarked (place, GPS, IST time, user), blocks on mock GPS or accuracy > 50 m.
  - **≤ 3-Tap Daily Actions:** Group-photo Attendance (`Today → Attendance → Photo → Done`), Planned Expense (`Today → Expense → Line → Amount/Photo → Save`), Daily Progress, and Office Staff `My Day`.
  - **Role Tabs:** `Today`, `Sites`, `Cash`, `More` (+ `Approvals` tab for Owner / view-only PM).

---

## 2. Admin Web & External Portals (`apps/web` — Next.js 15 App Router)

- **Architecture & Auth:** Single Next.js 15 TypeScript app (`Tailwind` + `shadcn/ui` + `TanStack Query/Table` + `ECharts` + `@vis.gl/react-google-maps`). Route handlers (`/api/session/*`) proxy auth to store JWT/refresh tokens in `httpOnly`, `Secure`, `SameSite=Lax` cookies; `middleware.ts` enforces role routing (`07-web-app-spec.md` §1–2).
- **Route Groups:**
  1. **`(auth)`:** `/login` (email + password) → `/login/mfa` (TOTP).
  2. **`(admin)` (Owner, Accounts, PM):**
     - `/` Dashboard (6 KPI tiles, status-colored Google Map, active sites `Day X/N`, alerts feed, 60s auto-refresh).
     - `/approvals` Inbox (inline photos + flag evidence, J/K/A/R keyboard shortcuts, bulk approve for unflagged items).
     - `/sites/[projectId]` 11-tab workspace (Overview, Timeline, Attendance, Allowance, Estimates, Expenses, Ledger, Materials, Bills, Flags, History).
     - `/attendance` (Excel-layout monthly grid + export), `/workers`, `/contractors`, `/cash`, `/labour-bills`, `/flags`, `/analysis` (P&L + ECharts), `/reports`, `/imports` (Excel wizard), `/settings`.
     - Phase 2: `/purchase/*`, `/invoices/*`, `/payments`.
  3. **`vendor` (Phase 2 — Vendor OTP Portal):** Lightweight SSR pages (`< 2.5 s` LCP on 4G) for POs, deliveries, OCR-prefilled invoice upload, and payment tracking.
  4. **`contractor` (Phase 2 Optional — Contractor OTP Portal):** Read-only attendance grid and labour bills for own workers.

# Technical Considerations (Pre-Architecture Lock)

> **Important Notice:** Per discovery guidelines, **no technology stack or database architecture is finalized here**, and **no code is being written**. This document summarizes the technical preferences, constraints, and integration points documented in the reference files (`02-technical-architecture.md`, `03-data-model.md`, `04-api-spec.md`, `05-backend-flows.md`, `06-mobile-app-spec.md`, `07-web-app-spec.md`, `10-security-and-nfr.md`), along with architectural considerations to validate before implementation.

---

## 1. Documented Application Platform Preferences

| Client / Layer | Documented Preference | Key Constraints | Source |
|---|---|---|---|
| **Field Mobile App** | Flutter 3.x (Dart 3), **Android only** (Min SDK 26 / Android 8+, 2 GB RAM, APK < 30 MB). No iOS. | Offline-first local SQLite/SQLCipher DB, background sync, in-app camera only, ≤ 3-tap daily workflows, Odia/Hindi/English l10n. | `02-technical-architecture.md` §2, `06-mobile-app-spec.md`, `12-open-questions.md` D4–D5 |
| **Admin Web & Portals** | Next.js 15 (App Router), TypeScript, React 19, Tailwind + shadcn/ui. | Single web app serving `/(admin)`, `/vendor`, and `/contractor` route groups; httpOnly cookie session proxy; lightweight server-rendered portal pages for 4G (< 2.5 s LCP). | `02-technical-architecture.md` §2 & §6, `07-web-app-spec.md` |
| **Backend API & Workers** | NestJS 10+ (Node 22, TypeScript), Prisma ORM, BullMQ + Redis 7. | REST `/api/v1` + OpenAPI; all business rules and money math server-side; async workers for face match, OCR, hashing, flags, PDF/Excel, and alerts. | `02-technical-architecture.md` §2–4, `05-backend-flows.md` |
| **Database & Storage** | PostgreSQL 16 + PostGIS 3; AWS S3 (`ap-south-1`). | Geospatial geofencing (`geography(Point, 4326)`), integer paise (`bigint`), insert-only ledgers, S3 Object Lock on `media/`, PITR 35 days. | `03-data-model.md`, `10-security-and-nfr.md` |

---

## 2. Expected External Integrations

1. **Face Recognition (`FaceMatchProvider` interface):** Documented preference is **AWS Rekognition Collections** (`ap-south-1`, ~150 searches/day), paired with on-device **Google ML Kit Face Detection** for live face counting and single-face enrolment validation (`02-technical-architecture.md`, `06-mobile-app-spec.md`).
2. **Invoice OCR (`OcrProvider` interface, Phase 2):** Documented preference is **AWS Textract (`AnalyzeExpense`)** or **Google Document AI** to prefill vendor invoice number, date, GSTIN, and line items (`02-technical-architecture.md` §2).
3. **Messaging & Notifications (`Notifier` interface):**
   - **Push:** Firebase Cloud Messaging (FCM).
   - **SMS:** **MSG91** with DLT-registered templates (mandatory in India for OTP and transactional SMS).
   - **Email:** **AWS SES** (weekly summaries, reports, vendor notifications).
4. **Maps & Geocoding:** **Google Maps** (`google_maps_flutter` on mobile, `@vis.gl/react-google-maps` on web) for site survey pins and dashboard map.
5. **PDF & Excel Processing:** **Puppeteer** (HTML → PDF for survey reports, POs, statements) and **exceljs** (historical `.xlsx` import and monthly wage sheet/attendance grid export).

---

## 3. Key Architectural & Operational Constraints

- **Offline-First & Idempotency:** Field records use client-generated **UUIDv7** primary keys and `Idempotency-Key` headers (cached 7 days) so retries over flaky rural Odisha networks never create duplicate expenses or attendance sessions (`04-api-spec.md`, `05-backend-flows.md` §2).
- **Clock Skew Handling:** Offline devices can have incorrect local clocks; the sync engine must measure `serverTime − deviceTime` offset and store `captured_at_server_est` alongside `captured_at_device` (`03-data-model.md` §3, `06-mobile-app-spec.md` §6).
- **Media Authenticity Pipeline:** Direct-to-S3 presigned PUT uploads decouple binary traffic from the API server. Server-side workers compute SHA-256 and 64-bit `pHash` (Hamming distance ≤ 6) to catch reused/forwarded photos (`05-backend-flows.md` §3).
- **Data Residency & Hosting:** All storage and compute must remain in **India (`AWS ap-south-1` Mumbai)** to satisfy DPDP Act 2023 expectations (`10-security-and-nfr.md` §2).

---

## 4. Recommendations for Next Phase `[Recommendations]`

1. **`[Recommendation]` Validate Cloud Cost & Service Quotas (Q9):** Before locking AWS Rekognition and Textract, estimate monthly costs at ~500 photos/day and ~150 face searches/day, and confirm DLT template registration lead time with MSG91 (typically 1–2 weeks in India).
2. **`[Recommendation]` Validate Low-End Android Performance Early:** Test Flutter + Drift/SQLCipher + `camera` + `google_mlkit_face_detection` together on an actual 2 GB RAM Android 8/10 device to verify the `< 3 s` cold start and `< 30 MB` APK size targets (`10-security-and-nfr.md` §4).
3. **`[Recommendation]` Clarify Accounting Export Format (Q8):** Confirm Tally version and preferred import format (XML vs. Excel/CSV) before finalizing the Phase 1/2 reporting schema.
4. **`[Recommendation]` Finalize Open Blocking Decisions First:** Resolve `Q1` (actual `.xlsx` files), `Q2` (half-day/overtime), `Q3` (dismantling stages), and `AMB-01` (cash advance > ₹5,000 approval timing) in Phase 0 before locking the database schema and Sprint 1–3 contracts.

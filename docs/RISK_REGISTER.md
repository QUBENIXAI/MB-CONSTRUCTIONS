# Risk Register — MB Constructions ERP

> **Purpose:** Comprehensive register of the 7 operational/technical risks documented in `12-open-questions.md` (`R1`–`R7`), plus 5 additional risks identified from the technical, security, and operational specifications (`R8`–`R12`).

---

## 1. Documented Project Risks (`12-open-questions.md`)

| ID | Risk Description | Probability | Impact | Mitigation Strategy | Responsible Stakeholder | Source |
|---|---|---|---|---|---|---|
| **R1** | **Face match inaccuracy in harsh outdoor light, helmets, or crowded group photos** | High | High (wrong attendance / wage disputes) | Provide individual-shot fallback in Field App; allow Supervisor manual tick with mandatory reason; tune similarity threshold (start `0.90`) during 4-week pilot; highlight manual overrides to Owner. | Tech Lead / Supervisors (Pilot tuning) | `12-open-questions.md`, `06-mobile-app-spec.md` §4.6 |
| **R2** | **Supervisor resistance to adopting the app (continuing WhatsApp & paper)** | Medium–High | High (system bypassed; leakage continues) | Odia-first UI with ≥ 56 dp buttons and ≤ 3-tap daily flows; in-person Odia training + printed 1-page guide; Owner enforces policy by stopping payment on WhatsApp bills after pilot. | Owner (enforcement) / Product & Training Team | `12-open-questions.md`, `11-roadmap-and-sprints.md` |
| **R3** | **Multi-day cellular network dead zones at remote Odisha tower sites** | High | Medium (delayed visibility for Owner) | Offline-first local encrypted DB (Drift + SQLCipher) + background outbox sync; SMS fallback for critical alerts; dashboard alerts Owner if a supervisor is unsynced > 24 h. | Mobile Dev / Supervisors | `12-open-questions.md`, `06-mobile-app-spec.md` §6, `07-web-app-spec.md` §4.1 |
| **R4** | **GPS spoofing or photo reuse for fake attendance / expense proof** | Medium | High (fraudulent payouts) | In-app camera only (no gallery); block capture if `isMocked == true` or GPS accuracy > 50 m; server-side PostGIS geofence check (`PHOTO_OFF_SITE`); SHA-256 + `pHash` ≤ 6 duplicate check (`PHOTO_REUSED`). | Backend Dev / Owner (flag review) | `12-open-questions.md`, `05-backend-flows.md` §3, `08-bill-checks-rules.md` |
| **R5** | **Biometric (face) data privacy & DPDP Act 2023 non-compliance** | Low–Medium | High (legal/regulatory exposure) | Capture explicit consent (read aloud in Odia/Hindi/English); store face templates only; host all data in India (`ap-south-1`); auto-delete face data within 30 days of worker deactivation (unless disputed). | Backend Dev / Owner (data controller) | `12-open-questions.md`, `10-security-and-nfr.md` §2 |
| **R6** | **Missing engineer BOQ data delaying Phase 3 material checks** | Medium | Medium (Phase 3 `QTY_ABOVE_BOQ` delayed) | Request BOQ norms early (`Q5`); if unavailable, derive baseline BOQ standards from completed sites' actual material consumption. | Owner / Engineer | `12-open-questions.md`, `01-PRD.md` F22 |
| **R7** | **Messy or inconsistent historical Excel data delaying Phase 0 import** | High | Medium (delayed Day-1 dashboards) | Build interactive `/imports` mapping UI for place/worker/activity aliases; enforce 100% days & wage reconciliation before commit; run 1-hour Owner mapping & reconciliation workshop. | Backend Dev / Owner & Accounts | `12-open-questions.md`, `09-data-import-plan.md` |

---

## 2. Additional Risks Identified from Reference Specifications

| ID | Risk Description | Probability | Impact | Mitigation Strategy | Responsible Stakeholder | Source |
|---|---|---|---|---|---|---|
| **R8** | **Low-end Android hardware constraints (2 GB RAM, storage exhaustion from offline photos)** | Medium | High (app crashes or inability to capture proof offline) | Compress photos immediately to ~300 KB (1600 px JPEG q=80); enforce APK < 30 MB (R8 + split per ABI); clean up synced local media files; test early on actual 2 GB RAM Android 8/10 devices. | Mobile Dev / QA | `06-mobile-app-spec.md` §4.3 & §9, `10-security-and-nfr.md` §4 |
| **R9** | **SMS DLT template registration delays in India blocking OTP login** | Medium | High (cannot test or launch OTP auth) | Initiate MSG91 account setup and TRAI DLT template registration during Phase 0 (1–2 weeks lead time) before Sprint 1 OTP testing. | DevOps / Owner (company KYC) | `02-technical-architecture.md` §2, `05-backend-flows.md` §1.1 |
| **R10** | **Device clock tampering / drift on offline phones** | Medium | Medium (wrong business dates / bypassing 23:59 lock) | Measure `serverTime − deviceTime` offset on every sync; warn user if drift > 10 min; store `captured_at_server_est` and `received_at` on server; flag `LATE_UPLOAD` > 24 h. | Mobile & Backend Devs | `03-data-model.md` §3, `05-backend-flows.md` §2.3, `08-bill-checks-rules.md` |
| **R11** | **Single-approver bottleneck (Owner travels / unavailable)** | Medium | Medium–High (delayed advances, expenses, and material POs) | Provide mobile Approval Inbox in Field App + responsive Web Inbox with keyboard shortcuts; enable 1-click Bulk Approve for clean (unflagged) items; configure push alerts for pending items. | Owner / Product Designer | `01-PRD.md` §3–4 & F26, `06-mobile-app-spec.md` §4.13 |
| **R12** | **Unbudgeted cloud & AI API costs (Rekognition, Textract, Maps, SMS)** | Low–Medium | Medium (unexpected monthly opex) | Obtain budget sign-off (`Q9`) in Phase 0; monitor Rekognition/OCR usage; use `FaceMatchProvider`/`OcrProvider` interfaces so providers can be swapped if needed; gate OCR behind feature flag (`ocr.enabled`). | Owner / Tech Lead | `02-technical-architecture.md` §2 & §8, `10-security-and-nfr.md` §7 |

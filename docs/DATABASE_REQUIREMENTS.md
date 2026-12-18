# Database Requirements — PostgreSQL 16 + PostGIS 3

> **Primary Sources:** `03-data-model.md`, `05-backend-flows.md`, `10-security-and-nfr.md`  
> **Note:** No DDL or Prisma schema code is generated here; this defines the validated database requirements and gaps to resolve before schema lock.

---

## 1. Core Database Standards (`03-data-model.md`)

1. **Primary Keys:** `uuid` (**UUIDv7**), generated **client-side** for offline-created mobile records and server-side otherwise.
2. **Audit & Sync Columns:** Every table includes `created_at timestamptz` (UTC), `updated_at timestamptz`, `created_by uuid null`, and `version int default 1` for optimistic locking (`409 VERSION_CONFLICT`) and incremental `/sync/pull`.
3. **Soft Delete vs. Immutability:**
   - Master tables (`places`, `workers`, `vendors`, `items`, `users`) use `deleted_at timestamptz null` (soft delete).
   - **Financial & audit tables** (`ledger_entries`, `advances`, `expenses`, `invoice_versions`, `payments`, `audit_log`) are **never soft-deleted or updated**; corrections use insert-only `REVERSAL` entries or new immutable versions.
4. **Monetary Precision:** All currency stored as `bigint` integer **paise** (`*_paise`) to eliminate floating-point rounding errors.
5. **Time & Dates:** Event timestamps in UTC (`timestamptz`); business dates (attendance day, expense date) stored as IST `date`.
6. **Geospatial:** PostGIS `geography(Point, 4326)` on `places.location` and `media.location` with GiST indexes for `ST_Distance` geofence checks.
7. **Multi-Tenancy Future-Proofing:** Single-company at launch, with `company_id` retained on top-level tables (`places`, `users`, `vendors`, `workers`, `settings`).

---

## 2. Required Domain Tables & Key Constraints (`03-data-model.md` §1–8)

- **Identity & Access (6 tables):** `users` (with `vendor_id`, `contractor_id`, `worker_id` links), `user_devices` (unique active device per field user), `refresh_tokens` (family-based reuse detection), `otp_requests`, `user_places` (`PK (user_id, place_id, from_date)`), `settings` (JSONB thresholds).
- **Places & Projects (8 tables):** `places` (with `aliases text[]`), `districts`, `operators`, `tower_types`, `projects` (`unique-per-active place_id`), `stage_templates`, `stage_template_items`, `project_stages`, `activities`.
- **Media (2 tables):** `media` (`sha256` indexed, `phash bigint` indexed for near-duplicate Hamming distance ≤ 6, `is_mock_location`, `distance_from_place_m`, `captured_at_server_est`), `media_links` (polymorphic link table).
- **Workforce & Attendance (7 tables):** `contractors`, `workers` (`face_external_id`, `face_consent_at`), `worker_rates` (non-overlapping date ranges per worker + rate_type), `attendance_sessions`, `attendance_records` (**unique `(worker_id, business_date)`**, `day_rate_paise`, `wage_paise`), `allowance_budgets`, `allowance_draws` (unique `(budget_id, business_date)`), `contractor_entries`, `labour_bills`, `labour_bill_lines`.
- **Estimates & Cash (6 tables):** `rate_cards`, `rate_card_items`, `estimates`, `estimate_lines` (`spent_paise` maintained), `advances`, `expenses`, `ledger_entries` (insert-only) + `supervisor_balances` SQL view.
- **Procurement & Invoices — Phase 2 (10 tables):** `vendors` (`bank_account_enc`), `vendor_items`, `items`, `material_requests`, `purchase_orders`, `po_lines`, `deliveries`, `delivery_lines`, `invoices` (**unique `(vendor_id, lower(invoice_no))`**), `invoice_versions`, `invoice_lines`, `matches`, `payments`, `payment_allocations`.
- **Controls, Audit & Imports (8 tables):** `boq_standards`, `price_observations`, `red_flags`, `approvals`, `comments`, `notifications`, `audit_log` (**monthly partitioned, append-only**), `sync_cursors`, `import_batches`, `import_rows`.

---

## 3. Database Decisions Needed Before Schema Lock

1. **`estimates` Foreign Key (`INC-04`):** Lock `place_id NOT NULL` + `project_id NULL` so both tower projects and stores/office can raise estimates.
2. **`HALF_DAY` Enum (`Q2`):** Confirm whether `HALF_DAY` remains active in `attendance_status` or is disabled by default.
3. **`advances` Approval Status (`AMB-01`):** Add `status` (`APPROVED` / `PENDING_APPROVAL` / `REJECTED`) to `advances` if cash > petty limit requires Owner approval before ledger posting.
4. **Least-Privilege DB Roles (`10-security-and-nfr.md` §1):** Provision separate PostgreSQL roles (`app` DML-only, `readonly` for analytics/reporting, `migrator` for Prisma migrations).

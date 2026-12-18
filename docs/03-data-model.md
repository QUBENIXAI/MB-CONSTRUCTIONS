# 03 — Data Model (PostgreSQL 16 + PostGIS)

## Conventions

- Primary keys: `id uuid` (UUIDv7), generated **on the client** for records created offline; server generates otherwise.
- Every table: `created_at timestamptz`, `updated_at timestamptz`, `created_by uuid null`, `version int default 1` (optimistic locking + sync), `deleted_at timestamptz null` only on master data (soft delete). Money/ledger tables are never soft-deleted.
- Money: `bigint` paise, column names end in `_paise`.
- Business dates (attendance day, expense date): `date` in IST. Event times: `timestamptz` UTC.
- Quantities: `numeric(12,3)`.
- Geometry: `geography(Point,4326)`.
- `company_id` is omitted below for brevity; a single-company setup is confirmed, but the column is kept on top-level tables (`places`, `users`, `vendors`, `workers`, `settings`) for future use.
- Enums are Postgres enums (listed at the end).

## ER overview

```mermaid
erDiagram
  USERS ||--o{ USER_PLACES : assigned
  PLACES ||--o{ USER_PLACES : has
  PLACES ||--o| PROJECTS : "tower site has project"
  PROJECTS ||--o{ PROJECT_STAGES : has
  PROJECTS ||--o{ SURVEYS : has
  PLACES ||--o{ ATTENDANCE_RECORDS : at
  WORKERS ||--o{ ATTENDANCE_RECORDS : has
  WORKERS ||--o{ WORKER_RATES : has
  CONTRACTORS ||--o{ WORKERS : supplies
  ATTENDANCE_SESSIONS ||--o{ ATTENDANCE_RECORDS : produces
  PROJECTS ||--o{ PROGRESS_ENTRIES : has
  PROJECTS ||--o{ ESTIMATES : has
  ESTIMATES ||--o{ ESTIMATE_LINES : has
  ESTIMATE_LINES ||--o{ EXPENSES : covers
  USERS ||--o{ LEDGER_ENTRIES : "supervisor account"
  ADVANCES ||--|| LEDGER_ENTRIES : posts
  EXPENSES ||--|| LEDGER_ENTRIES : posts
  PROJECTS ||--o| ALLOWANCE_BUDGETS : has
  ALLOWANCE_BUDGETS ||--o{ ALLOWANCE_DRAWS : has
  CONTRACTORS ||--o{ CONTRACTOR_ENTRIES : account
  LABOUR_BILLS ||--o{ LABOUR_BILL_LINES : has
  VENDORS ||--o{ VENDOR_ITEMS : sells
  PROJECTS ||--o{ MATERIAL_REQUESTS : has
  PURCHASE_ORDERS ||--o{ PO_LINES : has
  PURCHASE_ORDERS ||--o{ DELIVERIES : receives
  DELIVERIES ||--o{ DELIVERY_LINES : has
  INVOICES ||--o{ INVOICE_VERSIONS : has
  INVOICE_VERSIONS ||--o{ INVOICE_LINES : has
  INVOICES ||--o{ PAYMENT_ALLOCATIONS : paid_by
  PAYMENTS ||--o{ PAYMENT_ALLOCATIONS : allocates
  MEDIA }o--|| USERS : captured_by
  RED_FLAGS }o--|| PROJECTS : about
  APPROVALS }o--|| USERS : decided_by
```

---

## 1. Identity and access

### users
| column | type | notes |
|---|---|---|
| id | uuid pk | |
| name | text | |
| phone | text unique null | E.164, for OTP users |
| email | text unique null | for web users |
| password_hash | text null | argon2id |
| totp_secret_enc | text null | encrypted |
| role | user_role | OWNER, ACCOUNTS, PM, SUPERVISOR, OFFICE_STAFF, VENDOR, CONTRACTOR |
| vendor_id | uuid fk null | when role = VENDOR |
| contractor_id | uuid fk null | when role = CONTRACTOR |
| worker_id | uuid fk null | supervisors/office staff also exist as workers for daily log + wages |
| language | text | 'or' / 'hi' / 'en' |
| status | text | ACTIVE / INACTIVE |
| last_login_at | timestamptz | |

### user_devices
id, user_id, device_id (Android ID hash), model, os_version, app_version, fcm_token, is_active, bound_at, last_seen_at. Unique active device per field user.

### refresh_tokens
id, user_id, device_id, token_hash, family_id, expires_at, revoked_at, replaced_by.

### otp_requests
id, phone, code_hash, expires_at, attempts, consumed_at, ip.

### user_places
user_id, place_id, role_on_place ('SUPERVISOR','PM','STAFF'), from_date, to_date. PK (user_id, place_id, from_date).

### settings
key text pk, value jsonb, updated_by, updated_at. Examples: `approval.ownerOnly=true`, `petty.cashLimitPaise=500000`, `attendance.faceThreshold=0.90`, `geofence.defaultM=200`, `gps.maxAccuracyM=50`, `flags.*` thresholds, `sites.maxActiveTower=5`.

## 2. Places and projects

### places
| column | type | notes |
|---|---|---|
| id | uuid pk | |
| code | text unique | e.g. BALIKUDA-04, TRISULIA-STORE, HO |
| name | text | |
| type | place_type | TOWER_SITE, STORE, OFFICE |
| district_id | uuid fk | |
| block, village | text | |
| location | geography(Point) | |
| geofence_m | int | default 200 |
| address | text | |
| aliases | text[] | names seen in Excel ("Balikuda 04", "Balikuda-04") |
| status | text | ACTIVE / INACTIVE |

### districts
id, name (Koraput, Jagatsinghpur, …), state default 'Odisha'.

### operators
id, name (Airtel, Jio, Vi, BSNL, …), contact.

### tower_types
id, name (e.g. GBT 30m, RTT, Pole), description.

### projects
| column | type | notes |
|---|---|---|
| id | uuid pk | |
| place_id | uuid fk unique-per-active | tower site |
| code | text unique | |
| project_type | project_type | NEW_TOWER, DISMANTLING |
| operator_id | uuid fk | |
| tower_type_id | uuid fk null | |
| operator_ref | text | operator's site ID / PO number |
| contract_value_paise | bigint | |
| planned_days | int | default 25 |
| day0_date | date null | |
| actual_end_date | date null | |
| status | project_status | SURVEY, SURVEY_SUBMITTED, REWORK, APPROVED, IN_PROGRESS, COMPLETED, CLOSED, DROPPED |
| is_delayed | bool | computed nightly |
| primary_supervisor_id | uuid fk users | |

### stage_templates / stage_template_items
Template per project_type: (template_id, seq, activity_id, planned_days).

### project_stages
id, project_id, activity_id, seq, planned_start_day, planned_days, actual_start_date, actual_end_date, status (PENDING, ACTIVE, DONE).

### activities
id, code, name_en, name_or, name_hi, kind (SITE_WORK / OFFICE / NO_WORK), seed: SITE_SURVEY, SITE_LAYOUT, EXCAVATION, BREAKING, FOUNDATION, CASTING, CURING, ERECTION, ELECTRICAL_PUNCH_POINT, EARTHING, DISMANTLING, MATERIAL_SHIFTING, HANDOVER, OFFICE, NO_WORK.

## 3. Media

### media
| column | type | notes |
|---|---|---|
| id | uuid pk | client-generated |
| storage_key | text | `media/{yyyy}/{mm}/{id}.jpg` |
| thumb_key | text | |
| kind | media_kind | SURVEY, ATTENDANCE, FACE_ENROL, PROGRESS, BILL, MATERIAL, CHALLAN, INVOICE, OTHER |
| mime, bytes, width, height | | |
| sha256 | text | indexed |
| phash | bigint | 64-bit perceptual hash, indexed for near-duplicate search |
| location | geography(Point) null | |
| gps_accuracy_m | real | |
| is_mock_location | bool | |
| captured_at_device | timestamptz | |
| captured_at_server_est | timestamptz | device time corrected with server offset |
| received_at | timestamptz | |
| device_id | text | |
| captured_by | uuid fk users | |
| place_id | uuid fk null | expected place |
| distance_from_place_m | real null | computed server-side |
| status | text | PENDING_UPLOAD, UPLOADED, VERIFIED, REJECTED |

`media_links (media_id, entity_type, entity_id, role)` links media to any record.

## 4. Workers and labour

### contractors
id, name, phone, address, bank/UPI, status.

### workers
| column | type | notes |
|---|---|---|
| id | uuid pk | |
| code | text unique | W-0001 |
| name | text | |
| worker_type | worker_type | LABOUR, OFFICE_STAFF |
| contractor_id | uuid fk null | |
| phone | text null | |
| aadhaar_last4 | text null | |
| photo_media_id | uuid fk | |
| face_external_id | text null | Rekognition FaceId(s) |
| face_consent_at | timestamptz null | |
| home_place_id | uuid fk null | |
| status | text | ACTIVE / INACTIVE |

### worker_rates
id, worker_id, rate_type ('DAY_WAGE','MONTHLY'), amount_paise, effective_from date, effective_to date null, set_by. Constraint: no overlapping ranges per worker+rate_type.

### attendance_sessions
id, place_id, business_date, taken_by, media_ids uuid[], faces_detected int, status (QUEUED, MATCHING, DONE, FAILED), created_at.

### attendance_records
| column | type | notes |
|---|---|---|
| id | uuid pk | |
| worker_id | uuid fk | |
| business_date | date | |
| status | attendance_status | PRESENT, ABSENT, NO_WORK, OFFICE, HALF_DAY (pending confirmation), LEAVE |
| place_id | uuid fk null | null if ABSENT/NO_WORK |
| activity_id | uuid fk null | |
| work_description | text null | free text like Excel column |
| source | attendance_source | FACE, MANUAL, IMPORTED, STAFF_LOG |
| session_id | uuid fk null | |
| match_score | real null | |
| override_reason | text null | required when MANUAL |
| is_provisional | bool | true until face match done |
| locked | bool | true after day lock |
| day_rate_paise | bigint | snapshot of rate effective that day |
| wage_paise | bigint | rate × factor (1 for PRESENT, 0.5 for HALF_DAY) |
| unique (worker_id, business_date) | | one place per worker per day |

### allowance_budgets
id, project_id, crew_size, planned_days, allowance_type (FOOD, TRANSPORT), rate_paise, budget_paise (computed), created_by, created_at.

### allowance_draws
id, budget_id, business_date, present_count, amount_paise, generated_from 'ATTENDANCE'. Unique (budget_id, business_date).

### contractor_entries (contractor account)
id, contractor_id, entry_date, type (BILL_GENERATED, BILL_CLAIMED, ADVANCE, PAYMENT, DEDUCTION, NON_WORK), amount_paise (signed), labour_bill_id null, note, media_id null, approval_id null.

### labour_bills / labour_bill_lines
labour_bills: id, contractor_id null (null = direct workers), period_from, period_to, gross_paise, advances_paise, deductions_paise, net_paise, claimed_paise null, status (DRAFT, SUBMITTED, APPROVED, PAID).
lines: bill_id, worker_id, place_id, days_present numeric(5,1), rate_paise, amount_paise.

## 5. Estimates and cash

### rate_cards / rate_card_items
rate_cards: id, scope ('COMPANY' or place_id), name, effective_from.
items: id, rate_card_id, item_code (LABOUR_DAY, FOOD_DAY, TRANSPORT_DAY, WATER_TANKER_DAY, PETROL_BIKE_DAY, …), name, uom, rate_paise, category (expense_category), cap_paise null.

### estimates
id, project_id (or place_id), supervisor_id, for_date, total_paise, status (DRAFT, SUBMITTED, APPROVED, PARTLY_APPROVED, REJECTED, CANCELLED), submitted_at, decided_at, decided_by, decision_note.

### estimate_lines
id, estimate_id, rate_item_code null, description, category, qty, uom, rate_paise, amount_paise, approved_qty, approved_amount_paise, spent_paise (maintained), note.

### advances
id, supervisor_id, estimate_ids uuid[], amount_paise, mode (UPI, BANK, CASH), reference (UTR), paid_on date, recorded_by, approval_id null (needed if CASH over petty limit).

### expenses
| column | type | notes |
|---|---|---|
| id | uuid pk | |
| place_id | uuid fk | |
| project_id | uuid fk null | |
| supervisor_id | uuid fk | who spent |
| expense_date | date | |
| estimate_line_id | uuid fk null | null = unplanned |
| unplanned_reason | text null | required if no estimate line |
| category | expense_category | |
| description | text | |
| qty, uom, rate_paise | | optional |
| amount_paise | bigint | |
| payee_name | text | shop / person |
| vendor_id | uuid fk null | |
| bill_media_id | uuid fk null | |
| no_bill_reason | text null | |
| material_media_ids | uuid[] | for variable material |
| status | approval_status | SUBMITTED, APPROVED, REJECTED |
| district_id | uuid | copied for benchmarks |

### ledger_entries (supervisor cash ledger)
id, supervisor_id, entry_date, type (ADVANCE, EXPENSE, SETTLEMENT_TO_SUPERVISOR, RETURN_BY_SUPERVISOR, REVERSAL, OPENING), amount_paise (signed: + credit to supervisor's cash, − spend), source_type, source_id, reverses_id null, note. **Insert-only.** Balance view:

```sql
create view supervisor_balances as
select supervisor_id, sum(amount_paise) as balance_paise
from ledger_entries group by supervisor_id;
```

## 6. Vendors, purchase, invoices (Phase 2)

### vendors
id, name, gstin, pan, address, phone, email, bank_account_enc, ifsc, upi, status, district_id.

### vendor_items
id, vendor_id, item_id, rate_paise, gst_rate, effective_from, effective_to.

### items (material master)
id, code, name, uom, category (FIXED_MATERIAL / VARIABLE_MATERIAL), hsn.

### material_requests
id, project_id, requested_by, vendor_id, status (SUBMITTED, APPROVED, REJECTED, CONVERTED), lines jsonb or table `material_request_lines(item_id, qty)`.

### purchase_orders / po_lines
po: id, number (MB/PO/2026-27/0001), project_id, vendor_id, status (ISSUED, PARTLY_DELIVERED, DELIVERED, CLOSED, CANCELLED), issued_at, total_paise.
lines: id, po_id, item_id, qty, rate_paise (locked), gst_rate, amount_paise.

### deliveries / delivery_lines
delivery: id, po_id, place_id, received_by, received_at, challan_no, challan_media_id, material_media_ids.
lines: delivery_id, po_line_id, qty_received.

### invoices / invoice_versions / invoice_lines
invoices: id, vendor_id, invoice_no, po_id null, current_version, status (RECEIVED, MATCHING, READY_TO_PAY, HELD, PAID, REJECTED). Unique (vendor_id, lower(invoice_no)).
versions: id, invoice_id, version_no, invoice_date, subtotal_paise, tax_paise, total_paise, media_id, ocr_json, uploaded_by, reason.
lines: id, version_id, po_line_id null, item_id, qty, rate_paise, amount_paise.

### matches
id, invoice_version_id, result (PASS, FAIL), details jsonb (per line: po_qty, delivered_qty, invoiced_qty, po_rate, invoiced_rate, diffs), run_at.

### payments / payment_allocations
payments: id, payee_type (VENDOR, CONTRACTOR, WORKER, SUPERVISOR), payee_id, amount_paise, mode, reference, paid_on, recorded_by.
allocations: payment_id, target_type (INVOICE, LABOUR_BILL), target_id, amount_paise.

## 7. Controls

### boq_standards
id, tower_type_id, item_id, std_qty, uom, tolerance_pct default 10, source ('ENGINEER','DERIVED').

### price_observations
id, item_id (or expense category key), district_id, rate_paise, observed_on, source_type, source_id.

### red_flags
| column | type | notes |
|---|---|---|
| id | uuid pk | |
| rule_code | text | e.g. NO_ESTIMATE, OVER_ESTIMATE, LABOUR_ABOVE_ATTENDANCE |
| severity | text | LOW, MEDIUM, HIGH |
| entity_type, entity_id | | the expense/invoice/bill |
| project_id, place_id | | |
| amount_at_risk_paise | bigint | |
| evidence | jsonb | numbers, media ids, comparisons |
| status | text | OPEN, ACCEPTED (paid anyway), REJECTED (not paid), AUTO_CLEARED |
| resolved_by, resolved_at, resolution_note | | |

## 8. Workflow and audit

### approvals
id, entity_type, entity_id, requested_by, requested_at, status (PENDING, APPROVED, REJECTED, CANCELLED), decided_by, decided_at, note, has_flags bool, amount_paise.

### comments
id, entity_type, entity_id, author_id, body, created_at.

### notifications
id, user_id, type, title, body, data jsonb, read_at, sent_push_at, sent_sms_at.

### audit_log (append-only; partitioned monthly)
id bigserial, at timestamptz, actor_id, device_id, ip, action (CREATE, UPDATE, APPROVE, REJECT, DELETE, LOGIN, EXPORT), entity_type, entity_id, before jsonb, after jsonb.

### sync_cursors
user_id, device_id, table_name, last_pulled_at.

### import_batches / import_rows
batches: id, file_name, kind (LABOUR_ATTENDANCE, STAFF_LOG), status, stats jsonb, uploaded_by.
rows: id, batch_id, sheet, row_no, col, raw jsonb, parsed jsonb, status (OK, NEEDS_MAPPING, ERROR), message.

## 9. Enums

```
user_role: OWNER, ACCOUNTS, PM, SUPERVISOR, OFFICE_STAFF, VENDOR, CONTRACTOR
place_type: TOWER_SITE, STORE, OFFICE
project_type: NEW_TOWER, DISMANTLING
project_status: SURVEY, SURVEY_SUBMITTED, REWORK, APPROVED, IN_PROGRESS, COMPLETED, CLOSED, DROPPED
worker_type: LABOUR, OFFICE_STAFF
attendance_status: PRESENT, ABSENT, NO_WORK, OFFICE, HALF_DAY, LEAVE
attendance_source: FACE, MANUAL, IMPORTED, STAFF_LOG
expense_category: LABOUR, FOOD, TRANSPORT, FIXED_MATERIAL, VARIABLE_MATERIAL, TOOLS, OTHER, NON_WORK
approval_status: SUBMITTED, APPROVED, REJECTED
media_kind: SURVEY, ATTENDANCE, FACE_ENROL, PROGRESS, BILL, MATERIAL, CHALLAN, INVOICE, OTHER
pay_mode: UPI, BANK, CASH
```

## 10. Key indexes

- `attendance_records (business_date, place_id)`, unique `(worker_id, business_date)`.
- `media (sha256)`, `media (phash)` + bk-tree/LSH table for near-dup lookups, GiST on `media.location`, `places.location`.
- `expenses (place_id, expense_date)`, `expenses (supervisor_id, status)`.
- `ledger_entries (supervisor_id, entry_date)`.
- `invoices unique (vendor_id, lower(invoice_no))`.
- `price_observations (item_id, district_id, observed_on desc)`.
- `red_flags (status, project_id)`.

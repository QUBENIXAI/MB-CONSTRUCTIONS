# 04 — API Specification (REST, `/api/v1`)

The source of truth will be the generated OpenAPI file (`apps/api/openapi.json`). This document defines the contract to build against.

## 1. Conventions

| Topic | Rule |
|---|---|
| Base URL | `https://api.<domain>/api/v1` |
| Format | JSON, camelCase. Money as integer paise (`amountPaise`). Dates `YYYY-MM-DD` (IST business date). Timestamps ISO 8601 UTC. |
| Auth | `Authorization: Bearer <accessToken>` (field app); httpOnly cookie via Next.js proxy (web). |
| IDs | UUIDv7. Clients may send `id` on create (offline). |
| Idempotency | `Idempotency-Key` header on every POST from the field app; repeat → same response (stored 7 days). |
| Concurrency | `version` in body on PATCH; mismatch → `409 VERSION_CONFLICT`. |
| Pagination | `?limit=50&cursor=<opaque>` → `{ items, nextCursor }`. |
| Filters | query params, e.g. `?placeId=&status=&from=&to=`. |
| Sorting | `?sort=-createdAt`. |
| Errors | RFC 7807: `{ type, title, status, code, detail, errors?: [{field, message}] }`. |
| Rate limits | 100 req/min per user; OTP endpoints stricter. |
| Versioning | Breaking changes → `/api/v2`; additive changes allowed in v1. |

Roles abbreviations: **O** owner, **A** accounts, **P** PM, **S** supervisor, **F** office staff, **V** vendor, **C** contractor.

## 2. Endpoints

### Auth
| Method | Path | Roles | Body / notes |
|---|---|---|---|
| POST | /auth/otp/request | public | `{ phone }` |
| POST | /auth/otp/verify | public | `{ phone, code, deviceId, deviceModel, appVersion, fcmToken }` → `{ accessToken, refreshToken, user }` |
| POST | /auth/login | public | `{ email, password }` → `{ mfaToken }` |
| POST | /auth/mfa | public | `{ mfaToken, totp }` → tokens |
| POST | /auth/refresh | any | `{ refreshToken }` |
| POST | /auth/logout | any | revokes refresh family for this device |
| GET | /me | any | user, role, assigned places, settings needed by client |
| PATCH | /me | any | language, fcmToken |

### Users and settings
| GET/POST | /users | O | create user with role, places |
| PATCH | /users/{id} | O | role, status, places |
| POST | /users/{id}/reset-device | O | clears device binding |
| GET/PATCH | /settings | O (GET also A,P) | key-value settings |

### Masters
| GET/POST/PATCH | /districts, /operators, /tower-types, /activities | O (GET all) |
| GET/POST/PATCH | /stage-templates | O |
| GET/POST/PATCH | /rate-cards, /rate-cards/{id}/items | O (GET all internal) |
| GET/POST/PATCH | /items | O |

### Places and projects
| Method | Path | Roles | Notes |
|---|---|---|---|
| GET | /places | O,A,P,S,F | scoped to assignments for S/F |
| POST | /places | O,P,S | S may create during survey (TOWER_SITE only) |
| GET/PATCH | /places/{id} | O,P (PATCH) | |
| GET | /projects | O,A,P,S | `?status=&type=&delayed=` |
| POST | /projects | O,P,S | created with survey |
| GET | /projects/{id} | scoped | overview incl. dayX, stage, spend, budget |
| POST | /projects/{id}/day0 | O,P | `{ day0Date, crewSize, plannedDays, allowances:[{type, ratePaise}], supervisorIds, templateId }` |
| POST | /projects/{id}/complete, /close | O | |
| GET | /projects/{id}/timeline | scoped | stages planned vs actual + progress photos |
| PATCH | /projects/{id}/stages/{stageId} | O,P | dates/status override |

### Surveys
| POST | /projects/{id}/surveys | S,P,O | `{ id, location:{lat,lng,accuracy}, mediaIds[4..6], checklist:{...} }` |
| POST | /surveys/{id}/submit | S | |
| POST | /surveys/{id}/decision | O | `{ decision: APPROVE|REWORK|DROP, note }` |
| GET | /surveys/{id}/pdf | O,P | redirect to signed URL |

### Media
| POST | /media/upload-url | any internal + V | `{ id, kind, mime, bytes }` → `{ uploadUrl, storageKey, expiresAt }` |
| POST | /media/{id}/complete | same | `{ sha256, lat, lng, accuracyM, capturedAt, isMock, placeId? }` |
| GET | /media/{id} | scoped | signed GET URL (5 min) + metadata |

### Workers and contractors
| GET/POST | /contractors | O,P (POST), A,P,S (GET) |
| GET | /workers | scoped | `?placeId=&type=&contractorId=` |
| POST | /workers | S,P,O | `{ id, name, type, contractorId, dayRatePaise, phone, consent:true, photoMediaId }` |
| POST | /workers/{id}/faces | S,P,O | `{ mediaIds[3] }` → enrol job |
| POST | /workers/{id}/rates | O | `{ ratePaise, effectiveFrom }` |
| PATCH | /workers/{id} | O,P | status, contractor |

### Attendance and staff log
| POST | /places/{id}/attendance-sessions | S | `{ id, businessDate, mediaIds, provisional:[workerId] }` |
| GET | /attendance-sessions/{id} | S,P,O | status, matches, unmatched faces (crops) |
| PATCH | /attendance-records/{id} | S (before lock), O (after) | `{ status, activityId, reason, version }` |
| POST | /attendance-records | S | manual add `{ workerId, placeId, businessDate, status, activityId, reason }` |
| GET | /attendance/grid | O,A,P,S,C | `?month=2026-11&placeId=&contractorId=&type=` → rows: worker, cells by date |
| POST | /staff-log | F,S | `{ id, businessDate, placeId, activityId, note, mediaId? }` |

### Progress
| POST | /projects/{id}/progress | S,P | `{ id, businessDate, activityId, note, mediaIds[2..3] }` |
| GET | /projects/{id}/progress | scoped | |

### Estimates, advances, expenses, ledger
| POST | /estimates | S | `{ id, placeId, forDate, lines:[{rateItemCode, description, category, qty, uom, ratePaise}] }` |
| PATCH | /estimates/{id} | S (DRAFT) | |
| POST | /estimates/{id}/submit | S | |
| GET | /estimates | scoped | `?status=&placeId=&from=&to=` |
| GET | /estimates/{id} | scoped | lines with spent vs approved |
| POST | /advances | A | `{ supervisorId, estimateIds, amountPaise, mode, reference, paidOn }` |
| GET | /advances | O,A,S(own) | |
| POST | /expenses | S | `{ id, placeId, expenseDate, estimateLineId?, unplannedReason?, category, description, qty?, uom?, ratePaise?, amountPaise, payeeName, vendorId?, billMediaId?, noBillReason?, materialMediaIds? }` |
| GET | /expenses | scoped | |
| GET | /ledgers/{supervisorId} | O,A,S(own) | `?from=&to=` → opening, entries, closing |
| GET | /ledgers/balances | O,A | all supervisors |
| POST | /ledgers/settlements | A | `{ supervisorId, amountPaise, direction, mode, reference }` |
| POST | /ledgers/{entryId}/reverse | O | `{ reason }` |

### Allowance
| GET | /projects/{id}/allowance | scoped | budget, drawn, saved, forecast |
| PATCH | /projects/{id}/allowance | O | change rate/crew (from a date) |

### Labour bills and contractor accounts
| POST | /labour-bills/generate | A,O | `{ contractorId?, from, to }` |
| GET | /labour-bills/{id} | O,A,C(own) | |
| PATCH | /labour-bills/{id}/claim | A | `{ claimedPaise, mediaId }` |
| POST | /labour-bills/{id}/submit | A | → approval |
| GET | /contractors/{id}/account | O,A,C(own) | entries + balance |
| POST | /contractors/{id}/entries | A | `{ type: ADVANCE|DEDUCTION|NON_WORK, amountPaise, note, mediaId }` |

### Vendors, purchase, invoices, payments (Phase 2)
| GET/POST/PATCH | /vendors, /vendors/{id}/items | O (write) |
| POST | /material-requests | S,P | `{ id, projectId, vendorId, lines:[{itemId, qty}] }` |
| POST | /material-requests/{id}/convert | O | creates PO |
| GET | /purchase-orders | O,A,P,S,V(own) | |
| GET | /purchase-orders/{id}/pdf | | |
| POST | /deliveries | S | `{ id, poId, challanNo, challanMediaId, materialMediaIds, lines:[{poLineId, qtyReceived}] }` |
| POST | /invoices | V,S,A | `{ vendorId, invoiceNo, poId, invoiceDate, mediaId, lines?[] }` (lines prefilled by OCR) |
| POST | /invoices/{id}/versions | V,A | correction with reason |
| GET | /invoices/{id} | scoped | with match result |
| POST | /invoices/{id}/rematch | A,O | |
| POST | /payments | A | `{ payeeType, payeeId, amountPaise, mode, reference, paidOn, allocations:[{targetType, targetId, amountPaise}] }` |
| GET | /payments | O,A,V(own),C(own) | |

### Approvals and flags
| GET | /approvals/inbox | O | `?type=&hasFlags=` → items with summary, proof media, flags |
| POST | /approvals/{id}/approve | O | `{ note?, edits?: [{lineId, approvedQty}] }` |
| POST | /approvals/{id}/reject | O | `{ note }` (required) |
| POST | /approvals/bulk-approve | O | `{ ids[] }` — refused if any has open flags |
| GET | /red-flags | O,A,P | `?status=&rule=&projectId=` |
| POST | /red-flags/{id}/resolve | O | `{ status: ACCEPTED|REJECTED, note }` |

### Dashboard, analytics, reports
| GET | /dashboard/today | O,A,P | tiles + site list + alerts |
| GET | /dashboard/map | O,A,P | places with status/colour |
| GET | /analytics/overview | O | `?from=&to=&district=&operator=&type=` |
| GET | /analytics/projects/{id} | O | sanctioned/invoiced/paid, category split, BOQ vs actual, profit |
| GET | /analytics/compare | O | `?by=site|supervisor|vendor|contractor&metric=` |
| POST | /reports | O,A | `{ type, params }` types: SURVEY_PDF, SITE_SUMMARY, LEDGER, LABOUR_BILL, WAGE_SHEET, ATTENDANCE_GRID, VENDOR_STATEMENT, FLAGS → `{ jobId }` |
| GET | /reports/{jobId} | requester | `{ status, url? }` |

### Sync (field app)
| GET | /sync/pull | S,F,P,O | `?cursor=` → `{ changes: { table: rows[] }, nextCursor, serverTime }` |
| POST | /sync/push | S,F,P,O | `{ items: [{ entity, op, id, idempotencyKey, payload }] }` → per-item results |

### Imports (Phase 0)
| POST | /imports | O | `{ kind, mediaId(xlsx) }` → batch |
| GET | /imports/{id} | O | stats, rows needing mapping |
| POST | /imports/{id}/mappings | O | `{ type: PLACE|WORKER|ACTIVITY, raw, targetId|create }` |
| POST | /imports/{id}/commit | O | writes history (source IMPORTED) |

### Notifications and audit
| GET | /notifications | any | | 
| POST | /notifications/{id}/read | any | |
| GET | /audit?entityType=&entityId= | O | history |

### Health
`GET /health` (public, liveness) · `GET /health/ready` (db, redis, s3).

## 3. Example payloads

**Create expense (field app, offline-created)**
```http
POST /api/v1/expenses
Idempotency-Key: 0193a1c2-...-exp-1
{
  "id": "0193a1c2-7b10-7f00-9a1e-5c3e2d7a1b01",
  "placeId": "0193...",
  "expenseDate": "2026-10-22",
  "estimateLineId": "0193...",
  "category": "FOOD",
  "description": "Labour food 5 x 80",
  "qty": 5, "uom": "worker-day", "ratePaise": 8000,
  "amountPaise": 40000,
  "payeeName": "Maa Tarini Hotel",
  "billMediaId": "0193..."
}
```
**Response**
```json
{ "id": "0193a1c2-...", "status": "SUBMITTED", "flags": [], "version": 1 }
```

**Error**
```json
{ "type": "https://errors.mb-erp/estimate-required", "title": "Estimate line required",
  "status": 422, "code": "ESTIMATE_REQUIRED",
  "detail": "Pick an approved estimate line or give a reason for unplanned spend." }
```

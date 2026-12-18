# 06 — Field App Spec (Flutter, Android)

## 1. Principles
1. **Offline-first:** every action saves locally first, then syncs. No screen blocks on the network except login.
2. **Three taps or fewer** for daily actions (attendance, progress, expense).
3. **Proof by default:** in-app camera only, every photo geotagged, time-stamped and watermarked.
4. **Field-friendly UI:** Odia / Hindi / English, big buttons (≥ 56 dp), icons on every action, high-contrast theme, works on Android 8+ with 2 GB RAM.

## 2. Packages

| Need | Package |
|---|---|
| State / DI | flutter_riverpod, riverpod_generator |
| Routing | go_router |
| Local DB | drift + sqlcipher_flutter_libs |
| HTTP | dio + generated openapi client, dio_smart_retry |
| Camera | camera (no image_picker gallery) |
| Location | geolocator (+ `isMocked` on Position) |
| Face detection | google_mlkit_face_detection |
| Image | image (resize, watermark), crypto (sha256) |
| Background | workmanager |
| Connectivity | connectivity_plus |
| Push | firebase_messaging, flutter_local_notifications |
| Maps | google_maps_flutter |
| i18n | flutter_localizations, intl, ARB files |
| Secure storage | flutter_secure_storage (tokens, DB key) |
| Errors | sentry_flutter |
| Voice note to text (optional) | speech_to_text |
| PDF view | pdfx |

## 3. Navigation map

```
Splash → Language pick (first run) → Login (phone) → OTP → Home
Home (tabs): Today | Sites | Cash | More
  Today: 4 big tiles → Attendance · Progress · Expense · Material (P2)
         + pending items (estimates to submit, unmatched faces, sync queue)
  Sites: list/map of my places → Site detail
         Site detail: Overview (Day X of N, stage) · Survey · Workers · Attendance grid · Progress · Estimates · Expenses · Materials (P2)
  Cash:  balance card · ledger · estimates · advances received
  More:  Sync status · Language · Profile · Help · Logout
Owner/PM extra tab: Approvals
Office staff: Today = "My day" (place + activity + photo)
```

## 4. Screens and behaviour

### 4.1 Login
- Phone field (+91 prefixed), "Send OTP"; OTP auto-read (SMS Retriever API) where possible.
- Errors: not registered, too many attempts, device not bound (shows "Ask owner to reset your phone").

### 4.2 Today (home)
- Header: selected site (switcher if more than one), date, sync dot (green/amber/red).
- Tiles: **Attendance** (shows "Not taken" / "14/16 present"), **Progress** ("Today: Excavation"), **Expense** (balance ₹X), **Material**.
- Pending list: drafts, rejected items with reason, unmatched faces.

### 4.3 Camera (shared component)
- Full-screen camera, shutter button, flash toggle, GPS status chip (accuracy in m; red if > 50 m or outside geofence).
- On capture: resize to 1600 px long edge, JPEG q=80 (~300 KB), make 320 px thumbnail, burn watermark (place name, lat/lng, date-time IST, user name), compute sha256, store file in app-private dir, create `media` row (PENDING_UPLOAD).
- Blocks capture if: location permission off, GPS accuracy > setting, `isMocked == true`.
- Warns (does not block) if outside geofence; server will flag.

### 4.4 Site survey (supervisor)
Steps (stepper, can save draft any time):
1. Site details: operator (dropdown), district (dropdown), block, village, tower type, operator site ID.
2. Tower point: map with current location pin, accuracy shown; "Capture point" button.
3. Photos: 4–6 slots with prompts (North, East, South, West, Access road, Other).
4. Checklist: road access, soil type, power line, water source, nearby structures, dos and don'ts, risks.
5. Review → Submit (queued if offline; shows "Will send when network returns").

### 4.5 Workers
- List by place with search; filter labour/office; each row: photo, name, contractor, rate (owner only sees rate edit).
- Register worker: name, type, contractor (dropdown), day rate (prefilled from rate card), phone (optional), consent checkbox (text read aloud in selected language), 3 face photos (front, slight left, slight right) with on-device check that exactly one face is visible.

### 4.6 Attendance (≤ 3 taps)
1. Tap **Attendance** → camera opens in group mode.
2. Take 1–n photos (ML Kit shows "faces found: 14").
3. Tap **Done** → session queued. Screen shows crew list with provisional status.
- When results arrive (push): list of PRESENT (green), UNMATCHED faces (crops) to assign to a worker or mark "not our worker", registered-but-not-seen (grey, will be ABSENT).
- Manual tick requires reason (pick list: face not visible, helmet, new worker, other + text).
- Activity per worker defaults to today's progress stage; can change in bulk.
- Monthly grid view: names down, dates across, cells = place short code / A / NW / OFF, like their Excel.

### 4.7 My day (office staff)
- Place picker (assigned + Office) → activity picker → optional note → photo if tower site → Save. One record per day; editable until lock.

### 4.8 Progress
- Pick stage (current stage preselected) → 2–3 photos → one-line note (voice input button) → Save.
- Timeline view: stages with planned vs actual bars; Day X of N.

### 4.9 Estimate
- "New estimate for tomorrow": lines from rate card (Labour ×N @ rate, Food ×N @ ₹80, Tanker @ ₹2,500, Petrol, Other), qty steppers, auto totals; notes; Submit.
- Status chip; owner edits shown with strike-through and comment.

### 4.10 Expense (≤ 3 taps for planned spend)
1. Tap **Expense** → list of today's approved estimate lines with remaining amount; tap one.
2. Enter amount (numeric keypad), payee (recent list), take bill photo.
3. Save.
- "Unplanned spend" button → category + reason required.
- Variable material categories also ask for material photo.
- "No bill" option → reason; item will be flagged.
- Balance card updates immediately (provisional) and is confirmed when approved.

### 4.11 Cash
- Balance card (green = company cash with me, red = company owes me).
- Ledger list with filters; tap entry → source record with photos.
- Share statement (PDF from server when online).

### 4.12 Material (Phase 2)
- Request: vendor → item → qty → submit.
- Receive delivery: pick open PO → qty per line → challan photo + material photos → challan no. → Save.
- Photograph vendor invoice (if vendor doesn't upload).

### 4.13 Approvals (owner, PM view-only)
- Inbox cards: type, site, amount, who, flags badge; tap → detail with photos, estimate vs actual, flags evidence; Approve / Reject (reason) / Edit qty.

### 4.14 Sync status
- Counts: waiting, uploading, failed; list with retry; last successful sync time; "Sync now".
- Never allow logout while items are pending (warn).

## 5. Local database (Drift) tables
Mirrors of: places, projects, project_stages, activities, workers (+ rates for my places), rate_card_items, estimates, estimate_lines, expenses, ledger_entries (mine), attendance_records (my places, last 62 days), progress_entries (last 30 days), approvals (owner), notifications; plus `media_local (id, path, thumbPath, status, attempts)`, `outbox`, `sync_state`.
DB encrypted with SQLCipher; key in flutter_secure_storage.

## 6. Sync engine
- Triggers: app start, connectivity regained, every 15 min (workmanager periodic), manual.
- Order: media uploads (max 2 parallel, resumable by retrying presigned PUT) → outbox push (batches of 50) → pull.
- Backoff: 30 s, 2 min, 10 min, 1 h; give up after 20 attempts → visible failed item.
- Clock: store `serverTime − deviceTime` offset at each sync; show warning if device time differs > 10 min.

## 7. Permissions
Camera, fine location (while in use), notifications. Background location **not** requested.

## 8. Localisation
- ARB files `app_en.arb`, `app_hi.arb`, `app_or.arb`; all strings externalised; numbers via `NumberFormat.currency(locale: 'en_IN', symbol: '₹')`.
- Odia font: Noto Sans Oriya bundled.
- Activity/stage names come from server with `name_en/name_or/name_hi`.

## 9. Build and release
- Flavors: `dev`, `staging`, `prod` (different API URLs, app IDs `com.mbconstructions.erp[.dev|.stg]`).
- Min SDK 26, target latest; R8 + split per ABI; AAB to Play internal → closed testing (pilot) → production.
- Forced update: `/me` returns `minAppVersion`; app blocks with update prompt (in_app_update).

## 10. Testing
- Unit: estimate totals, allowance math, ledger balance, outbox ordering.
- Widget: each form's validation.
- Integration (on emulator): login → attendance offline → go online → results.
- Field test checklist: no signal, low battery, cheap phone, sunlight readability, Odia text.

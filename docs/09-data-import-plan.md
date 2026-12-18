# 09 — Historical Data Import Plan (Excel)

Goal: load Apr–Nov 2026 attendance and staff records so dashboards, wage history and site labour costs work from day one, and so we can check the system's wage maths against their own Excel.

## 1. Sources (seen as screen photos on 26 Nov 2026)

| Workbook | Layout | Notes |
|---|---|---|
| **Staff Attendance details 26-27.xlsx** (labour) | One sheet per month: Apr-26, May-26, June-26, July-26, Aug-26, Sep-26, Oct-26, Nov-26. Row 1–2: date header merged over two columns per day (Site Name, Work Description). Column A: Name (~60 workers). Cells: place name or "Absent" (yellow). Wage column at the end, e.g. `BK55 = BJ55*540` (days × rate). | Workers move between places daily. Places include stores ("Trisulia Store"). Rate ₹540 seen. |
| **Office staff sheet** | One row per staff (Sarbeswar Sahoo, Dhanjay Dwivedy, Pabitra Nayak, Sankar Das, Soumya Sahoo, Guru Sahoo, Prakash Mohaptra, Biswajit Mohanty…). One column per date (Site Name). Cell = "Place-Activity" (e.g. "Balikuda-04-Site Survey", "Kaunripal-Excavation", "HandiBhanga-Electrical Punch Point", "Balikuda-04-Dismentaling"), "Office" or "No Work". | Gives activities and stage dates per site. |

**Needed:** the actual .xlsx files (photos can't be imported). Also any vendor list, rate sheets, and the voucher notebook if digitised.

## 2. Parsing rules

### Labour workbook
1. For each sheet: find header row with dates (parse `DD-MM-YYYY`); each date spans two columns (Site Name, Work Description).
2. For each worker row (col A non-empty, not a total row):
   - Cell = "Absent" (case-insensitive, trimmed) → status ABSENT.
   - Cell empty → status UNKNOWN (reported, not imported as present).
   - Otherwise → status PRESENT, place = cell text, work description = next column.
3. Wage column: read the formula (`=BJ55*540`) with exceljs to get the **rate** (540) and the **days** cell reference; read cached values for days and wage.
4. Output one `import_row` per worker per day.

### Office staff sheet
1. Header row with dates; col A name.
2. Cell "No Work" → NO_WORK; "Office" → OFFICE at HO; otherwise split on the **last** hyphen that is followed by a known activity name: `Balikuda-04-Site Survey` → place "Balikuda-04", activity "Site Survey". Unknown activity → NEEDS_MAPPING.

## 3. Normalisation and mapping

| Thing | Normalise | Match | If no match |
|---|---|---|---|
| Place | trim, collapse spaces, unify hyphens, title case; "Balikuda 04" = "Balikuda-04" | exact code/alias → fuzzy (trigram ≥ 0.8) | mapping screen: pick existing or create (type TOWER_SITE / STORE / OFFICE) |
| Worker | trim, title case | exact name → fuzzy ≥ 0.9 (e.g. "Mohaptra"/"Mohapatra") | create worker (type from workbook) |
| Activity | lower-case, fix spelling ("Breakering" → Breaking, "Dismentaling" → Dismantling) | dictionary | mapping screen |

Mappings are saved as `places.aliases` / worker aliases so the next import matches automatically.

## 4. Reconciliation (must pass before commit)

For every worker × month:
- `days_present (system)` == Excel days cell (BJ)
- `wage (system)` == Excel wage cell (BK) using imported rate

Report lists mismatches with cell references. Owner reviews; commit allowed when mismatches are 0 or each is acknowledged.

## 5. Commit

- Insert `attendance_records` with `source = IMPORTED`, `locked = true`, `day_rate_paise` from the rate found, no media.
- Create `worker_rates` with `effective_from` = first month the rate appears (rate changes across months create new rows).
- Derive stage history per site from staff sheet: first and last date of each activity → `project_stages.actual_start/end` (marked imported).
- Imported data is clearly labelled in UI ("Imported from Excel — no photo proof") and excluded from proof-based metrics.

## 6. Steps and owner time

1. Receive files (owner).
2. Dry-run import on staging (dev, 1 day).
3. Mapping session with owner (~1 hour).
4. Reconciliation review (owner + accounts, ~1 hour).
5. Commit to production at go-live.
6. Run Excel and app in parallel for the pilot month; compare month-end wage sheet.

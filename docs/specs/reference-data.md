<!-- Generated on 2026-12-10 from artifacts/ww2-reference-tech.html (published page: https://claude.ai/artifact/FXGFjLJHEn3fsmq1ZcXXq8). -->

Web Warranty 2.0 · module 11 · spec §13 · technical

# Reference data: how it is built

One administration module serves all the reference tables from a table definition: columns, keys, dropdown sources, rules and rights. Each table is a real PostgreSQL table with the same common columns. Every insert, change and void writes an append-only change row, which gives the history, the undo and the audit trail. Excel files go out with the key column locked and come back through a check-and-preview pipeline that saves all or nothing. The other modules read the tables through one cached read API and copy what they use onto the claim. This page holds the decisions, the components, the table definitions, the import and undo code, the flows, the endpoints, what WW 1.0 does today and how its data makes the first load. The plain-language version is [Warranty 2.0 Reference Data](reference-data-functional.md).

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code: aprilaire-warranty-old/Website, paths below are relative to it · Prepared 2026-12-02 · updated 2026-12-10: one site at warranty.researchproducts.com, brand only as data (AprilAire) · Draft, local

1 · Decisions

## What the spec fixes and what we propose

| # | Decision | Status |
| --- | --- | --- |
| TD1 | Reference data lives in WW 2.0 and is maintained there, as §13 describes ([Q-45](open-questions.md#Q-45)). If AprilAire picks RP Lighthouse, the read API of TD18 stays and only the source changes. | Proposed |
| TD2 | One generic administration module drives every table from a definition: columns and types, natural key, dropdown sources, rules, which groups read and write. A new table is a definition plus a migration, not a new screen. | Proposed |
| TD3 | Every table has a system key `id` (§13.1.2.1) p.91 and a natural key enforced by a unique index on active rows: brand; brand + product line (§13.4.1.3); brand + line + model + part; model + part + reason; brand + line + model; serial; customer + ZIP; location; sub-series + model. The system key is never editable (§13.1.8.3.1). | Spec natural keys: Proposed |
| TD4 | Common columns: `status` Active or Void, created Active (§13.1.2.2), `status_at` (§13.1.2.3), `created_by/at`, `updated_by/at`, `row_version`. There is no delete, in the API or in the database role. | Spec |
| TD5 | Every insert, update and void writes a `reference_change` row: table, row, field, old and new value, user, time, batch, source (screen, import, claim, migration). Insert-only. | Proposed |
| TD6 | Undo (§13.1.8.3.5) p.91: in the grid, unsaved edits are undone in the browser. Any saved change can be reverted, which writes a new change back to the old value. A whole import batch can be reverted at once while no later change touched its rows. See [Q-139](open-questions.md#Q-139). | Spec scope: Proposed |
| TD7 | Two screens per table: the record view (§13.1.3–7) and the grid (§13.1.8). The grid pages and filters on the server: dropdown, contains, and "and" / "or" groups on any column (§13.1.8.2, §13.1.8.4.1) p.91–92. Needed for the not-eligible table, about 232,000 rows. | Spec |
| TD8 | Export (§13.1.8.4): .xlsx with the grid's filters. The `id` column is locked with sheet protection (§13.1.8.4.2), a hidden `row_version` column travels along, and a second sheet lists the columns and allowed values. Above 20,000 rows the export runs as a job, as in Claim Lookup LD15. | Spec detail: Proposed |
| TD9 | Import, mass add (§13.1.8.5) or mass update (§13.1.8.6): upload, then check the columns exactly (§13.1.8.5.3–4), then every row (types, dropdown values, rules, natural-key duplicates, §13.1.8.5.2, §13.1.8.7), then a preview of rows added, cells changed and rows voided, then save in one transaction under one batch. Any error cancels the whole import and lists every problem (§13.1.8.5.2.1). Mass add ignores the `id` column (§13.1.8.5.1); mass update matches on it (§13.1.8.6.1). | Spec |
| TD10 | Rows missing from an update file are voided only if the user ticks "void rows missing from this file", off by default, and the preview shows the count (§13.1.8.6.4) p.92, [Q-46](open-questions.md#Q-46). | Changes spec |
| TD11 | An update row whose `row_version` no longer matches, because the row changed in WW 2.0 after the export, stops the import with both values shown. | Proposed |
| TD12 | Rights per table and group in configuration. Default: TSA, BSMA, ENG and RP Admin write every table (§4.2.2.6, §4.2.5.6, §4.2.8.1) p.28, 39, 46, [Q-52](open-questions.md#Q-52); other internal groups read; customers never see the screens. The menu lists only the tables the user may open (§13.1.1). | Spec |
| TD13 | Changes reach new work only. Claims and authorizations copy what they use at submit (Submit C9, C12); a voided part stays readable on old lines and is reported on unsubmitted ones at submit. The read API caches each table under a version number that every change raises. | Proposed |
| TD14 | Parts rules (§13.5) p.95–96: Obsolete needs a replacement that is an active row (§13.5.1.7.1); return start ≤ end, blank start = now, blank end = never (§13.5.1.9–10); Authorization Required per §13.5.1.12; "Who requested" from internal users ([Q-49](open-questions.md#Q-49)). Model # takes a model, a sub-series (§13.5.1.3 note) or `*` for every model of the line. See [Q-136](open-questions.md#Q-136). | Spec `*`: Proposed |
| TD15 | The product line gets a flag `whole_unit_auth_default`, preset when the name contains "dehum" (§13.5.1.12.4–5) and editable. The Authorization Required default reads the flag, not the name. See [Q-141](open-questions.md#Q-141). | Proposed |
| TD16 | Not-eligible serials (§13.9) p.98 get `reason`, `source` (manual, claim, migration) and `claim_line_id`. The model is looked up from the serial (§13.9.1.2.2), typed if the serial table does not know it. Accepted whole units add a row in the acceptance transaction, effective the approval date (§13.9.2); a cancelled claim voids it (Claim Processing D13). See [Q-137](open-questions.md#Q-137). | Spec reason: Proposed |
| TD17 | Other tables. Reason codes: model and part from the parts table (§13.2.1), sub-series and `*` allowed ([Q-29](open-questions.md#Q-29)). Send-parts customers: customer number and ZIP checked against the ERP ship-to list ([Q-47](open-questions.md#Q-47)). Return locations: the address columns of Returns RD4. Brands: the name only. There is one site at warranty.researchproducts.com with one look, one sender and one support contact (AprilAire, 2026-12-10), so a brand row carries no address, logo, sender or support contact ([Q-71](open-questions.md#Q-71)). Test results: an 11th table ([Q-140](open-questions.md#Q-140)). | Proposed |
| TD18 | One read API for the other modules: `active rows of table T matching …`, with sub-series expanded through §13.11 and `*` expanded to the line's models. Submit, Authorization, Returns, Credits and Lookup never query the tables directly. | Proposed |
| TD19 | Claim Cause (§13.7, §7.2.9.2) p.71, 97 is a short global list, separate from reason codes. What it is for and its values: [Q-138](open-questions.md#Q-138). | Our reading |
| TD20 | First load: converted from WW 1.0 by a migration script, loaded as batch "migration", then exported for AprilAire to review and corrected through the normal import before go-live ([Q-48](open-questions.md#Q-48)). Section 10. | Proposed |

2 · Components

## Who touches reference data

![Diagram](reference-data-diagram-1.png)

In WW 1.0 the same data are Sitefinity content items edited in the CMS back office, and the not-eligible serials are a CSV file in `App_Data` (section 8).

3 · Tables

## The table definitions

All have the common columns of TD4. Names are proposals.

| Table | Columns | Natural key | Spec |
| --- | --- | --- | --- |
| brand | name (TD17) | name | §13.3 p.93 |
| product_line | brand_id, name, whole_unit_auth_default (TD15) | brand + name | §13.4 p.93–94 |
| part_authorized | brand_id, product_line_id, model (model, sub-series or `*`), part_number, part_name, part_status, replacement_part_number, return_required, return_start, return_end, requested_by, authorization_required, default_return_location_id (Returns RD4) | brand + line + model + part | §13.5 p.94–96 |
| reason_code | model, part_number, reason | model + part + reason | §13.2 p.92 |
| serial_required | brand_id, product_line_id, model, effective_date | brand + line + model | §13.6 p.96–97 |
| claim_cause | name | name | §13.7 p.97 |
| send_parts_customer | customer_number, postal_code | customer + ZIP | §13.8 p.98 |
| not_eligible_serial | serial_number, model, effective_date, added_by, reason, source, claim_line_id (TD16) | serial (active rows) | §13.9 p.98 |
| return_location | location; address, carrier account, default and whole-unit flags (Returns RD4) | location | §13.10 p.98 |
| sub_series_model | sub_series, model | sub-series + model | §13.11 p.98 |
| test_result P | name | name | [Q-140](open-questions.md#Q-140) |

### reference_change · import_batch

| Column | Type | Notes |
| --- | --- | --- |
| reference_change: id · table_name · row_id · field · old_value · new_value | bigint · varchar · bigint · varchar · jsonb · jsonb | One row per changed field; a new row records all its fields (TD5) |
| user_id · changed_at · batch_id · source · reverts_change_id | user id · timestamptz · bigint null · enum · bigint null | `screen`, `import`, `claim`, `migration`, `revert` |
| import_batch: id · table_name · mode · file_id · user_id | bigint · varchar · enum · file id · user id | `add` or `update` |
| state · void_missing · added · changed · voided · errors | enum · bool · int · int · int · jsonb | `checked`, `saved`, `rejected`, `reverted`; preview kept 24 h |

4 · Code

## Import, revert and the automatic not-eligible row

```
import_check(table, mode, file, void_missing, actor):           -- POST /api/admin/reference/{t}/imports (TD9)
  require write right on table (TD12); file is .xlsx, ≤ 10 MB
  rows = read sheet 1; header = first row
  if header != columns(table): reject "columns do not match: …" listing each one   -- §13.1.8.5.4, §13.1.8.6.3
  for each row:
    mode = add:    ignore id; validate types, dropdown values, rules (TD14–TD17)       -- §13.1.8.5.1
                   natural key already active, or twice in the file → error            -- §13.1.8.5.2, §13.1.8.7
    mode = update: id must exist; row_version must match (TD11); validate; diff cells  -- §13.1.8.6.1
  if mode = update and void_missing: missing = active ids not in file                  -- TD10
  INSERT import_batch(state = errors ? rejected : checked, counts, errors)
  return preview: added, changed cells, voided, every error with row and column

import_save(batch, actor):                                       -- POST /imports/{id}/confirm
  require state = checked and age < 24 h; BEGIN
    apply inserts, updates, voids; one reference_change per field, batch_id = batch
    re-check natural keys inside the transaction (someone may have added the same row)
  COMMIT; state = saved; bump table version (TD13)

revert(change or batch, actor):                                  -- TD6
  batch: refuse if any row of the batch has a later change; else write the old values back
  change: write old_value as a new change with reverts_change_id; rules are checked again

whole unit accepted (inside Claim Processing T1):                -- §13.9.2, TD16
  if line.authorization_required or (line.model = line.part and line.serial):
    INSERT not_eligible_serial(serial, model, effective_date = approval date,
           added_by = system, reason = 'replaced on claim C… line …', source = claim, claim_line_id)
```

5 · Flows

## Step by step, with the calls

<a id="flows"></a>
<a id="S1"></a>
S1

### Add a new part

TSA, new humidifier part for model 700

1. user

   Parts table, record view: brand, line, model 700, part, name, Active, Return No, Authorization No (locked: model ≠ part)
2. WW

   Rules pass; natural key free; INSERT with status Active; reference_change rows (source screen)
3. WW

   Table version raised; the claim form sees the part on the next request

**Live** for new claims at once.

<a id="S2"></a>
S2

### A part becomes obsolete

ENG, humidistat 5711 replaced by 5712

1. user

   Grid: status Obsolete, replacement 5712
2. WW

   5712 must be an active row: it is; saved
3. WW

   No-charge orders resolve 5711 to 5712 from now on (Credits OD5)

**Replacement** ships on new orders; old lines keep 5711.

<a id="S3"></a>
S3

### Return rule for a season, through Excel

TSA, water panels must come back from 1 January

1. user

   Filter part name contains "water panel"; export (id locked)
2. user

   In Excel: Return Yes, start 2027-01-01 on 14 rows
3. user

   Import, mode update, void-missing off
4. WW

   Columns match; 14 rows changed, 0 added, 0 voided; preview
5. user

   Confirm
6. WW

   One transaction, batch 381; version raised

**14 rows** changed, all on one batch.

<a id="S4"></a>
S4

### Wrong columns

An old export with a column removed

1. user

   Import
2. WW

   Rejected: "columns do not match: 'Who Requested' missing" (§13.1.8.6.3)

**Nothing** saved.

<a id="S5"></a>
S5

### Duplicates in an added file

Mass add of 200 reason codes, 3 already exist

1. user

   Import, mode add
2. WW

   3 rows flagged with their natural keys; import cancelled (§13.1.8.5.2.1)
3. user

   Removes them, imports again; preview 197 added; confirms

**197 rows** added.

<a id="S6"></a>
S6

### A filtered file and void-missing

Export of 40 AprilAire rows from a 700-row table

1. user

   Imports it back as update with void-missing ticked
2. WW

   Preview: 0 changed, 660 voided
3. user

   Sees the count, cancels

**Saved from** voiding the table (Q-46).

<a id="S7"></a>
S7

### Undo a whole import

Batch 381 set the wrong start date

1. user

   Import history: revert batch 381
2. WW

   No later change on its 14 rows: old values written back as new changes, source revert

**Back** as before, with both steps in the history.

<a id="S8"></a>
S8

### A whole unit accepted

Dehumidifier claim line accepted

1. WW

   Claim Processing T1: authorization required → INSERT not_eligible_serial, source claim, effective today
2. WW

   A second claim on that serial is stopped by the not-eligible check (Submit §7.2.9.5.3)

**Serial** closed for warranty, linked to the claim.

<a id="S9"></a>
S9

### That claim is cancelled

TSA cancels the line

1. WW

   Claim Processing M5: the not-eligible row of that line is voided with the reason

**Serial** eligible again.

<a id="S10"></a>
S10

### Two editors on one row

TSA and BSMA open the same part

1. user

   TSA saves first
2. user

   BSMA saves with the old row version
3. WW

   409: row changed; BSMA sees both values and saves again

**No change** lost.

6 · API

## Endpoints

Same conventions as the other modules. `{t}` is a table name from the definitions; a table the user may not open answers 404.

| Method and path | Who | Does |
| --- | --- | --- |
| GET /api/admin/reference | internal | The tables this user may open, with read or write (§13.1.1) |
| POST /api/admin/reference/{t}/search | read right | `{filters, sort, after, limit}` → grid page (TD7) |
| GET /api/admin/reference/{t}/{id} | read right | Record view |
| POST /api/admin/reference/{t} | write right | Add a row (§13.1.6) |
| PATCH /api/admin/reference/{t}/{id} | write right | Change cells, `If-Match` row version; the key is refused (§13.1.5, §13.1.8.3) |
| POST /api/admin/reference/{t}/{id}/void · /activate | write right | §13.1.7 |
| GET /api/admin/reference/{t}/{id}/history | read right | The row's changes (TD5) |
| POST /api/admin/reference/changes/{id}/revert | write right | TD6 |
| POST /api/admin/reference/{t}/export | read right | `{filters}` → .xlsx, or a job above 20,000 rows (TD8) |
| POST /api/admin/reference/{t}/imports | write right | Upload with `{mode, void_missing}` → check report and preview (TD9) |
| POST /api/admin/reference/imports/{id}/confirm · /revert | the uploader; RP Admin | Save the checked batch; revert a saved one (TD6) |
| GET /api/reference/{t}/options?… | any signed-in user | Active values for dropdowns, filtered by the parent fields (TD18) |

7 · Security

## Controls

| Risk | Control |
| --- | --- |
| A rule changed by someone who should not | Write rights per table and group, checked in the API; menu limited to them; every change logged with the user |
| A whole table wiped by one upload | No delete; void-missing off by default; preview with counts before saving; batch revert |
| A crafted spreadsheet | .xlsx only, 10 MB; parsed without macros, external links or formulas evaluated; limits on rows (500,000), columns and cell size against zip bombs |
| Formulas in exported files | Cells starting with `=`, `+`, `-` or `@` written as text |
| History rewritten afterwards | `reference_change` insert-only; the application's database role has no UPDATE or DELETE on it |
| Anonymous import or delete pages (WW 1.0 F6) | No such pages; migration scripts run from the deployment pipeline, not over HTTP |

8 · WW 1.0 code

## What it does today, and what is wrong with it

| Topic | WW 1.0 | Where |
| --- | --- | --- |
| Storage | Sitefinity dynamic content types: parts, product categories, authorization part categories, reason codes, reason code lists, test results, settings. Edited one item at a time in the CMS back office | Warranty/API/Data/*BuilderModuleApi.cs · ModuleTypes.cs |
| Parts | 700 items: name, AS400 part number, Return Required (Yes, No, BasedOnAuthorization), plant for return, Inactive, display message, install-date range for returns, categories, reason list | CSVs/part_export.csv · DatabaseMigrate/Models.cs:340-460 |
| Product categories | 17, one flagged `IsDehumidifier`; a part can sit in several | CSVs/productcategory_export.csv · Administrative/EngineerReview.aspx.cs:392-410 |
| Reason codes | 142 codes grouped into 52 lists; each part points to one list | CSVs/reasoncode_export.csv · reasoncodelist_export.csv |
| Do-not-warrant serials | A CSV file of 232,221 rows (product, serial, reason), read from the first line on every check | App_Data/Data/sf-do-not-warrant.csv · Administrative/Authorization.aspx.cs:32-66 |
| Test results | 21 values picked twice per line in the engineer review | Administrative/EngineerReview.aspx.cs:62-110 |

### Faults

| # | Fault | Where | WW 2.0 |
| --- | --- | --- | --- |
| F1 | No business checks on edit: nothing stops, for example, an inactive part with no replacement, or a return rule that contradicts the authorization rule | CMS back office | Rules on save (TD14–TD17) |
| F2 | Return Required is recomputed from today's part settings on every view, so editing a part silently changes old claims (Returns F4) | Customer/ClaimConfirmation.aspx.cs:180 · Administrative/PoynetteCheckIn.aspx.cs:728-808 | Copies at submit (TD13) |
| F3 | The do-not-warrant file is scanned line by line, about 232,000 lines, on every serial check, and splits on commas, so a product name with a comma shifts the columns | Authorization.aspx.cs:32-66 | Indexed table (TD16) |
| F4 | The do-not-warrant list can be changed only by replacing the file on the server; there is no screen, no history and no user | App_Data/Data/sf-do-not-warrant.csv | Table with history (TD5) |
| F5 | All 700 AS400 part numbers carry leading spaces, trimmed in some places and not others | CSVs/part_export.csv · AS400Helper.cs:102 | Trimmed once at load; checked on save |
| F6 | The migration import and delete pages need no sign-in and can recreate or delete every reference item | Warranty/DatabaseMigrate/Import.aspx.cs:16-19 · Delete.aspx.cs | No such pages |

9 · First load

## From WW 1.0 data to the new tables

Loaded as batch `migration`, then exported for AprilAire's review (TD20, [Q-48](open-questions.md#Q-48)).

| WW 2.0 table | From | Gap |
| --- | --- | --- |
| brand | Typed: AprilAire, Santa Fe, EWC, RP Filter ([Q-71](open-questions.md#Q-71)) | – |
| product_line | The 17 product categories; `IsDehumidifier` → `whole_unit_auth_default` | Brand of each category; categories that are not product lines |
| part_authorized | The 700 parts: name, trimmed AS400 number, Return Required (BasedOnAuthorization → Yes with authorization rules), Inactive → Obsolete, plant → default return location. One row per part and category, model `*`. The 75 parts flagged display message (filter media, air cleaners, kits) are not loaded: in WW 1.0, picking one shows "Warranty coverage is available for components only" for 10 seconds and the customer must pick another part (Customer/Claim2022.aspx:146-150, Warranty/Scripts/warranty-2023.js:46, 75-81). They are listed separately in the review export, so AprilAire can confirm them | Models ([Q-136](open-questions.md#Q-136)); replacements for the obsolete ones; "who requested" |
| reason_code | Each part × the reasons of its list: 2,818 pairs, model `*` | [Q-29](open-questions.md#Q-29) |
| not_eligible_serial | The 232,221 do-not-warrant rows with their reason, source `migration`, effective at migration | Model from the product name; reason column ([Q-137](open-questions.md#Q-137)) |
| test_result | The 21 test results | [Q-140](open-questions.md#Q-140) |
| serial_required · claim_cause · send_parts_customer · return_location · sub_series_model | No WW 1.0 source | [Q-25](open-questions.md#Q-25), [Q-138](open-questions.md#Q-138), [Q-47](open-questions.md#Q-47), [Q-44](open-questions.md#Q-44), [Q-24](open-questions.md#Q-24) |

10 · Spec mapping

## Where each part of the spec lands

| Spec | Lands in |
| --- | --- |
| §13.1.1 p.91 | TD12 |
| §13.1.2 p.91 | TD3, TD4 |
| §13.1.3–13.1.7 p.91 | TD7, record endpoints |
| §13.1.8.1–13.1.8.3 p.91 | TD6, TD7 |
| §13.1.8.4 p.91–92 | TD8 |
| §13.1.8.5–13.1.8.7 p.92 | TD9–TD11, `import_check()`, `import_save()` |
| §13.2–13.11 p.92–98 | Section 3; TD14–TD17, TD19 |
| §13.9.2 p.98 | TD16, the automatic row in section 4 |
| §4.2.2.6, §4.2.5.6, §4.2.8.1 p.28, 39, 46 | TD12 |

11 · Readings

## Where the text is wrong or unclear, and how we read it

| # | Text | Our reading |
| --- | --- | --- |
| R1 | 13.4.1.1.2, 13.5.1.1.2, 13.6.1.1.2 "Brand Field in the Section 0", then a stray "Brand Table" line p.93–97 | Broken references to §13.3 |
| R2 | 13.1.2.1 "Autogenerate a Master Key Field for any table that does not have a Master Key Field" | Every table gets a system key; the business key becomes a unique constraint (TD3) |
| R3 | 13.1.8.5.2 duplicate master key on import, while 13.1.8.5.1 ignores autogenerated keys | With system keys, duplicates are checked on the natural key |
| R4 | 13.1.8.6.4 "Rows … not in the imported table are recorded as voided rows" | Kept, but only when asked (TD10, [Q-46](open-questions.md#Q-46)) |
| R5 | 13.1.8.3.5 "undo any modification" | Revert of any change or batch, recorded as a new change (TD6) |
| R6 | 13.1.8.4.1.3 "advanced filters allowing 'and' & 'or'" | Filter groups on the grid and before export |
| R7 | 13.5.1.3 note: "the user can input the sub-system instead of model number" | "Sub-system" means sub-series (§13.11) |
| R8 | 13.5.1.12.4–5 "Product Line contains dehum" | A flag on the product line, preset from the name (TD15) |
| R9 | 13.9.2.2.3 "the date the Claim Status changed to Approved" | The date the line was accepted (8.1); there is no "Approved" status in §8 |
| R10 | 13.9.1.2.2 model "looked up from the Serial Number" | From the serial table ([Q-24](open-questions.md#Q-24)); typed when unknown |
| R11 | 13.8 "created for a small group of BSM Crawl Distributors" | Any business customer can be on it; the table is not limited to BSM Crawl |
| R12 | 13.11 "bridge between the serial number birth certificate automatic lookup and automatic filling in of the model #" | Used by the serial lookup (§7.2.9.5.2.2.1) and to expand sub-series in parts and reason rows (TD18) |

12 · Open points

## Questions already asked, and new ones proposed

### Already in Open Questions

[Q-45](open-questions.md#Q-45) WW 2.0 or RP Lighthouse · [Q-46](open-questions.md#Q-46) voiding rows missing from an import · [Q-47](open-questions.md#Q-47) send-parts customers · [Q-48](open-questions.md#Q-48) first load · [Q-49](open-questions.md#Q-49) "who requested" list · [Q-52](open-questions.md#Q-52) who maintains which table · [Q-24](open-questions.md#Q-24) serial table · [Q-25](open-questions.md#Q-25) serial-required date · [Q-29](open-questions.md#Q-29) reason codes per model + part · [Q-44](open-questions.md#Q-44) return locations · [Q-122](open-questions.md#Q-122) replacement chain

### New for this module, added to Open Questions

| # | Question | Severity | Our proposal |
| --- | --- | --- | --- |
| [Q-136](open-questions.md#Q-136) | What goes in Model # on a parts row: one model, a sub-series, or "every model of the product line"? WW 1.0 parts have no model at all; 381 of the 700 sit in two or more product categories (§13.5.1.3) p.95. | High | A model, a sub-series, or `*` for every model of the line. WW 1.0 parts load with `*`, and AprilAire narrows them where needed. |
| [Q-137](open-questions.md#Q-137) | Should the not-eligible table keep a reason, and should WW 1.0's 232,221 do-not-warrant serials load as they are? 187,746 of them come from two date rules, "built before 1/1/2018" and "purchased before 1/1/2020", not from events on single units (§13.9) p.98. | Medium | Add a reason column; load every row with its reason; keep the date-rule rows as rows, since a lookup by serial stays instant. |
| [Q-138](open-questions.md#Q-138) | What is Claim Cause for, next to Reason Code, and what are its values? It is a dropdown on every claim line (§7.2.9.2, §13.7) p.71, 97; WW 1.0 has no such field. | Medium | A short list of why the claim is made (for example failed in use, dead on arrival, damaged in shipping), separate from the part's failure reason. Please send the values. |
| [Q-139](open-questions.md#Q-139) | How far back should "undo any modification" (§13.1.8.3.5) reach p.91? | Low | Unsaved grid edits undone on screen; any saved change revertible from the history; a whole import revertible while its rows are untouched. |
| [Q-140](open-questions.md#Q-140) | Should WW 2.0 keep WW 1.0's list of 21 test results that engineers pick on returned parts? The spec has no table for it. | Low | Yes, as an 11th reference table, used in the internal claim view; old values migrate. |
| [Q-141](open-questions.md#Q-141) | Should "Product Line contains dehum" (§13.5.1.12.4–5) become a flag on the product line p.96? | Low | Yes: a "whole unit needs authorization by default" flag, preset from the name and editable, as WW 1.0's dehumidifier flag on its categories. |

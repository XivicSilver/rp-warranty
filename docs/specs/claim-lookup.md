<!-- Generated on 2026-12-10 from artifacts/ww2-lookup-tech.html (published page: https://claude.ai/artifact/NpoN9uAgSwzFMVdvPys8EU). -->

Web Warranty 2.0 · module 10 · spec §9.1–9.5 · technical

# Claim lookup and export: how it is built

The list reads one search table, `claim_line_search`, with one row per claim line. Every claim write in the other modules updates it in the same transaction. The scope of the session is applied in SQL, and the columns a user may see are picked on the server, the same way for the list, the claim view and the export. Text filters use trigram indexes, so "contains" stays fast on ten years of claims. Small exports stream straight back as Excel; large ones run in a worker. This page holds the decisions, the components, the tables, the query and export code, the flows, the endpoints, what the WW 1.0 code does today and how its claims enter the search. The plain-language version is [Warranty 2.0 Claim Lookup](claim-lookup-functional.md). The claim view's line details come from the [Claim Processing](claim-processing.md), [Returns](returns.md) and [Credits and Orders](credits-and-orders.md) tech specs.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code: aprilaire-warranty-old/Website, paths below are relative to it · Prepared 2026-12-02 · updated 2026-12-10: one site at warranty.researchproducts.com, no brand portals (AprilAire) · Draft, local

1 · Decisions

## What the spec fixes and what we propose

| # | Decision | Status |
| --- | --- | --- |
| LD1 | Scope is a SQL condition built from the session, never from the request. External users: `customer_number = ANY(session.customer_numbers)`, every submitter included, so a business customer sees colleagues' claims of the same customer number (§9.1.1, §9.4.1) p.81, 86. Internal users: no condition (§9.1.2). No brand narrows it: one site at warranty.researchproducts.com, no brand on the site ([Q-74](open-questions.md#Q-74), AprilAire, 2026-12-10). | Spec |
| LD2 | Unsubmitted claims appear to the user who created them, to the BCA of the same customer number and to internal users, who find them with the Submitted / Unsubmitted filter (§9.3.1.15, §9.4.13) p.86–87. Other users of the customer number do not see someone else's draft. | Proposed |
| LD3 | One list endpoint, two views: `summary`, one row per claim, the default (Figure 19, "**") p.80, and `detailed`, one row per line, the "Detailed tabular view" Receiving works from (§9.7.3.4) p.88. | Spec |
| LD4 | Summary columns: the four of §9.1.3 p.81 (claim number, debit memo, claim date, submitter name) plus customer number, customer name (internal only), brand, number of lines, claim status and last change. See [Q-131](open-questions.md#Q-131). | Spec extra: Proposed |
| LD5 | Detailed columns: claim number, line, claim date, customer, brand, claim type, product line, model, part, serial, reason code, line status, Return Required, RMA, due date, return date, credit or ship details (§9.2.1.3) p.82–84. Internal users also get part cost and true warranty cost (§9.3.2.2–3) p.86. Inspection notes stay on the claim view, being long text. | Spec |
| LD6 | Claim status on the summary row comes from its lines ([Q-41](open-questions.md#Q-41)): `Unsubmitted` before Submit. One line: that line's status. Several lines: a count per status, rejected lines first, for example "1 rejected · 2 credit sent" or "3 of 3 closed"; customers see "to correct" and "in process" for rejected and accepted ([Q-168](open-questions.md#Q-168)). The row is red when a line is rejected. Filtering by status matches any line of the claim. | Proposed |
| LD7 | Filters: the internal list of §9.3.1.3–19 and the customer list of §9.4.4–15 p.86–87, plus claim number, RMA, brand and authorization number for both. Customers have no customer name, customer number, location, invoice or build date filter, as in the spec. See [Q-133](open-questions.md#Q-133). | Spec extra: Proposed |
| LD8 | Matching. Text: "contains" (§9.3.1.20) p.86, case- and accent-insensitive, with `%`, `_` and `\` escaped. Dropdowns: exact. Dates: inclusive ranges in US Central. All filters combine with AND (§9.3.1.21). A status filter matches a claim if any of its lines has that status (summary) or the line itself (detailed). | Spec detail: Proposed |
| LD9 | The search reads `claim_line_search` (section 4): one row per line, plus one row for a draft with no line yet, holding copies of every searchable value. The claim service updates it in the same transaction as every claim write. Text columns have trigram (`pg_trgm`) GIN indexes; dates, customer number and status have b-tree indexes. Target: 95% of searches under 1 s at 100,000 claims; statement timeout 5 s. | Proposed |
| LD10 | Paging by key (sort value, claim id), not by offset: 50 rows by default, 25 or 100 on request. Any visible column sorts; default newest claim first. The count is exact up to 10,000 and shown as "10,000+" above. | Proposed |
| LD11 | "Location" (§9.3.1.6) p.86 searches the city, state and ZIP of the claim address. A separate "return location" filter, from the receipts, is added for internal users. See [Q-130](open-questions.md#Q-130). | Our reading |
| LD12 | Where values come from. Customer name: the AS400 customer master name, copied at submit. Customer address: the claim's address copy (Submit C5). Build date: copied on the line from the serial table at submit ([Q-24](open-questions.md#Q-24)). Invoice number: every invoice and credit number on the line's orders (Credits and Orders OD12). Submitter name and username: the submitting user's at submit time. | Proposed |
| LD13 | Opening a row (§9.1.4) p.81–82: an unsubmitted claim opens the claim form (§9.1.4.2); a submitted one opens the claim view, customer or internal by role (§9.1.4.1). A claim with rejected lines opens the claim view with those lines marked and a "Fix and resubmit" action ([Q-89](open-questions.md#Q-89)). See [Q-134](open-questions.md#Q-134). | Spec rejected: Proposed |
| LD14 | Columns by role are picked on the server, in one place, for the list, the claim view and the export. External users never receive part cost, true warranty cost, inspection notes, AS400 order numbers or the customer name of the ERP. The credit amount follows [Q-128](open-questions.md#Q-128). | Spec |
| LD15 | Export (§9.5.1) p.87: an .xlsx file of the current view, filters and sort, all matching rows, with the columns that user sees. Up to 20,000 rows: streamed back at once. Above: an export job in the worker, with a notice in the app and an e-mail linking to it; the file is kept 7 days. Hard limit 500,000 rows. See [Q-132](open-questions.md#Q-132). | Spec detail: Proposed |
| LD16 | Who exports: the groups §4 gives "9.5 Exporting Data" p.10–51, that is every customer group and every internal group except RP Receiving ([Q-55](open-questions.md#Q-55)), and RP Admin. Figure 19 marks Export as internal only. See [Q-129](open-questions.md#Q-129). | Spec |
| LD17 | Every export writes an audit row: user, time, view, filters, row count, file size, downloads. The file starts with three lines: who, when, which filters. Cells that start with `=`, `+`, `-` or `@` are written as text. | Proposed |
| LD18 | Defaults and saved searches: customers start with no filter; internal users with the last 90 days. A user can save named searches (view, filters, sort), private to that user. See [Q-135](open-questions.md#Q-135). | Proposed |
| LD19 | Quick search: one box that looks for claim number, RMA, debit memo, serial, authorization number and, for internal users, customer number, any of them (OR), returning the first 20 claims. It keeps WW 1.0's single search box. | Proposed |
| LD20 | Filters travel in the request body (`POST /api/claims/search`), never in the address, and logs record which fields were used, not their values (WW 1.0 F4). The browser may keep the last filters in local storage for that user. | Proposed |

2 · Components

## Who touches the list

![Diagram](claim-lookup-diagram-1.png)

The export worker runs in the worker process next to the API and reads with the same scope and column rules as the endpoint. In WW 1.0 there is no claim export for users at all (section 9).

3 · Fields

## Filters and where each one looks

| Filter | Customers | Internal | Column | Match |
| --- | --- | --- | --- | --- |
| Claim number P | P | P | claim_number | contains |
| RMA P | P | P | rma_number, legacy_rma | contains |
| Claim date range (§9.4.15, §9.3.1.17) | ✓ | ✓ | claim_date | range |
| Submitter name, username (§9.4.10–11, §9.3.1.12–13) | ✓ | ✓ | submitter_name, submitter_username | contains |
| Product line (§9.4.5, §9.3.1.7) | ✓ | ✓ | product_line | dropdown |
| Model, part (§9.4.7–8, §9.3.1.9–10) | ✓ | ✓ | model_number, part_number | dropdown or contains |
| Serial (§9.4.6, §9.3.1.8) | ✓ | ✓ | serial_number | contains |
| Reason code (§9.4.9, §9.3.1.11) | ✓ | ✓ | reason_code | dropdown |
| Claim status (§9.4.12, §9.3.1.14) | ✓ | ✓ | line_status | multi-select (LD8) |
| Submitted or unsubmitted (§9.4.13, §9.3.1.15) | ✓ | ✓ | claim_state | dropdown |
| Debit memo (§9.4.14, §9.3.1.19) | ✓ | ✓ | debit_memo | contains |
| Customer address (§9.4.4, §9.3.1.5) | ✓ own | ✓ | address_text | contains |
| Customer name, number (§9.3.1.3–4) | – | ✓ | customer_name, customer_number | contains |
| Location (§9.3.1.6) | – | ✓ | city, state, postal_code | contains (LD11) |
| Invoice number (§9.3.1.16) | – | ✓ | invoice_numbers | contains |
| Build date range (§9.3.1.18) | – | ✓ | build_date | range; lines with none excluded |
| Brand, authorization number P | P | P | brand, authorization_number | dropdown · contains |
| Return location P | – | P | return_location_id | dropdown (LD11) |

Dropdown values come from `GET /api/claims/filter-options`, limited to what the user's scope contains, so a customer's model list shows only models that customer claimed. Pages: §9.3.1 p.86, §9.4 p.86–87.

4 · Data

## Tables

Adds to the tables of the earlier modules. Names are proposals.

### claim_line_search

| Column | Type | Notes |
| --- | --- | --- |
| claim_id · claim_line_id · claim_number · line_number | bigint · bigint null · varchar · int null | Unique (claim_id, claim_line_id); a draft with no line has a null line |
| claim_state · claim_type · claim_date · updated_at | enum · enum · date · timestamptz | `claim_date` = submit date, or creation date for drafts (R12) |
| created_by · submitter_name · submitter_username | user id · varchar · varchar | LD2, LD12 |
| customer_number · ship_to · customer_name · address_text · city · state · postal_code · country | varchar(6) · int · varchar · text · varchar | LD1, LD11, LD12 |
| brand · product_line · model_number · part_number · serial_number · reason_code | enum · varchar | Copies from the line |
| line_status · return_required · rma_number · legacy_rma · return_location_id | enum · bool · varchar · varchar · int | From Claim Processing and Returns |
| debit_memo · invoice_numbers · authorization_number · build_date | varchar · text · varchar · date | LD12 |
| part_cost · true_warranty_cost | numeric(12,2) null | Internal only (LD14); [Q-43](open-questions.md#Q-43), [Q-54](open-questions.md#Q-54) |
| indexes | GIN `gin_trgm_ops` on lower(unaccent()) of claim_number, rma_number, serial_number, model_number, part_number, debit_memo, customer_name, address_text, submitter_name, submitter_username, invoice_numbers. B-tree on (customer_number, claim_date desc), (claim_date desc, claim_id), line_status, build_date |   |

### saved_search · export_job

| Column | Type | Notes |
| --- | --- | --- |
| saved_search: id · user_id · name · view · filters · sort | bigint · user id · varchar · enum · jsonb · jsonb | Private to the user (LD18) |
| export_job: id · user_id · view · filters · sort | bigint · user id · enum · jsonb · jsonb | One row per export, small or large (LD17) |
| row_count · file_id · bytes · state | int · file id null · bigint · enum | `streamed`, `queued`, `running`, `ready`, `failed`, `expired` |
| created_at · finished_at · expires_at · downloads | timestamptz · int | File deleted at `expires_at` (7 days); the row is kept 2 years as the trace |

5 · Code

## The query, the export and the index upkeep

```
search(actor, view, filters, sort, after, limit = 50):            -- POST /api/claims/search
  where  = scope(actor)                                            -- LD1: customer_number = ANY(:numbers) for externals
           AND drafts_visible(actor)                               -- LD2
  for f in filters allowed for actor.role:                         -- LD7; unknown or forbidden field → 400
    text  → lower(unaccent(col)) LIKE '%' || escape(lower(unaccent(:v))) || '%'   -- trigram index (LD8)
    pick  → col = :v      range → col BETWEEN :from AND :to       status → line_status = ANY(:v)
  cols   = columns_for(actor.role, view)                           -- LD14, one function for list, view, export
  if view = detailed:
    SELECT cols FROM claim_line_search WHERE where AND keyset(after, sort) ORDER BY sort LIMIT limit
  else:                                                            -- summary
    SELECT claim_id, claim_number, debit_memo, claim_date, submitter_name, customer…, brand,
           count(claim_line_id) AS lines, summary_status(array_agg(line_status))     -- LD6
    FROM claim_line_search WHERE where GROUP BY claim_id … ORDER BY sort LIMIT limit
  count  = SELECT count(*) … LIMIT 10001                           -- "10,000+" (LD10)

export(actor, view, filters, sort):                                -- POST /api/exports
  require role has 9.5 (LD16); n = count(where)
  INSERT export_job(actor, view, filters, sort, row_count = n)
  if n <= 20000: stream .xlsx now (header lines, then rows by keyset, 5,000 at a time); state = streamed
  elif n <= 500000: state = queued; worker picks it up; 202 {export_id}
  else: 422 too_many_rows

export worker:
  same where and columns as the endpoint, under the job owner's scope and role
  write .xlsx in batches; values starting with = + - @ as text (LD17)
  store file (expires_at = now + 7 days); state = ready; outbox(mail "export ready", link to /exports)

index upkeep:                                                       -- LD9
  every claim write (submit, transition, receipt, order feed, edit) calls refresh_search(claim_id)
  in the same transaction: DELETE + INSERT the claim's rows from claim, claim_line, returns, orders
  nightly check: rows whose updated_at is older than the claim's → rebuilt and logged
```

6 · Flows

## Step by step, with the calls

<a id="flows"></a>
<a id="S1"></a>
S1

### A distributor finds a claim by debit memo

Business customer, customer number 104233

1. user

   Types "55120" in Debit memo
2. WW

   search(): scope customer_number = 104233; debit_memo contains '55120' (trigram index)
3. WW

   Summary row C900612346, 3 lines, "2 open · 1 closed"
4. user

   Opens it: the customer claim view (§9.2, §9.4)

**Found** in one step, colleagues' claims included.

<a id="S2"></a>
S2

### Tech support looks for a serial across all customers

TS, serial known from a phone call

1. user

   Quick search: "E100A0012"
2. WW

   quick-search(): serial, claim number, RMA, debit memo, authorization contain the text; no scope (internal)
3. WW

   Two claims on that serial, from two customers
4. user

   Opens one: internal view with part cost and inspection notes

**Both claims** on the serial, whoever filed them.

<a id="S3"></a>
S3

### An inspector studies one model

RP Inspector, model 600, units built in 2025

1. user

   Detailed view; Model 600; Build date 2025-01-01 to 2025-12-31
2. WW

   search(): 2,140 lines; lines with no build date left out (LD12)
3. user

   Export
4. WW

   export(): 2,140 ≤ 20,000 → .xlsx streamed with internal columns; export_job state streamed

**Excel file** in seconds, traced.

<a id="S4"></a>
S4

### An engineer exports ten years

RP Engineer, all claims, detailed view

1. user

   Clears the date filter; Export
2. WW

   export(): 148,000 rows → job queued; 202
3. job

   Export worker writes the file in batches of 5,000; state ready
4. mail

   E-mail "your export is ready" with a link to the Exports page
5. user

   Downloads it within 7 days

**File ready** in a few minutes; deleted after 7 days.

<a id="S5"></a>
S5

### A homeowner goes back to a saved claim

Homeowner, claim saved for a missing authorization

1. user

   Opens the list: one row, status Unsubmitted
2. WW

   Row opens the claim form (§9.1.4.2)
3. user

   Adds the authorization number, submits

**Submitted** from where they left off.

<a id="S6"></a>
S6

### A claim with a rejected line

Business customer, line 002 rejected for a missing serial

1. user

   Opens the claim from the list
2. WW

   Claim view; line 002 marked rejected with its message; "Fix and resubmit" shown (LD13)
3. user

   Fixes the serial in the form; resubmits
4. WW

   Only line 002 is checked again (Submit C16)

**Line 002 accepted** ; the other lines untouched.

<a id="S7"></a>
S7

### Receiving starts from the detailed view

RP Receiving

1. user

   Detailed view, filter Return Required = Yes, status 8.4 and 8.6, location Poynette dock
2. WW

   Rows with the Receipt button (Figure 19)
3. user

   Receipt → receiving mode of the line (Returns RD16)

**Receipt** recorded; the list shows the new status on refresh.

<a id="S8"></a>
S8

### A migrated claim

Employee, WW 1.0 claim 900012345

1. user

   Types "12345" in Claim number
2. WW

   claim_number contains '12345' finds 900012345 and any C-number with those digits
3. user

   Opens the migrated claim: lines with mapped statuses (Q-50)

**Old and new** claims in one list.

<a id="S9"></a>
S9

### A customer tries another customer's claim

Business customer edits the address bar to another claim id

1. user

   GET /api/claims/98765
2. WW

   Scope check fails; 404 not_found, the same answer as a missing claim

**Nothing shown** , and nothing learned.

<a id="S10"></a>
S10

### An export with a formula in it

A debit memo typed as "=HYPERLINK(…)"

1. user

   Exports the list
2. WW

   Cell written as text, not as a formula (LD17)

**Harmless** in Excel.

7 · API

## Endpoints

Same conventions as the other modules: JSON, signed-in session, scope applied by the server. Filters go in the body (LD20).

| Method and path | Who | Does |
| --- | --- | --- |
| POST /api/claims/search | everyone, scope | `{view, filters, sort, after?, limit?}` → rows, next cursor, count (LD3–LD10) |
| POST /api/claims/quick-search | everyone, scope | `{q}` → up to 20 claims (LD19) |
| GET /api/claims/filter-options?field=&q= | everyone, scope | Dropdown values within the user's scope |
| GET /api/claims/{id} | everyone, scope | The claim view, columns by role (Claim Processing, section 7); unsubmitted → the form data (LD13) |
| POST /api/exports | groups with 9.5 (LD16) | `{view, filters, sort}` → 200 .xlsx, or 202 `{export_id}` |
| GET /api/exports · /api/exports/{id} | the owner | The user's exports and their state |
| GET /api/exports/{id}/file | the owner | The file, `Cache-Control: no-store`; 410 after expiry |
| GET · POST · PATCH · DELETE /api/saved-searches | the owner | LD18 |
| GET /api/admin/exports?user=&from= | RP Admin | The export trace (LD17) |

8 · Security

## Controls

| Risk | Control |
| --- | --- |
| A customer reads another customer's claims | Scope is a SQL condition from the session in every query, the export worker included; a claim outside scope answers 404, the same as one that does not exist |
| Internal fields reach a customer | One `columns_for(role, view)` for list, view and export; tests assert the external column set |
| Bulk copying of customer data by export | Export only for the groups of LD16; 500,000-row limit; 10 exports an hour per user; every export traced; files private to their owner, kept 7 days |
| Customer names in addresses, history and logs | Filters in the request body; logs keep field names, not values (LD20); export e-mails carry a link, never the file |
| Slow or crafted searches | Parameters only; LIKE characters escaped; filters limited to 100 characters; statement timeout 5 s |
| Formulas in an exported file | Cells starting with `=`, `+`, `-` or `@` written as text (LD17) |
| Data files reachable from the web site (WW 1.0 F8) | No file is written under the web root; exports live in the file store and are served only through the API |

9 · WW 1.0 code

## What it does today, and what is wrong with it

| Topic | WW 1.0 | Where |
| --- | --- | --- |
| Customer list | None. The customer pages are the claim form, the confirmation page shown once after submit, profile, sign-in and sign-up | Customer/*.aspx |
| Internal list | "View Open Claims", for administrative users: claims except APPROVED, DECLINED and DOWNLOADED, newest first, 10 a page | Administrative/ViewOpenclaims.aspx.cs:39, 62-67, 86-163 |
| Search | One text box and a picker: all, claim number, debit memo, customer name, customer number. "Contains" | Administrative/ViewOpenclaims.aspx.cs:97-134 |
| Claim detail | Lines with quantity and replacement serial editable in place; one notes field | Administrative/ViewOpenclaims.aspx.cs:211-283, 429-510 |
| Exports | No claim export for users. A parts-list CSV page in the customer folder; a migration page that writes every table, claims and profiles included, to `/CSVs/` | Customer/PartsExport.aspx.cs:11-40 · Warranty/DatabaseMigrate/Export.aspx.cs · Models.cs:26-35 |

### Faults

| # | Fault | Where | WW 2.0 |
| --- | --- | --- | --- |
| F1 | Closed claims cannot be found: the only list leaves out APPROVED, DECLINED and DOWNLOADED. In the export that is 5,269 of 8,093 claims (65.1%) | ViewOpenclaims.aspx.cs:88-91 | Every claim (LD1) |
| F2 | Every page view loads all open claims into memory and filters them in code. For the customer-name search it opens a database connection and queries the customer master once per claim, on every load, whatever was searched | ViewOpenclaims.aspx.cs:88-115 | SQL with indexes (LD9) |
| F3 | Claim number, debit memo and customer number are compared case-sensitively; only the customer name ignores case | ViewOpenclaims.aspx.cs:101-103, 110 | LD8 |
| F4 | The search text goes into the page address (`?cond=…&txt=…`), so customer names end up in browser history and server logs | ViewOpenclaims.aspx.cs:512-517 | LD20 |
| F5 | No search by serial, model, part, status or date; 10 rows a page, Previous and Next only | ViewOpenclaims.aspx.cs:39, 140-152 | LD7, LD10 |
| F6 | Customers cannot see a claim again once they leave the confirmation page | Customer/ClaimConfirmation.aspx | Customer list (LD1) |
| F7 | The parts-list export has no sign-in check: `Page_Load` is empty and the button streams the CSV | Customer/PartsExport.aspx.cs:11-40 | No anonymous export |
| F8 | The migration export needs no sign-in and writes claims and profiles, with names, e-mails and phones, to `/CSVs/` under the web root; nothing in `web.config` blocks that folder (Claim Processing F2) | Warranty/DatabaseMigrate/Export.aspx.cs · Models.cs:26-35 | Files only in the file store |

10 · Migration

## Old claims in the new search

All WW 1.0 claims move over (earlier modules) and are indexed by the same `refresh_search()` at the end of the import.

| WW 1.0 | In `claim_line_search` |
| --- | --- |
| Claim number (9 digits) | Kept as it is; "contains" finds it from any part of the number |
| ContactName on the claim | `submitter_name`. `submitter_username` empty: WW 1.0 claims do not record the user who submitted them |
| Customer number | `customer_number`; `customer_name` from the AS400 customer master at migration |
| Claim status | Line statuses as mapped in [Q-50](open-questions.md#Q-50) |
| Debit memo, RMA | Copied; `legacy_rma` = the WW 1.0 claim number (Returns, section 10) |
| Build date | Empty unless the serial is in the serial table; such lines drop out of build-date searches (LD12) |

11 · Spec mapping

## Where each part of the spec lands

| Spec | Lands in |
| --- | --- |
| §4 lookup and export rights p.10–51 | LD1, LD16 |
| Figures 18–19 p.80 | LD3, row actions, the list layout |
| §9.1.1–9.1.3 p.81 | LD1, LD4 |
| §9.1.4 p.81–82 | LD13 |
| §9.2.1 p.82–84 | LD5; the claim view of Claim Processing, with returns and orders |
| §9.3.1 p.86 | LD7–LD11, section 3 |
| §9.3.2 p.86 | LD5, LD14 |
| §9.4 p.86–87 | LD1, LD7, section 3 |
| §9.5.1 p.87 | LD15–LD17, `export()` |

12 · Readings

## Where the text is wrong or unclear, and how we read it

| # | Text | Our reading |
| --- | --- | --- |
| R1 | 9.1.1 "…they shall only have" and 9.1.2 "access to their own customer number data"; 9.1.3 continues with the summary fields p.81 | 9.1.1–9.1.2 are one rule for external users, 9.1.3 the rule for internal users; the field list belongs to the summary view |
| R2 | 9.1.4.1.2 "defined in section 0", then 9.1.4.1.3 "Looking up a Claim - Internal User" p.81–82 | A broken reference to §9.3; 9.1.4.1.3 is its leftover title |
| R3 | 9.3.1.1 and 9.4.2 "all the information defined in 0", followed by "Looking up a claim – Summary Information" p.85–87 | Both lists include the summary view of §9.1 |
| R4 | 9.1.4.1 "If the claim is accepted or beyond" | Any submitted claim; rejected lines: LD13, [Q-134](open-questions.md#Q-134) |
| R5 | 9.3.1.20 "Search shall be based on contains" | Text fields; dropdowns are exact and dates are ranges (LD8) |
| R6 | 9.3.1.6 "Search by Location" | City, state or ZIP of the claim address (LD11, [Q-130](open-questions.md#Q-130)) |
| R7 | 9.4.4 "their own Customer Address" | The addresses of the customer numbers in the session |
| R8 | 9.4.10–11 "their own Submitter Name / username" | Submitters within the user's customer numbers, colleagues included |
| R9 | 9.5.1 "export a table into excel" | The current list, view and filters, as .xlsx (LD15) |
| R10 | Figure 19 key: Export drawn in the "Internal Access Group" colour; §4 gives 9.5 to customers p.10–18, 80 | §4 is the rule; the figure is asked about ([Q-129](open-questions.md#Q-129)) |
| R11 | 9.3.2.2 "the cost per each part on the claim" | The part cost read from the ERP, per line ([Q-43](open-questions.md#Q-43)) |
| R12 | 9.1.3 "Claim Date" | The submit date; the creation date for an unsubmitted claim |

13 · Open points

## Questions already asked, and new ones proposed

### Already in Open Questions

[Q-24](open-questions.md#Q-24) serial table, for build dates · [Q-41](open-questions.md#Q-41) claim-level status · [Q-43](open-questions.md#Q-43) part cost and true warranty cost · [Q-50](open-questions.md#Q-50) WW 1.0 statuses · [Q-54](open-questions.md#Q-54) inspection notes · [Q-55](open-questions.md#Q-55) RP Receiving export · [Q-74](open-questions.md#Q-74) visibility without brand (settled 2026-12-10) · [Q-85](open-questions.md#Q-85) getting back to a saved claim · [Q-89](open-questions.md#Q-89) resubmitting rejected lines · [Q-128](open-questions.md#Q-128) credit amount for customers

### New for this module, added to Open Questions

| # | Question | Severity | Our proposal |
| --- | --- | --- | --- |
| [Q-129](open-questions.md#Q-129) | Can customers export their claims? §4 gives "9.5 Exporting Data" to homeowners, business customers and installers p.12–18, but Figure 19 draws Export in the internal-only colour p.80. | Medium | Yes, their own claims, with the customer columns only. |
| [Q-130](open-questions.md#Q-130) | What is "Location" in the internal search (§9.3.1.6) p.86: the customer's city and state, a branch, or the return location? | Medium | The city, state or ZIP of the claim address, plus a separate return-location filter. |
| [Q-131](open-questions.md#Q-131) | Which columns should the summary list show? §9.1.3 lists claim number, debit memo, claim date and submitter name only p.81. | Medium | Add customer number, customer name (employees), brand, number of lines, claim status and last change. |
| [Q-132](open-questions.md#Q-132) | What exactly does the Excel export contain, and how big can it be? §9.5.1 says only "export a table into excel" p.87. | Medium | Every row matching the filters, in the chosen view, with the columns that user sees. Up to 20,000 rows at once; larger exports prepared in the background and kept 7 days. |
| [Q-133](open-questions.md#Q-133) | Should both lists search by claim number and RMA? Figure 19 shows a "Claim #" filter p.80, but §9.3.1 and §9.4 do not list it. | Low | Yes: claim number and RMA for everyone, plus brand and authorization number. |
| [Q-134](open-questions.md#Q-134) | What does a claim with rejected lines open: the form or the claim view? §9.1.4 covers accepted claims and incomplete ones p.81–82. | Low | The claim view, with the rejected lines marked and a "Fix and resubmit" action that opens them in the form. |
| [Q-135](open-questions.md#Q-135) | What should the list show before any filter is set, and can users save searches? The spec says neither. | Low | Customers: all their claims, newest first. Employees: the last 90 days. Saved searches, private to each user. |

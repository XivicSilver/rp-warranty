<!-- Generated on 2026-12-10 from artifacts/ww2-reference.html (published page: https://claude.ai/artifact/2atfHpH7B8nb4aMBBdhUHB). -->

Web Warranty 2.0 · module 11 · spec §13

# Reference data: the lists and rules the claim system reads

Ten tables tell Warranty 2.0 which parts are covered, which need a return or an authorization, which serials need checking or are no longer eligible, which reason codes fit a part, which customers get parts instead of credit and where returns go. AprilAire employees keep them up to date, one row at a time or a whole table through Excel. Nothing is ever deleted: a row is voided, and every change is kept (§13) p.91–98.

Tables

10

Reason codes, brands, product lines, parts, serial required, claim causes, send-parts customers, not-eligible serials, return locations, sub-series (§13.2–13.11).

Rows

Active or Void

With the date and time of the change. Voided rows stay (§13.1.2.2–3) p.91.

Editing

row or grid

One record at a time, or a table with filters on every column, with undo (§13.1.3–13.1.8) p.91.

Excel

out and back in

Export with filters, edit in Excel, import new rows or changes, with checks before saving (§13.1.8.4–7) p.91–92.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code and data export read for comparison · Before this: [Warranty 2.0 Claim Lookup](claim-lookup-functional.md) · Technical detail: [Warranty 2.0 Reference Data Tech Spec](reference-data.md) · Prepared 2026-12-02 · updated 2026-12-10: one site at warranty.researchproducts.com, brand only as data (AprilAire)

1 · The big picture

## Which table feeds which part of the system

Reference data is maintained in Warranty 2.0 itself, as §13 describes, unless AprilAire decides on RP Lighthouse ([Q-45](open-questions.md#Q-45)).

![Diagram](reference-data-functional-diagram-1.png)

Solid lines: the table decides something. Dashed: the table fills a dropdown. Each claim keeps a copy of the values it used, so a later change to a table does not rewrite submitted claims (section 7).

2 · The tables

## What one row says, and where the first rows come from

| Table | One row says | Must be unique | First load |
| --- | --- | --- | --- |
| Brand (§13.3) | A brand of the products: AprilAire, Santa Fe, EWC, RP Filter. Only data for product lines, parts and claim lines: the site itself has no brand (one site at warranty.researchproducts.com, AprilAire, 2026-12-10) | Brand | Typed in: 4 rows ([Q-71](open-questions.md#Q-71)) |
| Product line (§13.4) | A product line of a brand | Brand + product line (§13.4.1.3) | From the 17 WW 1.0 product categories |
| Parts authorized (§13.5) | A part covered for a model: name, status, replacement if obsolete, return required with dates, who asked, authorization required | Brand + line + model + part | From the 700 WW 1.0 parts; models must be added ([Q-48](open-questions.md#Q-48), [Q-136](open-questions.md#Q-136)) |
| Reason code (§13.2) | A reason that may be picked for a model + part | Model + part + reason | From WW 1.0's 52 reason lists ([Q-29](open-questions.md#Q-29)) |
| Serial required (§13.6) | A model needs a serial from a date on | Brand + line + model | From AprilAire ([Q-25](open-questions.md#Q-25)) |
| Claim cause (§13.7) | A value for the Claim Cause dropdown on each line (§7.2.9.2) | Claim cause | None in WW 1.0 ([Q-138](open-questions.md#Q-138)) |
| Send-parts customers (§13.8) | A business customer number + ZIP that gets parts instead of credit | Customer + ZIP | From AprilAire ([Q-47](open-questions.md#Q-47)) |
| Not-eligible serials (§13.9) | A serial with no more warranty, from a date, and who added it | Serial | WW 1.0's do-not-warrant list: 232,221 serials ([Q-137](open-questions.md#Q-137)) |
| Return location (§13.10) | A place that receives returns | Location | From AprilAire ([Q-44](open-questions.md#Q-44), [Q-111](open-questions.md#Q-111)) |
| Sub-series to model (§13.11) | A model belongs to a sub-series such as E100 | Sub-series + model | From AprilAire ([Q-24](open-questions.md#Q-24)) |

Every row also gets a key made by the system, a status (Active or Void) and the date and time of its last status change (§13.1.2) p.91. We add: who changed it and when, for every change.

3 · Editing

## One record at a time, or the whole table in a grid

The spec asks for both (§13.1.3–13.1.8.3) p.91. The example is the parts table in the grid.

Parts authorized for warranty

Tech Support Admin

+ Add row

Void

Undo

Export to Excel

Import

Save 1 change

| Key | Brand | Product line | Model # | Part # | Part name | Status | Replacement | Return | From | Auth. req. | Row |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
|   | AprilAire ▾ | humid | 600 |   |   | any ▾ |   | any ▾ |   | any ▾ | Active ▾ |
| 10412 | AprilAire | Humidifiers | 600 | 35 | Water panel 35 | Active | – | Yes | 2027-01-01 | No | Active |
| 10413 | AprilAire | Humidifiers | 600 | 5711 | Humidistat | Obsolete | 5712 | No | – | No | Active |
| 10388 | AprilAire | Humidifiers | 600 | 4004 | Solenoid valve (old) | Active | – | No | – | No | Void |

**Grey** key: never editable

**Teal** a changed cell, not yet saved

**Struck** a voided row, kept

Filters

A filter on every column: a dropdown for lists, "contains" for text, and "and" / "or" combinations (§13.1.8.2, §13.1.8.4.1) p.91–92.

Void, never delete

A voided row disappears from the dropdowns of new claims but stays readable, with its history (§13.1.2.2).

Undo

Any change can be undone (§13.1.8.3.5). We propose: undo in the grid before leaving, a "revert" on any past change, and a whole import undone at once ([Q-139](open-questions.md#Q-139)).

Big tables

The not-eligible list holds about 232,000 serials. The grid loads one page at a time and the filters run on the server.

4 · Excel

## Export, edit in Excel, import back, with checks before anything is saved

From §13.1.8.4–13.1.8.7 p.91–92.

1. Export

   The table as filtered, as an Excel file. The key column is locked (§13.1.8.4.2).
2. Edit

   Change cells, or add rows at the bottom without a key.
3. Import

   Upload the file: "add rows" or "update rows" (§13.1.8.5–6).
4. Check

   Columns must match the table exactly; values, dropdown entries and rules are checked; duplicates are reported by key (§13.1.8.5.2–4, §13.1.8.7).
5. Preview

   "12 rows added, 40 changed, 0 voided", with every changed cell, before saving.
6. Save

   All or nothing. One error cancels the whole import and lists every problem.

Rows missing from the file

The spec voids every row that is not in an update file (§13.1.8.6.4). Someone who imports a filtered export would void the rest of the table. We propose a "void the rows missing from this file" box, off by default, and the preview ([Q-46](open-questions.md#Q-46)).

Edited meanwhile

If a row was changed in Warranty 2.0 after the file was exported, the import stops on that row and shows both values.

Safe files

Only .xlsx files, up to 10 MB. Exported cells that start with "=" are written as text.

5 · Rules inside the tables

## What the system checks when a row is saved

| Table | Rule | Spec |
| --- | --- | --- |
| Parts | An obsolete part needs a replacement part #, which must be on the list ([Q-122](open-questions.md#Q-122)) | §13.5.1.7 p.95 |
| Parts | Return required from the start date (blank: now) to the end date (blank: never); start before end | §13.5.1.8–10 p.95 |
| Parts | Authorization required: No and locked when model ≠ part; Yes by default for a whole dehumidifier, No for other whole units, both changeable. We propose a flag on the product line instead of looking for "dehum" in its name ([Q-141](open-questions.md#Q-141)) | §13.5.1.12 p.96 |
| Parts, reason codes | Model # may be a model or a sub-series such as E100 (§13.5.1.3 note). We propose "all models of the line" as a third choice ([Q-136](open-questions.md#Q-136)) | §13.5.1.3 p.95 |
| Parts | "Who requested": a dropdown of employees ([Q-49](open-questions.md#Q-49)) | §13.5.1.11 p.95 |
| Reason codes, serial required | Model and part picked from the parts table | §13.2.1, §13.6.1.3 p.92, 97 |
| Not-eligible serials | Model looked up from the serial; the user who added it recorded. A whole unit accepted on a claim adds its serial by itself, dated the day of approval. We propose a reason column ([Q-137](open-questions.md#Q-137)) | §13.9 p.98 |
| Send-parts customers | The customer number and ZIP must exist in the ERP ship-to list | §13.8 p.98 |

6 · Who does what

## Four groups maintain the tables; everyone else only reads them

✓ in the spec · P proposed · – no.

| Action | Customers | TS BSM INS REC | TSA BSMA ENG | RP Admin |
| --- | --- | --- | --- | --- |
| See the values, in dropdowns | ✓ | ✓ | ✓ | ✓ |
| Open the reference data screens | – | P read only | ✓ | ✓ |
| Add, change, void, undo | – | – | ✓ (which tables: Q-52) | ✓ |
| Export and import | – | – | ✓ | ✓ |

§4.2.2.6, §4.2.5.6 and §4.2.8.1 give the administration of reference data to Tech Support Admin, BSM Crawl Admin and RP Engineer p.28, 39, 46; RP Admin has full access. Whether each of them may change every table is [Q-52](open-questions.md#Q-52).

7 · Effects

## What a change does to claims already in the system

Submitted claims

Nothing changes. Each line kept a copy of the part, the return rule and the reason at submit. Changing a line afterwards goes through the claim edit of [Claim Processing](claim-processing-functional.md).

Unsubmitted claims

They are checked again at submit with the tables as they are then. A part voided in between is reported on that line.

The next claim

Sees the change at once: dropdowns, return rules, authorization and serial checks.

Not-eligible serials

A row added by an accepted claim is voided again if that claim is cancelled, with the reason.

8 · Compared with WW 1.0

## What changes for the people who use it today

| Topic | WW 1.0 today | WW 2.0 |
| --- | --- | --- |
| Where it is edited | In the website's content back office, item by item, like web pages | Screens made for it: record view, grid, Excel round trip |
| Parts and models | Parts belong to product categories, not to models; 381 of 700 parts sit in two or more categories | Each part row names a model, a sub-series or all models ([Q-136](open-questions.md#Q-136)) |
| Reason codes | 52 lists of reasons; each part points to one list | Reasons per model + part ([Q-29](open-questions.md#Q-29)) |
| Obsolete parts | Only an "Inactive" flag, set on 2 parts; no replacement | Status and replacement part (§13.5.1.6–7) |
| Not-eligible serials | A CSV file of 232,221 serials, read line by line at each check; edited outside the system | A table, maintained on screen and filled automatically |
| History | No record of who changed a rule | Every change kept, with user and time, and undo |

Parts

700

596 never returned, 68 always, 36 depending on the authorization. The date range for returns is empty on all of them.

Part + reason pairs

2,818

138 of the 142 reason codes are in use, through 52 lists of 1 to 28 reasons.

Do-not-warrant serials

232,221

164,284 "built before 1/1/2018", 44,475 "warranted – scrapped", 23,462 "purchased before 1/1/2020".

Product categories

17

One is flagged as dehumidifier; that flag, not the name, drives the rules today.

### WW 1.0 has it, the spec does not

**Test results.** A list of 21 test results that engineers pick, twice per line, when reviewing returned parts. The spec has no table for it. Proposed as an 11th table ([Q-140](open-questions.md#Q-140)).

**A reason for not-eligible serials.** Every row of the WW 1.0 list says why, and the authorization form shows it. The spec's table has no reason ([Q-137](open-questions.md#Q-137)).

**Plant for return.** Each part carries plant 1 or 2. In WW 2.0 that becomes the part's default return location ([Returns](returns-functional.md), [Q-111](open-questions.md#Q-111)).

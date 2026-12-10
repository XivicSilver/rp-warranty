<!-- Generated on 2026-12-10 from artifacts/ww2-submit-claim-tech.html (published page: https://claude.ai/artifact/7NEYBXeyfTX8iRruFmtD9g). -->

Web Warranty 2.0 · module 6 · spec §7 · technical

# Submitting a claim: how it is built

A claim is a row in the Web Warranty database with its lines, served by the same REST API behind `/api` as the rest of the app, with one React form for new, saved and rejected claims. This page holds the decisions, the data model, which check runs when, the submit transaction, every flow with the calls it makes, the endpoints, the number generator, what the WW 1.0 code does today and how its claims move over. The plain-language version is [Warranty 2.0 Submit Claim](submit-claim-functional.md); authorizations are in [Warranty 2.0 Authorization Tech Spec](authorization.md); session and API security in [Warranty 2.0 Sign-in Tech Spec](sign-in.md#api-security).

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code: aprilaire-warranty-old/Website, paths below are relative to it · Prepared 2026-11-26, updated 2026-12-10 (one site, brand only on the claim line) · Draft, local

1 · Decisions

## What the spec fixes and what we propose

| # | Decision | Status |
| --- | --- | --- |
| C1 | One claim per customer number, with any number of lines (000–999). Status lives on the line (§8 items 1–2) p.76; the claim's own status is derived from its lines ([Q-41](open-questions.md#Q-41)). WW 1.0's split into one claim per dehumidifier is dropped. | Spec roll-up: Proposed |
| C2 | A claim exists from "Start new claim": it gets its number and claim date then (§7.2.1, §7.2.6) p.66–67, with `state = draft`. A separate `submitted_at` is set on the first Submit; reports, the authorization's 6-month limit (§6.8.1) p.64 and Claim Date Range use it where "submitted" is meant. | Spec `submitted_at`: Proposed |
| C3 | Claim number "C" + 9 digits from a database sequence, started above the highest migrated WW 1.0 number (§7.2.1.3–4) p.66. Unique index; gaps from abandoned drafts are accepted ([Q-20](open-questions.md#Q-20)). | Spec sequence: Proposed |
| C4 | Autosave (§7.1.4) p.65: the form sends a `PATCH` 600 ms after the last change and on blur, with the row version; a stale version gets `409` and the form reloads. Two tabs on one claim cannot overwrite each other. | Spec method: Proposed |
| C5 | The header stores customer number, ship-to number and a copy of the address as chosen. Customers get the number from their account (§7.2.2) p.66; employees search the ERP ship-to table, earlier claims and product registration (§7.2.3.1) p.67. | Spec copy: Proposed |
| C6 | Claim type is computed by the API, never trusted from the browser: chosen by TS, TSA, BSM, BSMA and RP Admin; otherwise Part Claim for DUC and for BC/BCA on the Send Parts table (§13.8, matched on customer number + ZIP of the chosen address), Credit Claim for other BC/BCA (§7.2.8) p.67–71. FSS: [Q-21](open-questions.md#Q-21). | Spec RP Admin, ZIP: Our reading |
| C7 | Each line has a Brand dropdown listing the §13.3 Brand Table, the same for every group (§7.2.9.17) p.74–75. There is one site at warranty.researchproducts.com and no brand portal, so no rule depends on a portal or fixes the brand to AprilAire; AprilAire said the line is the only place a brand may appear (AprilAire, 2026-12-10), and whether the dropdown is shown is still to confirm ([Q-79](open-questions.md#Q-79)). The brand is filled in from the product line's brand (§13.4.1.1) when the product line is picked first; a chosen brand filters the Product Line and Model lists. The API accepts the posted brand only if it is in the Brand Table and matches the product line. | Spec prefill and filter: Proposed |
| C8 | "Whole unit" is a stored flag on the line: part number = model number (§7.2.9.6.1.2) p.72. Every rule that says whole unit reads the flag. | Our reading |
| C9 | When the serial is entered, one call returns the Birth Certificate data (model, sub-series, build date), the Not Eligible match, the authorization found and earlier claims on the serial. The answers are stored on the line as they were at that moment, with their source. | Proposed |
| C10 | A line that needs authorization also needs a serial, even when the model is not on the Serial Number Required table, since the authorization is found by serial (§7.2.9.8.3) p.72. | Our reading |
| C11 | An authorization counts only when Approved, not Void and not used by another line. The line points to it by ID; the "used on a claim" link is written in the submit transaction, not on save (Authorization Tech Spec A2). | Proposed |
| C12 | Return Required is computed by the API and stored per line with its source: `outside_us`, `parts_table`, `disposition` or `authorization_copy` (§7.2.9.10) p.73. For an authorized unit the disposition is read from RPCLIB/SERNUMDSP when the line is checked (§7.2.9.10.4); only if AS400 does not answer is the copy saved on the authorization used (Authorization Tech Spec). The Start/End Date of the Parts Authorized row is compared with the submit date. Never recomputed later; WW 1.0 recomputes it and gets it wrong. | Spec date, storage: Proposed |
| C13 | Every check runs in the API. On save it returns findings without blocking; on Add line and Submit it blocks. The React form only shows what the API says. | Proposed |
| C14 | Overrides (serial not valid, already replaced) are rows of their own on the line: check, notes (required), files, who, when (§7.2.9.5.5, §7.2.9.9.4) p.72–73. Who may override: TSA ([Q-26](open-questions.md#Q-26)). | Spec |
| C15 | Submit runs in one database transaction per claim (section 5). ERP orders, return labels and e-mails are written to an outbox in the same transaction and sent by workers afterwards, so a failed ERP call never loses or doubles a claim. | Proposed |
| C16 | A resubmit re-checks only lines that are Rejected or still unsubmitted; Accepted lines are locked here and changed only through the claim edit of §9.6 (module 7) p.87–88. See [Q-89](open-questions.md#Q-89). | Proposed |
| C17 | Files (override pictures) go to private storage, pdf/jpg/png, at most 10 MB each, read through the API only. The spec gives no limits; pdf/jpg/png matches §5.3.2 p.57. | Proposed |

2 · Components

## What the claim service talks to

Everything goes through the one API. Reference tables (§13) live in the Web Warranty database; the Birth Certificate and product registration tables are read where AprilAire IT puts them ([Q-24](open-questions.md#Q-24), [Q-30](open-questions.md#Q-30)).

![Diagram](submit-claim-diagram-1.png)

3 · Data

## Tables

Names are proposals. Every lookup result is copied onto the line, so a claim still reads the same after the reference tables change.

### claim

| Column | Type | Notes |
| --- | --- | --- |
| id | bigint | Internal key |
| claim_number | char(10) | "C" + 9 digits, unique (C3) |
| state | enum | `draft`, `submitted`. Line statuses carry the rest. |
| claim_date · modified_at · submitted_at | timestamptz | §7.2.6, §7.2.7 p.67; `submitted_at` C2 |
| created_by · submitted_by | user id | Saved claims by user (§7.1.3) p.65; Submitter Name in lookup (§9.1.3) p.81 |
| customer_number · ship_to | varchar(6) · int | AS400 CNBR and SHADDR, as in WW 1.0 |
| address_* | varchar | Copy of the chosen address, plus `country` for the outside-US rule |
| registration_data | jsonb | §7.2.5 p.67; fields not listed in the spec |
| claim_type | enum | `credit`, `part` (C6) |
| debit_memo | varchar(25) | 25 = the AS400 column. Claim or line level: [Q-57](open-questions.md#Q-57) |
| version | int | Row version for autosave (C4) |

### claim_line

| Column | Type | Notes |
| --- | --- | --- |
| claim_id · line_number | bigint · smallint | Unique pair; 0–999, shown as "000" (§7.2.9.1) p.71 |
| brand · claim_cause_id | enum · fk | §7.2.9.17, §7.2.9.2 |
| product_line · model_number · part_number · part_name | varchar | From §13.4–13.5, copied |
| whole_unit | bool | part = model (C8) |
| serial_number · serial_required | varchar · bool | §7.2.9.5.1; required also when authorization is (C10) |
| bc_model · bc_sub_series · bc_build_date · bc_found | varchar · date · bool | Birth Certificate answer (C9); build date is searched in lookup (§9.3.1.18) p.86 |
| not_eligible_hit | bool | §7.2.9.5.3 |
| authorization_required · authorization_id | bool · fk | §7.2.9.8; C11 |
| replaced_by_claim_line_id | fk | The earlier claim that replaced this serial (§7.2.9.9) |
| return_required · return_source · disposition | bool · enum · varchar | C12 |
| alternate_address_* | varchar | §7.2.9.11; label address order in §10.1.4 p.89 |
| replacement_serial · original_unit_serial | varchar | Figure 16 field; WW 1.0 chain. See [Q-90](open-questions.md#Q-90) |
| reason_code_id · install_date · install_date_source | fk · date · enum | §7.2.9.12–13; source `registration`, `earlier_claim`, `typed` |
| substituted_part_number | varchar | Obsolete part replaced (§13.5.1.7) p.95 |
| quantity | smallint | Always 1 by the spec; see [Q-87](open-questions.md#Q-87) |
| status · status_reason · status_at | enum · text · timestamptz | `draft`, `accepted`, `rejected`, then the §8 statuses (module 7) |

### Also

| Table | Holds |
| --- | --- |
| claim_line_override | line, check (`serial_not_valid`, `already_replaced`), notes, user, time |
| claim_file | line or claim, override id, storage key, name, type, size, uploaded by |
| claim_event | timeline rows: submitted, line accepted or rejected with the exact message (§15.2.2.1.1) p.100, override, authorization linked |
| outbox | ERP order header and lines, return label, e-mails; one row per job, retried until done |

4 · Checks

## Which check runs when, and what it does

"Change" means the field is filled; findings show at once. "Submit" means the check repeats inside the submit transaction.

| Check | When | Result | Spec |
| --- | --- | --- | --- |
| Required fields | Add line, Submit | Block, fields highlighted | §7.2.9.15.1, §7.2.9.16.1 p.74 |
| Serial required | Change of model | Field becomes required | §7.2.9.5.1 p.71 |
| Serial in Birth Certificate | Change, Submit | Not found: block unless TSA override ([Q-59](open-questions.md#Q-59)) | §7.2.9.5.2 p.71 |
| Model matches serial | Change | Offer to change; if declined, kept and flagged | §7.2.9.5.2.3 p.71 |
| Not Eligible list | Change, Submit | Message, call-center number for customers; outcome [Q-59](open-questions.md#Q-59) | §7.2.9.5.3 p.71–72 |
| Authorization | Change of serial, Submit | Found: linked. Missing: TS/TSA to §6 form; others save and get the call-center number | §7.2.9.8 p.72 |
| Already replaced | Change of serial, Submit | Line rejected unless TSA override | §7.2.9.9 p.72–73 |
| Return required | Change, Submit | Computed and stored (C12) | §7.2.9.10 p.73 |
| Install date vs build date | Change | Prompt to correct | §7.2.9.13.5 p.73 |
| Install date not in the future | Change, Submit | Block | Proposed |
| Warranty period | Submit | Not in the spec; see [Q-86](open-questions.md#Q-86) | – |
| Debit memo used | Change | Notice only ([Q-28](open-questions.md#Q-28)) | §7.2.9.14 p.73 |
| Obsolete part | Change of part | Notice with the replacement part | §7.2.9.15.2 p.74 |
| Same serial + part twice in the claim | Add line, Submit | Block | Proposed |
| §8.1 acceptance | Submit | Line accepted or rejected | §8.1 p.76 |

5 · Submit

## One transaction per claim

```
POST /api/claims/{id}/submit   (If-Match: version)
BEGIN
  lock claim row (SELECT … FOR UPDATE); 409 if version differs
  lines = lines where status in (draft, rejected)            -- C16
  for each line:
    re-run every check of section 4 against current data
    if a blocking finding:          return 422 with findings  -- nothing saved
  for each line:
    lock authorization row if needed (FOR UPDATE)
    accepted = required fields
           and part on Parts Authorized for Warranty          -- §8.1.2
           and (not authorization_required or authorization ok) -- §8.1.3
           and no accepted whole-unit line on this serial     -- §8.1.4, unless override
    status = accepted | rejected, status_reason = message
    if accepted and authorization: mark authorization used by this line
    if accepted and (authorization_required or whole_unit with serial):
       insert Not Eligible row                                -- §13.9.2
    insert claim_event
  claim.state = submitted; submitted_at = coalesce(submitted_at, now())
  insert outbox jobs for accepted lines: return label if return_required;
       no-charge order (§12) for every Part Claim line;
       ERP credit (§11) only for Credit Claim lines with no return
       and no no-credit flag (Q-80) --
       a credit with a return waits for receipt (§8.4, §11.3; module 7);
       a no-credit line with no return closes at once (Claim Processing D18)
COMMIT
respond with every line's status and message
```

The §8.1.4 check and the authorization lock stop two claims on one serial from both being accepted. The Not Eligible insert uses a unique key on serial, so a race fails cleanly.

6 · Flows

## Step by step, with the calls

<a id="flows"></a>
<a id="S1"></a>
S1

### A business customer starts a claim

Signed in on the site (warranty.researchproducts.com) with one customer number

1. user

   Clicks Start new claim
2. WW

   POST /api/claims: number C900612345, claim date, customer number from the account, claim type Credit (not on Send Parts)
3. WW

   Address list from the profile; the only one is preselected
4. user

   Adds lines; every change is autosaved (PATCH)

**Draft claim** in Saved Claims from the first second.

<a id="S2"></a>
S2

### Tech support files for a customer

A customer phones TS about a failed part

1. user

   Start new claim, searches the customer by company name
2. WW

   GET /api/customers?q=: ERP ship-to, earlier claims, product registration
3. user

   Picks customer and address, chooses Part Claim
4. user

   Picks the brand on each line, or lets the product line fill it in

**Claim for the customer** , created_by = the TS user.

<a id="S3"></a>
S3

### A part line

Filter for a model that needs no serial

1. user

   Product line, model, part
2. WW

   Serial not required; part name filled; return from the Parts Authorized row and its dates
3. user

   Reason code, install date
4. WW

   Install date not in the future; obsolete part notice if any

**Line ready** ; Add another line or Submit.

<a id="S4"></a>
S4

### A whole dehumidifier with its authorization

Authorization approved earlier by tech support

1. user

   Model E070, serial, part E070
2. WW

   Serial lookup: Birth Certificate model and build date, Not Eligible no, authorization A482113 found
3. ERP

   Return from the disposition, read now from SERNUMDSP (the copy on the authorization only if AS400 does not answer)
4. WW

   Install date from registration if found

**Line ready** , authorization linked by ID, marked used only on submit.

<a id="S5"></a>
S5

### Authorization missing

A customer's dehumidifier line finds no authorization

1. WW

   Serial lookup finds no approved authorization
2. WW

   Customer: the claim stays a draft; message with the call-center number
3. user

   TS or TSA instead: taken to the authorization form with the serial filled in, then back to the claim
4. WW

   On reopening, the lookup runs again and links the new authorization

**Waiting claim** ; see Q-58, Q-85 and Q-91.

<a id="S6"></a>
S6

### Serial already replaced

Whole unit, no authorization needed

1. WW

   Earlier claim found that replaced this serial
2. WW

   Line marked rejected with the reason; customers get the call-center number, claim and line
3. user

   TSA overrides with notes and pictures
4. WW

   Override row saved; the line can be submitted

**Rejected line** or **override on record** .

<a id="S7"></a>
S7

### Submit with a mixed result

Three lines, one fails §8.1

1. user

   Submit
2. WW

   Transaction: lines 000 and 001 accepted, 002 rejected (part not on the warranty list)
3. WW

   Not Eligible row for the accepted whole unit; authorization marked used; timeline events
4. job

   Outbox: return label for 000, credit for 001; the credit for 000 waits until the unit is received (module 7)
5. mail

   Confirmation e-mail with each line's result (Q-94)

**Two accepted, one rejected** , shown line by line.

<a id="S8"></a>
S8

### Fixing a rejected line

After S7

1. user

   Opens the claim, edits line 002
2. user

   Submit
3. WW

   Only line 002 is checked again (C16)

**Accepted lines untouched** ; no double credit.

<a id="S9"></a>
S9

### Two people on one claim

Same claim open in two tabs

1. user

   Tab A saves version 7 → 8
2. user

   Tab B saves with version 7
3. WW

   409: tab B reloads the claim and shows the newer values

**No lost changes.**

7 · API

## Endpoints

All need a signed-in session. Customers only ever see claims of their own customer numbers; the API checks this on every call.

| Call | Does |
| --- | --- |
| POST /api/claims | Start a claim: number, date, customer (automatic or given by an employee), claim type |
| GET /api/claims?state=draft | Saved Claims: mine, and my customer numbers' (§7.1.2–3) |
| GET · PATCH /api/claims/{id} | Read; autosave the header (If-Match) |
| DELETE /api/claims/{id} | Delete a draft (proposed, [Q-92](open-questions.md#Q-92)) |
| POST · PATCH · DELETE /api/claims/{id}/lines[/{n}] | Add, autosave, remove a line not yet accepted |
| GET /api/claims/{id}/lines/{n}/serial?value= | The serial lookup of C9 |
| POST /api/claims/{id}/lines/{n}/overrides | TSA override with notes and files |
| POST /api/claims/{id}/submit | Section 5 |
| GET /api/customers?q= | Employee customer search (§7.2.3.1) |
| GET /api/ref/product-lines · models · parts · reason-codes · claim-causes | Lists filtered by brand, product line, model |
| POST /api/addresses/validate | Address check with a suggestion (§7.2.4.2.1) |

8 · Claim number

## A sequence, not a counter in a row

WW 1.0 reads a counter, adds 1 and writes it back with no lock, and falls back to a random number on any error. The 2016–2017 export has 20 duplicate numbers in 8,093 claims. WW 2.0 uses a database sequence: `nextval` never hands the same value twice, even under load.

```
CREATE SEQUENCE claim_number_seq START WITH <highest WW 1.0 number + 1>;
claim_number = 'C' || lpad(nextval('claim_number_seq')::text, 9, '0')
-- WW 1.0 numbers keep their 9 digits, stored as "C" + number, so lookups by the old number still work
```

WW 1.0 numbers start at 900000001, so 9 digits leave room for about 99 million more claims. Whether old numbers get the "C" prefix: [Q-20](open-questions.md#Q-20).

9 · Security

## What the API enforces

| Risk | Control |
| --- | --- |
| Reading or changing another customer's claim | Every claim call checks the customer number against the user's own numbers; employees by access group |
| Changing claim type, return or authorization from the browser; a forged brand | Claim type, return and authorization are computed by the API (C6, C11, C12); posted values ignored. The brand is accepted only if it is in the Brand Table and matches the product line (C7) |
| Claiming a whole unit as a plain part to skip authorization (a WW 1.0 hole) | Authorization need comes from the Parts Authorized row of model + part, never from a category |
| Serial lookup leaking data | The lookup returns only what the line shows: model, build date, found or not. Never the authorization's customer e-mail or address. Rate-limited per user. |
| Files | Type checked from content, size limit, private storage, served through the API |
| Text injection | Parameterised queries; all text encoded in pages and e-mails |
| Double submit | Row version plus the submit transaction |

10 · WW 1.0 code

## What the current claim page does

Live page `Customer/Claim.aspx` with `Warranty/Scripts/warranty-2023.js`; `Claim2022.aspx` and the root `Claim.aspx.cs` are older copies, not compiled. Figures from the 2016–2017 export in the repository.

| Area | WW 1.0 | Where |
| --- | --- | --- |
| Who | Role "Warranty - Customer" only | Customer/Claim.aspx.cs:105 |
| Customer | "Branch location" = WarrantyProfile (customer number + ship-to); linked by customer number + ZIP with no approval | Claim.aspx.cs:1265–1353, 1561–1650 |
| Lines | Kept in the session until Submit; part lines without serial; quantity 1–99 in the browser only | Claim.aspx.cs:236–369, 495–514 |
| Dehumidifier | Known by product category; authorization number + serial typed, Lookup; replacement serial required unless "not replaced" | Claim.aspx.cs:878–940, 264–321 |
| Install date | Not in the future and at most 66 months back, browser only | Claim.aspx.cs:124; warranty-2023.js:754–844 |
| Return | Part setting Yes / No / BasedOnDate / BasedOnAuthorization; never in Canada | Claim.aspx.cs:1092–1257 |
| Submit | One claim for parts, one per dehumidifier; statuses AUTHORIZED, ProductReturnExpected, NOCREDIT | Claim.aspx.cs:442–701 |
| ERP | AUTHORIZED claims written to SQL tables `Warranty_Order_Header` / `_Line`, copied to AS400 tables by a separate page; status APPROVED / DECLINED read back | API/Helpers/AS400Helper.cs:16–119 |
| E-mail | Confirmation to the typed contact e-mail; Logistics notice for dehumidifiers that come back | Claim.aspx.cs:586–649, 955–1090 |

### Faults found

| # | Fault | Severity | Where |
| --- | --- | --- | --- |
| F1 | The page methods (parts, reasons, pickup address, authorization details) need no sign-in; the authorization lookup reveals model, install date and dealer | High | Claim.aspx.cs:728–940 |
| F2 | Dehumidifier is decided by the posted category: a whole unit posted under another category becomes a part line with no authorization and any quantity | High | Claim.aspx.cs:249, 1490–1499 |
| F3 | Model, date and reason of an authorized unit come from hidden fields, not from the authorization | High | Claim.aspx.cs:325–342 |
| F4 | Quantity and install date checked only in the browser | Medium | warranty-2023.js:499–508, 754–844 |
| F5 | Debit memo put straight into a query filter; errors shown with stack trace | High | Claim.aspx.cs:707; web.config:154 |
| F6 | Unencoded text in the grid and in e-mails | Medium | Claim.aspx:711–763; Claim.aspx.cs:1086 |
| F7 | Claim number read, +1, write with no lock; random fallback; 20 duplicates in the export | High | API/Data/WarrantyClaimIdentityModuleApi.cs:40–59 |
| F8 | No transaction: lines created and authorization marked Used before the claim exists; an error mid-way leaves orphans and a used authorization | High | Claim.aspx.cs:472–495, 691–695 |
| F9 | Editing a dehumidifier line drops its authorization: return becomes No and the unit gets a credit | High | Claim.aspx.cs:403–421 |
| F10 | The Logistics e-mail uses the last serial typed for every unit in the submit; one pickup address per session for all units | Medium | Claim.aspx.cs:574 |
| F11 | Return status recomputed from today's part settings on the confirmation and e-mail, not stored | Medium | ClaimConfirmation.aspx.cs:117, 180–244 |
| F12 | Header insert to the ERP tables fails silently on a long memo or e-mail; the claim never reaches AS400 | Medium | API/Helpers/AS400Helper.cs:73–78 |

11 · Migration

## How WW 1.0 claims move over

Every WW 1.0 claim and line is imported. WW 1.0's split claims stay separate claims, each with its own number.

| WW 1.0 | WW 2.0 |
| --- | --- |
| Claim.IdentificationNumber | `claim_number` with "C" prefix ([Q-20](open-questions.md#Q-20)); the 20 duplicate numbers get a suffix and a flag |
| Customer · SHADDR | `customer_number` · `ship_to`; 157 claims without ship-to flagged |
| ContactName · Phone · Email | Kept on the claim ([Q-88](open-questions.md#Q-88)) |
| DistribuitorDebitMemo | `debit_memo` |
| ClaimStatus | Line statuses: mapping [Q-50](open-questions.md#Q-50) |
| Pickup* | `alternate_address_*` on the unit line |
| WarrantyProduct | `claim_line`, numbered 000, 001… in their order |
| Part · Category | `part_number` from AS400PartNumber, `model_number` for units, product line from the category |
| AuthorizationNumber · AuthorizationSerialNumber | `authorization_id` (matched by number + serial) · `serial_number` |
| ReplacementSerialNumber · OriginalUnitSerialNumber | Kept as is ([Q-90](open-questions.md#Q-90)) |
| QuantityExpected · QuantityReceived | `quantity`; received amount goes to receiving (module 8) |
| OriginalInstallDate · ReasonCode · DealerName · DealerZip | `install_date` · `reason_code_id` · dealer fields ([Q-88](open-questions.md#Q-88)) |
| TestingResult · Notes · DateReceived | Modules 7 and 8 |

12 · Spec mapping

## Where each part of §7 lands

| § | Page | Built as |
| --- | --- | --- |
| 7.1 | p.65 | Draft state, autosave, Saved Claims (C2, C4) |
| 7.2.1, 7.2.6–7 | p.66–67 | Sequence, claim_date, modified_at (C3) |
| 7.2.2–7.2.5 | p.66–67 | Header customer, address, registration data (C5) |
| 7.2.8 | p.67–71 | claim_type computed (C6) |
| 7.2.9.1–7.2.9.7 | p.71–72 | Line fields, serial lookup (C8–C10) |
| 7.2.9.8 | p.72 | Authorization link (C11), flows S4–S5 |
| 7.2.9.9 | p.72–73 | Already-replaced check, override (C14), flow S6 |
| 7.2.9.10–7.2.9.14 | p.73 | Return (C12), alternate address, reason, install date, debit memo |
| 7.2.9.15–7.2.9.16 | p.73–74 | Add line, submit transaction (section 5) |
| 7.2.9.17 | p.74–75 | Line brand (C7) |

13 · Readings

## How we read the editing errors

| # | Spec says | Our reading |
| --- | --- | --- |
| R1 | Fig. 15 cites "7.2.10.1" and "7.2.10.9" p.65 | 7.2.9.1 Line number and 7.2.9.9 Already replaced; there is no 7.2.10 |
| R2 | "10 digits long" and "C#########" (§7.2.1.1, §7.2.1.4) p.66 | 10 characters: "C" + 9 digits |
| R3 | "…not on the 0" / "Business Customers Send Parts Table" as two items (§7.2.8.4–5) p.67–71 | One sentence each, a broken cross-reference to §13.8 |
| R4 | "Section 0" / "Brand Table…" (§7.2.9.17.3–4) p.74–75 | One rule for everyone: a dropdown from the §13.3 Brand Table. The per-group rules (TS/TSA/BSM/BSMA always AprilAire, AprilAire on the AprilAire portal) no longer apply: one site, no brand portal (AprilAire, 2026-12-10) |
| R5 | "8.1 Accepted" followed by a Word error text (§7.2.9.16.3) p.74 | Reference to §8.1 |
| R6 | "…and not add additional line" under Submit (§7.2.9.16.1) p.74 | "…and not submit the claim" |
| R7 | "4.2.2" and "AprilAire Tech Support Administrator" as two items (§7.2.9.5.4) p.72 | One group: TSA |
| R8 | "claim that is approved" (§8.1.4), "changed to Approved" (§13.9.2.2.3) p.76 p.98 | Accepted |
| R9 | "Prod Pick Up Address" in Fig. 16, "Alternate Address for full unit replacement" in §7.2.9.11 p.66 p.73 | The same field: where the unit is picked up for return |
| R10 | Brand numbered last (§7.2.9.17) but first in Fig. 15–16 | Brand is the first field of a line |
| R11 | "Required … when provided" vs "when there is an override" (§7.2.9.5.5.1.1, §7.2.9.9.4.1.1) p.72–73 | Notes required for every override |
| R12 | RP Admin missing from §7.2.3.2 and §7.2.8.3 | RP Admin has full access (§4.2.11.1) p.51, so it submits like tech support |

14 · Open points

## Questions already asked, and new ones proposed

### Already in Open Questions

[Q-20](open-questions.md#Q-20) number format · [Q-21](open-questions.md#Q-21) FSS claim type · [Q-22](open-questions.md#Q-22) whole unit as a part · [Q-23](open-questions.md#Q-23) brand for unlisted users (settled: one dropdown for everyone, AprilAire, 2026-12-10) · [Q-24](open-questions.md#Q-24) Birth Certificate · [Q-25](open-questions.md#Q-25) serial-required date · [Q-26](open-questions.md#Q-26) who overrides · [Q-27](open-questions.md#Q-27) BSM to the authorization form · [Q-28](open-questions.md#Q-28) debit memo rule · [Q-29](open-questions.md#Q-29) reason codes · [Q-30](open-questions.md#Q-30) registration table · [Q-41](open-questions.md#Q-41) claim status from lines · [Q-50](open-questions.md#Q-50) WW 1.0 statuses · [Q-57](open-questions.md#Q-57) debit memo level · [Q-58](open-questions.md#Q-58) who finishes a waiting claim · [Q-59](open-questions.md#Q-59) invalid or not-eligible serial · [Q-79](open-questions.md#Q-79) whether the line Brand dropdown is shown · [Q-85](open-questions.md#Q-85) back to a saved claim

### Proposed on this page, now in Open Questions

| # | Question | Severity | Our proposal |
| --- | --- | --- | --- |
| [Q-86](open-questions.md#Q-86) | How long is the warranty for each product, counted from which date, and is it checked when the claim is filed? The spec has no warranty period (§3 item 7 mentions extended warranty only) p.6; WW 1.0 allows 66 months for everything. | High | A term in months per product line or model in reference data, counted from install date to submit date; a line past it is rejected with the reason, TSA can override. 66 months for all until AprilAire gives the terms. |
| [Q-87](open-questions.md#Q-87) | Should a part line have a quantity? The spec has one item per line; WW 1.0 allows 1–99. | High | Quantity 1–99 on part lines without serial; 1 for lines with a serial and for whole units |
| [Q-88](open-questions.md#Q-88) | Which contact and dealer details does a claim keep? WW 1.0 has contact name, phone and e-mail per claim and dealer name and ZIP per line; §7 has none. | High | Contact name, phone and e-mail on the claim, filled from the user's profile and editable; dealer or installer name and ZIP per line, optional |
| [Q-89](open-questions.md#Q-89) | When a claim with a rejected line is submitted again, are the accepted lines left alone? §7.2.9.16.4.4 and Fig. 17 send "the claim" back p.74 p.76. | High | Only rejected and new lines are checked again; accepted lines are locked and change only through the claim edit of §9.6 |
| [Q-90](open-questions.md#Q-90) | When a whole unit is replaced, is the new unit's serial recorded, and does its warranty count from the first unit's install date? Fig. 16 shows "Replacement Serial #" with no rules p.66. | Medium | Replacement serial on whole-unit lines, required when a unit was replaced; the new serial is linked to the first unit, inherits its install date, and its history shows the whole chain, as WW 1.0 does |
| [Q-91](open-questions.md#Q-91) | When one line waits for an authorization, must the other lines wait too? §7.2.9.8.5.1 saves the whole claim p.72. | Medium | The claim is saved with all lines; the user may remove the waiting line and submit the rest, or wait |
| [Q-92](open-questions.md#Q-92) | Who sees a saved claim, can it be deleted, and how long is it kept? | Low | Seen by its creator, the customer's administrator and internal users; a customer does not see an employee's unfinished claim; the creator can delete it; untouched for 90 days, it is deleted after an e-mail warning |
| [Q-93](open-questions.md#Q-93) | May a customer attach photos or documents to a claim line? The spec allows files only for overrides. | Low | Optional files on any line, pdf/jpg/png, up to 10 MB each, 5 per line |
| [Q-94](open-questions.md#Q-94) | Which e-mail does the customer get after Submit? §7 sends none; WW 1.0 sends what to return and what not to, and a notice to Logistics. | Medium | One e-mail per submit with each line's result, return instructions and label link; the Logistics notice comes from returns (§10) |

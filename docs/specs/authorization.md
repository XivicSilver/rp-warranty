<!-- Generated on 2026-12-10 from artifacts/ww2-authorization-tech.html (published page: https://claude.ai/artifact/3eowuSJNgh3VdkbVHJ9jud). -->

Web Warranty 2.0 · module 5 · spec §6 · technical

# Whole-unit authorization: how it is built

The authorization is its own record in the Web Warranty database, served by the same REST API behind `/api` as the rest of the app, with React screens 5.1–5.9. This page holds the data model, the rules on submit with their locking, every flow with the calls it makes, the endpoints, the number generator, the expiry job, what the WW 1.0 code does today and how its data moves over. The plain-language version is [Warranty 2.0 Whole-unit Authorization](authorization-functional.md); session, cookies and general API security are in [Warranty 2.0 Sign-in Tech Spec](sign-in.md#api-security).

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code: aprilaire-warranty-old/Website, paths below are relative to it · Prepared 2026-11-25, updated 2026-12-10 (one site at warranty.researchproducts.com, no brand on the site) · Draft, local

1 · Decisions

## What the spec fixes and what we propose

| # | Decision | Status |
| --- | --- | --- |
| A1 | One `authorization` table holds every request, approved or rejected (§6.6) p.62–63. A claim line points to it by ID; the link is found by serial number, never typed (§7.2.9.8.3) p.72. | Spec ID link: Proposed |
| A2 | Status is Approved, Rejected or Void. "Used on a claim" is a separate link to the claim line, set when that claim is submitted, not when it is saved (§6.7.2.4–5) p.63. | Spec Our reading R5 |
| A3 | At most one Approved, unused authorization per serial, enforced by a unique index in the database. Two people submitting the same serial at once cannot both get a number. | Proposed |
| A4 | The submit check, "void the previous" and the new approval run in one database transaction that locks the serial. | Proposed |
| A5 | The "void the previous?" question is answered before the save: the form asks when the serial is entered, and the API refuses a submit that needs the answer but lacks it (`409`), so nothing half-done is stored. | Proposed |
| A6 | Numbers come from a cryptographic random source, "A" + 6 digits, checked by a unique index; 7 digits once 6-digit values run short (§6.5) p.62. | Spec method: Proposed |
| A7 | Override works on the rejected row itself: it becomes Approved and gets a number, with reason, pictures, who and when (§6.3.1.5–6, §6.4) p.60–62. | Our reading R9 |
| A8 | An `expires_at` column, set at approval to approval + 6 months, drives a nightly expiry job (§6.8.1) p.64. Bringing one back sets a new `expires_at` ([Q-63](open-questions.md#Q-63)). | Spec column: Proposed |
| A9 | One event row per status change (§15.3) p.101, plus events for edits, e-mails, use on a claim and comments, all on the authorization timeline. | Spec extra events: Proposed |
| A10 | Model and build date come from the Serial Number Birth Certificate table, disposition from AS400 `RPCLIB/SERNUMDSP`. Both are looked up when the serial is entered and stored on the row as they were at that moment (§6.2.2, §6.2.7–8) p.59. | Spec stored copy: Proposed |
| A11 | Each authorization stores the Brand of its model in the Parts Authorized for Warranty table (§13.5.1.1) p.94, as data shown in the lookup. There is one site at warranty.researchproducts.com with one look and one e-mail sender, so the brand picks no template or sender, and it never limits who sees the row ([Q-74](open-questions.md#Q-74); AprilAire, 2026-12-10). | Proposed |
| A12 | Only TS, TSA, BSM, BSMA and RP Admin may call `/api/authorizations/*`. The claim API tells everyone else only whether a number was found and what it is, never the customer e-mail or address. | Spec claim side: Proposed |
| A13 | Every WW 1.0 pre-authorization is imported with its number unchanged (§6.5.4) p.62; section 11. | Spec |

2 · Components

## What the module talks to

Everything goes through the one API. The ERP adapter, the e-mail service and file storage are shared with the rest of Web Warranty.

![Diagram](authorization-diagram-1.png)

3 · Data

## Four tables and two columns on the claim line

Types are generic SQL; the database engine is not chosen yet. Every table also has `created_at` and `updated_at`.

| Column | Type | Rule | Source |
| --- | --- | --- | --- |
| authorization |   |   |   |
| id | bigint PK |   |   |
| number | varchar(8) null | "A" + 6 or 7 digits; unique (see section 7 for WW 1.0 duplicates); null on a Rejected row | §6.5 p.62 |
| serial_number | varchar(30) | Required, trimmed, upper case, index | §6.2.1 |
| model_number, build_date | varchar(30), date | Copied from the Birth Certificate lookup | §6.2.7–8 |
| disposition, disposition_state | varchar(40), enum | Value from SERNUMDSP; state found / not_found / unavailable ([Q-64](open-questions.md#Q-64)) | §6.2.2 |
| customer_email | varchar(254) | Required, e-mail format | §6.2.3 |
| pickup_line1, _line2, _city, _state, _postal, _country | varchar | Optional; kept in parts because it becomes the return label address | §6.2.4, §10.1.4.1 |
| expected_return_date | date null | Optional; not in the past | §6.2.5 |
| call_id | varchar(40) null | Required when the submitter is TS or TSA | §6.2.10 |
| reason | text | Required (list or text: [Q-34](open-questions.md#Q-34)) | §6.2.11 |
| install_date | date null | Optional; prefilled from the latest earlier claim of the serial; not in the future | AprilAire, [Q-82](open-questions.md#Q-82) |
| submitted_by, submitted_at | FK user, timestamp | From the session | §6.2.9 |
| brand_id | FK brand | A11 | Proposed |
| status | enum | Approved, Rejected, Void | §6.3 |
| rejection_text | varchar(200) null | The Rejection field: the fixed texts of §6.3 and §6.8, or the reason a request was refused; shown to the user on every rejection | §6.3.1.2.2, §6.3.1.3 (added by AprilAire, [Q-80](open-questions.md#Q-80)) |
| void_cause | enum null | replaced / expired; only "expired" may be brought back (R6) | Proposed |
| approved_at, expires_at | timestamp null | expires_at = approved_at + 6 months | §6.8.1 |
| previous_id | FK self null | The authorization this one voided, or the one returned on a "no" | §6.3.1.3 |
| override_reason, override_by, override_at | text, FK user, timestamp | Reason required on override; "Override field" = override_at is set (R8) | §6.4.3–4 |
| used_claim_line_id, used_at | FK claim_line null | Set when that claim is submitted; shown as "used on a claim" + claim number | §6.7.2.4–5 |
| row_version | int | Optimistic locking for edits from Lookup | Proposed |
| legacy_* | various null | WW 1.0 fields kept read-only (section 11) | §6.5.4 |
| authorization_event |   |   |   |
| authorization_id, at, actor_id | FK, timestamp, FK user null | actor null = the system (expiry job) | §15.1.3 |
| type, from_status, to_status, text | enum, enum, enum, text | created, approved, rejected, voided, restored, overridden, edited (with old and new values), emailed, used, released, comment | §15.3, §15.1.4 |
| authorization_attachment |   |   |   |
| authorization_id, serial_number | FK, varchar | Stored against serial and number, as §6.4.2 asks | §6.4.2 p.62 |
| file_name, content_type, size, sha256, storage_key, scan_state, uploaded_by | various | jpg, png, heic, pdf; 10 MB each, 10 per authorization; virus scan before it can be opened | Proposed |
| authorization_email |   |   |   |
| authorization_id, to_address, copy_to, sent_by, sent_at, provider_id, state | various | One row per send, from Submit or from Lookup; failures are shown to the user, not swallowed | §6.3.2, §6.7.2.6 |
| claim_line (columns added for this module) |   |   |   |
| authorization_required | bool | From Parts Authorized for Warranty for model + part | §7.2.9.8.1 |
| authorization_id | FK null | Filled by the serial lookup; unique among submitted lines | §7.2.9.8.3 |

```
-- one approved, unused authorization per serial (A3); PostgreSQL syntax,
-- a filtered index in SQL Server, a generated column + unique index in MySQL
CREATE UNIQUE INDEX ux_auth_one_open_per_serial
  ON authorization (serial_number)
  WHERE status = 'Approved' AND used_claim_line_id IS NULL;

CREATE UNIQUE INDEX ux_auth_number ON authorization (number)
  WHERE number IS NOT NULL AND legacy_duplicate = false;
```

<a id="rules"></a>
4 · The rules on submit

## One transaction, the serial locked, six outcomes

The same code path serves the New tab, the claim shortcut (§7.2.9.8.4) and override at submit time. Inputs are checked before the transaction starts: required fields, formats, Call ID for TS and TSA, the serial found in the Birth Certificate table.

```
BEGIN
  lock every authorization row of this serial          -- SELECT … FOR UPDATE
  open := the Approved row with no used_claim_line_id   -- at most one (A3)
  used := the latest Approved row with used_claim_line_id
  new  := insert request row (status pending in memory only)

  if serial in not_eligible and no override requested:     §6.3.1.2, §13.9 (AprilAire, Q-82)
      new.status := Rejected
      new.rejection_text := "Serial number is not eligible for warranty"
  elif override requested and caller in {TSA, BSMA, ADM}:    §6.3.1.5–6
      if open exists: refuse 409 "void the open one first"   (R12)
      approve(new); new.override_* := …
  elif open exists:                                         §6.3.1.3
      if voidPrevious is missing: ROLLBACK, 409 {open.number, open.approved_at}
      if voidPrevious = yes:
          open.status := Void; open.void_cause := replaced
          open.rejection_text := "Void, newer authorization submitted"
          approve(new); new.previous_id := open.id
      else:
          new.status := Rejected
          new.rejection_text := "Already Previously Authorized"
          new.previous_id := open.id                -- user is shown open.number
  elif used exists:                                         §6.3.1.2
      new.status := Rejected
      new.rejection_text := "Already used on whole-unit claim " + claim number
  else:                                                     §6.3.1.4
      approve(new)
  write one event per status change                         §15.3
COMMIT
-- every Rejected outcome returns rejection_text, and the form shows it (§6.3.1.3)

approve(a): a.status := Approved; a.number := next_number(); a.approved_at := now;
            a.expires_at := now + 6 months
```

The 409 answer carries the open authorization so React shows screen 5.3 and sends the same request again with `voidPrevious`. If someone else changed the serial in between, the second call sees a different state and returns the right answer for that state. The rejection texts for an already-used serial and a not-eligible serial are not fixed by the spec; the ones above are our proposal. A serial missing from the Birth Certificate table is refused before the transaction and can be overridden ([Q-84](open-questions.md#Q-84)). Who may override: TSA, BSMA and RP Admin per §6.4.1; AprilAire wrote "Tech can override", asked in [Q-83](open-questions.md#Q-83).

5 · Flows

## Every flow, with the calls it makes

USER tech support or RP Admin, CLAIM any claim user, WW the API, ERP AS400, MAIL the e-mail service, JOB the nightly job.

<a id="flows"></a>
<a id="W1"></a>
W1

### New authorization, serial never authorized

Tech support on the phone with a customer; New tab (screens 5.2, 5.4).

1. USER

   Types the serial. React calls `GET /api/authorizations/serial/{serial}` after a short pause.
2. WW

   Birth Certificate lookup (model, build date); Parts Authorized check that the model needs an authorization ([Q-65](open-questions.md#Q-65)); the serial's state, the Not Eligible list, and its earlier authorizations and claims, listed read-only; the latest install date prefills the form ([Q-82](open-questions.md#Q-82)).
3. ERP

   Disposition from `RPCLIB/SERNUMDSP` by serial, 3-second timeout.
4. USER

   Sees model, build date and disposition filled in; types e-mail, Call ID, reason and the optional fields (install date, pickup address, return date); Submit.
5. WW

   `POST /api/authorizations`: validation, then the transaction of section 4; Approved, new number, event "approved".
6. USER

   Screen 5.4 shows the number; screen 5.5 offers the e-mail (W6).

**One row, one event.** The disposition is stored as it was at that moment.

<a id="W2"></a>
W2

### Serial has an unused authorization

The customer called before and the first number was never used.

1. WW

   The serial lookup already returns "open: A482913, approved 2026-09-02", so React can warn before Submit.
2. USER

   Submit; screen 5.3 asks "Do you want to void the previous authorization?" with the old number and date.
3. WW

   Yes: the old row becomes Void ("Void, newer authorization submitted"), the new one Approved with a new number, both in one transaction, two events.
4. WW

   No: the new row is saved Rejected ("Already Previously Authorized") and the answer carries the old number to show.

**Submit without the answer** returns 409; React shows 5.3 and sends the same request again with `voidPrevious`.

<a id="W3"></a>
W3

### Serial already used on a whole-unit claim

A second whole-unit request for a serial that was claimed.

1. USER

   Submit.
2. WW

   Rejected, with the claim number in the rejection text; event "rejected".
3. USER

   TS or BSM sees the reason (§6.3.1.3). TSA or BSMA sees an Override button right away (W4).

**The rejected row stays** in Lookup and the Override tab. A serial on the Not Eligible list ends the same way, with its own text ([Q-82](open-questions.md#Q-82)).

<a id="W3b"></a>
W3b

### Serial on the Not Eligible list

The serial was claimed before, or AprilAire listed it (§13.9).

1. WW

   The serial lookup already says "on the Not Eligible list", so the form warns before Submit.
2. USER

   Submit.
3. WW

   Rejected, "Serial number is not eligible for warranty"; event "rejected".
4. USER

   The reason is shown. TSA or BSMA may override (W4).

**Override** clears the way for the claim too ([Q-83](open-questions.md#Q-83)).

<a id="W4"></a>
W4

### Override a rejected authorization

TSA, BSMA or RP Admin, from the result, the Override tab or Lookup (screen 5.8).

1. USER

   Ticks "This is an override", types the reason, adds pictures; each picture goes first to `POST /api/authorizations/attachments`.
2. WW

   `POST /api/authorizations/{id}/override`: group check; the row must be Rejected; the serial must have no open authorization (R12).
3. WW

   Row becomes Approved with a new number, override reason, who and when; pictures linked; event "overridden".
4. USER

   Number shown; e-mail offered (W6).

**Pictures** are stored against serial and number and opened only through the API (§6.4.2).

<a id="W5"></a>
W5

### Bring back an expired authorization

TS, TSA or RP Admin, from Lookup (screen 5.9).

1. USER

   Picks a row voided by expiry; confirms.
2. WW

   `POST /api/authorizations/{id}/restore`: void_cause must be expired, the serial must have no other open authorization.
3. WW

   Approved again, rejection text cleared, new expires_at ([Q-63](open-questions.md#Q-63)); event "restored".

**Rows voided by a newer authorization** cannot be brought back (R6).

<a id="W6"></a>
W6

### E-mail the authorization

After approval (5.5) or from Lookup.

1. USER

   Chooses the customer e-mail or types another address; optional copy to self or another address; or "Don't send".
2. WW

   `POST /api/authorizations/{id}/emails`; only Approved rows can be sent.
3. MAIL

   The authorization template: number, serial, model, valid until, what to do next; the site's one sender.
4. WW

   One `authorization_email` row and an "emailed" event; a failure is shown to the user.

**Wording** : [Q-67](open-questions.md#Q-67).

<a id="W7"></a>
W7

### Look up and edit

Lookup tab (screens 5.6, 5.7).

1. USER

   Types in the search box or a column filter; "Attachment" filter yes or no.
2. WW

   `GET /api/authorizations?q=…`: contains-search over number, serial, model, e-mail, address, Call ID, reason, submitter, status, rejection text and claim number; paged.
3. USER

   Edits a cell or opens the row form; saves.
4. WW

   `PATCH` with `If-Match`; only allowed fields; a stale version returns 412 and React reloads the row; event "edited" with old and new values.

**Status never changes by edit** , only through void, override and restore.

<a id="W8"></a>
W8

### Claim line for a whole dehumidifier

Anyone filling in a claim line (§7.2.9.8).

1. CLAIM

   Picks model and part; the part is the model and Parts Authorized says Authorization Required = Yes.
2. WW

   The line is marked authorization_required; the authorization field appears.
3. CLAIM

   Types the serial; React calls `GET /api/claims/{id}/lines/{n}/authorization` on its own when the field loses focus or 400 ms after the last keystroke. There is no Lookup button: this replaces WW 1.0's Lookup, where the customer typed number and serial and the pair had to match.
4. WW

   Finds the open authorization of that serial, not expired; links it to the line and returns the number only.
5. WW

   None found, user TS or TSA: React opens the New form with serial and claim e-mail filled in and a return address to the line; after approval the line is linked.
6. WW

   None found, anyone else: the claim is saved, the message says an authorization is needed, with the call center number (§7.2.9.8.5).
7. CLAIM

   After the call: reopens the claim from Saved Incomplete Claims (§7.1); the lookup by serial runs again and links the new authorization (§7.2.9.8.3, AprilAire, [Q-85](open-questions.md#Q-85)). Tech support may have e-mailed the number (§6.3.2.1). A serial typed differently finds nothing until the customer corrects it.

**Return required** on that line comes from the disposition (§7.2.9.10.4); the alternate address starts from the pickup address.

<a id="W9"></a>
W9

### Claim submitted, then accepted

The claim with that line is submitted.

1. WW

   In the claim submit transaction: lock the linked authorization; it must still be Approved, unused, not expired, same serial.
2. WW

   Set used_claim_line_id and used_at; event "used on claim … line …".
3. WW

   Another claim already used it: that line fails with "authorization already used on claim …"; the claim stays saved.
4. WW

   On acceptance (§8.1): the line is accepted only with the link (§8.1.3); the serial goes on the not-eligible list (§13.9.2.1.1); the RMA label uses the pickup address (§10.1.4.1).

**Deleted or rejected claim** : release or keep, per [Q-62](open-questions.md#Q-62); a release writes a "released" event.

<a id="W10"></a>
W10

### Nightly expiry

01:00 America/Chicago.

1. JOB

   Selects Approved, unused rows with expires_at in the past, 500 at a time.
2. WW

   Void, void_cause expired, "Void, Authorization not Submitted within 6 months"; one event each, actor system.
3. JOB

   Writes a run summary to the log; an alert if the run fails.

**Safe to run twice.** The claim service checks expires_at too (section 8).

6 · API

## Endpoints

JSON over the session cookie, CSRF header on every change, as in the Sign-in Tech Spec. "Groups" is checked in the API on every call.

| Call | Groups | What it does | Spec |
| --- | --- | --- | --- |
| GET /api/authorizations/serial/{serial} | TS TSA BSM BSMA ADM | Birth Certificate check, model, build date, disposition, Authorization Required for that model, and the serial's state: none, open (number, date) or used (claim); whether it is on the Not Eligible list; plus its earlier authorizations and claims, the latest install date among them prefilling the form ([Q-82](open-questions.md#Q-82)) | §6.2.2, §6.2.6–8, §6.3.1 |
| POST /api/authorizations | TS TSA BSM BSMA ADM | Submit. Body: form fields, `voidPrevious`, optional `override` {reason, attachmentIds} for TSA, BSMA, ADM. Returns 201 with status, number, rejection text, previous number; 409 when the void question must be answered | §6.2.12, §6.3 |
| GET /api/authorizations | TS TSA BSM BSMA ADM | Lookup: `q` contains-search on every field or `field=…&value=…`, `attachment=yes\|no`, status, used, paging, sorting | §6.7.1–6.7.2.5 |
| GET /api/authorizations/{id} | TS TSA BSM BSMA ADM | One authorization with its claim number and attachments list | §6.7.1 |
| PATCH /api/authorizations/{id} | TS TSA BSM BSMA ADM | Edit allowed fields with `If-Match: row_version`; one "edited" event with old and new values | §6.7.2.10, [Q-66](open-questions.md#Q-66) |
| POST /api/authorizations/{id}/override | TSA BSMA ADM | Rejected → Approved with a new number; reason required | §6.4, §6.7.2.7 |
| POST /api/authorizations/{id}/restore | TS TSA ADM (BSMA: [Q-35](open-questions.md#Q-35)) | Void (expired) → Approved, rejection text cleared, new expires_at | §6.8.2, §6.7.2.9 |
| POST /api/authorizations/{id}/emails | TS TSA BSM BSMA ADM | Send: `to` = customer or an address, `copyToSelf` or a copy address | §6.3.2, §6.7.2.6 |
| POST /api/authorizations/attachments | TSA BSMA ADM | Upload one picture (multipart) before the override; returns an ID | §6.4.2 |
| GET /api/authorizations/{id}/attachments/{aid} | TS TSA BSM BSMA ADM | Streams the file after the permission check; never a public link | §6.4.2 |
| GET /api/authorizations/{id}/timeline · POST …/comments | Internal groups | Events and comments, newest first | §15.1, §15.3 |
| GET /api/claims/{id}/lines/{n}/authorization | Anyone who may edit that claim | Required or not, and the number found by serial (AprilAire, [Q-85](open-questions.md#Q-85)). No e-mail, address or history. | §7.2.9.8.1–3 |

7 · The number

## Random, unique, and room for WW 1.0's duplicates

| Point | How | Status |
| --- | --- | --- |
| Source | The language's cryptographic generator (`secrets.randbelow` in Python, `random_int` in PHP), a value from 000000 to 999999, written as "A" + 6 digits. | Proposed |
| Uniqueness | The insert relies on the unique index; on a clash the transaction retries with a new value, up to 20 times. No "check first, then insert". | Proposed |
| Seventh digit | Switch to "A" + 7 digits when more than 90% of the 6-digit values are taken, or 20 tries in a row clash. At WW 1.0's pace, about 1,600 a year in the export, that is centuries away. | Our reading of §6.5.1.1 |
| Imported numbers | Imported into the same table before go-live, so new numbers never repeat them (§6.5.3–4). | Spec |
| WW 1.0 duplicates | WW 1.0 checks only published records and has no lock, so the same number was issued twice. The 2016–2017 export in the repository has 9 numbers on two serials each. Both rows are imported unchanged (claims refer to them), flagged `legacy_duplicate`, and left out of the unique index; a search by number shows both with their serials. The count on the live data is part of the migration dry run. | Proposed |

8 · Expiry

## The nightly job and the check at claim time

```
every night 01:00 America/Chicago, in batches of 500:
  UPDATE authorization
     SET status = 'Void', void_cause = 'expired',
         rejection_text = 'Void, Authorization not Submitted within 6 months'
   WHERE status = 'Approved' AND used_claim_line_id IS NULL AND expires_at <= now()
  + one "voided" event per row, actor = system
```

The job can run twice without harm. The claim service also treats an Approved row whose `expires_at` has passed as expired, so a claim submitted at 00:30 cannot use an authorization the job has not reached yet. A saved, unsubmitted claim does not stop expiry (R5); the risk for customers waiting on tech support is part of [Q-58](open-questions.md#Q-58).

9 · Security

## What this module adds to the general API rules

| Control | What exactly | Status |
| --- | --- | --- |
| Who | The group list per endpoint in section 6, checked in the API. React hides buttons too, but that is never the check. WW 1.0 only hid buttons and left page methods open (section 10). | Spec enforcement: Proposed |
| Personal data | Customer e-mail and pickup address are visible only to the five groups. The claim side gets the number and nothing else. Exports and logs never carry them. | Proposed |
| Serial probing | The serial endpoint is internal only and rate-limited per user, so it cannot be used to list which serials have authorizations. | Proposed |
| Server-side truth | The API reads model, build date, disposition and status itself; values posted by the browser for these fields are ignored. WW 1.0 trusted hidden form fields. | Proposed |
| Pictures | Type checked by content, size limit, virus scan, private storage, streamed only through the permission check. | Proposed |
| E-mail | Every value HTML-encoded in the template; one sender for the whole site; a failed send is shown and logged. WW 1.0 inserted raw values and hid failures. | Proposed |
| Audit | Every change is an event with who and when; nothing is deleted. Edits keep old and new values. | Spec edits: Proposed |

<a id="ww1"></a>
10 · WW 1.0 today

## What the current code does

Read from the code, not from the generated documents in `docs/`, which describe several things the code does not do (an "AUTH-XXXXXX" number, 90-day expiry, a 10-column lookup with export).

| Area | What the code does | Where |
| --- | --- | --- |
| Storage | A Sitefinity dynamic module "Preauthorization", not an SQL table. No database constraints. The claim line copies the number and serial; the pre-authorization has no link back to the claim. | Warranty/API/Data/PreAuthorizationModuleApi.cs, ModuleTypes.cs |
| Fields | AuthorizationNumber, AuthorizationSerialNumber, ContactName, ContactEmail, DealerName, DealerZip, IssueStatus (New, Used), ReturnRequired, NoCredit, NotReplaced (always true), InstallDate, Notes, OriginalUnitSerialNumber, Model and ReasonCode (links) | PreAuthorizationModuleApi.cs:52-110 |
| Who | The admin role only; pages check the role on load, but the page methods `GetAuthorizationDetails` and `GetReasonCodesByModel` have no check at all | Administrative/Selection.aspx.cs:12; Customer/Claim.aspx.cs:878 |
| Before the number | "Check Related Claims": serial on `sf-do-not-warrant.csv` (about 232,000 rows) blocks; any earlier pre-authorization blocks with "The serial number has already been used for an authorization!"; a replacement serial warns; install date over 5 years asks "Continue Anyway" | Administrative/Authorization.aspx.cs:277-356; warranty.js:601-689 |
| The number | `"A" + new Random().Next(1000000).ToString("D6")`, redrawn while it exists among published items; no lock | PreAuthorizationModuleApi.cs:41-59, 274-283 |
| E-mail | Always to the contact e-mail, from office@aprilaire.com, subject "AprilAire/Santa-Fe Warranty Claim Pre-Authorization", always the "ReplacementSN" template ("return the unit to your wholesaler", "provide the serial number for the replacement"), even for field scrap | Authorization.aspx.cs:219-243; App_Data/Templates/ |
| Lookup | Search by number or serial ("contains"), 3 columns, 10 per page. Details edit serial, model, reason, return required, install date and notes; not status or contact | Administrative/ViewPreauthorizations.aspx(.cs) |
| On the claim | A dehumidifier is known by its product category's IsDehumidifier flag. The customer types number and serial and presses Lookup; the pair must match and not be Used. Marked Used at submit, right after the claim line is written. One claim per dehumidifier. | Customer/Claim.aspx.cs:236-369, 442-701 |
| Return and credit | ReturnRequired from the pre-authorization, except Canada (never). Claim status: return → ProductReturnExpected; NoCredit → NOCREDIT; else AUTHORIZED, which alone goes to AS400 at submit. A "Dehumidifier Return Submitted" e-mail goes to the Logistics address. | Claim.aspx.cs:531-641, 1101-1257 |
| Receiving | Poynette check-in shows number and serial and sets NOCREDIT or AUTHORIZED from the pre-authorization; engineering searches by serial | Administrative/PoynetteCheckIn.aspx.cs, EngineerReview.aspx.cs |
| Expiry, void, override | None. New at create, Used at claim submit, nothing else. |   |

### Faults found, and how WW 2.0 avoids them

|   | Fault in WW 1.0 | In WW 2.0 |
| --- | --- | --- |
| High | The same number issued twice: uniqueness checked on published items only, no lock, no constraint. 9 cases in the 2016–2017 export. | Unique index, retry on clash (section 7) |
| High | Open page methods return dealer, ZIP, install date and model for any number + serial pair, and tell whether it was used | Every endpoint checks the group (section 9) |
| High | The data migration pages, including "delete all pre-authorizations", have no sign-in check; an export with customer names and e-mails sits in a web folder (`CSVs/`) | No such pages; migration runs offline |
| High | Editing a cart line drops the authorization: the pre-authorization is never marked Used, return and no-credit are lost, and the claim goes to AS400 as AUTHORIZED | The link lives on the claim line in the database, set and checked by the server |
| Medium | "Used" is checked when the line is added, not at submit, so two sessions can both submit the same authorization | Checked and set inside the submit transaction |
| Medium | The do-not-warrant check runs only on the "Check" button; "Generate" never repeats it, so another serial can be typed in between | All checks run on the server at submit |
| Medium | Model, reason, install date and dealer on the claim line come from hidden form fields, not from the pre-authorization; a posted category ID can skip the authorization check | The API reads them itself (section 9) |
| Medium | The serial-update widget builds its query by string concatenation and has no role check | Parameterised queries; edits only through PATCH with permissions |
| Medium | Editing a serial in Lookup breaks the number + serial join, so return and no-credit silently become false downstream | Serial not editable ([Q-66](open-questions.md#Q-66) proposal); claim links by ID |
| Low | E-mail failures are swallowed; values are inserted into the HTML unencoded; the template asks for a replacement serial nobody is asked to give | Section 9; templates in [Q-67](open-questions.md#Q-67) |
| Low | After a save the form clears both return choices, so the next one is saved as "no return" unless re-chosen; the model list ignores inactive models; the Canada test matches any country containing "can" | Return from the disposition; reference data with active flags; country codes |

<a id="migration"></a>
11 · Migration

## Moving every WW 1.0 pre-authorization

Read straight from the Sitefinity database, not from the module's CSV export, which leaves out NotReplaced and OriginalUnitSerialNumber and exports only published items. The repository export holds 2,470 rows from 2016–2017 (712 New, 1,758 Used); the live system has more.

| WW 1.0 | WW 2.0 | Rule |
| --- | --- | --- |
| AuthorizationNumber | number | Unchanged; duplicates flagged (section 7) |
| AuthorizationSerialNumber | serial_number | Trimmed, upper case; original kept in legacy_serial |
| ContactEmail | customer_email | As is |
| DateCreated | submitted_at, approved_at | As is; submitted_by = the WW 1.0 owner if the user was migrated |
| Model, ReasonCode | model_number, legacy_reason | Model's part number; reason title as text in reason |
| IssueStatus = Used | Approved + used_claim_line_id | Linked to the claim line that carries the same number and serial; if none is found, Approved with "used, claim not found" in the event |
| IssueStatus = New | Approved or Void | Proposed for [Q-32](open-questions.md#Q-32): created within the last 6 months → Approved, expires 6 months after creation; older → Void, expired, which TS or TSA can bring back if a customer turns up with it |
| ContactName, DealerName, DealerZip, InstallDate, Notes, ReturnRequired, NoCredit, NotReplaced, OriginalUnitSerialNumber | legacy_*; InstallDate → install_date | Kept read-only on the authorization page; no WW 2.0 rule reads them. InstallDate also fills the new install_date. NoCredit (64 rows) is shown as a note, since "Do not issue credit" is not kept (Q-80) |
| — | disposition, build_date, call_id, pickup | Empty; disposition_state = not_looked_up |

One "imported" event per row records the WW 1.0 status and ID. The import runs as a dry run first, with a report of duplicates, Used rows without a claim, and serials with more than one row.

12 · Spec mapping

## Each requirement and where it is met

| Spec | Requirement | Met by |
| --- | --- | --- |
| §6.1 p.58 | Only TS, TSA, BSM, BSMA | Group check on every endpoint; RP Admin as well (R7) |
| §6.2.1–6.2.11 p.59–60 | Request fields, lookups, Call ID by group | Table `authorization`; `GET …/serial/{serial}` |
| §6.2.12, §6.5 p.60–62 | Submit generates the number | Section 4 and 7 |
| §6.3.1 p.60–61 | The repeat-serial cases | Section 4, one transaction |
| §6.3.2 p.61 | E-mail, copy to self, or decline | Screen 5.5, `POST …/emails` |
| §6.4 p.62 | Override by TSA, BSMA; pictures; reason | `POST …/override`, attachments |
| §6.6 p.62–63 | Everything saved in a table | Four tables, section 3 |
| §6.7 p.63–64 | Lookup: all fields, contains-search, attachment yes/no, claim columns, e-mail, override, restore, edit | `GET /api/authorizations`, screens 5.6–5.9 |
| §6.8 p.64 | 6-month expiry; restore by TS, TSA | Section 8, `POST …/restore` |
| §7.2.9.8 p.72 | Claim line: required flag, lookup by serial, shortcut for TS/TSA, save + call center for others | Flows W8–W9 |
| §7.2.9.10.4 p.73 | Return required from the disposition | Claim service reads SERNUMDSP at claim time; the authorization's copy if AS400 is down |
| §8.1.3, §13.9.2.1.1 p.76 p.98 | Accepted only with it; serial to the not-eligible list | Claim acceptance rules |
| §10.1.4.1 p.89 | Pickup address on the return label | RMA label reads the authorization's pickup fields first |
| §15.2.1.1, §15.3 p.100–101 | Events on status change; link from the claim timeline | `authorization_event` |

13 · How we read the spec

## Editing errors and gaps, and our reading

Rev. 1.2 is final, so these are our reading, not requests for a corrected spec.

| # | Spec text | Our reading |
| --- | --- | --- |
| R1 | §6.3.1.5, §6.6.1.3, §6.7.2.7 "section 0" p.60 p.62–63 | §6.4 Overriding a Rejected Authorization |
| R2 | §6.7.2.7 "override a rejected claim" p.63 | A rejected authorization |
| R3 | §4.2.2.1, §4.2.5.1 "section 0" p.24 p.35 | §6, as the next line says |
| R4 | §6.3.1 "previously been authorized" p.60 | Has an Approved authorization; Void and Rejected rows do not count |
| R5 | §6.3.1.1, §6.8.1 "submitted for a claim" p.60 p.64 | A claim using it was submitted; a saved claim neither uses it up nor stops expiry |
| R6 | §6.8.2 "an expired authorization" p.64 | Only rows voided by expiry, and only when the serial has no other open one |
| R7 | §6.1.1, §6.4.1, §6.8.2.1 list no RP Admin | RP Admin can do all of it (§4.2.11.1) p.51 |
| R8 | §6.4.3 "Override Field", required p.62 | A yes/no confirmation that this is an override, beside the required reason |
| R9 | §6.3.1.5–6 override "filled out" at submit; §6.4 and Fig. 11 an Override tab | Both: TSA and BSMA can override a rejection right after submit, or later from the Override tab or Lookup; either way the rejected row becomes Approved |
| R10 | Fig. 15 "Serial # Already Replaced (7.2.10.9)" p.65 | §7.2.9.9 |
| R11 | §6.2.6.1 "Required for user to fill out" under the serial check p.59 | The serial must be found in the Birth Certificate table before submit |
| R12 | Override when the serial already has an open authorization (not covered) | Refused until the open one is voided, so the one-open-per-serial rule holds |

14 · Open points

## What still needs an answer

| # | Point | Proposal |
| --- | --- | --- |
| [Q-32](open-questions.md#Q-32) | How WW 1.0 statuses carry over | Section 11: Used → Approved and used; New → Approved if under 6 months old, else Void (expired) |
| [Q-62](open-questions.md#Q-62) [Q-63](open-questions.md#Q-63) [Q-64](open-questions.md#Q-64) [Q-66](open-questions.md#Q-66) | Release after a rejected or deleted claim; 6 months after restore; no disposition; editable fields | As in Open Questions; the data model above supports each answer |
| [Q-85](open-questions.md#Q-85) | How the customer gets back to a claim saved for a missing authorization | **Answered:** the number fills in by serial when the claim is opened; tech support can e-mail it (§6.3.2.1). No link and no mismatch prompt. |
| [Q-80](open-questions.md#Q-80) | WW 1.0's "Do not issue credit" on the authorization: keep it? (64 of 2,470 in the export) | **Answered: no.** Status Approved, Void or Rejected, with a Rejection field shown to the user (§6.3.1.3). The 64 flags stay in `legacy_no_credit`, read-only. |
| [Q-81](open-questions.md#Q-81) | Return or field scrap: today tech support chooses; the spec takes the disposition from AS400. May tech support change it on the authorization? | Disposition by default; TSA or BSMA may change it with a reason, recorded on the timeline |
| [Q-82](open-questions.md#Q-82) | History and checks before a number, as WW 1.0's "Check Related Claims": earlier claims of the unit, the not-eligible list, the age of the unit | **Answered:** the Not Eligible list refuses (§6.3, override by TSA or BSMA); earlier claims listed and the install date gathered from them; no age warning, because the warranty starts at install. The replacement chain waits for the claim questions. |
| [Q-83](open-questions.md#Q-83) | After an override for a serial already used on a claim, the new claim still meets §8.1.4 and the not-eligible list. Does the override carry through? | **Answered: yes** ("Tech can override"). Follow-up: every TS user, or only TSA and BSMA as §6.4.1 says? |
| [Q-84](open-questions.md#Q-84) | A serial not in the Birth Certificate table on the authorization form | **Answered:** refused, override per §6.4. The table will include past serials, from the printed lists before 10in6. |
| AT-1 | Where the Serial Number Birth Certificate table lives and who keeps it (Fig. 15 "IT to Develop", PH22, PH25); AprilAire says it will cover past serials (Q-84) | AprilAire IT names the source; we read it through a view or a nightly copy |
| AT-2 | Read access to `RPCLIB/SERNUMDSP`, its key and the list of disposition values with their return meaning | AprilAire IT provides the list; we map each value to Return Required Yes or No |
| AT-3 | Access to the WW 1.0 Sitefinity database for the import (NotReplaced and OriginalUnitSerialNumber are not in the CSV export) | A read-only copy for the dry run |

Q-80 to Q-85 came from this review; AprilAire answered Q-80, Q-82 to Q-85 on 2026-12-07. AT-n are technical points for AprilAire IT.

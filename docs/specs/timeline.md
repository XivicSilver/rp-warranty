<!-- Generated on 2026-12-10 from artifacts/ww2-timeline-tech.html (published page: https://claude.ai/artifact/5jy97UXYWgEPjRh3cBQPGZ). -->

Web Warranty 2.0 · module 13 · spec §15 · technical

# Timeline: how it is built

The timeline adds no new event store. Modules 6 to 9 already write a `claim_event` or `authorization_event` row inside the same transaction as each change. Both tables are insert-only. This module adds four things on top of them: a catalogue of event types, a read view for each claim and authorization, comments, and the events for claims migrated from WW 1.0. The claim view reads every line of the claim with one indexed query, newest first. Comments are events of type `comment`. Hiding one writes another event, so nothing is ever updated or deleted. Only internal sessions reach the endpoints. This page holds the decisions, the components, the tables, the code, the flows, the endpoints, what WW 1.0 does today and the open points. The plain-language version is [Warranty 2.0 Timeline](timeline-functional.md). The events themselves are defined in the [Claim Processing](claim-processing.md), [Returns](returns.md) and [Credits](credits-and-orders.md) tech specs.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code: aprilaire-warranty-old/Website, paths below are relative to it · Prepared 2026-12-03, updated 2026-12-10 · Draft, local

1 · Decisions

## What the spec fixes and what we propose

| # | Decision | Status |
| --- | --- | --- |
| TL1 | One timeline per claim (§15.2) p.100. It holds the claim-level events and the events of every line, each tagged with its line number. A line filter shows one line plus the claim-level events. Opening the timeline from a line applies that filter ([Q-147](open-questions.md#Q-147)). | Spec per claim: Proposed |
| TL2 | One timeline per authorization (§15.3) p.101, shown in the authorization view of Lookup. The two timelines link both ways. Events of a line with an authorization link to its timeline (§15.2.1.1.1) p.100, and the authorization's `used` event links back to the claim line. | Spec back link: Proposed |
| TL3 | No new event store. The events are the `claim_event` and `authorization_event` rows that modules 6–9 write in the same transaction as the change (Claim Processing D2, D12; Authorization A9). This module owns the event catalogue, the views, comments and the migration events. | Proposed |
| TL4 | Event catalogue `event_type`: code, subject (claim or authorization), category (status, orders and returns, edits, comments, e-mails, migration), label and spec reference. The filters and the labels come from it, so a new event type needs no change to the view. | Proposed |
| TL5 | Details the spec requires, stored when the event is written and never rebuilt later. Rejection: the exact message sent (§15.2.2.1.1). Part sent and credit: the AS400 order header and line numbers (§15.2.2.2.1, §15.2.2.3.1). Receipt: date, location, condition (§15.2.3). Authorization rejected or void: the Rejection field text (§15.3.1.2.1) p.100–101. | Spec |
| TL6 | Time (§15.1.3) p.100. Stored as `timestamptz`; shown in America/Chicago as `2026-12-03 14:07 CT`. Order (§15.1.5): `at DESC, id DESC`, so events saved in the same transaction keep the order they were written in. | Spec detail: Proposed |
| TL7 | Actor. A person's display name and access group are copied into the event when it is written, so a renamed or deactivated user still shows correctly. System actors are named by step: submit checks, order worker, due-date job, AS400 feed, carrier tracking, migration. | Proposed |
| TL8 | Comments (§15.1.4) p.100: plain text, 1 to 4,000 characters, line breaks kept, control characters removed. Each is saved with the user's name, date and time. On a claim, a comment is tied to one line or to the claim; on an authorization, to the authorization. No formatting and no attachments. | Spec limits: Proposed |
| TL9 | Comments are never edited or deleted ([Q-148](open-questions.md#Q-148)). RP Admin can hide one with a reason. Hiding writes a `comment_hidden` event that points to the comment. Other users then see "hidden by … on … : reason"; RP Admin still sees the text. | Proposed |
| TL10 | Access (§15.1.1) p.100. Every internal group that can open the claim or authorization in Lookup can read its timeline and add comments ([Q-151](open-questions.md#Q-151)). External sessions get 404 from every timeline endpoint. | Spec groups: Proposed |
| TL11 | Customers ([Q-150](open-questions.md#Q-150)). The customer claim view keeps what Lookup already shows: status, status date and the rejection message. No customer API reads `claim_event` comments, and comments are never put into an e-mail. | Proposed |
| TL12 | Filters: category chips from the catalogue and a line selector. The default is every event, newest first. | Proposed |
| TL13 | Paging: 50 events per call, then "Show older" with a cursor `(at, id)`. A claim with hundreds of events stays fast. | Proposed |
| TL14 | Edits: one save that changes several fields is one event, with its field changes listed in `data`. The view shows one row that opens to old → new ([Q-107](open-questions.md#Q-107)). | Proposed |
| TL15 | Migration ([Q-149](open-questions.md#Q-149)). Each WW 1.0 claim and authorization gets one `migrated` event, dated with its WW 1.0 creation date and carrying the WW 1.0 status and the mapped one ([Q-50](open-questions.md#Q-50)). Its notes become comments marked "date not recorded" and "author not recorded"; line notes take the test date when it is valid. See section 9. | Proposed |
| TL16 | Drafts have no timeline: the first event is `submitted` (§15.2) p.100. Changes made while a claim is still a draft are not recorded. | Our reading |
| TL17 | Cost: index `(claim_id, at DESC, id DESC)` on `claim_event` and `(authorization_id, at DESC, id DESC)` on `authorization_event`. Target: under 100 ms for a page of 50. | Proposed |
| TL18 | Accessibility: an ordered list with `<time datetime>`, line tags and categories as text (not only colour), and the comment box labelled. Works at 400 px. | Proposed |

2 · Components

## Who writes events, who reads them

![Diagram](timeline-diagram-1.png)

The timeline service never writes a status or an order event itself. If it did, an event could exist without its change, or a change without its event.

3 · Data

## Tables

Columns added to the event tables of the earlier modules, plus one catalogue. Names are proposals.

### claim_event (columns added)

| Column | Type | Notes |
| --- | --- | --- |
| id | bigint identity | Second sort key (TL6) |
| claim_id · claim_line_id | FK · FK null | Null line = a claim-level event: submitted, claim comment, e-mail (TL1) |
| type | FK event_type | Adds `comment_hidden`, `emailed`, `authorization_linked` to the types of modules 7–9 |
| text | text null | Comment, exact rejection message, reason for a manual change (TL5, TL8) |
| data | jsonb null | Structured detail: order header and line, RMA, location and condition, field changes, target of a hide (TL5, TL9, TL14) |
| actor_kind · actor_id · actor_name · actor_group | enum · FK null · text · text | `user`, `system`, `erp`, `carrier`, `migration`; name and group copied at write (TL7) |
| at | timestamptz | Database time of the transaction, or the WW 1.0 date for migrated events |
| index | `(claim_id, at DESC, id DESC)` (TL17). Still insert-only: the app role has no UPDATE or DELETE |   |

### authorization_event (columns added) · event_type

| Column | Type | Notes |
| --- | --- | --- |
| authorization_event: id · data · actor_kind · actor_name · actor_group | bigint · jsonb · enum · text · text | Same meaning as on `claim_event`. Its `text` holds the Rejection field on rejected and void events (§15.3.1.2.1). Adds `comment_hidden` and `migrated`. Index `(authorization_id, at DESC, id DESC)` |
| event_type: code · subject · category · label · spec_ref · sort | varchar · enum · enum · text · text · int | Catalogue for labels and filters (TL4). Seeded by a migration script and changed only with a release |

### Event types by category

| Category | Claim event types | Authorization event types |
| --- | --- | --- |
| Status | submitted, status_changed, authorization_linked | created, approved, rejected, voided, restored, overridden |
| Orders and returns | order_queued, order_held, order_written, order_confirmed, order_refused, order_error, order_cancelled, order_resent, part_substituted, ship_to_changed, rma_issued, label_ready, label_failed, label_voided, pickup_requested, in_transit, delivered, received, receipt_undone, receipt_decided, unmatched_linked | used, released |
| Edits | edited, erp_number_edited | edited |
| Comments | comment, comment_hidden, note | comment, comment_hidden |
| E-mails | emailed | emailed |
| Migration | migrated | migrated |

Types defined in Claim Processing (section 4), Returns (data), Credits (data) and Authorization (A9). `note` is the Returns system note, such as "no units to order".

4 · Code

## Reading a timeline, adding and hiding a comment

```
claim_timeline(session, claim_id, line = null, category = null, before = null):   -- GET /api/claims/{id}/timeline
  require session.is_internal                     else 404     -- TL10, §15.1.1
  claim = load_claim(claim_id); require can_open(session, claim) else 404   -- Lookup rules, Q-74
  rows = SELECT e.*, t.category, t.label FROM claim_event e JOIN event_type t ON t.code = e.type
    WHERE e.claim_id = :claim_id
      AND (:line IS NULL OR e.claim_line_id = :line OR e.claim_line_id IS NULL)     -- TL1
      AND (:category IS NULL OR t.category = :category)                            -- TL12
      AND (:before IS NULL OR (e.at, e.id) < :before)                              -- TL13
    ORDER BY e.at DESC, e.id DESC LIMIT 50                                         -- TL6, §15.1.5
  hidden = SELECT data->>'target', actor_name, at, text FROM claim_event
           WHERE claim_id = :claim_id AND type = 'comment_hidden'                  -- TL9
  for r in rows:
    if r.id in hidden and not session.is('RP_ADMIN'): r.text = null; r.hidden = hidden[r.id]
    if r.claim_line_id and line(r).authorization_id: r.link = authorization_timeline_url(line(r))   -- TL2
  return {events: rows.map(view), next: cursor(last(rows))}      -- at shown in America/Chicago

add_comment(session, subject, id, line_id, text):                 -- POST …/comments
  require session.is_internal and can_open(session, subject, id)  -- TL10
  text = strip_control(normalize_newlines(text)).trim()
  require 1 <= length(text) <= 4000                               -- TL8
  require line_id IS NULL OR line_id belongs to claim id
  INSERT {subject}_event(type = 'comment', id, line_id, text,
         actor_kind = 'user', actor_id = session.user,
         actor_name = session.display_name, actor_group = session.group, at = now())

hide_comment(session, event_id, reason):                          -- POST /api/timeline-events/{id}/hide
  require session.is('RP_ADMIN') and reason                       -- TL9
  target = event(event_id); require target.type = 'comment' and not already hidden
  INSERT {subject}_event(type = 'comment_hidden', same subject and line,
         data = {target: event_id}, text = reason, actor = session, at = now())

record(tx, subject, type, fields):                                -- used by modules 6–9 inside their transaction
  INSERT {subject}_event(type, fields…, actor snapshot, at = now())   -- TL3, TL5, TL7
```

5 · Flows

## Step by step, with the calls

<a id="flows"></a>
<a id="S1"></a>
S1

### Tech Support opens a claim's timeline

Tech Support Admin, claim C900612350 with two lines

1. user

   Opens the claim in Lookup, Timeline tab
2. WW

   GET /api/claims/{id}/timeline: internal session, can_open passes
3. WW

   50 newest events of both lines and the claim, times in CT; line 001 events carry a link to authorization A123456

**Whole history** on one screen, newest first.

<a id="S2"></a>
S2

### One line only

Same claim, opened from line 002's menu

1. user

   Clicks "Timeline" on line 002
2. WW

   Same call with line=002: line 002 events plus claim-level ones (submitted, e-mail)
3. user

   Picks the Status chip
4. WW

   category=status

**Rejected (8.2)** with the exact message sent, and the submission.

<a id="S3"></a>
S3

### A comment is added

Tech Support Admin after a phone call

1. user

   Types the note, ties it to line 001, Add comment
2. WW

   add_comment(): length 1–4,000, line belongs to the claim; comment event with name and group from the session
3. WW

   Returned and shown on top

**Saved** with name, date and time; nothing overwritten.

<a id="S4"></a>
S4

### A line is rejected at submission

Business customer submits; line 002 part not on the warranty list

1. user

   Submit
2. WW

   Submit transaction: status_changed to rejected with text = the message shown to the user (TL5)
3. mail

   Result e-mail queued; emailed event written when the worker sends it

**The timeline** holds the very words the customer saw.

<a id="S5"></a>
S5

### Credit order written and confirmed

Line 001 after its part was received

1. job

   Order worker writes the credit to AS400
2. WW

   order_written with data {header: 7716043, line: 1}; status_changed to credit_submitted (T5)
3. ERP

   AS400 confirms
4. WW

   Feed: order_confirmed; status_changed to closed (T11)

**Order numbers** on the timeline, as §15.2.2.3.1 asks.

<a id="S6"></a>
S6

### An authorization expires and comes back

Authorization approved in May, no claim in 6 months

1. job

   Nightly expiry job: status Void, Rejection field "Void, Authorization not Submitted within 6 months"; voided event with that text (§6.8.1)
2. user

   Tech Support restores it after a call
3. WW

   restored event: Void → Approved, Rejection field cleared (§6.8.2)

**Both steps** on the authorization timeline, with who and why.

<a id="S7"></a>
S7

### Personal data typed into a comment

A customer's card number pasted by mistake

1. user

   RP Admin opens the comment, Hide, reason "card number"
2. WW

   hide_comment(): comment_hidden event pointing to it
3. WW

   Other users now see "hidden by RP Admin on 2026-12-03: card number"

**Hidden** without rewriting history.

<a id="S8"></a>
S8

### A customer tries the timeline endpoint

Business customer session calls the internal URL

1. user

   GET /api/claims/{id}/timeline
2. WW

   is_internal = false → 404

**Nothing returned** , not even whether the claim exists.

<a id="S9"></a>
S9

### A WW 1.0 claim is loaded

Migration, claim 900004512 with a note

1. job

   Loader inserts the claim and its lines
2. WW

   migrated event at DateCreated with APPROVED → closed (Q-50)
3. WW

   Note: <br /> to line breaks; comment event, date not recorded, author not recorded

**Migrated history** as far as WW 1.0 kept it.

6 · API

## Endpoints

Same conventions as the other modules: JSON, signed-in session, the user comes from the session and never from the request.

| Method and path | Who | Does |
| --- | --- | --- |
| GET /api/claims/{id}/timeline?line=&category=&before= | internal groups that can open the claim | A page of 50 events, newest first, with links and hidden markers (TL1, TL6, TL12, TL13). Already listed in Claim Processing; extended here |
| POST /api/claims/{id}/comments | same | `{text, line_id?}` → 201 with the event (TL8) |
| GET /api/authorizations/{id}/timeline?category=&before= | internal groups that can open the authorization | Same shape (TL2). Already listed in Authorization |
| POST /api/authorizations/{id}/comments | same | `{text}` → 201 |
| POST /api/timeline-events/{id}/hide | RP Admin | `{reason}` → 201 with the `comment_hidden` event (TL9) |
| GET /api/event-types | internal | Labels and categories for the filter chips (TL4) |

7 · Security

## Controls

| Risk | Control |
| --- | --- |
| A customer reads internal comments | Timeline endpoints check `is_internal` first and answer 404. Customer endpoints never select from the event tables except the status and rejection message Lookup already shows. An automated test calls every customer endpoint and looks for comment text |
| Script stored in a comment | Stored and returned as plain text; React renders it as a text node. No endpoint returns comment HTML |
| History changed afterwards | Both event tables are insert-only for the application's database role. Hiding a comment is an event of its own; the original stays (TL9) |
| A comment posted under someone else's name | Actor id, name and group come from the session, never from the request (TL7) |
| Personal data typed into a comment | A short warning under the comment box; RP Admin can hide it with a reason; comments are never sent in e-mails (TL11) |
| Guessing claim ids to read other timelines | `can_open` on every call; 404 both for a missing claim and for one the user may not open |
| Flooding a timeline | 30 comments a minute per user; 4,000 characters per comment |

8 · WW 1.0 code

## What it does today, and what is wrong with it

| Topic | WW 1.0 | Where |
| --- | --- | --- |
| Claim status | One field, overwritten in place by check-in, by the AS400 page and by the manual update page. The date and the user of the change are not stored | Administrative/PoynetteCheckIn.aspx.cs:144 · Warranty/WarrantyAS400/WarrantyAS400.aspx.cs:71, 82 · Warranty/WarrantyAS400/UpdateClaimsManually.ascx.cs:65-100 |
| Claim notes | One `Notes` field, edited from the open-claims page and from check-in. Each save replaces the text; line breaks are stored as `<br />` | Administrative/ViewOpenclaims.aspx.cs:495-510 · Administrative/PoynetteCheckIn.aspx.cs:89-103 |
| Line notes | Engineer review saves `Notes`, `AuthorizationNotes` and `TestDate` on the line | Administrative/EngineerReview.aspx.cs:84-102 |
| Authorization notes | One `Notes` field, replaced on each edit | Warranty/API/Data/PreAuthorizationModuleApi.cs:214 |
| Serial history | The nearest thing to a history: earlier claims for a serial (claim number, claim date, install date), shown on the authorization page | Warranty/API/Models/SerialNumberHistory.cs · Administrative/Authorization.aspx.cs:197-203 |
| Data export | Only `DateCreated` and `PublicationDate` per item; no modified-by | CSVs/claim_export1-5.csv · warrantyproduct_export1-7.csv · preauthorization_export.csv |

### Faults

| # | Fault | Where | WW 2.0 |
| --- | --- | --- | --- |
| F1 | Every status change erases the previous status. When or by whom a claim was moved cannot be told afterwards | PoynetteCheckIn.aspx.cs:144 · WarrantyAS400.aspx.cs:71, 82 | TL3, insert-only events |
| F2 | Tech Support and the warehouse write the same notes box; the last save wins and the other text is lost | ViewOpenclaims.aspx.cs:495-510 · PoynetteCheckIn.aspx.cs:89-103 | TL8, one event per comment |
| F3 | Each save switches Sitefinity's permission checks off (`SuppressSecurityChecks = true`). Only the page's own access protects the data | ViewOpenclaims.aspx.cs:505 · PoynetteCheckIn.aspx.cs:62, 99, 131 · EngineerReview.aspx.cs:98 | Permission check on every call (TL10) |
| F4 | The test date is typed into three free text boxes with no check. An empty or invalid box makes `new DateTime(year, month, day)` throw, and the whole engineer save fails | EngineerReview.aspx.cs:88-92 | No WW 2.0 page defines a test date yet; the engineer writes findings as a timeline comment (TL8). If a test date is kept with the test results ([Q-140](open-questions.md#Q-140)), it is one date field checked by the server, and a bad value refuses only that field |
| F5 | No note keeps an author or a time | – | TL7, TL8 |

9 · Migration

## What comes over from WW 1.0

Counts from the WW 1.0 export (March 2016 – September 2017). The loader runs with the rest of the WW 1.0 migration, after claims, lines and authorizations are loaded.

| WW 1.0 | WW 2.0 |
| --- | --- |
| Claims: 8,093, each with `DateCreated` and one `ClaimStatus` (7 values) | One `migrated` claim event at `DateCreated`, read as US Central. Its `data` holds the WW 1.0 status and the mapped status ([Q-50](open-questions.md#Q-50)). Actor kind `migration` |
| Claim notes: 203 claims, no author, no date | One claim-level `comment` each. `<br />` becomes a line break and HTML entities are decoded. The time is the load time, with `data.date_unknown = true`, shown as "date not recorded". Actor name: "Author not recorded in WW 1.0" |
| Line notes: 1,043 of 11,177 lines; `AuthorizationNotes` where present | A `comment` on the line. Dated with `TestDate` when that is a real date on or after the line's creation; otherwise "date not recorded" |
| Authorizations: 2,470, with `IssueStatus` New or Used | One `migrated` authorization event at `DateCreated`, holding the WW 1.0 status. Notes (731) become comments as above |
| Anything else | No other history exists in the export. If AprilAire IT still has Sitefinity's version history for these items, the loader can add each saved version as an event ([Q-149](open-questions.md#Q-149)) |

10 · Spec mapping

## Where each part of the spec lands

| Spec | Lands in |
| --- | --- |
| Figure 1, "Timeline (15)" p.6 | This module |
| §15.1.1 p.100 | TL10, TL11 |
| §15.1.2 p.100 | TL3, TL4 |
| §15.1.3 p.100 | TL6 |
| §15.1.4–15.1.4.3 p.100 | TL8, TL9, `add_comment()` |
| §15.1.5 p.100 | TL6, `claim_timeline()` |
| §15.2, Figure 17 p.100 | TL1, TL16; the state machine of Claim Processing |
| §15.2.1.1–15.2.1.1.1 p.100 | TL2 |
| §15.2.2 p.100 | TL3, TL4 (`status_changed`) |
| §15.2.2.1.1, §15.2.2.2.1, §15.2.2.3.1 p.100–101 | TL5 |
| §15.2.3 p.101 | TL5 (`received`, Returns) |
| §15.3.1–15.3.1.2.1 p.101 | TL2, TL5; `authorization_event` |

11 · Readings

## Where the text is wrong or unclear, and how we read it

| # | Text | Our reading |
| --- | --- | --- |
| R1 | 15.1.1 "visible to Internal Users as defined in section 4.2" p.100 | Every internal group that can open the record; §4.2 does not mention the timeline group by group (TL10, [Q-151](open-questions.md#Q-151)) |
| R2 | 15.1.2 "Shall record Events" | The events modules 6–9 write in their own transactions; the timeline reads them (TL3) |
| R3 | 15.1.5 "chronological descending order" | `at DESC, id DESC` (TL6) |
| R4 | 15.2 "First Event shall start at Claim Submittal" | Drafts have no timeline (TL16) |
| R5 | 15.2.1.1 repeats the parts-table rule of 7.2.9.8 p.72, 100 | A copy slip. With 15.2.1.1.1 it means: a line with an authorization links to that authorization's timeline (TL2) |
| R6 | 15.2.2 "document all claim events as defined in section 8" | Every status change of every line |
| R7 | 15.2.2.2 "For a part sent out as defined in claim status 8.6" | A part sent with no return (straight to 8.8) gets its order numbers too; every no-charge order event carries them |
| R8 | 15.3.1.1 lists §6.3 and §6.8 only p.101 | Overrides (§6.4) and restores also change the status, so they are events too |
| R9 | 15.3.1.2 "If the Authorization Status Field is set to 'Void' or 'Rejected'" | The event shows the Rejection field text saved with that change |
| R10 | PH45 "This will be a maintenance item" p.100 | Not clear what it refers to; built with everything else ([Q-152](open-questions.md#Q-152)) |

12 · Open points

## Questions already asked, and new ones proposed

### Already in Open Questions

[Q-50](open-questions.md#Q-50) WW 1.0 status mapping · [Q-74](open-questions.md#Q-74) no brand filter (settled: one site, AprilAire, 2026-12-10) · [Q-83](open-questions.md#Q-83) overrides carried to the claim · [Q-104](open-questions.md#Q-104) a part that arrives late · [Q-107](open-questions.md#Q-107) every edit on the timeline · [Q-115](open-questions.md#Q-115) undoing a receipt

### New for this module, added to Open Questions

| # | Question | Severity | Our proposal |
| --- | --- | --- | --- |
| [Q-147](open-questions.md#Q-147) | Is there one timeline per claim, holding all its lines, or one per claim line? §15.2 speaks of "Claim Events" p.100, while statuses are set per line (Figure 17, §8) p.76. | Medium | One per claim, each entry tagged with its line, with a line filter. Opened from a line, it shows that line only. |
| [Q-148](open-questions.md#Q-148) | Can a comment be edited or deleted after it is saved? §15.1.4 asks for free text with name, date and time p.100. | Medium | No. A correction is a new comment. RP Admin can hide a comment with a reason; the timeline shows who hid it and when. |
| [Q-149](open-questions.md#Q-149) | WW 1.0 keeps only each claim's creation date, its current status and undated notes. Is it acceptable that a migrated claim's timeline starts with one "Migrated from WW 1.0" entry, followed by its old notes as comments marked "date and author not recorded"? | Medium | Yes. If AprilAire IT still has Sitefinity's version history for these items, we load it too. |
| [Q-150](open-questions.md#Q-150) | Should customers see any part of the timeline? §15.1.1 makes it visible to internal users p.100. | Low | No. Customers keep the status, its date and the rejection message in their claim view. Comments are never shown to customers or put in e-mails. |
| [Q-151](open-questions.md#Q-151) | Which internal groups see timelines and can add comments? §15.1.1 says "Internal Users as defined in section 4.2", and no group section mentions the timeline. | Low | Every internal group that can open the claim or authorization, RP Inspector and RP Receiving included. Hiding a comment: RP Admin only. |
| [Q-152](open-questions.md#Q-152) | Comment PH45 on §15.2 says "This will be a maintenance item" p.100. What does it mean for the timeline? | Low | We build the timeline with the rest of the system. Please tell us if the comment asks for something else, for example a way to keep Figure 17 up to date. |

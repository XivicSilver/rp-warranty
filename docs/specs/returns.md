<!-- Generated on 2026-12-10 from artifacts/ww2-returns-tech.html (published page: https://claude.ai/artifact/XswJofYv7L24ZeR1XH1GqM). -->

Web Warranty 2.0 · module 8 · spec §9.7, §10, §13.10 · technical

# Returns and receiving: how it is built

An accepted line that needs its part back gets a return record in the same transaction as its status change. That record holds the RMA number, the address the part comes from and the location it goes to. A worker then asks the carrier for the label, or asks Logistics for a pickup. Receiving records the receipt through one endpoint, which calls the claim-processing `transition()` in the same transaction. This page holds the decisions, the return life cycle, the tables, the jobs, the flows, the endpoints, what the WW 1.0 code does today and how its returns move over. The plain-language version is [Warranty 2.0 Returns](returns-functional.md). Statuses, the return clock and the due-date job are in the [Claim Processing Tech Spec](claim-processing.md).

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code: aprilaire-warranty-old/Website, paths below are relative to it · Prepared 2026-12-02 · Draft, local

1 · Decisions

## What the spec fixes and what we propose

| # | Decision | Status |
| --- | --- | --- |
| RD1 | The RMA number is the claim number, a hyphen, and the line number as three digits (§10.1.1, §7.2.9.1) p.71, 89, e.g. `C900612346-002`. When a shipped part is brought back (an RGA, Claim Processing D11), its return adds `-R1`, `-R2`. The number is unique and never reused. | Spec format: Proposed |
| RD2 | One `claim_line_return` row per expected return, inserted in the same transaction as T3 or T7 of Claim Processing. It links the RMA to the line (§10.1.2) and copies the line's serial number, if it has one (§10.1.3) p.89. A line has at most one open return of each kind. This table replaces the sketch in section 4 of the Claim Processing Tech Spec. | Spec |
| RD3 | The RMA address, where the part ships from, is chosen once, when the return is created, in the order of §10.1.4 p.89: the authorization's pickup address (§6.2.4) p.59, then the alternate address (§7.2.9.11) p.73, then the address of the customer number and postal code. It is stored on the return as a copy, with its source. A later correction voids the label and makes a new one under the same RMA. | Spec copy: Proposed |
| RD4 | Where the part goes: `return_location` (§13.10) p.98 gets an address, a carrier account reference, a default flag and a whole-unit flag. The parts table (§13.5) p.95 gets `default_return_location_id`, filled from WW 1.0's "Plant for Return". A part with none goes to the default location. See [Q-111](open-questions.md#Q-111). | Proposed |
| RD5 | The label comes from the carrier's API ([Q-07](open-questions.md#Q-07)), via an outbox job `return_label`. The job sends from and to addresses, a package weight and the RMA as reference. It stores the label PDF and the tracking number (§10.1.4–5) p.89. Retries come after 1 min, 5 min, 30 min, 2 h and 12 h. After the last one, `label_state = failed` and the return goes on the exceptions list. Until the label is ready, the customer sees "label being prepared". | Spec carrier: Proposed |
| RD6 | Lines of one claim that start waiting for a return in the same transaction, from the same address to the same location, share one `return_shipment`: one label and one tracking number. Each line keeps its own RMA, and the packing slip lists them all. Lines that start waiting later get a shipment of their own. If AprilAire wants one label per line, the same code runs with one line per shipment. See [Q-114](open-questions.md#Q-114). | Proposed |
| RD7 | WW makes the packing slip PDF: RMA numbers, a Code 128 barcode for each one, parts, serials and the return location. The label and the slip are both served as PDF, as a download or opened in the browser to print (§10.1.6) p.89. | Spec slip: Proposed |
| RD8 | A whole unit (a line with an authorization, or Model # = Part #) gets no parcel label. A `pickup_request` job e-mails the configured Logistics address ([Q-13](open-questions.md#Q-13)) with the RMA, pickup address, model, serial, expected return date (§6.2.5) p.59 and contact. Logistics enters the carrier and the tracking or PRO number on the return. See [Q-112](open-questions.md#Q-112). | Proposed |
| RD9 | A receipt is one call per line. It carries a location (required, active), a condition (`ok` or `wrong_part`), the scanned serial for a whole unit, and a note. The server sets `received_on` to today's date in US Central (§9.7.4) p.89; the client never sends a date. One transaction updates the return, writes the `received` event (§15.2.3) p.101 and calls `transition()` (T5, T9 or T12), except for a wrong part or a late receipt. A second receipt on the same line gets `409 already_received`. | Spec |
| RD10 | "Received in time" means `least(received_on, delivered_on) <= return_due_date`, where `delivered_on` is the carrier's delivery date. The due-date job of Claim Processing D6 uses the same test. If AprilAire keeps only the tick date, `delivered_on` is shown but not used. See [Q-113](open-questions.md#Q-113). | Proposed |
| RD11 | A receipt can be undone by the user who ticked it, on the same business day, while the credit order is still `queued`. Otherwise only RP Admin can undo it, with a reason, and only while no order has been written. After that, the manual moves of Claim Processing apply. Undoing never deletes the receipt: it sets `undone_at`, `undone_by` and `undo_reason`, and the status goes back. See [Q-115](open-questions.md#Q-115). | Proposed |
| RD12 | A wrong part does not change the status or queue the credit. The return goes on the exceptions list. TSA, BSMA or RP Admin then either accept it, which queues the credit or closes the line, or refuse it, in which case the clock keeps running ([Q-106](open-questions.md#Q-106)). | Proposed |
| RD13 | A receipt on a line already in 8.7 or 8.9 is saved with `late = true`, with no transition, and goes on the exceptions list. An administrator then uses M2 or M3 ([Q-104](open-questions.md#Q-104)). | Proposed |
| RD14 | A box with no RMA, or for a line that needs no return, becomes an `unmatched_receipt`. TSA or BSMA link it to a return, which records the receipt with the original date, or close it with a reason. No claim line is ever created at receiving. See [Q-116](open-questions.md#Q-116). | Proposed |
| RD15 | A tracking poller asks the carrier every 2 hours about shipments not yet delivered, and stores `in_transit_at` and `delivered_on`. A shipment delivered more than 3 business days ago and not yet ticked goes on Receiving's list. This needs a tracking API from the carrier (Q-07). | Proposed |
| RD16 | The receiving screen is the internal claim lookup (§9.7.3.4) p.88 in a receiving mode. A scan box looks for an RMA, a legacy RMA, a claim number, a serial or a tracking number. It also has the list of expected returns by due date and location ([Q-55](open-questions.md#Q-55)). The §9.3.1 search fields p.86 have no RMA. | Our reading |
| RD17 | After a receipt, Receiving can print a shelf sticker (PDF, 4 × 2 in) with the RMA barcode, the part, the location and the date. It replaces the WW 1.0 check-in stickers. | Proposed |
| RD18 | Changing Return Required (Claim Processing D14). Yes → No voids the open return: the label is voided, with a void call to the carrier if it has one, and the line moves on. No → Yes creates a return, with RMA and label, and the clock starts from the change. | Proposed |
| RD19 | For a Credit Claim, the clock starts on the day the label is ready, normally the day of acceptance, so a carrier failure does not eat the customer's 45 days. For a Part Claim it starts at the ship date (§10.2.1) p.89. For a whole unit it starts on the day of acceptance. This refines Claim Processing D5 ([Q-95](open-questions.md#Q-95)). | Proposed |
| RD20 | The mailer sends "label ready" (a link to the line, with sign-in), the reminders, "part received" and the 8.7 or 8.9 notice ([Q-105](open-questions.md#Q-105)). The label PDF is not attached: it is personal data and stays behind sign-in. | Proposed |

2 · Components

## Who touches a return

![Diagram](returns-diagram-1.png)

Workers, the poller and the job run in the worker process next to the API. They have no HTTP endpoint, and the carrier credentials exist only there. In WW 1.0 there is no carrier at all: the "label" is a printed page with a fixed address (section 9).

3 · Life cycle

## States of a return

The line has its status (Claim Processing). The return has a state of its own, which tells where the box is. Only the moves below exist.

| From | To | Trigger | Effect on the line |
| --- | --- | --- | --- |
| – | issued | `issue_return()` inside T3 or T7 | Line is 8.4 or 8.6; RMA shown at once |
| issued | label_ready | Label worker succeeds | Credit line: clock starts (RD19); e-mail "label ready" |
| issued | label_failed | Last retry fails | Exceptions list; TSA can retry or correct the address |
| issued | pickup_requested | Whole unit: pickup job sends the request (RD8) | Clock already running from acceptance |
| label_ready pickup_requested | in_transit | First carrier scan, or Logistics enters the PRO number | Customer sees "on its way" |
| in_transit | delivered | Carrier delivery scan | `delivered_on` stored (RD10); after 3 business days, on Receiving's list |
| any open state | received | `record_receipt()`, condition ok, in time | T5, T9 or T12 in the same transaction |
| any open state | received · held | Wrong part (RD12), or the line is already in 8.7 or 8.9 (RD13) | None until an administrator decides |
| received | previous state | Undo (RD11) | Transition reversed while no order has been written |
| any open state | voided | Return waived or line cancelled | Label voided at the carrier when possible |

Open states: `issued`, `label_ready`, `label_failed`, `pickup_requested`, `in_transit`, `delivered`. A correction of the address keeps the RMA: the old shipment is voided and a new one is attached to the same return.

4 · Data

## Tables

Adds to the Submit Claim and Claim Processing tables. Names are proposals.

### claim_line_return

| Column | Type | Notes |
| --- | --- | --- |
| id · claim_line_id · kind | bigint · bigint · enum | `original` or `rga`; partial unique index: one open return per (line, kind) |
| rma_number · legacy_rma | varchar(20) · varchar null | RD1, unique. `legacy_rma` = WW 1.0 claim number for migrated returns (section 10) |
| serial_number | varchar null | Copy at issue (§10.1.3) p.89 |
| state | enum | Section 3 |
| from_address · from_source | jsonb · enum | RD3: `authorization`, `alternate`, `customer` |
| return_location_id · shipment_id | int · bigint null | RD4, RD6 |
| issued_at · label_ready_at | timestamptz | RD19 uses `label_ready_at` |
| received_on · received_at · received_by · received_location_id | date · timestamptz · user id · int | §9.7.3–4 p.88–89; `received_on` is the US Central date of `received_at` |
| condition · scanned_serial · late · held | enum · varchar · bool · bool | `ok`, `wrong_part`; RD12, RD13 |
| undone_at · undone_by · undo_reason | timestamptz · user id · text | RD11 |
| voided_at · void_reason | timestamptz · text | Waived, cancelled, replaced |

### return_shipment

| Column | Type | Notes |
| --- | --- | --- |
| id · claim_id · mode | bigint · bigint · enum | `parcel` or `pickup` (RD8) |
| carrier · service · carrier_shipment_id · tracking_number | varchar | §10.1.5 p.89; for a pickup, the PRO number goes in `tracking_number` |
| label_file_id · slip_file_id | file id null | §10.1.6 p.89, RD7 |
| label_state · attempts · last_error | enum · int · text | `pending`, `ready`, `failed`, `voided` |
| in_transit_at · delivered_on | timestamptz · date | RD15 |

### return_location (§13.10) and parts

| Column | Type | Notes |
| --- | --- | --- |
| id · location | int · varchar | §13.10.1.1, required p.98 |
| address_1 · address_2 · city · state · postal_code · country · phone | varchar | RD4, [Q-111](open-questions.md#Q-111) |
| carrier_account_ref · is_default · takes_whole_units · active | varchar · bool · bool · bool | One default; inactive locations stay on old receipts |
| created_by · created_at · updated_by · updated_at | user id · timestamptz | Like every reference table (§13) p.91 |
| parts_authorized.default_return_location_id | int null | RD4; filled from WW 1.0 PlantForReturn |

### unmatched_receipt and new event types

| Column | Type | Notes |
| --- | --- | --- |
| id · scanned_text · description · part_number · sender | bigint · varchar · text · varchar null · text | RD14 |
| location_id · received_at · received_by · photo_file_id | int · timestamptz · user id · file id null |   |
| state · linked_return_id · close_reason | enum · bigint null · text | `open`, `linked`, `closed` |
| claim_event.type (added) | enum | `rma_issued`, `label_ready`, `label_failed`, `label_voided`, `pickup_requested`, `in_transit`, `delivered`, `received`, `receipt_undone`, `receipt_decided`, `unmatched_linked`, `note` |

5 · Jobs

## The two functions and the background parts

```
issue_return(line, kind = original):              -- called by transition() in T3 / T7 (RD2)
  rma  = line.claim.number || '-' || lpad(line.line_number, 3, '0') || rga_suffix(kind)
  from = authorization.pickup_address ?? line.alternate_address ?? customer_address(line)   -- RD3
  to   = part.default_return_location ?? location WHERE is_default                       -- RD4
  INSERT claim_line_return(rma, serial = line.serial, from, from_source, to, state = issued)
  INSERT claim_event(rma_issued)
  if whole_unit(line): INSERT outbox(pickup_request, return_id)                          -- RD8
  else: attach to the open shipment of this transaction with the same (from, to)          -- RD6
        or create one; INSERT outbox(return_label, shipment_id) once per shipment

record_receipt(line_id, location_id, condition, scanned_serial, note, actor):            -- RD9
  ret  = open return of the line FOR UPDATE; none → 404, already received → 409
  require actor in (RP_RECEIVING, RP_ADMIN); location active
  ret.received_at = now(); ret.received_on = date in US Central; ret.received_by = actor
  ret.condition = condition; ret.scanned_serial = scanned_serial
  if whole_unit and scanned_serial != ret.serial_number: ret.condition = wrong_part      -- Q-117
  INSERT claim_event(received, location, condition)                                      -- §15.2.3
  if line.status in (part_not_returned_charged, closed_credit_denied): ret.late = held = true  -- RD13
  elif ret.condition = wrong_part: ret.held = true                                       -- RD12
  else: transition(line, next_status(line), cause = receipt, actor)                      -- T5 / T9 / T12
  ret.state = received

label worker:                                     -- retries 1, 5, 30 min, 2 h, 12 h (RD5)
  call carrier: ship from → to, weight, reference = RMA numbers of the shipment
  store label PDF, tracking number; build packing slip PDF (RD7)
  shipment.label_state = ready; returns.state = label_ready; line clock starts (RD19)
  after the last retry: label_state = failed; returns.state = label_failed; exceptions list

tracking poller:                                  -- every 2 h, shipments not delivered (RD15)
  for each: ask carrier; first scan → in_transit; delivery scan → delivered, delivered_on
  delivered_on + 3 business days < today and not received → Receiving list

due-date job (Claim Processing D6) uses: least(received_on, delivered_on) <= return_due_date   -- RD10
```

6 · Flows

## Step by step, with the calls

<a id="flows"></a>
<a id="S1"></a>
S1

### Credit line, parcel, back in time

Business customer, humidifier water panel, Credit Claim, return required

1. WW

   Submit: line 002 accepted → credit_pending_return (T3); issue_return(): RMA C900612346-002, from = customer address, to = the part's location
2. job

   Label worker: carrier label and tracking number stored; packing slip made; state label_ready; clock starts (RD19)
3. mail

   E-mail "label ready" with a link to the line
4. user

   Customer downloads the label and the slip, ships the box
5. ext

   Carrier scans and delivers; poller stores delivered_on
6. user

   Receiving scans the barcode, ticks, picks "Poynette dock"
7. WW

   record_receipt(): received_on = today, event received, transition T5; credit job queued

**8.5** , then Closed when the credit number comes back.

<a id="S2"></a>
S2

### Two lines, one box

Claim with lines 001 and 003 needing a return, same address and location

1. WW

   Submit: both lines accepted in one transaction; two returns, one shipment (RD6)
2. job

   One label, one tracking number; the slip lists C900612347-001 and C900612347-003
3. user

   Receiving scans one RMA; the screen shows both lines of the claim
4. user

   Ticks both; one receipt call per line

**Both lines** move on; each receipt is its own event.

<a id="S3"></a>
S3

### Whole unit, picked up

Dehumidifier with an approved authorization and a pickup address

1. WW

   Submit: accepted; issue_return(): from = authorization pickup address (§10.1.4.1); clock starts at acceptance
2. job

   pickup_request: e-mail to Logistics with RMA, address, model, serial, expected return date
3. user

   Logistics books the freight and enters carrier and PRO number
4. user

   Unit arrives; Receiving scans the serial; it matches the claim
5. WW

   Receipt: T5 (credit) or T12 (no credit)

**Received** , with the pickup recorded on the return.

<a id="S4"></a>
S4

### Carrier fails

Carrier API down for a day

1. job

   Label job fails; retries at 1, 5, 30 min, 2 h, 12 h
2. WW

   Last retry fails: label_failed; exceptions list
3. ext

   Customer sees "label being prepared"; the clock has not started
4. user

   TSA presses retry the next day
5. job

   Label made; clock starts that day

**No days lost** for the customer.

<a id="S5"></a>
S5

### Address corrected before shipping

Customer typed the wrong pickup address on the authorization

1. user

   TS corrects the address on the claim
2. WW

   Old shipment voided (carrier void call); new shipment with the new from address; same RMA
3. job

   New label; e-mail "label ready"

**Same RMA** , new label, clock unchanged.

<a id="S6"></a>
S6

### Delivered day 44, ticked day 47

Busy week at the dock

1. ext

   Carrier delivery scan on day 44; delivered_on stored
2. job

   Day 47: shipment on "delivered, not received"
3. job

   Due-date job, night after day 45: least(received_on, delivered_on) = day 44 → in time, no move (RD10)
4. user

   Receiving ticks on day 47
5. WW

   Receipt counts as in time: T5

**No charge** for a delay at AprilAire's dock (Q-113).

<a id="S7"></a>
S7

### Wrong part in the box

Credit line for a control board; a fan motor arrives

1. user

   Receiving ticks with condition wrong_part
2. WW

   Receipt saved, held = true; no transition; exceptions list (RD12)
3. user

   TSA calls the customer, refuses the receipt with a reason
4. WW

   Return back to open; the clock keeps running

**Still 8.4** ; the customer can send the right part.

<a id="S8"></a>
S8

### Ticked by mistake

Receiving ticked line 002 instead of 003

1. user

   Same user, same day: undo, reason "wrong line"
2. WW

   Credit order still queued: cancelled; line back to credit_pending_return; receipt_undone event
3. user

   Ticks line 003

**Corrected** , both actions on the timeline.

<a id="S9"></a>
S9

### A box with no RMA

A bare part with a handwritten note

1. user

   Receiving creates an unmatched receipt: description, sender, location, photo
2. user

   TSA finds the claim by serial and links it to C900612350-001
3. WW

   Receipt recorded on that return with the original date

**Matched** , and no made-up claim line.

<a id="S10"></a>
S10

### Return waived

Tech support decides the part is not worth shipping

1. user

   TSA: Return Required → No, with a reason (Claim Processing M4)
2. WW

   Return voided; label voided at the carrier; credit job queued

**8.5** , then Closed; no RMA left open.

7 · API

## Endpoints

Same conventions as the other modules: JSON, `If-Match` with the row version on every change, `409` on a stale version or a move that is not allowed. "Scope" means the customer numbers of the session for external users, and everything for internal users.

| Method and path | Who | Does |
| --- | --- | --- |
| GET /api/claims/{id}/returns | scope | Returns of the claim: RMA, state, due date, tracking, delivered and received dates, location (§9.2.1.3.2–4) p.82 |
| GET /api/returns/{rma}/label · /packing-slip | scope | PDF, `Cache-Control: no-store` (§10.1.6) p.89 |
| GET /api/receiving/lookup?q= | RP Receiving, RP Admin | RMA, legacy RMA, claim number, serial or tracking number → the claim's lines and open returns (RD16) |
| GET /api/receiving/expected?location=&due_before= | RP Receiving, RP Admin | Open returns by due date ([Q-55](open-questions.md#Q-55)) |
| GET /api/receiving/delivered-not-received | RP Receiving, RP Admin | RD15 |
| POST /api/claim-lines/{id}/receipt | RP Receiving, RP Admin | `{location_id, condition, scanned_serial?, note?}`: RD9 |
| POST /api/claim-lines/{id}/receipt/undo | The user who ticked; RP Admin | `{reason}`: RD11 |
| GET /api/claim-lines/{id}/receipt/sticker | RP Receiving, RP Admin | PDF: RD17 |
| POST /api/returns/{rma}/decision | TSA, BSMA, RP Admin | `{accept \| refuse, reason}` for held receipts: RD12, RD13 |
| POST /api/returns/{rma}/label/retry | TSA, BSMA, RP Admin | New label after a failure or an address correction |
| POST /api/returns/{rma}/pickup | RP Admin; Logistics if a group is created | `{carrier, tracking_number, pickup_date}`: RD8 |
| POST /api/unmatched-receipts | RP Receiving, RP Admin | RD14 |
| PATCH /api/unmatched-receipts/{id} | TSA, BSMA, RP Admin | `{link_rma}` or `{close_reason}` |
| GET · POST · PATCH /api/reference/return-locations | Read: internal. Write: per [Q-52](open-questions.md#Q-52) | §13.10 p.98, RD4 |

8 · Security

## Controls

| Risk | Control |
| --- | --- |
| A customer downloads another customer's label: the RMA is easy to guess (claim number + line) | The RMA is never an access key. Every label, slip and return query is filtered by the session's customer numbers. Files are served only through the API, never from a public URL |
| A receipt backdated to beat the deadline | The server sets the date; the endpoint has no date field (WW 1.0 F1) |
| The same part ticked twice, by two people | Row lock on the return; the second call gets `409 already_received` |
| Receiving sees more customer data than it needs | The receiving lookup returns claim, line, part, serial, customer number and city. The full address and contact stay on the claim view |
| Carrier credentials leak | Held only by the worker process, in the secret store; the API never sees them |
| Personal data on labels in e-mails | E-mails link to the line behind sign-in; no PDF is attached (RD20). The barcode holds only the RMA number |
| A history rewritten after a dispute | Receipts are never deleted, only undone with a reason; `claim_event` is insert-only |

9 · WW 1.0 code

## What it does today, and what is wrong with it

| Topic | WW 1.0 | Where |
| --- | --- | --- |
| RMA form | A page shown once, right after Submit. Its "shipping label" is text: "AprilAire/Santa-Fe Warranty, 300 John Street, Poynette, WI 53955" and "RMA#" + claim number. A packing slip lists quantity and part. The page has a "Print RMA Form" button | Customer/ClaimConfirmation.aspx:257-320 |
| Return Required | Computed again on every page. Canada never returns. A dehumidifier follows its pre-authorization. Other parts use the part's Yes, No or "based on date" (an install-date range) | Customer/ClaimConfirmation.aspx.cs:180 · Administrative/PoynetteCheckIn.aspx.cs:728-808 |
| Whole units | An e-mail "Dehumidifier Return Submitted" to the `LogisticsEmail` setting, with the pickup address | Customer/Claim.aspx.cs:614-641 · App_Data/Templates/DehumidifierForLogistics.st |
| Receiving role | "Warranty - Poynette", with a page of its own and a login link `?return=poynette` | Warranty/API/Auth/RoleApi.cs:9 · Administrative/Login.aspx.cs:28 |
| Search | By claim number only. Editable only while the claim is ProductReturnExpected | Administrative/PoynetteCheckIn.aspx.cs:668-702 |
| Check-in | Quantity received and date received typed for each line, then Review (red where the quantities differ), then Complete Check In | Administrative/PoynetteCheckIn.aspx.cs:52-87, 426-604 |
| Complete Check In | Claim status set to AUTHORIZED, or NOCREDIT, and published. Header and lines written to the AS400 order tables. "Products received" e-mail. The browser prints stickers: claim, part, plant for return | Administrative/PoynetteCheckIn.aspx.cs:115-183, 653-666 |
| Quantity sent to AS400 | The received quantity of each line | Warranty/API/Helpers/AS400Helper.cs:103-104 |
| Add product | Receiving can add a line to the claim for a part that arrived unclaimed | Administrative/PoynetteCheckIn.aspx.cs:827-870 |

### Faults

| # | Fault | Where | WW 2.0 |
| --- | --- | --- | --- |
| F1 | The date received is typed and never checked. Any date, past or future, is accepted | PoynetteCheckIn.aspx.cs:72-77 | Server date (RD9) |
| F2 | The status is set and published before the AS400 write. If the write fails, the claim looks finished, AS400 never gets it, and no e-mail goes out | PoynetteCheckIn.aspx.cs:131-150 | Outbox with retries (Claim Processing) |
| F3 | Check-in is once per claim. A claim with a second box can never be recorded, and every line goes to AS400 at that moment, including a line received 0 times, which becomes an order line with quantity 0 | PoynetteCheckIn.aspx.cs:115-150 · AS400Helper.cs:103-104 | One receipt per line (RD9) |
| F4 | Return Required is recomputed at check-in from today's part rules and the profile country (`Contains("can")`). The lines listed can differ from the RMA form the customer printed | PoynetteCheckIn.aspx.cs:728-808 | Stored once (Submit C12) |
| F5 | The RMA form always shows Poynette. Yet 53 parts carry plant 2, and the check-in stickers print the part's plant | ClaimConfirmation.aspx:285-288 · PoynetteCheckIn.aspx.cs:653-666 | Location per part (RD4) |
| F6 | The items of every claim from one submit go into one page-level list and print under the last claim number. A parts claim plus a dehumidifier claim give one form with the wrong RMA on some items | ClaimConfirmation.aspx.cs:96, 133-143, 322 | RMA per line (RD1) |
| F7 | The RMA form exists only on the confirmation page. It cannot be printed again | Customer/ClaimConfirmation.aspx | Label on the line at any time |
| F8 | No deadline and no tracking. In the export, 501 claims are still ProductReturnExpected, 213 of them for more than 90 days | CSVs/claim_export*.csv | Clock and job (Claim Processing) |
| F9 | "Add product" creates claim lines with made-up data: dealer "not on original claim", ZIP 00000, install date = today, quantity expected 0. There are 11 such lines in the export | PoynetteCheckIn.aspx.cs:842-856 | Unmatched receipts (RD14) |
| F10 | The Logistics notice is an e-mail only. If it fails, the error is logged and nobody knows. The address is a setting (a test address in the deployed config) | Customer/Claim.aspx.cs:614-645 · bin/SitefinityWebApp.dll.config:43 | Pickup request recorded on the return (RD8) |
| F11 | Notes are one field on the claim, overwritten on every save, with no author or date | PoynetteCheckIn.aspx.cs:89-103 | Note events on the timeline |

10 · Migration

## Old returns into the new tables

All WW 1.0 data moves over. Return Required is computed once with the WW 1.0 rules and then frozen (Claim Processing, section 11).

| WW 1.0 | WW 2.0 |
| --- | --- |
| Line with Return Required = Yes | One `claim_line_return`. `rma_number` in the new format, `legacy_rma` = the WW 1.0 claim number, which is what customers wrote on their boxes. The scan box finds both |
| Quantity received > 0 | State `received`. `received_on` = DateReceived from the database: the CSV export in the repository has no such column. `received_by` = `migrated` |
| Plant for return 1 or 2 | Two return locations, "WW 1.0 plant 1" and "WW 1.0 plant 2", renamed once AprilAire names them ([Q-44](open-questions.md#Q-44)). Used for migrated receipts and as `default_return_location_id` |
| Claim still ProductReturnExpected | Open returns in state `issued`, with no label, since WW 1.0 never made one. TSA can make a label on request. Due date and review list as in Claim Processing, section 11 |
| Lines "not on original claim" | Kept as claim lines, flagged `added_at_receiving`, because AS400 already holds them as order lines |
| Claim notes | One `note` event per claim, author unknown, dated at migration |

11 · Spec mapping

## Where each part of the spec lands

| Spec | Lands in |
| --- | --- |
| §4.2.10, §5.1.2.11.11 p.48–50, 55 | RP Receiving role; receiving endpoints |
| §6.2.4–6.2.5 p.59 | RD3 from address; RD8 expected return date in the pickup request |
| §7.2.9.10–7.2.9.11 p.73 | Return Required (Submit C12); alternate address, RD3 |
| §9.2.1.3.2–4 p.82 | `GET /api/claims/{id}/returns` |
| §9.7.1–9.7.4 p.88–89 | RD9, RD16, `record_receipt()` |
| §10.1.1–10.1.3 p.89 | RD1, RD2 |
| §10.1.4 p.89 | RD3, RD5, label worker |
| §10.1.5–10.1.6 p.89 | `return_shipment`; label and slip endpoints |
| §10.2.1 p.89 | Claim Processing T6, T10; RD10, RD19 |
| §13.5.1.8–13.5.1.10 p.95 | Return Required lookup at submit; `default_return_location_id` added |
| §13.10 p.98 | `return_location`, RD4 |
| §15.2.3 p.101 | `received` event and the other return events |

12 · Readings

## Where the text is wrong or unclear, and how we read it

| # | Text | Our reading |
| --- | --- | --- |
| R1 | 9.7.2 "Customer Number – Line item level" p.88 | Claim number and line, the RMA key (as in Claim Processing R12) |
| R2 | 9.7.3.4 "Detailed tabular view defined in section 0", followed by 9.7.3.5 "Looking up a Claim - Internal User" p.88–89 | A broken cross-reference. 9.7.3.5 is its leftover text: the view is the internal claim lookup (§9.3) |
| R3 | 4.2.10.1.1 and 4.2.10.1.3 "0" p.48–49 | Broken references to the summary view and the internal lookup, listed next to them |
| R4 | 10.1.4 "RMA Address" p.89 | The address the part ships from. Its sources, a pickup address and the customer's own address, are all on the customer's side |
| R5 | 10.1.4.1 "the field 6.2 Fill out an Authorization Request was filled out" | The optional pickup address of the authorization (§6.2.4) p.59 |
| R6 | 10.1.4.2 "If 7.2.9.11 If this is a full unit replacement and return required, the system shall provide an Alternate Address for full unit replacement field is filled out…" | Two sentences merged: if the alternate address of §7.2.9.11 is filled in, use it |
| R7 | 9.2.1.3.4 Part Return Date shows a Word error ("reference source not found") p.82 | The receipt date of §9.7.4 (as in Claim Processing R2) |
| R8 | 13.10 has a single field, "Location" p.98 | The name of a receiving point. A label also needs its address: RD4, [Q-111](open-questions.md#Q-111) |
| R9 | 10.2.1 "the Customer ID for that claim shall be charged" p.89 | The claim's customer number |
| R10 | 10.2.1 "within 45 business days of sending out the part" | Fixes the start for Part Claims only; Credit Claims: RD19 |
| R11 | 9.7.2 a checkbox, with no way to untick it | Undo with rules and a trace (RD11) |
| R12 | 15.2.3 "retuned part" p.101 | Returned part |

13 · Open points

## Questions already asked, and new ones proposed

### Already in Open Questions

[Q-06](open-questions.md#Q-06) charge for a part not returned · [Q-07](open-questions.md#Q-07) carrier for the label · [Q-13](open-questions.md#Q-13) Logistics · [Q-31](open-questions.md#Q-31) pickup address on the claim · [Q-40](open-questions.md#Q-40) business days and holidays · [Q-43](open-questions.md#Q-43) part cost and charges · [Q-44](open-questions.md#Q-44) first list of return locations · [Q-52](open-questions.md#Q-52) who maintains reference tables · [Q-55](open-questions.md#Q-55) RP Receiving rights · [Q-81](open-questions.md#Q-81) return or scrap for authorized units · [Q-87](open-questions.md#Q-87) quantity on part lines · [Q-95](open-questions.md#Q-95) when the clock starts · [Q-102](open-questions.md#Q-102) Return Required changed · [Q-104](open-questions.md#Q-104) part arrives late · [Q-105](open-questions.md#Q-105) status e-mails (we would add "part received") · [Q-106](open-questions.md#Q-106) wrong part returned · [Q-109](open-questions.md#Q-109) partial returns

### New for this module, added to Open Questions

| # | Question | Severity | Our proposal |
| --- | --- | --- | --- |
| [Q-111](open-questions.md#Q-111) | Where does a returned part go, and which address goes on the label? The location list (§13.10) has only a name p.98. WW 1.0 prints Poynette on every form, although each part carries a plant for return, 1 or 2. | High | Each return location has an address. Each part on the warranty parts list has a default return location, and one location is the default for all other parts. Please send the locations with their addresses and say which parts go where. |
| [Q-112](open-questions.md#Q-112) | How does a whole unit come back: with a parcel label, or picked up by freight? WW 1.0 e-mails Logistics the pickup address and records nothing. | High | No parcel label for whole units. WW sends a pickup request to a Logistics mailbox with the RMA, pickup address, model, serial and expected return date. Logistics enters the carrier and PRO number. The clock starts at acceptance. |
| [Q-113](open-questions.md#Q-113) | Which date decides whether a part came back in time: the carrier's delivery date, or the day Receiving ticks it (§9.7.4) p.89? A box delivered on day 44 and ticked on day 47 would otherwise be charged. | High | The return date stays the tick date, as the spec says. The in-time test uses the earlier of the delivery date and the tick date. Boxes delivered more than 3 business days ago and not yet ticked go on a list for Receiving. |
| [Q-114](open-questions.md#Q-114) | One label per line, or one box per claim? §10.1 gives each line its own RMA and label p.89, so returning four parts means four labels and four parcels. | Medium | An RMA for each line, as in the spec. Lines of one claim that need a return at the same time, from the same address to the same location, share one label, with a packing slip listing every RMA. |
| [Q-115](open-questions.md#Q-115) | Can a receipt be undone, and by whom? §9.7.2 has a checkbox and nothing about unticking it. | Medium | The user who ticked it can undo it the same business day, while the credit is not yet sent. After that, only RP Admin, with a reason, and only while no order has been written. The undo stays on the timeline. |
| [Q-116](open-questions.md#Q-116) | What does Receiving do with a box that has no RMA, is for no claim, or holds a part that needs no return? WW 1.0 adds it to the claim as a new line, "not on original claim". | Medium | Receiving records it in a list of unmatched parts. Tech support links it to a return or closes it with a reason. No claim line is created at receiving. |
| [Q-117](open-questions.md#Q-117) | What must Receiving check at receipt besides the location? For example, the serial number of a returned unit, or the part number. | Medium | For whole units, Receiving scans the serial and the system compares it with the claim. A mismatch is a "wrong part" and holds the credit (Q-106). For parts, a visual check and the "wrong part" option. |
| [Q-118](open-questions.md#Q-118) | "Outside the United States" sets Return Required to No (§7.2.9.10.2) p.73. Is that judged on the customer number's address or on the pickup address? | Low | On the customer number's address, the same one used for the claim. WW 1.0 uses the profile country. |
| [Q-119](open-questions.md#Q-119) | What is the "expected return date" on the authorization (§6.2.5) p.59 used for? Does it change the 45-business-day clock? | Low | Information only. It goes in the pickup request and onto Receiving's expected list, and it does not move the due date. |

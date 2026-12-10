<!-- Generated on 2026-12-10 from artifacts/ww2-claim-processing-tech.html (published page: https://claude.ai/artifact/Eo3HRuH5j2a1su5LjfNTjt). -->

Web Warranty 2.0 · module 7 · spec §8, §9.6 · technical

# Claim processing: how it is built

Every claim line carries one status, changed only by one function in the claim service, inside a database transaction that also writes the timeline event and queues any order, label or e-mail. The ERP is reached only through the outbox and a feed reader; the return clock is a nightly job. This page holds the decisions, the state machine, the tables, the jobs, the edit rules, the flows, the endpoints, what the WW 1.0 code does today and how its statuses move over. The plain-language version is [Warranty 2.0 Claim Processing](claim-processing-functional.md); the step before is [Warranty 2.0 Submit Claim Tech Spec](submit-claim.md).

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code: aprilaire-warranty-old/Website, paths below are relative to it · Prepared 2026-11-26 · Draft, local

1 · Decisions

## What the spec fixes and what we propose

| # | Decision | Status |
| --- | --- | --- |
| D1 | Status is a column on `claim_line`, never on `claim` (§8 items 1–2) p.76. Values: `draft`, `rejected` 8.2, `accepted` 8.1, `credit_pending_return` 8.4, `credit_submitted` 8.5, `part_sent_return_required` 8.6, `part_not_returned_charged` 8.7, `closed` 8.8, `closed_credit_denied` 8.9, `cancelled`. 8.3 Awaiting Return is a label shown on 8.4 and 8.6, not a value ([Q-41](open-questions.md#Q-41)). | Spec 8.3, cancelled: Proposed |
| D2 | One function, `transition(line, to, cause, actor, reason)`, is the only code that writes `status`. It locks the line, checks the pair against the table in section 3, writes a `claim_event` and queues the side effects, all in one transaction. A database trigger rejects any other update of the column. | Proposed |
| D3 | Automatic moves come from four sources only: the submit transaction, outbox job results, the ERP feed reader and the nightly due-date job. Receipt (module 8) and §9.6 edits call the same function. | Spec Fig. 17 key p.76 |
| D4 | A Credit Claim line with Return Required = Yes gets its credit only after receipt (§8.4, §8.5.2, §11.3) p.76–90. A Part Claim line always gets its no-charge order at acceptance, before the return (Fig. 17). This corrects the Submit Claim Tech Spec, section 5, which queued every credit at submit. | Spec Changes module 6 |
| D5 | `return_due_date` is stored on the line when the clock starts: Credit at acceptance, Part at the ERP ship date, or the order date until the ship date is known. Day 45 counts. Business days from the `business_day` table ([Q-40](open-questions.md#Q-40)). See [Q-95](open-questions.md#Q-95). | Spec start, inclusive: Proposed |
| D6 | The due-date job runs at 01:00 US Central. It compares dates, not "yesterday", so a missed night is caught up on the next run. A receipt dated on or before the due date always wins, even if ticked after the job ran. | Proposed |
| D7 | 8.5 → Closed when the ERP feed returns the credit number (§11.7) p.90. A Part Claim line with no return stays `accepted`, shown as "order placed", until the feed returns the ship date; then Closed. See [Q-96](open-questions.md#Q-96), [Q-36](open-questions.md#Q-36). | Proposed |
| D8 | An order the ERP refuses, or the outbox cannot write after its retries, sets `erp_attention` on the line (`refused` or `error`) with the reason. The status does not change. The line appears on the exceptions list. See [Q-97](open-questions.md#Q-97). | Proposed |
| D9 | "Modify Claim Status" (§9.6.4.12) p.88 is not a free picker. Only the manual moves M1–M6 of section 3, by TSA, BSMA and RP Admin, with a reason. A move that implies an order runs that order. See [Q-98](open-questions.md#Q-98). | Spec limits: Proposed |
| D10 | An edit is checked against the line's stage (section 6). Before any ERP action it simply saves and re-runs the submit checks. After a credit or a shipment, a change of part or customer creates correcting orders. On 8.7, 8.8 and 8.9 it is for the record only (§9.6.2.2) p.87. | Spec stages: Proposed |
| D11 | Corrections never change an order already written. They add new `claim_line_order` rows: a debit that points to the credit it reverses and a new credit, or an RGA return plus a new no-charge order (§9.6.2.2.3) p.87. Automatic or order desk: [Q-42](open-questions.md#Q-42). | Spec |
| D12 | Every edit writes a `claim_event` with field, old value, new value, user and reason; status, return, price, cancel and unsubmit need a reason. Events are append-only. Edits on closed lines are tagged "record only". See [Q-107](open-questions.md#Q-107). | Spec §15.2 p.100 edits: Proposed |
| D13 | Cancel works per line, or on every open line of a claim. Effects by stage: nothing sent → cancelled; credit sent → debit; part shipped → RGA unless waived. The Not Eligible row added at submit is voided with the reason and the authorization is released ([Q-62](open-questions.md#Q-62)). See [Q-101](open-questions.md#Q-101). | Proposed |
| D14 | Return Required changes only through its own action (§9.6.4.13), never by recomputing (Submit C12). Yes → No: 8.4 queues the credit, 8.6 closes, the label is voided. No → Yes: an uncredited credit line goes to 8.4, a shipped part line to 8.6, clock from the change. See [Q-102](open-questions.md#Q-102). | Proposed |
| D15 | Price Adjustment (§9.6.4.17) is an `adjustment` order of its own, plus or minus, on credit lines, with a reason, also on closed lines. See [Q-103](open-questions.md#Q-103). | Proposed |
| D16 | A part received after the line moved to 8.7 or 8.9 is still recorded, with `late = true`; the status stays. An administrator may then use M2 or M3. See [Q-104](open-questions.md#Q-104). | Proposed |
| D17 | A claim's summary is computed from its lines on read: counts per status and "open" when any line is not in an end status. A status search matches a claim with at least one line in that status and shows how many. | Our reading Q-41 |
| D18 | A no-credit line (WW 1.0 "Do not issue credit", [Q-80](open-questions.md#Q-80)) never queues a credit: after receipt, or at once with no return, it goes to `closed` with `close_reason = no_credit`. | Proposed |

2 · Components

## Who can move a line

![Diagram](claim-processing-diagram-1.png)

Workers, feed reader and job run in a worker process next to the API, with no HTTP endpoint. In WW 1.0 the ERP transfer is started by opening a web page that anyone can reach (section 10, F1).

3 · State machine

## Every allowed move

Anything not in this table is refused by `transition()` with `409 transition_not_allowed`.

| # | From | To | Trigger | Side effects (same transaction) | Spec |
| --- | --- | --- | --- | --- | --- |
| Automatic |   |   |   |   |   |
| T1 | draft rejected | accepted | Submit, all checks pass | Authorization marked used; Not Eligible row; then T3 or T4/T7 decided at once | §8.1, §7.2.9.16.3 p.74–76 |
| T2 | draft rejected | rejected | Submit, a check fails | `status_reason` = message shown to the user | §8.2, §7.2.9.16.4 p.74–76 |
| T3 | accepted | credit_pending_return | Credit, return required (same transaction as T1) | RMA = claim + line; label job; `return_due_date` | §8.4, §10.1 p.76, 89 |
| T4 | accepted | credit_submitted | Credit, no return: credit order written by the worker | Order row `written` | §8.5, §11 p.76–90 |
| T5 | credit_pending_return | credit_submitted | Receipt on or before due date; then credit written | Credit job queued at receipt; status moves when written | §8.5.2, §11.3 p.77, 90 |
| T6 | credit_pending_return | closed_credit_denied | Due-date job, no receipt | Label voided; e-mail ([Q-105](open-questions.md#Q-105)) | §8.9 p.79 |
| T7 | accepted | part_sent_return_required | Part, return required: NC order written | RMA, label job; due date from order date, moved to ship date when known | §8.6, §12 p.78, 90 |
| T8 | accepted | closed | Part, no return: ship date from the feed | Tracking and carrier stored | §8.8.1–2 p.78, D7 |
| T9 | part_sent_return_required | closed | Receipt on or before due date | – | §8.8.3 p.78 |
| T10 | part_sent_return_required | part_not_returned_charged | Due-date job, no receipt | Charge order job ([Q-06](open-questions.md#Q-06)); e-mail | §8.7, §10.2.1 p.78, 89 |
| T11 | credit_submitted | closed | Credit number from the feed | PO / credit number on the line | §8.8.4, §11.7 p.78, 90, D7 |
| T12 | accepted credit_pending_return | closed | No-credit line: no return, or receipt | `close_reason = no_credit` | D18, Q-80 |
| Manual · TSA, BSMA, RP Admin · reason required |   |   |   |   |   |
| M1 | rejected | accepted | Override | Same as T1, then T3/T4/T7 | [Q-98](open-questions.md#Q-98) |
| M2 | closed_credit_denied | credit_submitted | Credit given after all | Credit job | [Q-98](open-questions.md#Q-98), [Q-104](open-questions.md#Q-104) |
| M3 | part_not_returned_charged | closed | Charge reversed | Reversal of the charge order | [Q-98](open-questions.md#Q-98), [Q-104](open-questions.md#Q-104) |
| M4 | credit_pending_return part_sent_return_required | credit_submitted / closed | Return waived (Return Required → No) | Credit job, or close; label voided | §9.6.4.13, D14 |
| M5 | any open status | cancelled | Cancel | By stage: none, debit, or RGA; Not Eligible voided; authorization released | §9.6.4.18, D13 |
| M6 | claim `submitted` | claim `draft` | Unsubmit, only if no line has an order | Lines back to `draft`; authorization released | §9.6.4.14, [Q-108](open-questions.md#Q-108) |

"Open" = `accepted`, `credit_pending_return`, `credit_submitted`, `part_sent_return_required`, `rejected`. End statuses: `closed`, `closed_credit_denied`, `part_not_returned_charged`, `cancelled`.

4 · Data

## Tables

Adds to the tables of the Submit Claim Tech Spec. Names are proposals.

### claim_line (new columns)

| Column | Type | Notes |
| --- | --- | --- |
| status | enum | D1; written only by `transition()` (D2) |
| status_reason · status_at · status_by | text · timestamptz · text | `status_by` is a user id or `job:due-date`, `feed:erp`, `worker:outbox` |
| close_reason | enum null | `no_credit`, `migrated_declined` (section 11) |
| return_clock_start · return_due_date | date | D5; index on `(status, return_due_date)` for the job |
| erp_attention · erp_attention_reason | enum null · text | `refused`, `error` (D8) |
| version | int | Row version, shared with autosave (Submit C4); every change checks it |

### claim_line_order

| Column | Type | Notes |
| --- | --- | --- |
| id · claim_line_id · seq | bigint · bigint · int | Unique `(claim_line_id, kind, seq)`: the key sent to the ERP, so a retry cannot double an order |
| kind | enum | `credit`, `nc_order`, `debit`, `charge`, `charge_reversal`, `adjustment` |
| reverses_order_id | bigint null | Debit → the credit it reverses (D11) |
| part_number · quantity · amount | varchar · int · numeric(12,2) null | Amount only for adjustments; the ERP prices credits (§11.4) p.90, [Q-37](open-questions.md#Q-37) |
| state | enum | `queued`, `written`, `confirmed`, `refused`, `error` |
| erp_order_number · erp_line_number · credit_number · invoice_number | varchar | From the feed (§9.2.1.3.5–6) p.82–84 |
| ship_date · tracking_number · carrier | date · varchar · varchar | NC orders |
| refusal_reason · created_by · created_at | text · text · timestamptz |   |

### claim_line_return

| Column | Type | Notes |
| --- | --- | --- |
| id · claim_line_id · kind | bigint · bigint · enum | `original` or `rga` (a shipped part brought back, D11) |
| rma_number · label_file · tracking_number · carrier | varchar · file id · varchar · varchar | RMA = claim + line (§10.1.1) p.89; `-R1` suffix for an RGA |
| received_at · received_by · location_id | date · user id · int | §9.7.3–4 p.88–89; written by module 8 |
| late · condition | bool · enum | D16; `ok` or `wrong_part` ([Q-106](open-questions.md#Q-106)) |
| voided_at · void_reason | timestamptz · text | Return waived or line cancelled |

### claim_event (extended) and business_day

| Column | Type | Notes |
| --- | --- | --- |
| type | enum | `submitted`, `status_changed`, `edited`, `received`, `order_written`, `order_confirmed`, `order_refused`, `comment`, `migrated` |
| from_status · to_status · field · old_value · new_value · reason | text | D12 |
| actor · at | text · timestamptz | Insert only: the app role has no UPDATE or DELETE on the table |
| business_day(day, is_business) | date · bool | Filled years ahead from the calendar AprilAire confirms (Q-40); `add_business_days(d, n)` reads it |

5 · Jobs

## The function and the three background parts

```
transition(line_id, to, cause, actor, reason):
  line = SELECT … FROM claim_line WHERE id = line_id FOR UPDATE
  rule = RULES[(line.status, to, cause)]       -- section 3; none → 409
  if rule.manual: require role in (TSA, BSMA, RP_ADMIN) and reason  -- D9
  apply rule.guard(line)                        -- e.g. receipt date <= due date
  UPDATE claim_line SET status = to, status_at = now(), status_by = actor,
         version = version + 1 …
  INSERT claim_event(type = status_changed, from, to, actor, reason)
  for job in rule.effects(line): INSERT outbox(job)   -- credit, nc_order, label, e-mail
  -- caller's transaction commits; workers pick the outbox rows afterwards

due_date_job():                                  -- 01:00 US Central, D6
  for line in claim_line WHERE status IN (credit_pending_return, part_sent_return_required)
                         AND return_due_date < today()
                         AND no receipt with received_at <= return_due_date:
     transition(line, overdue_target(line), cause = due_date, actor = 'job:due-date')
  send reminders for lines whose due date is 15 or 5 business days away   -- Q-105

erp_feed_reader():                               -- every 15 min, source per Q-36
  for row in new ERP rows since last cursor:
     order = claim_line_order by (claim, line, kind, seq)
     update order: state, numbers, ship date, tracking, refusal reason
     if credit confirmed      → transition(line, closed)            -- T11
     if NC shipped, no return → transition(line, closed)            -- T8
     if NC shipped, return    → move return_due_date to ship date   -- D5
     if refused               → set erp_attention = refused          -- D8

outbox worker:                                   -- retries 1, 5, 30 min, 2 h, 12 h
  write order header + line to the ERP tables, keyed by (claim, line, kind, seq)
  on success: order.state = written; T4 / T7 if pending
  after last retry: order.state = error; erp_attention = error
```

6 · Edit rules

## What a change does, by stage

The API works out the effects before saving and the form shows them ("this will reverse credit 4471 and send a new one"); the user confirms and the edit and its orders are saved together.

| Field | Nothing sent yet | Credit sent | Part shipped | Closed 8.7 · 8.8 · 8.9 |
| --- | --- | --- | --- | --- |
| Part, model, serial, product line | Save; re-run submit checks; may become Rejected; Not Eligible row moves to the new serial | Debit + new credit (§9.6.2.2.3.1) | RGA + new NC order (§9.6.2.2.3.2); original clock keeps running | Record only |
| Reason code, install date | Save; re-run checks | Record only | Record only | Record only |
| Customer number, address, location | Save; re-run claim type and return; new label if the address changed | Debit to the old customer + credit to the new one | Record only; warning | Record only |
| Debit memo, invoice number, submitter | Save | Save; not resent | Save | Record only |
| Return Required | D14 · M4 · TSA, BSMA, RP Admin |   |   |   |
| Claim Status | M1–M6 only (D9) |   |   |   |
| Price Adjustment | – | Adjustment order (D15), credit lines only |   |   |
| Cancel | Cancelled | Debit, then cancelled | RGA unless waived, then cancelled | Not allowed; use a Price Adjustment |
| Who |   |   |   |   |
| Customers | Rejected lines and 8.4 lines before receipt: part, model, serial, reason, install date, debit memo, invoice, address ([Q-100](open-questions.md#Q-100)) | – | – | – |
| TS, BSM | All product fields | Product fields | Product fields | Record only |
| TSA, BSMA, RP Admin | Everything, incl. status, return, price, cancel, customer number |   |   |   |
| RP Inspector, Engineer | Inspection Notes, True Warranty Cost (§9.3.2.2) p.86; anything more: [Q-54](open-questions.md#Q-54) |   |   |   |

7 · Flows

## Step by step, with the calls

<a id="flows"></a>
<a id="S1"></a>
S1

### Credit, nothing to return

Business customer, a filter part, Credit Claim

1. WW

   Submit: line 000 accepted (T1); credit order queued in the same transaction
2. job

   Outbox worker writes order header and line to the ERP, key C900612345-000-credit-1
3. WW

   Order written: line to credit_submitted (T4)
4. ERP

   Credit number appears in the ERP
5. WW

   Feed reader: credit number stored, line closed (T11)
6. mail

   E-mail: credit posted (Q-105)

**Closed** with the credit number on the line.

<a id="S2"></a>
S2

### Credit, part comes back in time

Whole unit, return required

1. WW

   Submit: accepted, credit_pending_return (T3); RMA C900612345-000; due date = acceptance + 45 business days
2. job

   Label job: return label stored on the line
3. mail

   Reminders at 15 and 5 business days before the due date (Q-105)
4. ext

   Part arrives on day 30; RP Receiving ticks it (module 8)
5. WW

   Receipt dated before the due date: credit job queued; written → credit_submitted (T5)
6. WW

   Feed: credit number → closed (T11)

**Closed** ; the return is on the timeline with date and location.

<a id="S3"></a>
S3

### Credit, part never comes

After S2's acceptance, nothing arrives

1. job

   Night after day 45: due-date job moves the line to closed_credit_denied (T6); label voided
2. mail

   E-mail to the customer
3. ext

   Day 52: the part turns up; Receiving records it, late = true (D16)
4. user

   TSA reviews the exceptions list, gives the credit: M2 with a reason
5. WW

   Credit job → credit_submitted → closed

**Credit given late** , every step on the timeline.

<a id="S4"></a>
S4

### Part Claim with a return

DUC, a failed control board, return required

1. WW

   Submit: accepted; NC order queued
2. job

   Order written → part_sent_return_required (T7); due date from the order date
3. ERP

   Ship date and tracking appear
4. WW

   Feed: tracking stored; due date moved to ship date + 45 business days (D5)
5. ext

   Old board arrives on day 20; Receiving ticks it
6. WW

   Closed (T9)

**Closed** : replacement sent, old part back.

<a id="S5"></a>
S5

### Part not returned

After S4's shipment, nothing arrives

1. job

   Night after day 45: part_not_returned_charged (T10)
2. job

   Charge order queued (Q-06)
3. mail

   E-mail: charged for part, shipping and handling

**8.7** ; M3 can reverse it.

<a id="S6"></a>
S6

### Wrong part on a credited line

TS notices line 001 had the wrong part number, credit already sent

1. user

   Edits the part
2. WW

   edit-preview: will reverse credit 4471 and send a new credit
3. user

   Confirms
4. WW

   One transaction: line saved, debit order (reverses 4471) and new credit order queued, edit event with old and new part
5. job

   Both orders written
6. WW

   Feed confirms the new credit → closed

**Corrected** ; the first credit is never changed, only reversed.

<a id="S7"></a>
S7

### Wrong replacement shipped

Line in 8.6, the customer got the wrong part

1. user

   TS changes the part
2. WW

   RGA return record with its own label for the shipped part; new NC order
3. WW

   Original return clock keeps running for the old part

**Two returns expected** , one new shipment.

<a id="S8"></a>
S8

### The ERP refuses a credit

Customer number closed in the ERP

1. ERP

   Refusal with reason
2. WW

   Feed: order refused; line flagged erp_attention = refused (D8); status unchanged
3. user

   TSA opens the exceptions list, corrects the customer number
4. WW

   No credit was given, so nothing to reverse; new credit order queued

**Resent** , or cancelled with a reason.

<a id="S9"></a>
S9

### Override of a rejected line

Part missing from the warranty list by mistake

1. user

   TSA: M1 Rejected → Accepted, reason "part list error, ticket 112"
2. WW

   Same effects as an acceptance: orders, label, Not Eligible row

**Accepted** by override, visible on the timeline.

<a id="S10"></a>
S10

### Customer edits a line waiting for its part

Credit line in 8.4, wrong serial typed

1. user

   Customer edits the serial
2. WW

   Submit checks run again on the line: still passes
3. WW

   Not Eligible row moves to the new serial; edit event saved

**Still 8.4** , clock unchanged.

8 · API

## Endpoints

Same conventions as the Submit Claim endpoints: JSON, `If-Match` with the row version on every change, `409` on a stale version or a move not allowed.

| Method and path | Who | Does |
| --- | --- | --- |
| GET /api/claims/{id} | scope | Lines with status, label for 8.3, due date, orders, returns, and `allowed_actions` per line, worked out by the API |
| GET /api/claims?line_status=… | scope | Search (§9.3.1.14, §9.4.12) p.86–87; D17 |
| POST /api/claims/{id}/lines/{n}/edit-preview | editors | Effects of an edit (section 6) without saving |
| PATCH /api/claims/{id}/lines/{n} | editors | Saves the edit and its orders in one transaction |
| POST /api/claim-lines/{id}/status | TSA, BSMA, RP Admin | `{to, reason}`: M1–M3 |
| POST /api/claim-lines/{id}/return-required | TSA, BSMA, RP Admin | `{value, reason}`: D14, M4 |
| POST /api/claim-lines/{id}/price-adjustments | TSA, BSMA, RP Admin | `{amount, reason}`: D15 |
| POST /api/claim-lines/{id}/cancel · POST /api/claims/{id}/cancel | TSA, BSMA, RP Admin; customers for rejected lines | M5, D13 |
| POST /api/claims/{id}/unsubmit | TSA, RP Admin | M6 |
| GET /api/claims/{id}/timeline | internal | Events, newest first (§15.1) p.100 |
| GET /api/exceptions | TSA, BSMA, RP Admin | Lines with `erp_attention`, late or wrong-part returns |
| POST /api/claim-lines/{id}/receipt | RP Receiving, RP Admin | Module 8; calls T5, T9 or T12 |

9 · Security

## Controls

| Risk | Control |
| --- | --- |
| A customer edits or reads another customer's claim | Every query filtered by the customer numbers of the session; ids alone never give access |
| A status set by the browser | No endpoint takes a status except the manual one, which checks role, move and reason; the trigger of D2 blocks direct updates |
| Background work started from outside | Jobs and workers have no HTTP endpoint; ERP credentials exist only in the worker process |
| A credit sent twice | Unique key per order sent to the ERP; retries reuse it |
| History changed afterwards | `claim_event` insert only; database role without UPDATE or DELETE |
| Two editors at once | Row version on the line; the second save gets `409` |

10 · WW 1.0 code

## What it does today, and what is wrong with it

| Topic | WW 1.0 | Where |
| --- | --- | --- |
| Values | `AUTHORIZED`, `ProductReturnExpected`, `DOWNLOADED`, `APPROVED`, `DECLINED`, `NOCREDIT`, on the claim only | Warranty/API/Helpers/WarrantyHelper.cs:5-18 |
| Submit | Parts claim: `ProductReturnExpected` if any line needs a return, else `AUTHORIZED`; dehumidifier claim also `NOCREDIT` | Customer/Claim.aspx.cs:525, 542 |
| Check-in | Sets `AUTHORIZED` or `NOCREDIT` without checking the current status; writes the staging header | Administrative/PoynetteCheckIn.aspx.cs:133-163 |
| Push to AS400 | Copies staging headers with `AUTHORIZED` to the AS400 database | Warranty/WarrantyAS400/SendAuthorizedOrders.aspx.cs:20-41 |
| Pull from AS400 | Reads `approved` / `declined` rows dated today (UTC) and writes the raw string on the claim | Warranty/WarrantyAS400/WarrantyAS400.aspx.cs:37-94 |
| Manual change | CMS widget: claim number + any of the 6 values | Warranty/WarrantyAS400/UpdateClaimsManually.ascx.cs:57-103 |
| Engineer review | Test results, test date and notes per line; no effect on status | Administrative/EngineerReview.aspx.cs:80-151 |
| Open list | Claims not `APPROVED`, `DECLINED` or `DOWNLOADED`; no status filter | Administrative/ViewOpenclaims.aspx.cs:88-91 |
| Timers, history | None. No status dates, no actor | – |

### Faults

| # | Fault | Where | In WW 2.0 |
| --- | --- | --- | --- |
| F1 | The AS400 push and pull pages need no login; anyone can trigger a transfer or a full re-publish (`?type=all`) | WarrantyAS400.aspx.cs:24-28 · SendAuthorizedOrders.aspx.cs:15-18 | No HTTP endpoint for jobs |
| F2 | Anonymous pages delete all claims or export them; exports with personal data sit in `/CSVs/` under the web root | Warranty/DatabaseMigrate/Delete.aspx.cs:18-75 · Models.cs:26-35 | Not carried over |
| F3 | An order is marked sent even when its insert failed; failed lines only logged | SendAuthorizedOrders.aspx.cs:30-35 | Outbox with retries, D8 |
| F4 | The pull only sees rows dated today in UTC; a missed run loses decisions | WarrantyAS400.aspx.cs:37-48 | Cursor-based feed |
| F5 | The pull overwrites any status, stores the raw ERP string (3 claims "Approved"), compared case-sensitively elsewhere | WarrantyAS400.aspx.cs:71, 82 | Enum; only T8, T11 |
| F6 | Manual widget: no role check in code, query built from typed input, edits a random content version, no record | UpdateClaimsManually.ascx.cs:53-103 | M1–M6 with role and reason |
| F7 | Choosing `AUTHORIZED` by hand overwrites the counted quantities with the expected ones | UpdateClaimsManually.ascx.cs:237-257 | Receipts never overwritten |
| F8 | Check-in: no status guard, no transaction, quantity as unchecked text; NOCREDIT comes from a hidden form field | PoynetteCheckIn.aspx.cs:115-183, 750-761 | Module 8; server decides |
| F9 | `NOCREDIT` never reaches AS400 and never leaves the open list | SendAuthorizedOrders.aspx.cs:22 · ViewOpenclaims.aspx.cs:88-91 | D18 |
| F10 | Return Required recomputed on every view, in 5 copies; a rule or serial change alters old claims; `Contains("can")` as the Canada test | PoynetteCheckIn.aspx.cs:728-808 · EngineerReview.aspx.cs:415-479 · ViewOpenclaims.aspx.cs:566-630 | Stored once (Submit C12), D14 |
| F11 | A header already in the AS400 staging table is never updated: a later send is skipped, so the new status and the lines never reach AS400 | Warranty/API/Helpers/AS400Helper.cs:28-31, 64-68 · Administrative/PoynetteCheckIn.aspx.cs:161-163 | One order row per action |
| F12 | No transaction: the header and each line are saved separately and a failed line is only logged, so AS400 can get a header with some lines missing, and a retry skips the claim because the header exists | AS400Helper.cs:59-60, 95-115 | Single transaction + outbox |
| F13 | One shared Notes field for admin and warehouse, last write wins | ViewOpenclaims.aspx.cs:495-510 · PoynetteCheckIn.aspx.cs:89-103 | Timeline comments (§15.1) |
| F14 | Engineer review crashes on an empty test date; no reviewer recorded | EngineerReview.aspx.cs:88-92 | Q-54 |
| F15 | The decision e-mail is commented out; its template is placeholder text | WarrantyAS400.aspx.cs:73, 158 | [Q-105](open-questions.md#Q-105) |
| F16 | SMTP credentials in plain text | web.config:38-41 | Secrets store |

11 · Migration

## Old claim status to new line status

Every line takes its claim's status. The proposal answers [Q-50](open-questions.md#Q-50). Return Required and the no-credit flag are computed once at migration with the WW 1.0 rules and then frozen.

| WW 1.0 | Share in export | WW 2.0 |
| --- | --- | --- |
| `APPROVED`, `Approved` | 64.3% | closed; credit number from AS400 if available |
| `AUTHORIZED` | 28.4% | In the AS400 database: credit_submitted, waiting for the feed. Not there: review list, an administrator decides whether to send |
| `ProductReturnExpected` | 6.2% | Lines needing a return: credit_pending_return, due date = migration day + 45 business days, lines older than a year on the review list. Other lines of the claim: review list (WW 1.0 held them back) |
| `DECLINED` | 0.8% | closed, `close_reason = migrated_declined`, no credit |
| `NOCREDIT` | 0.3% | closed, `close_reason = no_credit` |
| `DOWNLOADED` | 0 | credit_submitted |
| empty or unknown | 1 claim | Review list |

Each migrated line gets one `migrated` event with the old status and the dates WW 1.0 has; there is no older history. Received quantity, test results, test date and notes go along. For claims before about May 2017 the received quantity does not mean "credited". The export in the repository covers only March 2016 to September 2017; migration needs a fresh export and the AS400 header status to compare against. Duplicate claim numbers: Submit Claim Tech Spec, section 11.

12 · Spec mapping

## Where each part of the spec lands

| Spec | Here |
| --- | --- |
| §8 items 1–2 p.76 | D1, `claim_line.status` |
| §8.1, §8.2 | Submit Claim Tech Spec, section 5; T1, T2 |
| §8.3 | D1 label |
| §8.4–§8.9, Fig. 17 p.76–79 | Section 3, T3–T11 |
| §9.2.1.3 p.82–84 | `GET /api/claims/{id}`, order and return tables |
| §9.3.1.14–15, §9.4.12–13 | D17, search |
| §9.6.1–9.6.2 p.87 | Section 6, D10, D11 |
| §9.6.3–9.6.4 p.87–88 | Edit endpoints; section 6; D9, D13–D15 |
| §9.7 p.88 | Module 8; calls T5, T9, T12 |
| §10.1, §10.2.1 p.89 | `claim_line_return`; T10 |
| §11, §12 p.90 | `claim_line_order`, outbox, feed (module 9) |
| §13.9.2 p.98 | Submit transaction; voided by D13 and serial edits |
| §15.2 p.100–101 | `claim_event`, D12 |

13 · Readings

## Where the text is wrong or unclear, and how we read it

| # | Text | Our reading |
| --- | --- | --- |
| R1 | "as defined in section 0" followed by a separate item with the title, in 8.5.3, 8.6.2, 8.7.3, 8.8.1, 8.8.4, 9.6.2.2.3.2 and others p.77–88 | One sentence each, pointing to §11 or §12 |
| R2 | 9.2.1.3.4 Part Return Date shows a Word error ("reference source not found") p.82 | The receipt date of §9.7.4 |
| R3 | 9.6.2.2.1 "8.8 Closed or 8.8.5" p.87 | 8.8 Closed or 8.9 Closed – Credit Denied |
| R4 | 9.6.2.1 lists eight editors p.87 | Six groups: TS, TSA, BSM, BSMA, RP Inspector, RP Engineer; plus RP Admin (§4.2.11.1) p.51 |
| R5 | 8.2.1 "Authorized a Claim Requirements" p.76 | The 8.1 Accepted checks |
| R6 | 8.8.3 return received within 45 business days, with no "if required" p.78 | Applies only when Return Required = Yes |
| R7 | 8.5.3 and 8.8.4 state the same condition p.77–78 | 8.5 = credit written; Closed = credit confirmed (D7) |
| R8 | 8.7.5 "45 days"; Fig. 17 "< 45"; elsewhere "within 45 business days" | 45 business days, day 45 counts (D5) |
| R9 | "Approved" in 8.1.4 and 13.9.2.2.3 p.76, 98 | Accepted or any later status except Cancelled |
| R10 | Return Required has five names (7.2.9.10, 8.4.2, 8.5.2, 9.6.4.13, Fig. 17) | One field, `return_required` |
| R11 | "Part Order", "Parts Order", "Part Claim", "credit Claims" | Part Claim and Credit Claim (§7.2.8.2) |
| R12 | 9.7.2 "Customer Number – Line item level" p.88 | Claim number and line, the RMA key |
| R13 | Fig. 17: a "No" label on the arrow into the 8.6 decision | The decision's No goes to 8.7, its Yes to Closed |
| R14 | 15.2.1 "Figure 17" numbered like a requirement; 15.2.2.2 records orders only for 8.6 p.100 | Reference only; every order and credit is recorded |
| R15 | §9.6 is titled "Override, Modify, Adjust" but defines no override | Override = manual status change; adjust = Price Adjustment |
| R16 | 10.2.1 "If a part claim is not received" p.89 | If the old part of a Part Claim is not received |
| R17 | 9.1.4.1 "accepted or beyond" opens the detail view p.81 | Any submitted claim; rejected lines there get "Edit and resubmit" |
| R18 | 9.6.4.4 "Location" p.88 | The claim's ship-to location, not the return location of §9.7.3 |

14 · Open points

## Questions already asked, and new ones proposed

### Already in Open Questions

[Q-06](open-questions.md#Q-06) charge for a part not returned · [Q-13](open-questions.md#Q-13) dehumidifier return notice · [Q-36](open-questions.md#Q-36) what WW 2.0 learns from the ERP · [Q-37](open-questions.md#Q-37) the PO system and pricing · [Q-40](open-questions.md#Q-40) 45 business days and holidays · [Q-41](open-questions.md#Q-41) claim status, Cancelled, Awaiting Return · [Q-42](open-questions.md#Q-42) corrections automatic or by the order desk · [Q-43](open-questions.md#Q-43) part cost and charges · [Q-50](open-questions.md#Q-50) WW 1.0 statuses · [Q-54](open-questions.md#Q-54) RP Inspector editing · [Q-55](open-questions.md#Q-55) RP Receiving editing · [Q-62](open-questions.md#Q-62) authorization after a rejected or deleted claim · [Q-80](open-questions.md#Q-80) "Do not issue credit" · [Q-81](open-questions.md#Q-81) return or scrap for authorized units · [Q-83](open-questions.md#Q-83) overridden authorization and claim checks · [Q-87](open-questions.md#Q-87), [Q-89](open-questions.md#Q-89) from the [Submit Claim Tech Spec](submit-claim.md)

### Proposed on this page, now in Open Questions

| # | Question | Severity | Our proposal |
| --- | --- | --- | --- |
| [Q-95](open-questions.md#Q-95) | When does the 45-business-day clock start, and is a part received on day 45 in time? §10.2.1 starts it at "sending out the part" for Part Claims p.89; for Credit Claims no start is given. | High | Credit: at acceptance, when the label is issued. Part: at the ERP ship date. Day 45 counts; the receipt date is the day Receiving ticks it. |
| [Q-96](open-questions.md#Q-96) | What moves a line to Closed after the credit is sent, and after a replacement ships with no return? 8.5.3 and 8.8.4 state the same condition p.77–78. | High | Closed when the ERP returns the credit number, or the ship date for a part. Until then 8.5, or "order placed". |
| [Q-97](open-questions.md#Q-97) | What happens when the ERP or the order desk refuses a credit or a no-charge order, or the order cannot be written? WW 1.0 gets "Declined" back; §8 has no such outcome. | High | The line keeps its status, is flagged with the reason and listed for TSA, BSMA and RP Admin, who fix and resend or cancel. |
| [Q-98](open-questions.md#Q-98) | "Modify Claim Status" (§9.6.4.12) p.88: which changes are allowed, by whom, and do they place orders? | High | Only: Rejected → Accepted, Credit Denied → Credit Submitted, Charged → Closed, return waived, Cancel. TSA, BSMA, RP Admin, with a reason. A change that implies an order places it. |
| [Q-99](open-questions.md#Q-99) | Which edits after a credit or a shipment trigger a correction? §9.6.2.2.3 covers only a changed part, and Part Number is not on the §9.6.4 list p.87–88. | High | Part, model or serial: debit and new credit, or RGA and new NC order. Customer number: debit and credit to the new customer. Closed lines: record only. Add Part Number to §9.6.4. |
| [Q-100](open-questions.md#Q-100) | What may a customer change after Submit (§9.6.1) p.87? The field list in §9.6.4 is for internal users. | High | Rejected lines, and credit lines still waiting for their part: part, model, serial, reason, install date, debit memo, invoice, address. Changes are checked again. Never status, return, customer number, claim type or price. |
| [Q-101](open-questions.md#Q-101) | What does "Cancel Claim" (§9.6.4.18) do to credits, shipped parts, the Not Eligible list and the authorization? | Medium | Per line or whole claim. Nothing sent: cancelled. Credit sent: debit. Part shipped: RGA unless waived. Not Eligible row voided, authorization released. Not on closed lines. |
| [Q-102](open-questions.md#Q-102) | What happens when Return Required is changed after acceptance (§9.6.4.13)? | Medium | Yes → No: the credit goes out, or a part line closes; label voided. No → Yes: the line waits for the part, clock from the change. TSA, BSMA, RP Admin, with a reason. |
| [Q-103](open-questions.md#Q-103) | What is "Claim Amount – Price Adjustment" (§9.6.4.17)? §7 has no amount and the ERP prices credits (§11.4) p.90. | Medium | An extra credit or debit on a credit line, with a reason, sent to the ERP as its own line; allowed on closed lines. |
| [Q-104](open-questions.md#Q-104) | A part arrives after the line moved to 8.7 or 8.9. Is the charge dropped or the credit given? | Medium | Receiving records it as late; the status stays; an administrator decides and the change goes on the timeline. |
| [Q-105](open-questions.md#Q-105) | Which status e-mails does the customer get? §14 has none after Submit; WW 1.0 sends a receipt notice only. | Medium | Return reminders 15 and 5 business days before the due date; part shipped with tracking; credit posted; line moved to 8.7 or 8.9. |
| [Q-106](open-questions.md#Q-106) | Does receiving the part release the credit by itself, even if the wrong part came back? | Medium | Yes, unless Receiving marks "wrong part", which holds the credit and lists the line for an administrator. |
| [Q-109](open-questions.md#Q-109) | If part lines get a quantity ([Q-87](open-questions.md#Q-87)), what happens when only some units come back? | Medium | Credit or no charge for the units received; the missing ones are denied or charged at the due date. |
| [Q-107](open-questions.md#Q-107) | Should every edit appear on the timeline with a reason? §15.2 lists status events only p.100. | Low | Every edit with old and new value, user and time; a reason required for status, return, price, cancel and unsubmit. |
| [Q-108](open-questions.md#Q-108) | When may a submitted claim be set back to Unsubmitted (§9.6.4.14)? | Low | Only while no line has an order; TSA or RP Admin; the authorization is released. |
| [Q-110](open-questions.md#Q-110) | Can a rejected line stay rejected for ever? Fig. 17 has no exit except resubmitting. | Low | No automatic expiry; the submitter or an internal editor can cancel it. |

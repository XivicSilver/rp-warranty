<!-- Generated on 2026-12-10 from artifacts/ww2-credits-tech.html (published page: https://claude.ai/artifact/3bUUobXoZ3YkZP3jX3rR1t). -->

Web Warranty 2.0 · module 9 · spec §11, §12 · technical

# Credits and no-charge orders: how they are built

Every order is a `claim_line_order` row, queued by `transition()` in the same transaction as the status change. One worker writes it into the AS400 order tables, header and line together, under a key that cannot be sent twice. A feed reader brings back numbers, dates, amounts and tracking, and calls `transition()` again. The part to ship is resolved against the parts list, following obsolete parts to their replacement. This page holds the decisions, the order life cycle, the tables and the contract with AS400, the jobs, the flows, the endpoints, what the WW 1.0 code does today and how its orders move over. The plain-language version is [Warranty 2.0 Credits and Orders](credits-and-orders-functional.md). Statuses and the outbox are in the [Claim Processing Tech Spec](claim-processing.md); receipts in the [Returns Tech Spec](returns.md).

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code: aprilaire-warranty-old/Website, paths below are relative to it · Prepared 2026-12-02 · Draft, local

1 · Decisions

## What the spec fixes and what we propose

| # | Decision | Status |
| --- | --- | --- |
| OD1 | One order per action. Every credit, no-charge order, debit, charge, charge reversal and adjustment is one `claim_line_order` row and one AS400 order: one header with one line. Its key is the claim number, the line, a kind code and a sequence, e.g. `C900612346-002-CR1`, `-NC1`, `-DB1`, `-CH1`, `-CV1`, `-AD1`. A key is never reused. Credits per line: §11.2 p.90. See [Q-120](open-questions.md#Q-120). | Spec key: Proposed |
| OD2 | When an order is queued. Credit: at acceptance when no return is needed (T4), or at a receipt in time (T5). No-charge order: at acceptance of every Part Claim line, with or without a return (§12.1) p.90. Debit, charge, reversal, adjustment: by the moves in Claim Processing (D11, D13, T10, M2, M3) and by price adjustments. Always in the same transaction as the status change, through the outbox. | Spec |
| OD3 | The "Order Header Table" and "Order Line Table" (§11.5–11.6, §12.4–12.5) p.90 are the tables the AS400 order job already reads. WW 2.0 writes the same columns as WW 1.0 plus the new ones of section 4: order key, order type, claim line, debit memo on the line, brand, ship-to and ship method. AprilAire IT owns the job and must accept the new columns ([Q-39](open-questions.md#Q-39)) and the 10-character claim number ([Q-20](open-questions.md#Q-20)). | Our reading |
| OD4 | WW 2.0 sends no price for credits and no-charge orders. AS400 prices the credit at the customer's price on the day it enters it (§11.4) p.90, and the feed returns the amount, stored as `erp_amount` for display. Only adjustments and charges carry an amount from WW 2.0 ([Q-103](open-questions.md#Q-103), [Q-06](open-questions.md#Q-06)). No price in AS400 for an old part: the order desk prices it by hand. See [Q-127](open-questions.md#Q-127), [Q-37](open-questions.md#Q-37). | Spec |
| OD5 | The part to ship is resolved by `resolve_part()` against the parts list (§13.5.1.6–7) p.95: Active ships as is; Obsolete ships its Replacement Part #, followed up to 5 steps. A loop, a missing replacement or no active part leaves the order `held`, the line flagged `erp_attention = no_part`, until TSA or RP Admin picks a part with a reason. Resolution runs at submit, to show the substitution notice (§7.2.9.15.2) p.74, and again when the order is queued. See [Q-122](open-questions.md#Q-122). | Spec chain: Proposed |
| OD6 | After a substitution, the line keeps the claimed part, the return (RMA) is for the claimed part, and the order stores both `claimed_part_number` and `ship_part_number`. A charge for a part not returned (8.7) uses the part shipped. See [Q-126](open-questions.md#Q-126). | Proposed |
| OD7 | Ship-to of a no-charge order: a copy of the claim's address when the order is queued. Business customer: the AS400 ship-to code (SHADDR) chosen on the claim. Homeowner and installer: their validated address and the customer number from the registration script (§5.1.2.4.1.1) p.54, [Q-19](open-questions.md#Q-19). TS, TSA, BSM, BSMA and RP Admin can change it, with a reason, while the order is `queued` or `held`. The claim contact gets an e-mail when it changes. See [Q-121](open-questions.md#Q-121). | Proposed |
| OD8 | Ship method on the no-charge order: `standard` by default, `expedited` chosen by TS or TSA with a reason, `freight` for whole units (Model # = Part #, §7.2.9.6.1.2) p.72. Outside the US the order carries the country and `international = true` for the order desk (§12.3.2) p.90, [Q-38](open-questions.md#Q-38). The warehouse picks the carrier. See [Q-123](open-questions.md#Q-123). | Proposed |
| OD9 | Debit memo: entered once per claim and copied to each line ([Q-57](open-questions.md#Q-57)), then copied to every order of the line, header and line (§11.6.1, §12.5.1) p.90. Optional. Capped at 25 characters at submit, the size of the AS400 column; 7 WW 1.0 claims exceed it. The repeat warning is Submit's ([Q-28](open-questions.md#Q-28)). | Spec cap: Proposed |
| OD10 | Quantity on the order line: the line's quantity, 1 while lines have none ([Q-87](open-questions.md#Q-87)). For a credit after a return, the units received ([Q-109](open-questions.md#Q-109)). An order with quantity 0 is never written (WW 1.0 F3). | Proposed |
| OD11 | The feed reader reads a read-only view from AS400 every 15 minutes, by a change sequence, not by date ([Q-36](open-questions.md#Q-36)). Rows are matched by order key. Posted credit → `confirmed`, T11. Shipped no-charge order → `confirmed`; no return: T8; return: the due date runs from the ship date (Claim Processing D5). Refused → D8. Rows with an unknown key are logged and skipped. | Proposed |
| OD12 | Numbers stored and shown (§9.2.1.3.5–6) p.82–84. Credit: credit date, PO/credit number, RP invoice number. Part: ship date, invoice number, carrier, tracking number. Plus the AS400 order number and `erp_amount` for internal users. Customers see the amount only if AprilAire agrees ([Q-128](open-questions.md#Q-128)). Names: R4. | Spec |
| OD13 | "Modify Invoice Number" and "Modify Debit Memo Number" (§9.6.4.15–16) p.88: TSA, BSMA and RP Admin, with a reason. A number edited by hand goes into `manual_fields`, and the feed no longer overwrites it. A debit memo changed after the order is written is recorded only; the exceptions list tells the order desk. | Spec rule: Proposed |
| OD14 | Every order carries the line's brand. All brands go to the same order tables unless AprilAire names a different company or division code. See [Q-125](open-questions.md#Q-125). | Proposed |
| OD15 | A part not returned (T10). Business customers: a charge order for part, shipping and handling (§10.2.1) p.89, amounts per [Q-06](open-questions.md#Q-06) and [Q-43](open-questions.md#Q-43). Homeowners: no automatic charge; the line is flagged `erp_attention = charge_decision` and TSA or RP Admin either queue the charge or waive it (M3). See [Q-124](open-questions.md#Q-124). | Proposed |
| OD16 | Order states: `queued`, `held`, `written`, `confirmed`, `refused`, `error`, `cancelled` (section 3). This adds `held` and `cancelled` to the Claim Processing list. | Proposed |
| OD17 | A refused or failed order is never edited and resent. TSA, BSMA or RP Admin correct the claim (customer number, ship-to, part) and resend: a new row with the next sequence, e.g. `CR2`. The old row stays `refused` or `error`, linked to the new one. Or they cancel the line (Claim Processing M5). | Proposed |
| OD18 | The worker writes header and line in one transaction on the AS400 side. Before inserting, it looks for the order key; if it is there, it marks the order written and stops. A retry can never double an order, and an order can never reach AS400 without its line (WW 1.0 F4, F5). | Proposed |
| OD19 | Status moves wait for the write. A credit line moves to 8.5 when its credit is `written` (T4, T5). A part line with a return moves to 8.6 when its no-charge order is `written` (T7). A part line with no return stays accepted, shown as "order placed", until the ship date (T8). Until the write, the line shows "order waiting". | Spec |
| OD20 | The mailer sends "credit posted" with the credit number, and "part shipped" with the carrier and a tracking link ([Q-105](open-questions.md#Q-105)). The amount is in the e-mail only if customers may see it ([Q-128](open-questions.md#Q-128)). | Proposed |

2 · Components

## Who touches an order

![Diagram](credits-and-orders-diagram-1.png)

The worker and the feed reader run in the worker process next to the API. They have no HTTP endpoint, and the AS400 credentials exist only there. In WW 1.0 the same work is done by two web pages that anyone can open (Claim Processing F1).

3 · Life cycle

## States of an order

The line has its status (Claim Processing). The order has a state of its own. Only the moves below exist.

| From | To | Trigger | Effect on the line |
| --- | --- | --- | --- |
| – | queued | `queue_order()` inside a transition or a manual move | "Order waiting" |
| – | held | No-charge order with no part to ship (OD5) | `erp_attention = no_part`; exceptions list |
| held | queued | TSA or RP Admin picks the part, with a reason | `part_substituted` event, source manual |
| queued | written | Worker writes header and line (OD18) | T4 or T5 → 8.5; T7 → 8.6; part, no return: "order placed" (OD19) |
| queued | error | Last retry fails | `erp_attention = error` (Claim Processing D8) |
| queued held | cancelled | Line cancelled, receipt undone, return waived before the write | The move that caused it decides |
| written | confirmed | Feed: credit posted, or order shipped | T11 Closed; T8 Closed; or the return clock starts at the ship date |
| written | refused | Feed: refused, with a reason | `erp_attention = refused`; status unchanged (D8) |
| refused error | new row queued | Resend (OD17) | Same status; the new order carries on |
| confirmed | stays | A debit or charge reversal points to it (Claim Processing D11) | The reversing order has its own life cycle |

Open states: `queued`, `held`, `written`. A line can have several orders over time; only one credit and one no-charge order may be open at once.

4 · Data

## Tables, and the contract with AS400

Adds to the Claim Processing table `claim_line_order`. Names are proposals. The AS400 side keeps its WW 1.0 table and column names where they exist.

### claim_line_order · columns added by this module

| Column | Type | Notes |
| --- | --- | --- |
| order_key · legacy | varchar(24) · bool | OD1, unique. Migrated orders: `WW1-900012345-1` (section 10) |
| brand · customer_number · ship_to_code | enum · varchar(6) · numeric(4) null | Copies at queue time; `ship_to_code` = AS400 SHADDR |
| debit_memo | varchar(25) null | OD9 |
| claimed_part_number · ship_part_number · substitution | varchar · varchar · jsonb null | OD5, OD6: chain, source (`auto` or `manual`), user, reason |
| ship_to · international · ship_method · ship_method_reason | jsonb · bool · enum · text | No-charge orders: OD7, OD8. `standard`, `expedited`, `freight` |
| erp_amount · credit_date · po_credit_number · rp_invoice_number | numeric(12,2) · date · varchar · varchar | From the feed: OD4, OD12. `rp_invoice_number` replaces `invoice_number` |
| feed_seq · manual_fields | bigint · text[] | OD11, OD13 |
| attempts · last_error · written_at · confirmed_at | int · text · timestamptz · timestamptz | Worker and feed |
| cancelled_at · cancel_reason · resent_as_id | timestamptz · text · bigint null | OD16, OD17 |

### What WW 2.0 writes into the AS400 order tables

| Column | WW 1.0 | WW 2.0 value | Change |
| --- | --- | --- | --- |
| Order header |   |   |   |
| claim_number | varchar(9) | The claim number, e.g. C900612346: 10 characters | widen [Q-20](open-questions.md#Q-20) |
| order_key | – | OD1, unique | new [Q-120](open-questions.md#Q-120) |
| order_type | – | `credit`, `no_charge`, `debit`, `charge`, `charge_reversal`, `adjustment` | new [Q-37](open-questions.md#Q-37) [Q-42](open-questions.md#Q-42) |
| claim_line | – | Three digits, 000–999 | new [Q-39](open-questions.md#Q-39) |
| customer_number · SHADDR | varchar(6) · decimal(4,0) | The claim's customer number and ship-to code | same |
| customer_dm_number | varchar(25) | Debit memo (OD9) | same |
| customer_email_address | varchar(100) | Claim contact e-mail | same |
| date · status | datetime · varchar(50) | Time written; `AUTHORIZED` as the "ready" signal the job already uses | same |
| brand | – | OD14 | new [Q-125](open-questions.md#Q-125) |
| ship_name · ship_address1 · ship_address2 · ship_city · ship_state · ship_zip · ship_country | pickup_* in the staging table only, never copied to AS400 | No-charge orders: the ship-to copy (OD7) | new [Q-121](open-questions.md#Q-121) |
| ship_method · international | – | OD8 | new [Q-123](open-questions.md#Q-123) [Q-38](open-questions.md#Q-38) |
| invoice_number_rp | varchar(8) | Not written: read back from the feed | read |
| Order line |   |   |   |
| claim_number | varchar(9) | As in the header | widen |
| order_key · claim_line | – | As in the header (§11.6.1) p.90 | new [Q-39](open-questions.md#Q-39) |
| item_number | varchar(8) | AS400 part number of the part shipped or credited (WW 1.0 data: 6 characters at most) | same |
| quantity_ordered | decimal(9,0) | OD10, never 0 | same |
| debit_memo | – | §11.6.1–11.6.2, §12.5.1–12.5.2 p.90 | new [Q-39](open-questions.md#Q-39) |
| amount | – | Adjustments and charges only (OD4) | new [Q-103](open-questions.md#Q-103) |

### What WW 2.0 reads back: the result view

| Column | Notes |
| --- | --- |
| order_key | Match key. For migrated orders, the 9-digit claim number (section 10) |
| erp_status | `entered`, `posted` (credit), `shipped` (part), `refused` |
| erp_order_number · po_credit_number · rp_invoice_number | §11.7, §9.2.1.3.5.3, §9.2.1.3.5.5, §9.2.1.3.6.3 p.82–90 |
| credit_date · amount | §9.2.1.3.5.1; amount for OD4 |
| ship_date · carrier · tracking_number | §9.2.1.3.6.1–7 p.84 |
| refusal_reason · change_seq | `change_seq` grows with every change; the reader keeps its cursor (OD11) |

The view is what [Q-36](open-questions.md#Q-36) asks AprilAire IT for. New `claim_event` types: `order_queued`, `order_held`, `order_written`, `order_confirmed`, `order_refused`, `order_error`, `order_cancelled`, `order_resent`, `part_substituted`, `ship_to_changed`, `erp_number_edited`, `charge_decided`.

5 · Jobs

## The two functions and the background parts

```
queue_order(line, kind, amount = null, actor):    -- called by transition() and the manual moves (OD2)
  seq  = 1 + max(seq) of the line's orders of this kind
  key  = claim.number || '-' || lpad(line.line_number, 3, '0') || '-' || code(kind) || seq   -- OD1
  part = line.part_number
  if kind = nc_order:
    part, chain = resolve_part(line.part_number)                                        -- OD5
    if part is none: INSERT order(key, state = held); line.erp_attention = no_part; return
  qty = (kind = credit and line.return_required) ? units_received(line) : line.quantity  -- OD10
  if qty = 0: INSERT claim_event(note, 'no units to order'); return
  ship_to = (kind = nc_order) ? copy(line.ship_to ?? claim_address(line)) : null           -- OD7
  INSERT claim_line_order(key, kind, claimed = line.part_number, ship_part = part, qty,
         debit_memo = line.debit_memo, brand, customer, ship_to_code, ship_to, method, amount, state = queued)
  INSERT outbox(erp_order, order_id); INSERT claim_event(order_queued)

resolve_part(part_number):                        -- §12.2, §13.5.1.6–7
  seen = []; p = part_number
  repeat 5 times:
    row = active parts-list row for p
    if row is none: return none
    if row.part_status = Active: return p, seen
    if row.replacement_part_number is empty or in seen: return none
    seen += p; p = row.replacement_part_number
  return none

order worker (ERP adapter):                       -- retries 1, 5, 30 min, 2 h, 12 h (Claim Processing D8)
  BEGIN (AS400 side)
    if a header with order_key exists: COMMIT; mark written; stop                       -- OD18
    INSERT header(...); INSERT line(...)
  COMMIT
  order.state = written; transition(line, …) for T4, T5, T7                              -- OD19
  after the last retry: order.state = error; line.erp_attention = error

feed reader:                                      -- every 15 min (OD11)
  for row in result_view WHERE change_seq > cursor ORDER BY change_seq:
    order = by order_key; legacy → by claim number; none → log, skip
    copy numbers, dates, amount, tracking, except fields in order.manual_fields             -- OD13
    posted  → confirmed; transition(line, closed)                                          -- T11
    shipped → confirmed; no return: transition(line, closed)                               -- T8
              return: line.return_due_date = business_days(ship_date, 45)                  -- D5
    refused → refused; line.erp_attention = refused                                        -- D8
    cursor = row.change_seq

part not returned (T10):                          -- OD15
  if claim.customer_type = DUC: line.erp_attention = charge_decision                        -- Q-124
  else: queue_order(line, charge, amount = part_cost(ship_part) + shipping + handling)       -- Q-06, Q-43
```

6 · Flows

## Step by step, with the calls

<a id="flows"></a>
<a id="S1"></a>
S1

### Credit, no return

Business customer, water panel, Credit Claim, Return Required = No

1. WW

   Submit: line 002 accepted (T1); queue_order(credit): C900612346-002-CR1, debit memo copied
2. job

   Order worker: key not in AS400; header and line written in one transaction
3. WW

   Order written: line to credit_submitted, 8.5 (T4)
4. ERP

   AS400 prices the credit at the customer's price that day and posts it
5. WW

   Feed: posted, PO/credit number, RP invoice number, credit date, amount; line Closed (T11)
6. mail

   E-mail "credit posted" with the credit number

**Closed** , with the credit number on the line.

<a id="S2"></a>
S2

### Credit after the part comes back

Credit Claim line in 8.4, part received on day 20

1. user

   Receiving ticks the line (Returns RD9)
2. WW

   transition T5; queue_order(credit, qty = units received)
3. job

   Worker writes CR1
4. WW

   Line to 8.5
5. WW

   Feed: posted; line Closed

**Closed** ; the credit counts the units that came back.

<a id="S3"></a>
S3

### Homeowner part, return required

Homeowner, Part Claim, part Active, Return Required = Yes

1. WW

   Submit: accepted; queue_order(nc_order): C900612351-001-NC1, ship-to = homeowner address, standard
2. job

   Worker writes header with the ship-to columns and the line
3. WW

   Order written: line to part_sent_return_required, 8.6 (T7); RMA and label as in Returns
4. ERP

   Warehouse ships
5. WW

   Feed: shipped, ship date, carrier, tracking; return_due_date = ship date + 45 business days
6. mail

   E-mail "part shipped" with a tracking link

**8.6** , return clock running from the ship date.

<a id="S4"></a>
S4

### Obsolete part

Part Claim for humidistat 5711, status Obsolete, replacement 5712

1. WW

   Claim form: resolve_part(5711) = 5712; notice shown to the user (§7.2.9.15.2)
2. WW

   Submit: accepted; queue_order resolves again: still 5712
3. job

   Worker writes NC1 with item 5712; claimed part 5711 kept on the order
4. WW

   Return expected for 5711 under the line's RMA (OD6)

**5712 ships** ; 5711 comes back.

<a id="S5"></a>
S5

### Replacement chain ends nowhere

Part A obsolete → B obsolete → no replacement

1. WW

   queue_order: resolve_part returns none; order held; erp_attention = no_part
2. user

   TSA opens the exceptions list, picks part C with a reason
3. WW

   Order queued with substitution source manual; event part_substituted
4. job

   Worker writes NC1

**Sent** , one day late, with the reason on the timeline.

<a id="S6"></a>
S6

### AS400 refuses a credit

Customer number closed in AS400

1. ERP

   Order refused with a reason
2. WW

   Feed: CR1 refused; line keeps 8.5; erp_attention = refused (D8)
3. user

   TSA corrects the customer number on the claim, presses resend
4. WW

   CR2 queued; CR1 stays refused, linked to CR2
5. job

   Worker writes CR2; feed: posted

**Closed** , with both orders in the history.

<a id="S7"></a>
S7

### Price adjustment

Closed credit line; AprilAire agrees to add $12.50

1. user

   TSA: adjustment {amount 12.50, reason}
2. WW

   queue_order(adjustment): AD1 with amount
3. job

   Worker writes AD1
4. WW

   Feed: posted; adjustment shown on the line

**Still Closed** , with the extra credit next to the first one.

<a id="S8"></a>
S8

### Shipping to Canada

Part Claim, homeowner in Ontario

1. WW

   Submit: Return Required = No (outside the US, §7.2.9.10.2)
2. WW

   queue_order: ship_country = CA, international = true
3. job

   Worker writes NC1
4. ERP

   Order desk handles the export paperwork; warehouse ships
5. WW

   Feed: shipped; no return, line Closed (T8)

**Closed** at the ship date.

<a id="S9"></a>
S9

### Wrong part found after the credit

Credit CR1 posted for the wrong part number

1. user

   TSA corrects the part number (Claim Processing D10)
2. WW

   DB1 queued, reversing CR1; CR2 queued for the right part (D11)
3. job

   Worker writes DB1, then CR2
4. WW

   Feed: both posted

**Closed** ; three orders, net one correct credit.

<a id="S10"></a>
S10

### Homeowner part not returned

Line in 8.6, day 45 passed with no receipt

1. job

   Due-date job: T10 to 8.7
2. WW

   Homeowner: no charge order; erp_attention = charge_decision (OD15)
3. user

   TSA calls the homeowner and waives the charge, with a reason (M3)
4. WW

   Line Closed; charge_decided event

**Closed** , no invoice sent to a consumer by surprise.

7 · API

## Endpoints

Same conventions as the other modules: JSON, `If-Match` with the row version on every change, `409` on a stale version or a move that is not allowed. There is no endpoint that writes to AS400; only the worker does.

| Method and path | Who | Does |
| --- | --- | --- |
| GET /api/claims/{id}/orders | scope | Orders per line with the numbers of OD12 (§9.2.1.3.5–6) p.82–84. External users: no order key, no AS400 order number; amount per [Q-128](open-questions.md#Q-128) |
| GET /api/orders/{key} | internal | Order, its history and the payload written to AS400 |
| GET /api/orders/exceptions?reason= | TSA, BSMA, RP Admin | `refused`, `error`, `no_part`, `charge_decision` |
| PATCH /api/claim-lines/{id}/ship-to | TS, TSA, BSM, BSMA, RP Admin | `{ship_to \| ship_to_code, ship_method, reason}` while the order is queued or held (OD7, OD8) |
| POST /api/claim-lines/{id}/ship-part | TSA, RP Admin | `{part_number, reason}` for a held order (OD5) |
| POST /api/orders/{key}/resend | TSA, BSMA, RP Admin | `{reason}` after the claim is corrected: OD17 |
| PATCH /api/orders/{key}/numbers | TSA, BSMA, RP Admin | `{field, value, reason}`: OD13 (§9.6.4.15–16) p.88 |
| POST /api/claim-lines/{id}/adjustments | TSA, BSMA, RP Admin | `{amount, reason}`: an `AD` order (§9.6.4.17), [Q-103](open-questions.md#Q-103) |
| POST /api/claim-lines/{id}/charge-decision | TSA, RP Admin | `{charge \| waive, reason}`: OD15 |

8 · Security

## Controls

| Risk | Control |
| --- | --- |
| A credit sent twice | Unique order key on the AS400 side and a look-up before insert (OD18); retries reuse the key |
| Someone credits an amount to a customer | No endpoint sets a credit price. Amounts exist only on adjustments and charges, by TSA, BSMA or RP Admin, with a reason and an event |
| A replacement part sent to another address | Only internal users change the ship-to, with a reason, before the write; the claim contact gets an e-mail; the event keeps old and new address |
| A customer sees another customer's credits | Orders are filtered by the session's customer numbers; the order key is never an access key |
| AS400 credentials leak, or the database account can do too much | Held only by the worker process, in the secret store. Insert on the two order tables and select on the result view, nothing else (WW 1.0 F10) |
| Feed rows forged or replayed | Read-only account on the view; rows applied only to known keys, in `change_seq` order; unknown keys logged |
| A number changed afterwards to hide a mistake | Manual edits need a reason and leave an `erp_number_edited` event with old and new value; `claim_event` is insert-only |

9 · WW 1.0 code

## What it does today, and what is wrong with it

| Topic | WW 1.0 | Where |
| --- | --- | --- |
| What is sent | Always a credit, one per claim. No order type, no price, no line number. Replacement parts are not handled | Warranty/API/Helpers/AS400Helper.cs:16-119 |
| When | At submit, for claims set to AUTHORIZED (no return, credit due); at Complete Check In; from a manual widget; from a profile import page | Customer/Claim2022.aspx.cs:605-611 · Customer/Claim.aspx.cs:672-677 · Administrative/PoynetteCheckIn.aspx.cs:157-163 · Warranty/WarrantyAS400/UpdateClaimsManually.ascx.cs:155-160 · Warranty/WarrantyAS400/ImportProfiles.aspx.cs:146-147 |
| Staging tables | In the "Warranty" SQL Server database. `Warranty_Order_Header`: claim number, customer number, SHADDR, debit memo, e-mail, pickup address, date, status, `AuthorizedSent`, `invoice_number_rp`. `Warranty_Order_Line`: claim number, item number, quantity | Warranty/API/AprilaireWarranty.designer.cs:93-190, 577-960 |
| Push | A page copies AUTHORIZED headers not yet sent, and their lines, to the same tables in a second database, "WarrantyAS400", which AS400 reads. Pickup fields are not copied | Warranty/WarrantyAS400/SendAuthorizedOrders.aspx.cs:20-104 · Warranty/API/WarrantyAS400.designer.cs:88-435 |
| Pull | A page reads headers dated today with status APPROVED or DECLINED and copies the status onto the claim | Warranty/WarrantyAS400/WarrantyAS400.aspx.cs:24-105 |
| Parts | 700 parts with an AS400 part number (6 characters at most) and an "Inactive" flag, set on 2. No part status, no replacement part | CSVs/part_export.csv |

### Faults

| # | Fault | Where | WW 2.0 |
| --- | --- | --- | --- |
| F1 | One header per claim. If a header with the claim number exists, nothing is inserted and the method returns false, so the lines are skipped too. A second order for the same claim can never be sent | AS400Helper.cs:27-31, 64-68 | One order per action (OD1) |
| F2 | The order line has no claim line, no order type and no price. AS400 cannot tell which line a credit pays | AprilaireWarranty.designer.cs:93-190 | OD3, [Q-39](open-questions.md#Q-39) |
| F3 | The quantity is the received quantity when set, otherwise 1. The claimed quantity is never sent. The export shows 0 received on 4,202 lines, 1,482 of them on claims AS400 approved; if 0 is stored at submit, those orders carried quantity 0. 1,503 lines claim more than one unit | AS400Helper.cs:103-104 | OD10 |
| F4 | The push sets `AuthorizedSent = true` even when the header insert fails. The order is never tried again | SendAuthorizedOrders.aspx.cs:28-35 | Outbox retries, then `error` |
| F5 | Lines are inserted one by one, each in its own call; a failure is only logged. A header can reach AS400 with some of its lines | SendAuthorizedOrders.aspx.cs:74-104 · AS400Helper.cs:91-116 | One transaction per order (OD18) |
| F6 | The pull reads headers whose `date` is today in UTC, but `date` is the time WW wrote the order, in server time. A decision made on a later day is picked up only by a full run (`?type=all`), unless the AS400 job rewrites the date | WarrantyAS400.aspx.cs:35-50 · AS400Helper.cs:50 | Change-sequence feed (OD11) |
| F7 | The credit number (`invoice_number_rp`) is never read back. A claim shows only APPROVED or DECLINED | WarrantyAS400.aspx.cs:62-87 | OD11, OD12 |
| F8 | A debit memo over 25 characters or an e-mail over 100 makes the header insert fail; it is logged and the claim never reaches AS400. 7 claims in the export have a longer debit memo | AS400Helper.cs:39-40, 73-78 | Length checks at submit (OD9) |
| F9 | The claim number column holds 9 characters; WW 2.0 numbers have 10 | AprilaireWarranty.designer.cs:146, 718 | [Q-20](open-questions.md#Q-20) |
| F10 | Both databases are reached with the SQL Server administrator account, its password in plain text in the config file | web.config:24-25 | Own account, least rights, secret store |

10 · Migration

## Old orders into the new tables

All WW 1.0 data moves over. Claim statuses map as in Claim Processing, section 11 ([Q-50](open-questions.md#Q-50)).

| WW 1.0 | WW 2.0 |
| --- | --- |
| Staging header and lines of a claim | One `credit` row per claim line, `legacy = true`, key `WW1-<claim number>-<n>`. Quantity as sent to AS400, not recomputed |
| AS400 header APPROVED | `confirmed`; `rp_invoice_number` from `invoice_number_rp` when filled |
| AS400 header DECLINED | `refused`; the line closes with that reason |
| AUTHORIZED and present in the AS400 database | `written`, waiting for the feed. AS400 knows only the 9-digit claim number, so the reader matches legacy orders by claim number until they close |
| AUTHORIZED but never reached AS400 (F4, F8) | Review list. Not resent automatically: an administrator decides |
| Part "Inactive" (2 parts) | Part status Obsolete, no replacement. Listed for AprilAire to fill in; no-charge orders for them stay `held` until then |
| Debit memo on the claim | Copied to every line ([Q-57](open-questions.md#Q-57)). The 7 longer than 25 characters are kept and flagged |

11 · Spec mapping

## Where each part of the spec lands

| Spec | Lands in |
| --- | --- |
| §5.1.2.4.1.1 p.54 | Homeowner customer number for no-charge orders (OD7) |
| §7.2.9.6.1.2 p.72 | Whole-unit no-charge order for the model number; freight (OD8) |
| §7.2.9.14 p.73 | Debit memo on the orders (OD9) |
| §7.2.9.15.2 p.74 | Substitution notice from `resolve_part()` at submit (OD5) |
| §8.5–8.8 p.76–78 | Claim Processing T4, T5, T7, T8, T11; OD19 |
| §9.2.1.3.5–6 p.82–84 | OD12, `GET /api/claims/{id}/orders` |
| §9.6.4.15–17 p.88 | OD13; adjustments endpoint |
| §10.2.1 p.89 | Charge order, OD15 |
| §11.1–11.3 p.90 | OD1, OD2 |
| §11.4 | OD4 |
| §11.5–11.6, §12.4–12.5 | OD3; section 4, AS400 columns |
| §11.7–11.8 | OD11, OD12; `po_credit_number` on the order |
| §12.1–12.2 | OD2, OD5, OD6, `resolve_part()` |
| §12.3 | OD3, OD7, OD8 |
| §13.5.1.6–7 p.95 | Part status and replacement read by `resolve_part()` |
| §15.2 p.100 | Order events on the timeline |

12 · Readings

## Where the text is wrong or unclear, and how we read it

| # | Text | Our reading |
| --- | --- | --- |
| R1 | 11.4 "the PO System" p.90 | AS400 order entry, reached through its order tables ([Q-37](open-questions.md#Q-37)) |
| R2 | 11.5–11.6, 12.4–12.5 "Order Header Table", "Order Line Table" | The tables the AS400 order job reads today, extended (OD3) |
| R3 | 11.6.1 "shall be linked" and 11.6.2 "should be added" | Linked: the order key and claim line on every order line. Added: the debit memo column on the line ([Q-39](open-questions.md#Q-39)) |
| R4 | 11.7 "PO Number for the credit", 9.2.1.3.5.3 "Customers PO/Credit Number", 9.2.1.3.5.5 "RP Invoice Number" p.82–90 | The first two: the number AS400 gives the credit. The third: the credit memo document. All from the feed |
| R5 | 11.8 "warranty backend tables" | The WW 2.0 database: `claim_line_order` |
| R6 | 11.3 "once the requirements for section 8.5 Credit Submitted are met", while 8.5.3 sends the credit "as defined in section 0" | Circular. Read as: an accepted credit line with no return, or with its part received in time |
| R7 | 8.5.3, 8.6.2, 8.7.3, 8.8.1, 8.8.4 and 9.2.1.3.5–6 "section 0" p.77–84 | Broken references to §11 for credits and §12 for no-charge orders |
| R8 | 12.1 "Shall be a Part Claim" | Every accepted Part Claim line gets a no-charge order, with or without a return |
| R9 | 12.3 "the standard AprilAire Form for AprilAire product" | The order record; the same record for every brand, with a brand column ([Q-38](open-questions.md#Q-38), [Q-125](open-questions.md#Q-125)) |
| R10 | 12.3.1–12.3.2 "automate shipping in US / out of US" | Ship-to and ship method on the order; the warehouse books the carrier; outside the US is flagged (OD8) |
| R11 | 11.4 "customer purchase price on date of credit is placed" | The customer's price on the day AS400 enters the credit, not the day the part was bought |
| R12 | 12.2.1 "send the customer the part defined in the Replacement Part # Field" | One step only in the text; a chain of obsolete parts is followed (OD5, [Q-122](open-questions.md#Q-122)) |

13 · Open points

## Questions already asked, and new ones proposed

### Already in Open Questions

[Q-06](open-questions.md#Q-06) charge for a part not returned · [Q-19](open-questions.md#Q-19) homeowner customer number · [Q-20](open-questions.md#Q-20) claim number and the AS400 column · [Q-28](open-questions.md#Q-28) debit memo repeats · [Q-36](open-questions.md#Q-36) what comes back from AS400 · [Q-37](open-questions.md#Q-37) the PO System and pricing · [Q-38](open-questions.md#Q-38) the "standard AprilAire form", outside the US · [Q-39](open-questions.md#Q-39) new order line columns · [Q-42](open-questions.md#Q-42) corrections automatic or by the order desk · [Q-43](open-questions.md#Q-43) part cost and charges · [Q-57](open-questions.md#Q-57) debit memo per claim or line · [Q-80](open-questions.md#Q-80) no-credit units · [Q-87](open-questions.md#Q-87) quantity on part lines · [Q-97](open-questions.md#Q-97) refused orders · [Q-99](open-questions.md#Q-99) edits that trigger corrections · [Q-103](open-questions.md#Q-103) price adjustment · [Q-105](open-questions.md#Q-105) status e-mails · [Q-109](open-questions.md#Q-109) partial returns · [Q-112](open-questions.md#Q-112) whole-unit pickup

### New for this module, added to Open Questions

| # | Question | Severity | Our proposal |
| --- | --- | --- | --- |
| [Q-120](open-questions.md#Q-120) | Can AS400 take more than one order for the same claim? WW 1.0 writes one header per claim and skips any later one, but §11.2 credits each line p.90, lines are credited on different days, and corrections add debits and new credits. | High | One header per order, with its own key (e.g. C900612346-002-CR1). AprilAire IT confirms the AS400 order job accepts several headers per claim number. |
| [Q-121](open-questions.md#Q-121) | Where does a no-charge order ship to? §12 gives no ship-to address p.90. | High | The claim's address: the business customer's ship-to code, or the homeowner's validated address. Tech support can change it until the order is written, and the customer is told. |
| [Q-122](open-questions.md#Q-122) | What ships when the replacement part (§12.2.1) is itself obsolete, missing or inactive p.90? | Medium | Follow the chain up to 5 steps to the first active part. A loop or a dead end holds the order and puts it on the tech support list to pick a part. |
| [Q-123](open-questions.md#Q-123) | How does a no-charge order ship: service level, and freight for whole units? §12.3.1 only says "automate shipping in US" p.90. | Medium | Standard by default; expedited chosen by tech support with a reason; freight for whole units. The warehouse picks the carrier. |
| [Q-124](open-questions.md#Q-124) | How is a homeowner charged for a part not returned (§10.2.1) p.89? A homeowner has a customer number but no account terms. | Medium | No automatic charge for homeowners. The line goes on the TSA list, and TSA either sends the charge or waives it, with a reason. |
| [Q-125](open-questions.md#Q-125) | Do orders for every brand go to the same AS400 order tables? §12.3 mentions the form "for AprilAire product" only p.90. | Medium | Yes, one set of tables, with the brand on each order, unless AprilAire names another company or division code. |
| [Q-126](open-questions.md#Q-126) | After a substitution, which part comes back and which part is charged if it does not? | Low | The claimed part comes back under the line's RMA. A charge uses the part that was shipped. |
| [Q-127](open-questions.md#Q-127) | What price does a credit use when the customer has no price in AS400 for the part on that day, for example an obsolete part (§11.4) p.90? | Low | The order desk prices it by hand. WW 2.0 waits for the amount in the feed and does not calculate one. |
| [Q-128](open-questions.md#Q-128) | Should customers see the credit amount on the line? §9.2.1.3.5 lists the credit date and numbers, not the amount p.82–84. | Low | Internal users always see it. Customers see it once the credit has posted. |

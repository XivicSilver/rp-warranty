<!-- Generated on 2026-12-10 from artifacts/ww2-claim-processing.html (published page: https://claude.ai/artifact/EKbWyXbaHh7GjUXRnfZQK9). -->

Web Warranty 2.0 · module 7 · spec §8, §9.6

# After Submit: each line follows its own path to Closed

Once a claim is submitted, every line has a status of its own. An accepted line ends either in a credit to the customer or in a free replacement part. If the old part has to come back, a 45-business-day clock starts. The system moves lines from one status to the next by itself. People only receive returned parts, fix rejected lines and correct claims when something was wrong (§8, §9.6) p.75–88.

Status lives on

each line

Nine statuses, 8.1 to 8.9, saved against claim number and line number (§8 items 1–2) p.76. The claim shows a summary of its lines.

Return clock

45 business days

A part that must come back and does not arrive in time means no credit or a charge for the part (§8.7, §8.9, §10.2.1) p.78–89.

Who moves a line

the system

Every step in Figure 17 is automatic p.76. People tick a returned part as received, resubmit, or edit.

Changes after Submit

§9.6

Customers can edit until a part ships or a credit is sent. Six employee groups and RP Admin can edit at any time, even after Closed p.87–88.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code read for comparison · Before this: [Warranty 2.0 Submit Claim](submit-claim-functional.md) · Technical detail: [Warranty 2.0 Claim Processing Tech Spec](claim-processing.md) · Prepared 2026-11-26

1 · The big picture

## From Submit to Closed, redrawn from Figure 17

Two things decide the path of an accepted line: is it a Credit Claim or a Part Claim, and must the old part come back? Return Required is fixed per line when the claim is submitted (§7.2.9.10) p.73.

![Diagram](claim-processing-functional-diagram-1.png)

**Awaiting Return (8.3)** is the same moment as 8.4 for credits and 8.6 for parts, so it is shown as a label on those two and not saved on its own ([Q-41](open-questions.md#Q-41)). On a Part Claim the replacement ships before the old part comes back: an advance replacement.

2 · The statuses

## What each status means

| Status | What it means | How a line gets here | Next |
| --- | --- | --- | --- |
| 8.1 Accepted | The line passed the four checks: required fields, part on the warranty parts list, authorization if needed, no earlier accepted whole-unit claim on the serial | Automatic, on Submit (§8.1) p.76 | 8.4, 8.5, 8.6 or Closed, by claim type and return |
| 8.2 Rejected | The line failed a check. The user sees why | Automatic, on Submit (§8.2, §7.2.9.16.4) p.74–76 | Fixed and resubmitted. Otherwise it stays Rejected |
| 8.3 Awaiting Return | The old part must come back and has not arrived | Shown on 8.4 and 8.6 (Q-41) | – |
| 8.4 Credit Pending Part Return | Credit Claim. The credit waits for the part | Accepted, return needed (§8.4) p.76 | 8.5 if the part is back in time, else 8.9 |
| 8.5 Credit Submitted | The credit has been sent to AS400 | Accepted with no return, or the part arrived (§8.5) p.76–78 | Closed |
| 8.6 Part Sent, Return Required | Part Claim. The replacement has gone out; the old part must come back | No-charge order placed (§8.6) p.78 | Closed if the part is back in time, else 8.7 |
| 8.7 Part Sent, Not Returned, Charged | The old part did not come back. The customer pays for the part, shipping and handling | Automatic after 45 business days (§8.7, §10.2.1) p.78–89 | End |
| 8.8 Closed | Done: credit given or replacement sent and, if needed, old part received | Automatic (§8.8) p.78–79 | End. Edits only for the record |
| 8.9 Closed – Credit Denied | The part did not come back in 45 business days. No credit | Automatic (§8.9) p.79 | End |
| Cancelled | The line is withdrawn | "Cancel Claim" exists in §9.6.4.18 p.88 but §8 has no status for it. Proposed (Q-41) | End |

**The claim itself** is only Draft or Submitted (§9.3.1.15) p.86. Lists show a summary from its lines, such as "2 of 3 lines closed". A search by status finds claims with at least one line in that status.

3 · Four journeys

## What a line goes through, start to end

### A. Credit, nothing to send back

1. Submit: the line is Accepted.
2. The credit is written to AS400 at once: 8.5 .
3. AS400 confirms the credit number: Closed .

What makes it Closed is not stated in the spec. Proposed: the credit number coming back from AS400 ([Q-96](open-questions.md#Q-96), Q-36).

### B. Credit, part must come back

1. Accepted. Return label and RMA number created (§10.1) p.89: 8.4 .
2. The part arrives; RP Receiving ticks it as received (§9.7) p.88.
3. The credit is written: 8.5 , then Closed .
4. Not back in 45 business days: 8.9 Closed – Credit Denied .

### C. Part, nothing to send back

1. Accepted. A no-charge order for the replacement goes to AS400 (§12) p.90.
2. The part ships: Closed .

The spec goes straight to Closed. Proposed: the line shows "order placed" until AS400 reports the ship date ([Q-96](open-questions.md#Q-96)).

### D. Part, old part must come back

1. Accepted. The replacement ships first: 8.6 , with a return label.
2. The old part arrives in time: Closed .
3. Not back in 45 business days: 8.7 Charged for the part, shipping and handling ([Q-06](open-questions.md#Q-06)).

4 · The return clock

## 45 business days, checked every night

The only timer in claim processing. The spec says when it starts for parts but not for credits, and does not say whether day 45 itself counts.

![Diagram](claim-processing-functional-diagram-2.png)

When it starts

Part Claim: when the replacement is sent out (§10.2.1) p.89. Credit Claim: not stated. Proposed: when the line is accepted and the label is issued ([Q-95](open-questions.md#Q-95)).

What counts

Business days, holiday calendar to confirm ([Q-40](open-questions.md#Q-40)). Proposed: a part received on day 45 is in time, and the receipt date is the day it is ticked (§9.7.4) p.89.

What happens after

A job runs every night and moves overdue lines to 8.7 or 8.9. Nobody has to remember.

Part arrives late

The spec has no way back from 8.7 or 8.9. Proposed: Receiving can still tick it, the line is marked "received late", and an administrator decides whether to give the credit or drop the charge ([Q-104](open-questions.md#Q-104)).

Reminders

The spec sends none. Proposed: e-mails 15 and 5 business days before the due date, and one when the line moves to 8.7 or 8.9 ([Q-105](open-questions.md#Q-105)).

5 · Who does what

## Most steps need nobody

✓ in the spec · P proposed · – no.

| Action | Customers DUC BC BCA FSS | TS BSM | TSA BSMA | RP Inspector, Engineer | RP Receiving | RP Admin |
| --- | --- | --- | --- | --- | --- | --- |
| See each line's status | ✓ own | ✓ | ✓ | ✓ | ✓ | ✓ |
| Fix and resubmit a rejected line | ✓ own | ✓ | ✓ | – | – | ✓ |
| Tick a returned part as received (§9.7) | – | – | – | – | ✓ | ✓ |
| Edit before a part ships or a credit is sent | ✓ own | ✓ | ✓ | ✓ Q-54 | – | ✓ |
| Edit at any time, even after Closed | – | ✓ | ✓ | ✓ Q-54 | – | ✓ |
| Change a status by hand, change Return Required, adjust the price, cancel | – | – | P | – | – | P |
| Inspection Notes, True Warranty Cost | – | – | – | ✓ Q-54 | – | ✓ |

The spec lets every internal editor change any field, status included (§9.6.2.1, §9.6.4) p.87–88. We propose keeping status, return, price and cancel to the administrators, with a reason every time ([Q-98](open-questions.md#Q-98)). Whether RP Inspector and RP Engineer edit at all is [Q-54](open-questions.md#Q-54); Receiving not editing is [Q-55](open-questions.md#Q-55).

6 · Changing a claim after Submit

## What a change does depends on how far the line has gone

Edits start from the claim lookup, with the same form used to submit (§9.6.3) p.87–88.

### Nothing has left AprilAire yet

Rejected lines, and credit lines still waiting for their part

1. The change is saved.
2. If serial, model or part changed, the line is checked again and can become Rejected.
3. The return label is made again if the address changed.

### A credit has been sent

8.5, or 8.4 after the credit

1. If the part changed: the first credit is reversed with a debit and a new credit is sent (§9.6.2.2.3.1) p.87.
2. Automatic or by the order desk: [Q-42](open-questions.md#Q-42).

### A replacement part has shipped

8.6, or a Part Claim with no return

1. If the part changed: an RGA brings the shipped part back and a new no-charge order sends the right one (§9.6.2.2.3.2) p.87.
2. The return clock of the first part keeps running.

### The line is closed

8.7, 8.8, 8.9

1. Changes are for the record only. No money and no parts move (§9.6.2.2.1–2) p.87.
2. Proposed: a Price Adjustment is the one way to fix money on a closed line ([Q-103](open-questions.md#Q-103)).

### Fields employees can change (§9.6.4) p.88

Customer Name

Customer Number

Customer Address

Location

Product Line

Serial Number

Replacement Serial Number

Model Number

Reason Code

Submitter Name

Submitter username

Claim Status

Return Required

Submitted or Unsubmitted

Invoice Number

Debit Memo Number

Price Adjustment

Cancel Claim

Part Number: missing

Orange fields change what happens to the line next; their rules are not in the spec ([Q-98](open-questions.md#Q-98), [Q-101](open-questions.md#Q-101)–[Q-103](open-questions.md#Q-103), [Q-108](open-questions.md#Q-108)). Part Number is not on the list although §9.6.2.2.3 is about a changed part ([Q-99](open-questions.md#Q-99)). Which fields a customer may change is not given at all ([Q-100](open-questions.md#Q-100)).

7 · What people see

## Customers see the line, employees see the history

Customer

Every claim of their customer number, each line with its status, Return Required, RMA, part return date, credit date and number, ship date, tracking number and carrier (§9.2.1.3, §9.4) p.82–87. Proposed: the return due date too.

Employees

The same plus cost per part, Inspection Notes and True Warranty Cost (§9.3.2) p.86, and the timeline: every status change, receipt and order, with date and time (§15.2) p.100–101.

Every edit on the timeline

The spec lists status events only. Proposed: every edit with old value, new value, who and why ([Q-107](open-questions.md#Q-107)).

Exceptions list

Proposed: lines AS400 refused or could not take, parts received late, the wrong part returned, all in one list for the administrators ([Q-97](open-questions.md#Q-97), [Q-104](open-questions.md#Q-104), [Q-106](open-questions.md#Q-106)).

8 · Compared with WW 1.0

## What changes for the people who use it today

| Topic | WW 1.0 today | WW 2.0 |
| --- | --- | --- |
| Where the status is | One status per claim. Each dehumidifier is split into a claim of its own so it can have its own status | One status per line, in one claim |
| Statuses | Six: Authorized, Product Return Expected, Downloaded, Approved, Declined, No Credit. Downloaded is never set by the code | Nine from §8, plus Cancelled if agreed |
| Who decides | The AS400 order desk sends back Approved or Declined for the whole claim | Accepted or Rejected at Submit; AS400 only confirms orders and credits ([Q-96](open-questions.md#Q-96), [Q-97](open-questions.md#Q-97)) |
| Return deadline | None. Nothing happens if a part never comes back | 45 business days, then 8.7 or 8.9 automatically |
| What the customer sees | Nothing after Submit: no claim list, and the decision e-mail is switched off | Every line's status, label, tracking and credit (§9.4) |
| Changing a status by hand | A back-office tool sets any status, with no record of who or why | Allowed changes only, with a reason, on the timeline ([Q-98](open-questions.md#Q-98)) |
| History | None: no dates for status changes, no names | Timeline of every event (§15.2) |
| Engineer review | Test results per line; no effect on the claim | Inspection Notes and True Warranty Cost (§9.3.2), [Q-54](open-questions.md#Q-54) |
| No Credit | A dead end: never reaches AS400 and stays in the open list for ever | Closes with the reason "no credit" ([Q-80](open-questions.md#Q-80)) |
| Sending to AS400 | Pages anyone can open start the transfer; an order is marked sent even when the insert failed | Queued in the database and retried until AS400 has it; nothing reachable from outside |

Claims in the export

8,093

Only March 2016 to September 2017. Newer data is needed for migration.

Approved

64%

28% still Authorized and 6% Product Return Expected when the export was taken.

Declined

0.8%

63 claims, 1.2% of those decided. No reason is ever recorded.

One line

82%

6,673 claims have a single line, partly because of the split per dehumidifier.

### WW 1.0 has it, the spec does not

**Declined by the order desk.** WW 1.0 gets Declined back from AS400. The spec has no outcome for a credit or order AS400 refuses. Proposed: the line keeps its status, is flagged with the reason and goes on the exceptions list ([Q-97](open-questions.md#Q-97)).

**Quantity received.** Receiving counts the units that came back, and the credit follows the count. The spec has one item per line. Partial returns matter only if part lines get a quantity ([Q-87](open-questions.md#Q-87), [Q-109](open-questions.md#Q-109)).

**Parts not on the original claim.** Receiving can add lines for parts that arrived without being claimed. That belongs to returns, module 8.

<!-- Generated on 2026-12-10 from artifacts/ww2-credits.html (published page: https://claude.ai/artifact/1h15fosjY54BS4kpSbAD3n). -->

Web Warranty 2.0 · module 9 · spec §11, §12

# Credits and no-charge orders: what goes to AS400 and what comes back

Every accepted claim line ends in an order. A Credit Claim line gets a credit on the customer's account. A Part Claim line gets a no-charge order, and the replacement part ships to the customer. Warranty 2.0 writes the order into the AS400 order tables by itself, one order per line. AS400 sets the price and ships the part. It then sends back the numbers, the dates and the tracking, and Warranty 2.0 closes the line or starts the return clock (§11, §12) p.90.

Credit

per line

For Credit Claims, applied on claim number and line item (§11.1–11.2) p.90.

No-charge order

per line

For Part Claims. The order form is filled in by the system, for shipments in and outside the US (§12.1, §12.3) p.90.

Price

set by AS400

The customer's price on the day AS400 enters the credit (§11.4) p.90. Warranty 2.0 does not calculate it.

Obsolete part

replacement ships

If the part's status is Obsolete, the replacement part from the parts list is sent (§12.2) p.90.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code and data export read for comparison · Before this: [Warranty 2.0 Returns](returns-functional.md) · Technical detail: [Warranty 2.0 Credits and Orders Tech Spec](credits-and-orders.md) · Prepared 2026-12-02

1 · The big picture

## From a finished line to AS400 and back

"AS400" stands for the ERP, which the spec calls the PO System ([Q-37](open-questions.md#Q-37)). Warranty 2.0 never changes anything inside AS400. It writes a row into the order tables that AS400 already reads, and it reads the result back.

![Diagram](credits-and-orders-functional-diagram-1.png)

Line statuses come from [Claim Processing](claim-processing-functional.md): a credit line goes 8.5 Credit Submitted → Closed; a part line with a return goes 8.6 → Closed when the old part is back ([Returns](returns-functional.md)).

2 · Credit

## A credit for each Credit Claim line

The credit goes to the claim's customer number. Nobody types it into AS400.

Credit order

written by the system

Order

C900612346-002-CR1

Claim · line

C900612346 · 002

Customer

104233 · ship-to 0003

Part

Water panel 35 · qty 1

Debit memo

DM-55120

Price

set by AS400 that day

Back from AS400

Credit date

2026-12-04

PO / credit #

from AS400

RP invoice #

from AS400

Amount Q-128

from AS400

**Black** spec

**Red** set by AS400

**Teal** proposed

### When the credit goes

1. No return needed: as soon as the line is accepted at submit (§8.5) p.76.
2. Return needed: when Receiving ticks the part as received in time (§8.5.2, §11.3) p.77, 90.
3. Never, for a whole unit marked "no credit" on its authorization. The line just closes ([Q-80](open-questions.md#Q-80)).

### The price

The spec says the customer's purchase price on the date the credit is entered (§11.4) p.90. AS400 knows that price; Warranty 2.0 does not. So the order carries no price, and the amount is read back afterwards. If AS400 has no price for an old part, the order desk prices it by hand ([Q-37](open-questions.md#Q-37), [Q-127](open-questions.md#Q-127)).

Debit memo

The distributor's own reference for the claim. It goes on every order of the claim (§11.6.1) p.90. Entered once per claim and copied to the lines ([Q-57](open-questions.md#Q-57)); a repeat warns and does not block ([Q-28](open-questions.md#Q-28)).

Quantity

One unit per line, unless part lines get a quantity ([Q-87](open-questions.md#Q-87)). With a return, the credit counts the units that came back ([Q-109](open-questions.md#Q-109)).

One order per line

Lines of a claim are credited on different days, after their parts arrive. Each line gets its own order. AS400 must accept more than one order for the same claim ([Q-120](open-questions.md#Q-120)).

3 · No-charge order

## A replacement part for each Part Claim line

Part Claims are for homeowners and for business customers on the Send Parts list (§7.2.8.5) p.69. The order goes out when the line is accepted, whether or not the old part must come back (§12.1) p.90.

No-charge order

written by the system

Order

C900612351-001-NC1

Claim · line

C900612351 · 001

Part claimed

Humidistat 5711 · Obsolete

Part shipped

5712 · replacement §12.2.1

Ship to Q-121

claim address · Madison, WI

Ship method Q-123

Standard ▾

Back from AS400

Ship date

2026-12-03

Carrier · tracking

from AS400

Invoice #

from AS400

**Black** spec

**Red** filled by the system

**Teal** proposed

### Which part ships

The system looks up the part's status on the parts list. If it is Obsolete, the replacement part ships instead (§12.2) p.90, and the customer is told when filling in the claim (§7.2.9.15.2) p.74. The check runs again when the order is written, in case the part became obsolete in between.

If the replacement is obsolete too, the system follows the chain. If it ends nowhere, no order goes out and tech support picks the part ([Q-122](open-questions.md#Q-122)). The old part still comes back, and a charge for not returning it uses the part that was shipped ([Q-126](open-questions.md#Q-126)).

### Where and how it ships

The spec does not give a ship-to address. We propose the claim's address: the ship-to of the business customer, or the homeowner's own address. Tech support can change it until the order is written ([Q-121](open-questions.md#Q-121)). Standard shipping, expedited with a reason, freight for whole units ([Q-123](open-questions.md#Q-123)). Outside the US the order carries the country and a flag for the order desk ([Q-38](open-questions.md#Q-38)).

"The standard AprilAire form"

The spec asks the system to fill in the order form (§12.3) p.90. We read the form as the order record itself, the same for every brand, with the brand on it ([Q-38](open-questions.md#Q-38), [Q-125](open-questions.md#Q-125)).

Whole units

A replacement dehumidifier is a no-charge order for the model number (§7.2.9.6.1.2) p.72, shipped by freight. The old unit is picked up as in [Q-112](open-questions.md#Q-112).

Homeowners

A homeowner gets a customer number from AprilAire IT's script at registration (§5.1.2.4.1.1) p.54, [Q-19](open-questions.md#Q-19). The no-charge order goes to that number, with the homeowner's address.

4 · What comes back

## What AS400 sends back, and what each number does

The claim view shows these on each line (§9.2.1.3.5–6) p.82–84. How AS400 hands them over is [Q-36](open-questions.md#Q-36); we propose a read-only table that the system checks every 15 minutes.

| From AS400 | Credit | No-charge order | What it does |
| --- | --- | --- | --- |
| Order taken or refused | ✓ | ✓ | Refused: the line keeps its status and goes on the administrators' list ([Q-97](open-questions.md#Q-97)) |
| Credit date | ✓ | – | Shown to the customer (§9.2.1.3.5.1) |
| PO / credit number | ✓ | – | Linked to the line (§11.7–11.8). Closes the line: Closed |
| RP invoice number | ✓ | ✓ | Shown on the line (§9.2.1.3.5.5, §9.2.1.3.6.3) |
| Amount | P | – | Shown to internal users; to customers as well if AprilAire agrees ([Q-128](open-questions.md#Q-128)) |
| Ship date | – | ✓ | No return: Closed . Return: the 45-day clock starts (§10.2.1) |
| Carrier, tracking number | – | ✓ | Shown to the customer, with a link to the carrier (§9.2.1.3.6.5–7) |

The spec uses three names for credit numbers: "PO Number" (§11.7), "Customers PO/Credit Number" (§9.2.1.3.5.3) and "RP Invoice Number" (§9.2.1.3.5.5). We read the first two as the number AS400 gives the credit, and the third as the credit memo document. Internal users can correct a number by hand, with a reason (§9.6.4.15) p.88.

5 · When something goes wrong or changes

## Refusals, corrections and charges

An order already in AS400 is never changed. A correction is a new order next to it.

AS400 refuses

For example a closed customer number. The line stays where it was and goes on the administrators' list with the reason. They fix it and send it again, or cancel the line ([Q-97](open-questions.md#Q-97)).

AS400 is down

The system keeps the order and tries again after 1, 5 and 30 minutes, 2 hours and 12 hours. After that it goes on the same list. Nothing is lost and nothing is sent twice.

A mistake after the credit

Wrong part or wrong customer found after the credit was given: a debit reverses the first credit and a new credit follows ([Q-42](open-questions.md#Q-42), [Q-99](open-questions.md#Q-99)).

Price adjustment

An extra credit or debit on a credit line, with an amount and a reason, sent as its own order (§9.6.4.17) p.88, [Q-103](open-questions.md#Q-103).

Part not returned

After 45 business days the customer is charged for the part, shipping and handling: a charge order to the claim's customer number (§10.2.1) p.89, [Q-06](open-questions.md#Q-06), [Q-43](open-questions.md#Q-43).

Homeowners and charges

A homeowner has no account terms to invoice against. We propose no automatic charge: tech support decides whether to invoice or let it go ([Q-124](open-questions.md#Q-124)).

6 · Who does what

## The system sends; administrators handle the exceptions

✓ in the spec · P proposed · – no.

| Action | Customers DUC BC BCA FSS | TS BSM | TSA BSMA | RP Admin |
| --- | --- | --- | --- | --- |
| Send credits and no-charge orders to AS400 | – automatic (§11.5, §12.4) |   |   |   |
| See credit and shipping details on the line | ✓ own | ✓ | ✓ | ✓ |
| Change the ship-to before the order is written | – | P | P | P |
| Pick the part when the replacement chain ends nowhere | – | – | P | P |
| Resend or cancel a refused order | – | – | P | P |
| Correct an invoice or debit memo number (§9.6.4.15–16) | – | – | ✓ | ✓ |
| Price adjustment (§9.6.4.17) | – | – | ✓ | ✓ |
| Decide a homeowner charge | – | – | P | P |

Who may edit a claim after submit follows §9.6.2.1 p.87 and the rules in [Claim Processing](claim-processing-functional.md).

7 · What people see

## The customer sees the credit or the tracking on the line

Customer

Credit line: credit date, PO/credit number, RP invoice number (§9.2.1.3.5) p.82–84. Part line: ship date, invoice number, carrier and tracking (§9.2.1.3.6) p.84, plus the part shipped if it was substituted. Proposed: an e-mail when the credit posts and when the part ships ([Q-105](open-questions.md#Q-105)).

Tech support

The same, plus the order number, its state (waiting, sent, done, refused) and the address it shipped to.

Administrators

One list of orders that need a person: refused, not written after the retries, no part to ship, homeowner charges. Every order and every correction is on the line's timeline.

8 · Compared with WW 1.0

## What changes for the people who use it today

| Topic | WW 1.0 today | WW 2.0 |
| --- | --- | --- |
| What is sent | A credit, always. One order per claim: a header with the debit memo and one row per part, with no line number and no price | A credit or a no-charge order, one per line (§11.2, §12) |
| A second order for the same claim | Impossible. If a header for the claim already exists, nothing more is written | Any number of orders per claim ([Q-120](open-questions.md#Q-120)) |
| Replacement parts | Not handled by the system | No-charge order, obsolete parts replaced (§12.2) |
| Quantity sent | The received quantity if set, otherwise 1. The claimed quantity is never sent | The line's quantity, or the units received when a return is needed |
| What comes back | APPROVED or DECLINED, read once a day for orders dated that day | Numbers, dates, amount and tracking, checked every 15 minutes |
| Credit number on the claim | Not shown. AS400 has a field for it, but it is never read back | On the line (§11.7, §9.2.1.3.5) |
| When AS400 is down | The order is marked as sent anyway and never retried | Retried, then listed for an administrator |

Claims credited by AS400

64.3%

5,205 of 8,093 claims are APPROVED. 2,300 (28.4%) are AUTHORIZED, waiting for AS400; 63 DECLINED; 23 no credit.

Debit memo filled

99.8%

But 278 debit memo values appear on more than one claim, 786 claims in all. One value is used on 43 claims.

Lines with more than one unit

1,503

13% of the 11,177 lines, 19,443 units in all. The quantity claimed never reaches AS400.

Parts list

700 parts

2 are marked inactive. None has a replacement part, a field the spec needs for §12.2.

### WW 1.0 has it, the spec does not

**Customer e-mail on the claim.** Sent to AS400 with each order. The spec's order tables list claim, line and debit memo only (§11.6). We propose to keep it on the order, so the order desk can reach the customer.

**Ship-to code.** Each order carries the customer's AS400 ship-to code. The spec does not mention it; Warranty 2.0 keeps it ([Q-121](open-questions.md#Q-121)).

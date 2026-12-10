<!-- Generated on 2026-12-10 from artifacts/ww2-returns.html (published page: https://claude.ai/artifact/SVTrWvcaBAxvGwLDUELopS). -->

Web Warranty 2.0 · module 8 · spec §9.7, §10, §13.10

# Returns: from the RMA label to the receiving dock

When an accepted line needs its old part back, Warranty 2.0 gives that line an RMA number and a return label straight away. The customer downloads or prints the label and ships the part. At the RPC facility, RP Receiving ticks the line as received and picks where the part is kept. The system records the date, and the line moves on by itself: the credit goes out or the line closes. If the part has not arrived after 45 business days, the customer gets no credit or is charged for the part (§9.7, §10) p.88–89.

RMA number

claim + line

Created by the system and linked to the line and to the serial number, if the line has one (§10.1.1–3) p.89.

Return label

automatic

Shows the RMA number. The customer can download and print it, and the tracking number is stored on the line (§10.1.4–6) p.89.

Receipt

one tick

A checkbox on the line, a location from the list, and the date of the tick as the return date (§9.7.2–4) p.88–89.

Deadline

45 business days

Missed: a credit line closes with no credit (8.9), and a part line is charged for the part, shipping and handling (8.7) (§10.2.1) p.89.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code read for comparison · Before this: [Warranty 2.0 Claim Processing](claim-processing-functional.md) · Technical detail: [Warranty 2.0 Returns Tech Spec](returns.md) · Prepared 2026-12-02

1 · The big picture

## The trip of a returned part

Return Required is set on each line when the claim is submitted, from the parts list or from the unit's disposition. It is always No when the customer's address is outside the United States (§7.2.9.10) p.73. Everything below applies only to lines where it is Yes.

![Diagram](returns-functional-diagram-1.png)

Status names come from [Claim Processing](claim-processing-functional.md): 8.4 is a credit line waiting for its part, 8.6 a part line whose replacement has already shipped. The return itself works the same way for both.

2 · RMA and label

## One RMA per line, and a label the customer prints at home

The RMA number and the label are made by the system, at the moment the line is accepted. Nobody at AprilAire has to issue them.

Return label · outside of the box

From · RMA address

Customer 104233<br>2210 Industrial Dr<br>Rockford, IL 61109

To · return location

AprilAire Warranty Returns<br>Receiving dock<br>address from the location list Q-111

RMA C900612346-002

Carrier tracking number printed by the carrier (Q-07) · stored on the line

Packing slip · inside the box

| RMA | Part | Serial |
| --- | --- | --- |
| C900612346-002 | Water panel 35 | – |

### Whose address is "From"

1. The pickup address typed on the authorization, if the line needed one and the field was filled in (§10.1.4.1, §6.2.4) p.59, 89.
2. Otherwise, the alternate address for a whole-unit replacement, if filled in (§10.1.4.2, §7.2.9.11) p.73, 89.
3. Otherwise, the address of the claim's customer number and postal code (§10.1.4.3) p.89.

### Where it goes

The spec does not say. The location list has a name and nothing else (§13.10) p.98. We propose that each location has an address, and that each part on the warranty parts list has a default return location ([Q-111](open-questions.md#Q-111)).

### Which carrier

None is named. The label comes from the carrier AprilAire already uses, through its system, which also gives the tracking number ([Q-07](open-questions.md#Q-07)).

Whole units

A dehumidifier does not go in a parcel. WW 1.0 e-mails Logistics with the pickup address. We propose a pickup request to Logistics instead of a parcel label, with the same RMA ([Q-112](open-questions.md#Q-112), [Q-13](open-questions.md#Q-13)).

Several lines, one box

The spec gives each line its own RMA and label. A customer returning four parts of one claim would print four labels. We propose one box per claim: one label, and a packing slip listing every RMA in it ([Q-114](open-questions.md#Q-114)).

Address changed

If someone corrects the address before the part ships, the old label is cancelled and a new one is made. The RMA number stays the same.

Return no longer needed

When an administrator changes Return Required to No, the label is cancelled and the line moves on ([Q-102](open-questions.md#Q-102)).

3 · At the receiving dock

## Scan the RMA, tick the line, pick a location

Receipt is recorded from the internal claim lookup (§9.7.3.4) p.88. RP Receiving is the group that does it (§9.7.1, §4.2.10) p.48–50, 88. Its users sign in with the company Okta account, like every employee.

Receiving

RP Receiving

Scan or type

C900612346-002

Line 002 · RMA C900612346-002

8.4 Credit Pending Return

Water panel 35 · customer 104233 · due 2027-01-21 · day 12 of 45

Received

part is here

Location

Poynette dock ▾

Return date

2026-12-02 · automatic

Condition Q-106

Right part ▾

Line 003 · RMA C900612346-003

8.6 Part Sent, Return Req.

Humidifier solenoid valve · not in this box

Line 001

Closed

No return required

Confirm receipt

**Black** spec

**Red** filled by the system

**Teal** proposed

### What the spec asks for

- A checkbox on each line (§9.7.2) p.88.
- A location, required, picked from the Warranty Return Location list (§9.7.3, §13.10) p.88, 98. The first list of locations is [Q-44](open-questions.md#Q-44).
- The return date is the day of the tick. Nobody types it (§9.7.4) p.89.
- The receipt goes on the claim's timeline (§15.2.3) p.101.

### What we add

- A scan box that finds the line from the RMA barcode, the claim number, the serial or the tracking number. The claim search in §9.3.1 has no RMA field.
- A list of expected returns, sorted by due date ([Q-55](open-questions.md#Q-55)).
- "Wrong part" holds the credit until an administrator looks at it ([Q-106](open-questions.md#Q-106)). For a whole unit, Receiving scans the serial and the system compares it with the claim ([Q-117](open-questions.md#Q-117)).
- A tick made by mistake can be undone, but only before the credit goes out. After that, only RP Admin can undo it, with a reason ([Q-115](open-questions.md#Q-115)).

A box with no RMA

Parts arrive that are on no claim, or for a line that needs no return. WW 1.0 adds them to the claim as "not on original claim". We propose a separate log of unmatched parts. Tech support either links the part to a line or closes the entry. No claim line is created ([Q-116](open-questions.md#Q-116)).

Delivered, but not yet ticked

The carrier may deliver on day 44 and Receiving tick on day 47. We propose that the delivery date counts if it is earlier. Parcels delivered more than 3 business days ago and still not ticked appear on a list for Receiving ([Q-113](open-questions.md#Q-113)).

Late arrival

A part ticked after the line has moved to 8.7 or 8.9 is still recorded, marked "late". An administrator decides whether to drop the charge or give the credit ([Q-104](open-questions.md#Q-104)).

4 · After the tick

## What the tick does to each kind of line

Nobody presses anything else. The tick moves the line in the same moment.

| Line | Ticked on or before day 45 | Not ticked by day 45 | Spec |
| --- | --- | --- | --- |
| Credit Claim, waiting for its part 8.4 | The credit goes to AS400: 8.5 , then Closed when AS400 returns the credit number | 8.9 Closed – Credit Denied | §8.4–8.5, §8.9, §11.3 p.76–79, 90 |
| Part Claim, replacement already sent 8.6 | Closed | 8.7 Charged for the part, shipping and handling ([Q-06](open-questions.md#Q-06), [Q-43](open-questions.md#Q-43)) | §8.6–8.8, §10.2.1 p.78, 89 |
| Whole unit marked "no credit" on its authorization | Closed , reason "no credit" | 8.9 | [Q-80](open-questions.md#Q-80) |
| Ticked as "wrong part" | The status stays. The credit is held and the line goes on the administrators' list | Still counts as received in time | [Q-106](open-questions.md#Q-106) |
| Already in 8.7 or 8.9 | Recorded as late. The status stays until an administrator decides | [Q-104](open-questions.md#Q-104) |   |

WW 1.0 sends the customer an e-mail when the parts are checked in. The spec has no such e-mail. We propose to keep it, together with the status e-mails of [Q-105](open-questions.md#Q-105).

5 · When the part does not come back

## 45 business days, then no credit or a charge

The clock and the night job belong to [Claim Processing](claim-processing-functional.md). What matters for returns:

When it starts

For a Part Claim, when the replacement is sent out (§10.2.1) p.89. For a Credit Claim the spec gives no start. We propose the day the label is made ([Q-95](open-questions.md#Q-95)).

Business days

The holiday calendar is still to be confirmed ([Q-40](open-questions.md#Q-40)). The customer sees the due date on the line.

Reminders

We propose e-mails 15 and 5 business days before the due date, and one when the line moves to 8.7 or 8.9 ([Q-105](open-questions.md#Q-105)).

The charge

The customer number of the claim is charged for the part, shipping and handling (§10.2.1) p.89. The amounts, and how the charge reaches AS400, are [Q-06](open-questions.md#Q-06) and [Q-43](open-questions.md#Q-43).

6 · Who does what

## Receiving ticks; administrators handle the exceptions

✓ in the spec · P proposed · – no.

| Action | Customers DUC BC BCA FSS | TS BSM | TSA BSMA | RP Receiving | RP Admin |
| --- | --- | --- | --- | --- | --- |
| See the RMA, download and print the label | ✓ own | ✓ | ✓ | ✓ | ✓ |
| Tick a part as received, pick the location | – | – | – | ✓ | P |
| Undo a receipt | – | – | – | P before credit | P |
| Waive a return (Return Required → No) | – | – | P | – | P |
| Decide on late, wrong or unmatched parts | – | – | P | – | P |
| Arrange the pickup of a whole unit | – | – | – | – | P Logistics |
| Maintain the location list | – | – | ✓ | – | ✓ |

The spec does not give RP Admin the receipt tick. We propose it, as a backup when no Receiving user is available. Who maintains the location list follows the reference data rules ([Q-52](open-questions.md#Q-52)). "Logistics" is in the employee dropdown but has no access group ([Q-13](open-questions.md#Q-13)).

7 · What people see

## The customer sees where the return stands

Customer

On each line: Return Required, RMA number, the label to download or print, and the part return date once it is received (§9.2.1.3.2–4) p.82. Proposed: the due date and the carrier's tracking status too.

RP Receiving

The expected returns, the parcels delivered but not yet ticked, and the scan screen. Customer details only as needed to identify the box.

Administrators

The timeline of each line: RMA made, label made or cancelled, received, by whom, where and when (§15.2.3) p.101. One list of lines needing a decision: late, wrong part, unmatched, label failed.

8 · Compared with WW 1.0

## What changes for the people who use it today

| Topic | WW 1.0 today | WW 2.0 |
| --- | --- | --- |
| RMA number | The claim number. One RMA for the whole claim | Claim number plus line, one per line (§10.1.1) |
| Label | A page printed right after Submit: cut out the top half, tape it on the box. No carrier, no tracking. It cannot be printed again later | A carrier label with tracking, available on the line at any time (§10.1.4–6) |
| Where returns go | The form always says Poynette, WI, although each part carries a plant for return, 1 or 2 | The return location of the part ([Q-111](open-questions.md#Q-111)) |
| Whole units | An e-mail to a Logistics mailbox with the pickup address. Nothing is recorded | A pickup request linked to the RMA ([Q-112](open-questions.md#Q-112)) |
| Check-in | The "Poynette" portal: type the claim number, the quantity received and the date received, then "Complete Check In" | Scan, tick, location. The date is set by the system |
| What check-in triggers | The whole claim goes to AS400 at once, with each line's received quantity, and the customer gets a "products received" e-mail | Each line moves on its own (section 4) |
| Deadline | None. A claim can wait for its part for ever | 45 business days, then 8.7 or 8.9 |
| Parts not on the claim | Added to the claim as new lines, "not on original claim" | A separate log, linked by tech support ([Q-116](open-questions.md#Q-116)) |

Waiting for a return

501 claims

6.2% of the 8,093 claims in the export (March 2016 to September 2017).

Waiting over 90 days

213

Of those 501. The oldest dates from May 2016. Nothing ever closes them.

Parts that can need a return

104 of 700

68 always, 36 depending on the authorization. 596 never.

Plant for return

1 or 2

640 parts carry plant 1 and 53 plant 2, but every return form shows the same address.

### WW 1.0 has it, the spec does not

**Quantity received.** Receiving counts the units, and the credit follows the count. The spec has one item per line, so this matters only if part lines get a quantity ([Q-87](open-questions.md#Q-87), [Q-109](open-questions.md#Q-109)).

**"Products received" e-mail.** Sent at check-in with the quantities expected and received. Proposed to keep ([Q-105](open-questions.md#Q-105)).

**Stickers for the shelf.** Printed at check-in so a part can be found later. Proposed: a sticker with the RMA barcode and the location.

**Notes.** One free-text field per claim, overwritten each time it is saved. In WW 2.0, notes go on the timeline with the user's name and the date.

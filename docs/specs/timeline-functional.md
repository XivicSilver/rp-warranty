<!-- Generated on 2026-12-10 from artifacts/ww2-timeline.html (published page: https://claude.ai/artifact/DdNaugSJM4TbYvNueXr9cK). -->

Web Warranty 2.0 · module 13 · spec §15

# Timeline: the history of every claim and authorization

Every claim and every authorization gets a timeline: a list of everything that happened to it, newest first, each entry with its date and time. Status changes, orders sent to AS400, returned parts arriving, rejections with the exact message the customer received. Employees can add their own comments, saved with their name and the time. Only AprilAire employees see it (§15) p.100–101.

Who sees it

employees

Internal users only, the groups of §4.2 (§15.1.1) p.100.

What it records

every event

With date and time, for claims and for authorizations (§15.1.2–15.1.3) p.100.

Comments

free text

Saved with the user's name, date and time (§15.1.4) p.100.

Order

newest first

Chronological, descending (§15.1.5) p.100.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code and data export read for comparison · Before this: [Warranty 2.0 User Notifications](notifications-functional.md) · Technical detail: [Warranty 2.0 Timeline Tech Spec](timeline.md) · Prepared 2026-12-03, updated 2026-12-10

1 · The big picture

## The other modules write it; employees read it

Nobody types the events in. Each module records its own step at the moment it happens: Submit Claim, the status changes, receiving, the orders to AS400, the authorization. The timeline puts those records in one list. Employees read it and add comments.

![Diagram](timeline-functional-diagram-1.png)

2 · A claim's timeline

## What Tech Support sees on claim C900612350

An example with two lines. Line 001 is a dehumidifier replaced under an authorization: the old unit was picked up and received, then credited. Line 002 was rejected at submission. Every entry says which line it belongs to.

Claim C900612350 · Timeline

Tech Support Admin · internal claim view

Add a comment…

Add comment

All

Status

Orders and returns

Edits

Comments

E-mails

All lines ▾

1. 2026-12-03 06:02 CT

   001

   Status → Closed (8.8)

   AS400 confirmed credit order 7716043.

   AS400 feed
2. 2026-12-02 02:15 CT

   001

   Status → Credit Submitted (8.5)

   Credit order header 7716043, order line 1.

   System · order worker
3. 2026-12-01 09:12 CT

   001

   Part received

   Poynette dock · serial matches · condition as described.

   Sam Patel · RP Receiving
4. 2026-11-24 15:40 CT

   001

   Comment

   Customer called: the carrier picked the unit up this morning. Tracking is on the return.

   Kim Ruiz · Tech Support Admin
5. 2026-11-20 10:31 CT

   002

   Status → Rejected (8.2)

   Message sent to the submitter:

   Part 4021 is not on the warranty parts list for model 800. Choose the part that failed, or call Tech Support.

   System · submit checks
6. 2026-11-20 10:31 CT

   claim

   E-mail sent P

   Claim result to the submitter: line 001 accepted, line 002 rejected.

   System
7. 2026-11-20 10:31 CT

   001

   Status → Credit Pending Part Return (8.4)

   RMA C900612350-001 · pickup requested · return due 2027-01-27.

   System
8. 2026-11-20 10:31 CT

   001

   Status → Accepted (8.1)

   Authorization A123456 approved and now used. Authorization timeline ↗

   System · submit checks
9. 2026-11-20 10:31 CT

   claim

   Claim submitted

   2 lines · debit memo DM-55812.

   Dana Wells · Business Customer

**Black** spec

**Teal / P** proposed

Newest first

The latest entry is on top, as §15.1.5 asks p.100. Entries saved in the same second keep the order they happened in.

All lines together

One timeline per claim, each entry tagged with its line. Opening it from a line shows that line only ([Q-147](open-questions.md#Q-147)).

The exact message

A rejection shows the very text the submitter received, saved at that moment, not rewritten later (§15.2.2.1.1) p.100.

Order numbers

A part sent out or a credit shows the AS400 order header and line numbers (§15.2.2.2.1, §15.2.2.3.1) p.100–101.

Who did it

A person's name and group, or the system step: submit checks, the nightly 45-day job, the AS400 feed.

Times

US Central time, like every other date in Web Warranty, with "CT" so nobody has to guess.

3 · An authorization's timeline

## Every status change, and the reason when it is refused

"Shall document an Event every time the Authorization Status Field changes" (§15.3.1) p.101. The example is the authorization used on line 001 above.

Authorization A123456 · Timeline

Tech Support · authorization lookup

1. 2026-11-20 10:31 CT

   Used on a claim P

   Claim C900612350, line 001. Claim timeline ↗

   System · submit
2. 2026-11-12 16:05 CT

   E-mail sent P

   Authorization number sent to the contractor.

   Kim Ruiz · Tech Support Admin
3. 2026-11-12 16:04 CT

   Status → Approved

   Serial checked; no earlier authorization for it (§6.3) p.60.

   Kim Ruiz · Tech Support Admin
4. 2026-11-12 15:58 CT

   Comment

   Homeowner reports the unit stopped draining; fault code confirmed on the phone.

   Kim Ruiz · Tech Support Admin
5. 2026-11-12 15:52 CT

   Request created P

   Dehumidifier E100, serial E100A2210457.

   Lee Moore · Tech Support

**Black** spec

**Teal / P** proposed

Refused or void

The entry shows the reason from the Rejection field, for example "Void, Authorization not Submitted within 6 months" (§15.3.1.2, §6.8.1.2) p.64, 101.

Expired, then brought back

Both steps are entries: the nightly job sets it to Void, and Tech Support sets it back to Approved (§6.8.2) p.64.

Linked both ways

The claim line links to the authorization's timeline (§15.2.1.1.1) p.100, and the authorization links back to the claim that used it.

Overrides

An override shows who made it and why, as Authorization already records ([Q-83](open-questions.md#Q-83)).

4 · What goes on the timeline

## The entries the spec asks for, and the ones we add

The spec lists status changes, rejections, order numbers and receipts. We add the other steps the earlier modules already record, so the timeline answers "what happened to this claim?" without opening other screens.

| Entry | What it shows | Source |
| --- | --- | --- |
| Claim submitted | Who submitted, how many lines; the first entry of every claim | §15.2 p.100 |
| Status change, 8.1 to 8.9 | Old and new status, and who or which step changed it | §15.2.2 p.100 |
| Rejected | The exact message sent to the submitter | §15.2.2.1.1 p.100 |
| Part sent out | AS400 order header and line numbers | §15.2.2.2.1 p.100 |
| Credit given | AS400 order header and line numbers | §15.2.2.3.1 p.101 |
| Part received | Date, location, condition, who received it | §15.2.3, §9.7 p.88, 101 |
| Authorization on the line | A link to the authorization's timeline | §15.2.1.1.1 p.100 |
| Authorization status change | Old and new status; the reason when Rejected or Void | §15.3.1 p.101 |
| Comment | Free text, name, date and time | §15.1.4 p.100 |
| Edits to a claim line | Field, old and new value, who, and the reason where one is required | P [Q-107](open-questions.md#Q-107) |
| Return label, pickup, tracking, delivery | RMA, carrier, tracking number | P Returns |
| Receipt undone, late part decided | Who, when and why | P [Q-115](open-questions.md#Q-115), [Q-104](open-questions.md#Q-104) |
| Order held, refused by AS400, resent, part substituted | The reason and who fixed it | P Credits and orders |
| E-mails sent | Which e-mail went to whom, and when | P |
| Authorization created, edited, e-mailed, used, overridden | Who and what changed | P Authorization |

5 · Comments

## Notes that keep their author and their date

"Shall allow free form text for a comment", with the date, time and user name (§15.1.4) p.100. Today in WW 1.0 there is one notes box per claim, and each save replaces what was there.

Free text

Any text, line breaks kept, up to 4,000 characters. No formatting and no attachments; attachments stay on the claim and the authorization.

On a line or on the claim

A comment can be tied to one line, or to the claim as a whole. On an authorization it belongs to the authorization.

Never rewritten

A comment cannot be edited or deleted. A correction is a new comment. RP Admin can hide one with a reason, for example personal data typed by mistake; the timeline then shows who hid it and when ([Q-148](open-questions.md#Q-148)).

Employees only

Comments are never shown to customers, on any screen or e-mail ([Q-150](open-questions.md#Q-150)).

6 · Who does what

## Every employee who can open the claim sees its timeline

✓ in the spec · P proposed · – no.

| Action | Customers DUC BC BCA FSS | TS BSM | TSA BSMA | INS ENG | RP Receiving | RP Admin |
| --- | --- | --- | --- | --- | --- | --- |
| See a claim's timeline | – | ✓ | ✓ | ✓ | ✓ | ✓ |
| See an authorization's timeline | – | ✓ | ✓ | ✓ | ✓ | ✓ |
| Add a comment | – | ✓ | ✓ | ✓ | ✓ | ✓ |
| Hide a comment, with a reason | – | – | – | – | – | P |

The spec says "Internal Users as defined in section 4.2" (§15.1.1) p.100, which covers every employee group. None of the group sections in §4.2 mentions the timeline, so we read it as every internal group that can open the claim or the authorization ([Q-151](open-questions.md#Q-151)). No brand limits which claims an employee can open: there is one site at warranty.researchproducts.com, and only the access group and customer numbers decide ([Q-74](open-questions.md#Q-74); AprilAire, 2026-12-10).

7 · Claims that come from WW 1.0

## Their history starts with what WW 1.0 kept

All WW 1.0 claims and authorizations move to WW 2.0. WW 1.0 keeps only the date a claim was created and its current status, plus undated notes. So a migrated claim's timeline starts with one entry for the move, followed by its old notes as comments ([Q-149](open-questions.md#Q-149)).

Claim 900004512 · Timeline

migrated from WW 1.0

1. date not recorded

   claim

   WW 1.0 note

   Waiting on serial from dealer. Unit shipped back 5/2.

   Author not recorded in WW 1.0
2. 2017-04-18 14:22 CT

   claim

   Migrated from WW 1.0

   Created on this date in WW 1.0 · WW 1.0 status APPROVED → Closed (8.8).

   Migration

Claims in the export

8,093

From March 2016 to September 2017, each with a creation date and one current status.

Claim notes

203

Claims with text in their one notes box, no author and no date.

Line notes

1,043

Of 11,177 lines, written by engineers during review, dated with the test date where it is valid.

Authorization notes

731

Of 2,470 authorizations, one notes box each.

How the WW 1.0 statuses map to the new ones is [Q-50](open-questions.md#Q-50).

8 · Compared with WW 1.0

## What changes for the people who use it today

| Topic | WW 1.0 today | WW 2.0 |
| --- | --- | --- |
| Status history | Only the current status. When it changes, the old one is gone, with no date and no name | Every change kept, with time and who or which step made it |
| Notes on a claim | One notes box shared by Tech Support and the warehouse. Each save replaces it; no name, no date | Comments, each with name, date and time, all kept |
| Notes on a line | One box filled during engineer review | Comments on the line; inspection notes stay a field of the line (Claim Processing) |
| Notes on an authorization | One box, replaced on each save | Comments on the authorization's timeline |
| Order and receipt | Not kept on the claim | Order numbers and the receipt are entries with their date |
| Rejection message | Not kept | The exact text sent, on the timeline |

### Unclear in the spec

**A sentence copied from another section.** §15.2.1.1 repeats the claim-line rule about "Authorization Required" in the parts table (§7.2.9.8) p.72, 100. Read with the sentence under it, we take it to mean: when a claim line has an authorization, its entries link to that authorization's timeline.

**"This will be a maintenance item."** A reviewer's comment on §15.2 p.100. We do not know what it refers to; we build the timeline with everything else ([Q-152](open-questions.md#Q-152)).

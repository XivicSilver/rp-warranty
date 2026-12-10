<!-- Generated on 2026-12-10 from artifacts/ww2-authorization.html (published page: https://claude.ai/artifact/BTV1i283v1u2PBu5TLAM4s). -->

Web Warranty 2.0 · module 5 · spec §6

# Whole-unit authorization: the number a dehumidifier claim needs first

When a whole dehumidifier, residential or commercial, comes back under warranty, the customer or contractor first calls tech support. Tech support checks that the right diagnostics were done and issues an authorization number. The claim line for that unit cannot be accepted without it (§6, §8.1.3) p.58 p.76.

Who issues it

Tech support

TS TSA BSM BSMA and RP Admin. Customers never see these screens (§6.1) p.58.

The number

A123456

"A" and six random digits, never repeated. A seventh digit once all are used (§6.5) p.62.

Outcomes

3

Approved Rejected Void . Every change shows on the authorization's timeline (§15.3) p.101.

Valid for

6 months

No claim within 6 months: Void. Tech support can bring it back (§6.8) p.64.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code read for comparison · Screens 5.1–5.9 as in the Warranty 2.0 Access Matrix · Technical detail: [Warranty 2.0 Authorization Tech Spec](authorization.md) · Prepared 2026-11-25, updated 2026-12-07 with AprilAire's answers and 2026-12-10 (one site at warranty.researchproducts.com, no brand on the site)

1 · The big picture

## From the phone call to the accepted claim

The authorization is its own record, made before the claim. The claim finds it by the unit's serial number, so nobody has to type the number in. Once the claim is accepted, that serial can never be claimed again.

![Diagram](authorization-functional-diagram-1.png)

**Which lines need it.** The Parts Authorized for Warranty table decides (§13.5.1.12) p.95–96: when the part number is the model number and the product line contains "dehum", the answer is Yes. In practice: a whole dehumidifier. Other whole units need no authorization; for them the claim checks instead whether the serial was already replaced (§7.2.9.9) p.72–73.

2 · Who does what

## Only tech support and RP Admin work with authorizations

RP Admin can do everything (§4.2.11.1) p.51. Installers, engineering, receiving and the other internal groups have no authorization screens.

| What | TS | TSA | BSM | BSMA | RP Admin | Spec |
| --- | --- | --- | --- | --- | --- | --- |
| Create a request, look up, e-mail again, edit | ● | ● | ● | ● | ● | §6.1, §6.7 p.58 p.63–64 |
| Call ID on the request | required | required | optional | optional | optional | §6.2.10 p.59 |
| Override a rejected authorization | – | ● | – | ● | ● | §6.4.1 p.62 |
| Bring back an expired authorization | ● | ● | – | [Q-35](open-questions.md#Q-35) | ● | §6.8.2.1 p.64 |
| Sent straight to the form when their claim line has none | ● | ● | [Q-27](open-questions.md#Q-27) | [Q-27](open-questions.md#Q-27) | ● | §7.2.9.8.4 p.72 |

Only the access group and the customer numbers decide which authorizations a user sees. There is one site at warranty.researchproducts.com and no brand on it ([Q-74](open-questions.md#Q-74); AprilAire, 2026-12-10).

3 · Filling in the request

## Type the serial first; the system fills in the rest it can

The module opens on three tabs, as drawn in Figure 11 p.58: New Authorization, Authorization Lookup and Override Authorization. The last one is only for the groups that may override. The form follows Figure 12 p.59.

Web Warranty

Hello, Dana

New Authorization

Authorization Lookup

Override Authorization

Serial number

E070A1234567

Disposition

from AS400

Customer e-mail

pat@example.com

Pickup address

Expected return date

Call ID *

Reason

Install date

2024-09-02

Model #

E070

Build date

2024-03-11

Submitted by

dana.k

Submit

**Black** required

**Red** filled in

**Teal** optional

* optional for BSM Crawl

### Tech support types

- **Serial number** , required. It must be a real serial (§6.2.1, §6.2.6).
- **Customer e-mail** , required. The authorization e-mail goes here by default (§6.2.3).
- **Reason** , required (§6.2.11). Free text or a list: [Q-34](open-questions.md#Q-34).
- **Call ID** , required for TS and TSA, optional for BSM Crawl (§6.2.10).
- **Install date** , optional, prefilled from an earlier claim for the serial. The 5-year warranty starts at install, and the build date alone cannot tell (AprilAire, [Q-82](open-questions.md#Q-82)).
- **Pickup address** and **expected return date** , optional (§6.2.4–5). The pickup address later becomes the address on the return label (§10.1.4.1) p.89.

### The system fills in

- **Model and build date** from the Serial Number Birth Certificate table (§6.2.7–8). AprilAire IT has to build or point to this table (Fig. 15 p.65).
- **Disposition** from AS400 (§6.2.2). It later decides whether the unit must be sent back (§7.2.9.10.4) p.73. Nothing found: [Q-64](open-questions.md#Q-64).
- **Submitted by** : the signed-in user (§6.2.9).
- **Earlier claims** for the serial, listed under the form; the install date comes from them ([Q-82](open-questions.md#Q-82)).

Which other fields to add, such as a delivery address or an internal e-mail (comment MC24 p.73): [Q-33](open-questions.md#Q-33).

4 · What happens on Submit

## The serial's history decides

Every submit is saved, even a rejected one, so Lookup shows the whole story of a serial (§6.3, §6.6) p.60–63. A rejected one keeps its reason in a Rejection field, and the user is told why (§6.3.1.3, added by AprilAire, [Q-80](open-questions.md#Q-80)).

![Diagram](authorization-functional-diagram-2.png)

The texts the spec fixes

On the voided old one: "Void, newer authorization submitted". On a "no": "Already Previously Authorized" (§6.3.1.3) p.60.

Then: e-mail it?

To the customer e-mail or another address, with an optional copy to yourself. Or no e-mail at all (§6.3.2) p.61. What it says: [Q-67](open-questions.md#Q-67).

Override

TSA and BSMA can turn a rejected request into an approved one: a required reason, optional pictures (§6.4) p.62. AprilAire wrote "Tech can override"; whether that means every TS user: [Q-83](open-questions.md#Q-83).

Serial not found

A serial missing from the Birth Certificate table is rejected and can be overridden (§6.4). The table will hold past serials too, back to the printed lists from before 10in6 ([Q-84](open-questions.md#Q-84)).

5 · The life of an authorization

## Approved, Rejected, Void, and how it moves between them

"Used on a claim" is not a status. It is a mark with the claim number, set when a claim using the authorization is submitted (§6.7.2.4–5) p.63. A claim that is only saved does not use it up.

![Diagram](authorization-functional-diagram-3.png)

After 6 months unused the text is "Void, Authorization not Submitted within 6 months" (§6.8.1) p.64. Whether a brought-back one gets another 6 months: [Q-63](open-questions.md#Q-63). Whether a rejected or deleted claim frees the authorization: [Q-62](open-questions.md#Q-62).

6 · Authorization Lookup

## One table to find, re-send and fix authorizations

Every field of every authorization, in a table with Edit, E-mail and Override buttons, as in Figure 13 p.63.

Search

"Contains" search on any field. Pictures attached: yes or no (§6.7.2.2–3).

Which claim

Two columns: used on a claim, and the claim number (§6.7.2.4–5).

E-mail again

To the row's customer e-mail, or to an address typed in (§6.7.2.6).

Edit

In the table, or in a form opened from the row (§6.7.2.10). Which fields: [Q-66](open-questions.md#Q-66).

Override

On a rejected row, by TSA or BSMA (§6.7.2.7).

Bring back

On a row voided because it expired, by TS or TSA (§6.7.2.9).

7 · On the claim

## When a claim line is a whole dehumidifier

The authorization field shows only on lines that need it, and the system finds the number from the line's serial (§7.2.9.8.1–3) p.72. Three things can happen.

### An approved, unused one exists

Anyone filling in the claim

1. The number fills in by itself.
2. Whether the unit goes back comes from its disposition in AS400 (§7.2.9.10.4) p.73.
3. The return address can start from the pickup address (comment PH23).

### None, and the user is tech support

TS TSA; BSM and BSMA: [Q-27](open-questions.md#Q-27)

1. Taken straight to the authorization form (§7.2.9.8.4) p.72, with serial and e-mail carried over.
2. After approval, back to the claim line with the number filled in.

### None, and the user is anyone else

Customers and other internal groups

1. The claim is saved, not submitted.
2. The message says an authorization is needed, with the call center number (§7.2.9.8.5) p.72.
3. After the call they reopen it from Saved Incomplete Claims (§7.1) p.65; the number then fills in from the serial (AprilAire, [Q-85](open-questions.md#Q-85)). Who finishes it: [Q-58](open-questions.md#Q-58).

### Compared with WW 1.0

|   | WW 1.0 today | WW 2.0 |
| --- | --- | --- |
| What the user types | The authorization number **and** the serial | Only the serial |
| How the search starts | The **Lookup** button | On its own, once the serial is entered (our proposal; the spec names no button) |
| What it searches by | The pair number + serial; both must match | The serial (§7.2.9.8.3) p.72 |
| No authorization | The line cannot be added to the claim | The claim is saved as a draft, with the call center number (§7.2.9.8.5) |

Simpler for the customer, but WW 2.0 loses one check: today, having the number shows the customer spoke to tech support. AprilAire chose this simple way: the number is found by serial each time the saved claim is opened, and tech support can e-mail it to the customer (§7.2.9.8.3, §6.3.2.1, [Q-85](open-questions.md#Q-85)). A serial typed differently on the claim finds nothing until the customer corrects it.

### After the claim is submitted and accepted

Marked as used

The authorization records the claim number and no longer expires.

Accepted only with it

A line that needs an authorization is not accepted without one (§8.1.3) p.76.

Not eligible again

On acceptance the serial goes on the Serial Numbers not Eligible for Warranty list (§13.9.2.1.1) p.98.

Return label

Uses the pickup address from the authorization when it was filled in (§10.1.4.1) p.89.

Timelines linked

The claim's timeline links to the authorization's timeline (§15.2.1.1) p.100.

8 · WW 1.0 today

## What tech support does now, and what changes

WW 1.0 calls them pre-authorizations. Every admin user can issue them, the customer types the number on the claim, and a serial that once had one is blocked for good.

| Topic | WW 1.0 today | WW 2.0 |
| --- | --- | --- |
| Who | Any user with the admin role | TS, TSA, BSM, BSMA and RP Admin, with different rights |
| The form | Contact name and e-mail, dealer name and ZIP, model picked from a list, reason code, install date, serial, notes, "Do not issue credit", return or field scrap | Serial first; model, build date and disposition looked up; customer e-mail, pickup address, return date, Call ID, reason. Install date optional, prefilled from earlier claims ([Q-82](open-questions.md#Q-82)); the claim line also asks for it (§7.2.9.13) p.73. |
| Checks | "Check Related Claims": the serial must not be on a do-not-warrant list, and a warning after 5 years from install | The serial must be real and not on the Not Eligible list; the cases in section 4. Earlier claims listed. No age warning, because the warranty starts at install ([Q-82](open-questions.md#Q-82)) |
| Serial already authorized | Always refused: "The serial number has already been used for an authorization!" | Void the old one, get it back, or override |
| The number | "A" + 6 random digits | Same format, so WW 1.0 numbers stay valid (§6.5.4) |
| Statuses | New, Used. No expiry. | Approved, Rejected (with reason), Void; 6-month expiry; timeline |
| E-mail | Always sent to the contact e-mail, from office@aprilaire.com | Customer e-mail, another address, a copy to yourself, or none |
| Lookup | Search by number or serial, 10 per page; a few fields editable | Search on every field; e-mail again, override, bring back, edit |
| On the claim | The customer types number and serial and presses Lookup; a dehumidifier is known by its product category | Found by serial; known from the Parts Authorized table |
| Return or not | Chosen by tech support on the authorization; never in Canada | From the disposition in AS400; never outside the US (§7.2.9.10.2) p.73 |

### What WW 1.0 does that the spec leaves out

**"Do not issue credit": not kept.** AprilAire: the system allows both credits and parts, and an authorization is Approved, Void or Rejected ([Q-80](open-questions.md#Q-80)). The 64 WW 1.0 authorizations that have it keep it as a note in their history.

**Return or field scrap.** Today tech support decides, about half each way. The spec takes it from the disposition in AS400. May tech support still change it? [Q-81](open-questions.md#Q-81)

**Checks before the number.** Today "Check Related Claims" lists the unit's earlier claims, including the units it replaced, refuses a serial on the do-not-warrant list and asks for confirmation after 5 years from the first install. §6 does none of this; the spec checks the not-eligible list only on the claim (§7.2.9.5.3) p.71. AprilAire added the Not Eligible refusal to §6.3 and the earlier-claims lookup for the install date; the age warning is dropped because only the build date is known: [Q-82](open-questions.md#Q-82)

**Contact and dealer.** Today the authorization keeps the contact name and the dealer; §6.2 keeps only the customer e-mail. Part of [Q-33](open-questions.md#Q-33).

Every WW 1.0 authorization moves to WW 2.0 with its number (§6.5.4) p.62. How their statuses carry over: [Q-32](open-questions.md#Q-32).

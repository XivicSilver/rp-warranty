<!-- Generated on 2026-12-10 from artifacts/ww2-submit-claim.html (published page: https://claude.ai/artifact/CXThVrSxKBYveHMMV1DKPo). -->

Web Warranty 2.0 · module 6 · spec §7

# Submitting a claim: one form, many lines, checked as you type

A claim is one customer's request for warranty on one or more items. Each item is a line: a part, or a whole unit. The form fills in what it can, such as the customer, the model from the serial and the install date, and checks each line while it is being typed. On Submit every line gets its own result, accepted or rejected (§7, §8) p.65–76.

Who submits

9 groups

Customers DUC BC BCA FSS, and employees TS TSA BSM BSMA plus RP Admin on behalf of a customer (§4) p.10–51.

The number

C900612345

"C" and 9 digits, counting on from the last WW 1.0 claim. Given when the claim is started (§7.2.1, §7.2.6) p.66–67.

Lines

up to 1,000

Numbered 000 to 999. Each line has its own brand, model, part, reason and install date (§7.2.9) p.71.

Never lost

autosave

Every change is saved. A claim not yet submitted waits in Saved Claims (§7.1) p.65.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code read for comparison · Technical detail: [Warranty 2.0 Submit Claim Tech Spec](submit-claim.md) · Prepared 2026-11-26, updated 2026-12-10 (one site at warranty.researchproducts.com, brand only on the claim line)

1 · The big picture

## From "Start new claim" to a credit or a replacement part

The form follows Figure 15 p.65: first the header, which is the same for the whole claim, then the lines one after another, then Submit. What happens after acceptance belongs to the next modules: returns, credits and no-charge orders.

![Diagram](submit-claim-functional-diagram-1.png)

**Part or whole unit.** The spec has no separate "whole unit" choice. A line is a whole unit when its part number is the model number itself (§7.2.9.6.1.2) p.72. Whole units bring extra steps: authorization for dehumidifiers, the "already replaced" check, and the pickup address.

2 · Who does what

## Customers submit for themselves, employees for a customer

The access group decides how the customer number is found, and which claim type applies. Inspector, engineering and receiving cannot submit claims (§4.2.7–4.2.10) p.41–50.

| Group | Customer number | Claim type | Spec |
| --- | --- | --- | --- |
| DUC Direct Use Consumer | Their own, automatic | Part Claim | §7.2.2.1, §7.2.8.5, §7.2.9.17.3 p.66–74 |
| BC BCA Business Customer and its administrator | Automatic; picked from a list when they have several | Credit Claim, or Part Claim if on the Send Parts table | §7.2.2.2, §7.2.8.4–5, §7.2.9.17 p.66–74 |
| FSS Field Service Supplier (installer) | Not said in §7 | Not said ([Q-21](open-questions.md#Q-21)) | §4.1.4.3 p.16 |
| TS TSA BSM BSMA | Looked up by company name, address, earlier claims or product registration | They choose | §7.2.3, §7.2.8.3, §7.2.9.17.2 p.66–74 |
| RP Admin | Like tech support (our reading) | They choose (our reading) | §4.2.11.1 p.51 |

**Credit or Part.** A Credit Claim ends in a credit to the customer's account in AS400 (§11) p.90. A Part Claim ends in a free replacement part, shipped on a no-charge order (§12) p.90. Business customers who should get parts instead of credit are listed in the Business Customers Send Parts table (§13.8) p.98. The type is set once per claim, so all its lines are of the same type.

**Brand.** The site is one site at warranty.researchproducts.com with no brand of its own. The only place a brand may appear is the claim line: a Brand dropdown from the Brand table (§7.2.9.17, §13.3) p.74–75, the same for every group. AprilAire said this is the only place a brand may appear (AprilAire, 2026-12-10); whether it is shown is still to confirm ([Q-79](open-questions.md#Q-79)).

3 · The form

## A header once, then one block per line

As drawn in Figure 16 p.66. Red fields are filled in by the system. Teal fields are only for employees. The Save button is not drawn in the figure, but saving is in the text (§7.1.1) p.65; autosave keeps it from being needed.

Web Warranty

Hello, Sam

Home

New Claim

Saved Claims

History

Claim #

C900612345

Claim date

2026-11-26 10:42

Customer #

104233 · Midwest Supply

Address

1200 Main St, Madison WI

Claim type

Credit Claim

Line 000 · Brand

AprilAire ▾

Product line

Dehumidifier

Model #

E070

Serial #

E070A1234567

Part #

E070 (whole unit)

Auth #

A482113 · found

Return required

Yes

Reason code

Not dehumidifying

Install date

2024-05-02

Debit memo

DM-55120

Add another line

Submit

**Black** you fill in

**Red** filled in

**Teal** employees only

### The header

- **Customer number.** Customers do not type it: it comes with their account. Employees look the customer up (§7.2.2–7.2.3) p.66–67.
- **Address.** Picked from the customer's addresses, or added. It is checked, and a corrected address is offered (§7.2.4) p.67.
- **Registration data** of the customer is attached to the claim (§7.2.5) p.67.
- **Claim type** , see section 2.

### Each line, in this order

- **Brand** , a dropdown, if AprilAire keeps it ([Q-79](open-questions.md#Q-79)). We propose it is filled in from the product line when that is picked first, and that a chosen brand narrows the Product line and Model lists. Then **Claim cause** for employees (optional).
- **Product line** , **Model #** , **Serial #** when the model needs one, **Part #** . The part name is filled in.
- **Authorization** , only when the line needs one. It is found by serial (§7.2.9.8) p.72.
- **Return required** , decided by the system (§7.2.9.10) p.73.
- For a whole unit that must come back: an **alternate pickup address** (§7.2.9.11).
- **Reason code** , **Install date** , **Debit memo** (§7.2.9.12–14) p.73.

4 · Checks while typing

## The line tells you at once what is wrong

Most checks run as soon as a field is filled, not at the end. Some only warn, some stop the line.

Serial needed?

Only when the product line and model are on the Serial Number Required table (§7.2.9.5.1) p.71. Which date counts for its effective date: [Q-25](open-questions.md#Q-25).

Is the serial real?

It must be in the Serial Number Birth Certificate table, which also gives the model and build date. If the model differs, the form offers to change it (§7.2.9.5.2) p.71. The table: [Q-24](open-questions.md#Q-24).

Not eligible?

A serial on the Not Eligible list cannot get warranty. Customers also get the call-center number, with the claim and line number to quote (§7.2.9.5.3) p.71. Warn or reject: [Q-59](open-questions.md#Q-59).

Authorization

Whole dehumidifiers need one. It is found by serial. If none exists, tech support is sent to the authorization form; anyone else has the claim saved and gets the call-center number (§7.2.9.8.4–5) p.72.

Already replaced?

For other whole units the system looks for an earlier claim that replaced this serial. If found, the line is rejected; a tech support administrator can override with notes and pictures (§7.2.9.9) p.72–73.

Must it come back?

Never outside the US. Otherwise the Parts Authorized table decides, or for authorized units the disposition in AS400 (§7.2.9.10) p.73.

Install date

Filled in from the product registration or an earlier claim on the same serial. If it is before the unit was built, the form asks you to correct it (§7.2.9.13) p.73.

Debit memo used before

Only a notice, it does not stop the claim (§7.2.9.14) p.73. Rules: [Q-28](open-questions.md#Q-28), [Q-57](open-questions.md#Q-57).

Part replaced by a newer one

When a part is obsolete, the form says which part will be sent instead (§7.2.9.15.2, §12.2.1) p.74 p.90.

**Missing fields** are highlighted, and the line cannot be added or the claim submitted until they are filled (§7.2.9.15.1, §7.2.9.16.1) p.74.

5 · Submit

## Every line gets its own answer

On Submit each line is checked against the acceptance rules of §8.1 p.76: required fields filled, part on the warranty list, authorization present when needed, and the serial not already claimed as a whole unit. The status is kept per line (§8) p.76.

### Accepted

1. The user is told, and the line is saved (§7.2.9.16.3).
2. If the part must come back: a return number and label (§10) p.89.
3. Credit Claim: credit in AS400. Part Claim: a free part on a no-charge order (§11–12) p.90.
4. A whole unit's serial goes on the Not Eligible list (§13.9.2) p.98.

Next statuses such as Awaiting Return or Credit Submitted: module 7, Claim Processing.

### Rejected

1. The user is told why; the same text goes on the claim's timeline (§7.2.9.16.4, §15.2.2.1.1) p.74 p.100.
2. The claim can be edited and submitted again.
3. Whether accepted lines stay untouched when it is submitted again is not written down; we propose they do.

The spec sometimes speaks of "the claim" being accepted or rejected (Fig. 17 p.76). How the claim's own status is summed up from its lines: [Q-41](open-questions.md#Q-41).

6 · Saved claims

## Stop any time, come back later

A claim is saved on every change (§7.1.4) p.65. Saved Claims lists the user's unfinished claims, and those of their customer number; opening one brings back the form where it was left (§7.1.2–7.1.5).

Waiting for an authorization

When a customer's dehumidifier line has no authorization, the whole claim is saved, not sent (§7.2.9.8.5.1) p.72. Who finishes it: [Q-58](open-questions.md#Q-58). How the customer gets back to it: [Q-85](open-questions.md#Q-85).

The number is already taken

The claim number and date are given when the claim is started (§7.2.6) p.67, so a claim left unfinished keeps its number. We add a separate "submitted on" date for reports and the authorization's 6-month limit.

Not described

Deleting an unfinished claim, how long it is kept, and whether a customer sees a claim an employee started for them.

7 · WW 1.0 today

## What customers do now, and what changes

Today only business customers with the Customer role file claims, on one page that keeps the lines in memory until Submit.

| Topic | WW 1.0 today | WW 2.0 |
| --- | --- | --- |
| Who | Business customers only. Employees cannot file for a customer. | Homeowners, business customers, installers, and employees on behalf of a customer |
| Customer | The user picks a "branch location" (customer number and ship-to); anyone knowing a customer number and ZIP can link one, with no approval | Comes with the account; employees look it up. Linking checks: [Q-15](open-questions.md#Q-15) |
| Contact | Contact name, phone and e-mail typed on each claim; dealer name and ZIP on each line | Not in the spec |
| Lines | Category, part, quantity 1–99, install date, reason, dealer. A dehumidifier needs the authorization number and serial typed, then Lookup. | Brand, product line, model, serial when needed, part, reason, install date, debit memo. No quantity. Authorization found by serial. |
| Serial on parts | Never asked | Asked when the model is on the Serial Number Required table |
| Warranty period | Install date at most 66 months back, for every product, checked only in the browser | No warranty period in the spec |
| Saving | None: lines are lost on time-out or sign-out | Autosave and Saved Claims |
| One claim or several | One claim for all part lines, plus one claim per dehumidifier, each with its own number and e-mail | One claim with any number of lines, a status per line |
| Claim number | 9 digits, 900000001 onwards; duplicates happen | "C" + 9 digits, continuing the sequence, never repeated |
| Replacement unit | The serial of the new unit is typed on the line, and the history follows it back to the first unit | "Replacement Serial #" drawn in Figure 16 but not described |
| After Submit | Confirmation page, a printable return form, an e-mail to the customer, a notice to Logistics for dehumidifiers that come back | A message on screen; e-mails not described in §7 |
| Brand | None | Only on the claim line, as a dropdown, if kept |
| Attachments | None | Only for overrides |

### What WW 1.0 does that the spec leaves out

**A warranty period.** WW 1.0 refuses an install date older than 66 months. The spec has no warranty period at all, so any install date would pass.

**Quantity.** WW 1.0 claims up to 99 of a part on one line. The spec has one item per line, so 20 filters would be 20 lines.

**Contact and dealer.** WW 1.0 keeps who to call about the claim and which dealer sold or installed each item. The spec keeps neither.

**The replacement unit.** WW 1.0 links a replacement unit to the one it replaced, so its warranty counts from the first install. In the spec the replacement would start a fresh warranty.

**Confirmation e-mail.** WW 1.0 e-mails the customer what to send back and what not to. §7 describes no e-mail.

The proposed questions for these, and the other open points, are in the technical page. Every WW 1.0 claim moves to WW 2.0; how their statuses carry over: [Q-50](open-questions.md#Q-50).

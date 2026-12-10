<!-- Generated on 2026-12-10 from artifacts/ww2-lookup.html (published page: https://claude.ai/artifact/XRoVMygjp1H2im53ZcfGwB). -->

Web Warranty 2.0 · module 10 · spec §9.1–9.5

# Claim lookup and export: find any claim, and take the list to Excel

One screen lists claims, with filters on the left and a table on the right. Customers see the claims of their own customer number; employees see every claim. The table has two views: one row per claim, or one row per claim line. A click opens the claim: an unfinished one opens in the claim form, a submitted one in the claim view. Whatever the list shows can be exported to Excel (§9.1–9.5) p.80–87.

Customers

own customer #

Only the claims of their own customer number, whoever submitted them (§9.1.1, §9.4.1) p.81, 86.

Employees

all claims

Every claim, every brand, every customer (§9.1.2) p.81.

Two views

summary · detailed

One row per claim by default, or one row per line (Figure 19) p.80.

Export

to Excel

The table on screen, as an Excel file (§9.5.1) p.87.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code and data export read for comparison · Before this: [Warranty 2.0 Credits and Orders](credits-and-orders-functional.md) · Technical detail: [Warranty 2.0 Claim Lookup Tech Spec](claim-lookup.md) · Prepared 2026-12-02 · updated 2026-12-10: one site at warranty.researchproducts.com, no brand portals (AprilAire)

1 · The big picture

## From the list to the right screen

The spec draws this as Figure 18 p.80. The list is the starting point for almost everything an employee does with a claim after it is submitted.

![Diagram](claim-lookup-functional-diagram-1.png)

2 · The list

## Filters on the left, the claims on the right

Laid out as in Figure 19 p.80. The example shows what an employee sees.

Claims

Tech Support · all customers

Claim date

last 90 days

Customer

allied

Product line

Humidifiers ▾

Model #

600 ▾

Part #

any ▾

Serial #

Debit memo

Status

any ▾

Claim # P

RMA P

+ 9 more filters

Summary

Detailed

14 claims

Export

| Claim # | Debit memo | Claim date | Submitter | Customer P | Brand P | Lines P | Status P |
| --- | --- | --- | --- | --- | --- | --- | --- |
| C900612346 | DM-55120 | 2026-11-30 | A. Moreno | 104233 Allied Supply | AprilAire | 3 | 2 open · 1 closed |
| C900612290 | DM-55088 | 2026-11-24 | A. Moreno | 104233 Allied Supply | AprilAire | 1 | Closed |
| C900611975 | – | 2026-10-02 | R. Iqbal | 104233 Allied Supply | AprilAire | 2 | Unsubmitted |

Newest first · 50 per page

‹ 1 ›

**Black** spec

**Teal / P** proposed

Summary view

One row per claim. The spec lists four columns: claim number, debit memo, claim date and submitter name (§9.1.3) p.81. We propose adding the customer, the brand, the number of lines and the status ([Q-41](open-questions.md#Q-41), [Q-131](open-questions.md#Q-131)).

Detailed view

One row per claim line: part, serial, reason, status, Return Required, RMA, due date, credit or shipping details. It is also the view Receiving works from (§9.7.3.4) p.88.

Brand

There is one site, at warranty.researchproducts.com, and no brand on it, so nothing is hidden by brand ([Q-74](open-questions.md#Q-74), settled 2026-12-10). Each claim line carries its brand, so the list can show a Brand column and filter on it.

Buttons on a row

Edit and Receipt, as in Figure 19, shown only to the people allowed to use them (sections 6 and [Returns](returns-functional.md)).

3 · Search

## What you can search by

Text fields match on "contains", and several filters combine (§9.3.1.20–21, §9.4.16–17) p.86–87. Case does not matter.

| Filter | Customers | Employees | Spec |
| --- | --- | --- | --- |
| Claim date range | ✓ | ✓ | §9.4.15, §9.3.1.17 |
| Submitter name, submitter username | ✓ own customer # | ✓ | §9.4.10–11, §9.3.1.12–13 |
| Product line, model, part, serial, reason code | ✓ | ✓ | §9.4.5–9, §9.3.1.7–11 |
| Claim status; submitted or unsubmitted | ✓ | ✓ | §9.4.12–13, §9.3.1.14–15 |
| Debit memo | ✓ | ✓ | §9.4.14, §9.3.1.19 |
| Customer address | ✓ own | ✓ | §9.4.4, §9.3.1.5 |
| Customer name, customer number | – | ✓ | §9.3.1.3–4 |
| Location | – | ✓ | §9.3.1.6 · meaning unclear ([Q-130](open-questions.md#Q-130)) |
| Invoice number | – | ✓ | §9.3.1.16 |
| Build date range | – | ✓ | §9.3.1.18 · from the serial table ([Q-24](open-questions.md#Q-24)) |
| Claim number, RMA | P | P | In Figure 19, missing from the lists ([Q-133](open-questions.md#Q-133)) |
| Brand, authorization number | P | P | Not in the spec |

The lists in the spec have no claim number, although Figure 19 shows a "Claim #" filter. Looking a claim up by its number is the most common search, so we add it, with the RMA, for everyone.

4 · Opening a claim

## Unfinished claims open in the form, the others in the claim view

| The claim is | Opens | Spec |
| --- | --- | --- |
| Saved, not yet submitted | The claim form, to carry on ([Q-85](open-questions.md#Q-85)) | §9.1.4.2 p.82 |
| Submitted, every line accepted or further on | The claim view: customers see §9.2 and §9.4, employees see §9.3 | §9.1.4.1 p.81 |
| Submitted, with rejected lines | The claim view, with the rejected lines marked and a "Fix and resubmit" button for them ([Q-89](open-questions.md#Q-89), [Q-134](open-questions.md#Q-134)) | Not covered |

Everyone sees

Everything entered on the claim, broken out by line, with each line's status, Return Required, RMA and return date, the credit details or the shipping details (§9.2.1) p.82–84.

Only employees see

The cost of each part (§9.3.2.2) and, per line, the inspection notes and the true warranty cost (§9.3.2.3) p.86. Where they come from: [Q-43](open-questions.md#Q-43), [Q-54](open-questions.md#Q-54).

Not your claim

A customer who types the address of another customer's claim gets "not found", the same answer as for a claim that does not exist.

5 · Export

## The table as you see it, in an Excel file

The spec has one line: "export a table into excel" (§9.5.1) p.87. What we propose:

What goes in

Every row that matches the filters, not just the page on screen, in the view chosen: one row per claim or one row per line. The columns are the ones on screen ([Q-132](open-questions.md#Q-132)).

Big exports

Up to 20,000 rows come straight back as a file. Bigger ones are prepared in the background; the user gets a notice and an e-mail with a link, and the file stays available for 7 days.

Who can export

§4 gives export to customers and to every internal group except RP Receiving ([Q-55](open-questions.md#Q-55)). Figure 19 colours the Export button as internal only. We propose customers can export their own claims ([Q-129](open-questions.md#Q-129)).

Customer files

A customer's export never holds internal fields: no part cost, no inspection notes, no true warranty cost.

Traced

Every export is recorded: who, when, which filters and how many rows. The file's first lines say the same.

6 · Who does what

## Everyone looks up; almost everyone exports

✓ in the spec · P proposed · – no.

| Action | Customers DUC BC BCA FSS | TS TSA BSM BSMA | INS ENG | RP Receiving | RP Admin |
| --- | --- | --- | --- | --- | --- |
| Claim list and search | ✓ own customer # | ✓ all | ✓ all | ✓ all | ✓ |
| Claim view | ✓ customer view | ✓ internal | ✓ internal | ✓ internal | ✓ |
| Export to Excel | ✓ own ([Q-129](open-questions.md#Q-129)) | ✓ | ✓ | – (Q-55) | ✓ |
| Save a search | P | P | P | P | P |

From §4 p.10–51. Editing (§9.6) and receipt (§9.7) start from this screen but belong to [Claim Processing](claim-processing-functional.md) and [Returns](returns-functional.md).

7 · Everyday use

## What the list does without being asked

Starting point

Customers see all their claims, newest first. Employees start on the last 90 days; the dates can be cleared ([Q-135](open-questions.md#Q-135)).

Saved searches

A user can name and keep a set of filters, for example "open lines, my customers, this month" ([Q-135](open-questions.md#Q-135)).

Quick search

One box above the table looks for a claim number, RMA, debit memo, serial or customer number at once, as WW 1.0's search box does today.

Speed

Any filter on ten years of claims answers in about a second. The filters are never put in the page address, so customer names do not end up in browser history.

8 · Compared with WW 1.0

## What changes for the people who use it today

| Topic | WW 1.0 today | WW 2.0 |
| --- | --- | --- |
| Customers | No list of their claims. A claim can be seen only on the confirmation page right after Submit | All the claims of their customer number, with search and export |
| Employees | "View Open Claims": approved, declined and downloaded claims are left out, so two claims in three cannot be found | Every claim, open or closed |
| Search | One box: claim number, debit memo, customer name or customer number | About twenty filters, combined (section 3) |
| Paging | 10 claims a page, Previous and Next | 50 a page, sortable columns |
| Export | None for users. A developer page with no sign-in writes all claims and profiles to a folder of the web site | Excel export of the list, by allowed users, traced |

Claims in the open list

34.9%

2,824 of the 8,093 claims in the export. The other 5,269 cannot be found from any screen.

Customer numbers

507

The busiest one has 523 claims; the ten busiest hold 26.7% of all claims.

Busiest month

858 claims

August 2017. At that pace, ten years is about 100,000 claims to search.

Customer self-service

none

No WW 1.0 page lets a customer see a claim after submitting it.

### WW 1.0 has it, the spec does not

**One search box for several fields.** WW 1.0 looks in claim number, debit memo, customer name and customer number at once. The spec has only field-by-field filters. Kept as the quick search (section 7).

**Customer name from the ERP.** WW 1.0 searches the customer's name in the AS400 customer master. The spec asks for "Customer Name" without saying where it comes from; we copy it onto the claim at submit.

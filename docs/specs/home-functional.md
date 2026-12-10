<!-- Generated on 2026-12-10 from artifacts/ww2-home.html (published page: https://claude.ai/artifact/E6T36KLkGWyVfYzpWSBGD8). -->

Web Warranty 2.0 · module 2 · spec §3.3

# Home: the first page after signing in

Everyone lands on Home after signing in. It shows the menu items their access group may use and nothing else, the claims they worked on lately, and, for employees, the lists that are waiting for them. Customers and employees get two different layouts, as Figure 5 draws them (§3.3) p.8.

When

every sign-in

"After a successful login the user shall be sent to the home page" (§3.3.1) p.8.

Menu

by access group

Only the items the user's access group allows (§3.3.2) p.8.

Layouts

2

One for customers, one for employees (Figure 5) p.8.

Menu items in the spec

7

Four for everyone, three for employees only (Figure 4) p.8.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code read for comparison · Before this: [Warranty 2.0 Sign-in & Register](sign-in-functional.md) · Technical detail: [Warranty 2.0 Home Tech Spec](home.md) · Prepared 2026-12-03 · updated 2026-12-10

1 · The big picture

## From sign-in to the work, in one step

Figure 4 draws Home as the hub: every part of Web Warranty is one click away. Login notices from module 12 pop up first. Figure 3 draws a brand choice for a Research Products portal p.7; there is no such step, because Web Warranty is one site at warranty.researchproducts.com with no brand on it (AprilAire, 2026-12-10).

![Diagram](home-functional-diagram-1.png)

2 · Home for customers

## What a business customer sees

Figure 5, left: a menu with New Claim, Saved Claims, History and Alerts, a search icon, "Hello Name", then Recent Activity, Submit New Claim and Claim History p.8. The example is a distributor on the site.

Web Warranty

Home

New claim

Saved claims2

My claims

Notices1

Claim #, debit memo, RMA…

Hello **Dana Wells** ▾

### Recent activity P

The latest claims of customer 104512, by last change.

| Claim | Submitted | Lines | Where it stands |
| --- | --- | --- | --- |
| C900612350 | 2026-11-20 | 2 | 1 credited 1 rejected |
| C900612331 | 2026-11-12 | 1 | Waiting for your return |
| C900612297 | 2026-10-30 | 3 | 3 of 3 closed |
| C900612240 | 2026-10-14 | 1 | Part shipped |

All my claims →

### Submit a new claim

Claim type is set from your account.

Start a new claim

### Not submitted yet

2 saved claims, the oldest from 2026-11-28.

**Black** spec

**P** proposed content

Only their own claims

Recent activity and My claims show the claims of the customer's own customer number, as Lookup does (§9.1) p.81.

"History" is Lookup

The History item of Figure 5 opens Lookup Claims with the customer's claims. We call it "My claims".

Status in plain words

A short summary of the lines, such as "1 credited, 1 rejected", from the same rule Claim Processing uses for lists.

What Recent Activity holds

Figure 5 draws the box without saying what goes in it. We propose the latest 10 claims ([Q-153](open-questions.md#Q-153)).

3 · Home for employees

## What a Tech Support Administrator sees

Figure 5, right: a menu with Authorize, New Claim, Saved Claims, Claim Lookup, Alerts and Ref Data, then "Recent Activity (user)" and buttons for each task p.8. We add a panel with the lists that wait for this group.

Web Warranty

Home

Authorize

New claim

Saved claims

Claim lookup

Reference data

Notifications

Notices

Claim, RMA, authorization…

Hello **Kim Ruiz** ▾

### Start here

Authorize

a whole unit

Start new

claim for a customer

Claim lookup

search and export

Reference data

tables and imports

### Your recent activity P

Claims and authorizations you created, changed or commented on.

| What | Customer | You | When |
| --- | --- | --- | --- |
| A123461 | Homeowner, Madison WI | approved | today 09:40 |
| C900612350 | 104512 | commented | yesterday |
| C900612344 | 220877 | submitted | 2026-12-01 |

### Waiting for you P

Lists from Returns and Credits that this group works. Each count opens the list.

- Lines needing a decision: late, wrong part, unmatched, label failed

   3
- Orders needing a person: refused, not written, no part to send

   1
- Homeowner charges to decide

   2
- Your saved claims

   0

**Black** spec

**P** proposed content

The work comes to them

Returns and Credits each end in a list of exceptions for administrators. Home shows how many are waiting, so nobody has to go looking ([Q-154](open-questions.md#Q-154)).

Recent activity (user)

Figure 5 adds "(user)" for employees. We read it as what this employee did, not everything that happened ([Q-153](open-questions.md#Q-153)).

RP Receiving

Their Home opens on the returns expected today and the parcels delivered but not checked in, with a Receiving item in the menu ([Q-154](open-questions.md#Q-154)).

4 · The menu

## Which items each access group sees

✓ spec (Figure 4 and the group sections of §4) · P proposed · – not shown. Codes as on the [Access Groups](access-groups.md#cards) page.

| Menu item | DUC BC BCA FSS | TS BSM | TSA BSMA | INS | ENG | REC | ADM |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Submit a Claim (7.2) | ✓ | ✓ | ✓ | – | – | – | ✓ |
| Saved Claims (7.1) | ✓ | ✓ | ✓ | – | – | – | ✓ |
| Lookup Claims (9) | ✓ own | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Account Management (5.3) | ✓ | ✓ | ✓ + users | ✓ | ✓ + users | ✓ | ✓ + users |
| Authorize a Whole Unit (6) | – | ✓ | ✓ | – | – | – | ✓ |
| Reference Data (13) | – | – | ✓ | – | ✓ | – | ✓ |
| User Notifications (14) | – | – | P | – | – | – | ✓ |
| Receiving (9.7) | – | – | – | – | – | P | P |
| Notices (Figure 5 "Alerts") | P | P | P | P | P | P | P |
| Waiting for you panel | – | – | P | – | – | P | P |

Sources: Figure 4 p.8; the group sections §4.1–4.2 p.10–51; who manages users §5.3.6 p.57. Who maintains reference data is [Q-52](open-questions.md#Q-52); Figure 5 shows the Ref Data button for engineers only, while §4.2.2.6 and §4.2.5.6 give it to TSA and BSMA too ([Q-155](open-questions.md#Q-155)). Who writes notifications is [Q-53](open-questions.md#Q-53). "Logistics" has no access group, so no menu ([Q-13](open-questions.md#Q-13)).

Hiding a menu item only tidies the screen. Every screen and every action checks the access group again on the server.

5 · The header

## Always there, on every page

The top of Figure 5 stays on every page, not only on Home.

Site name

One look for every user: the Web Warranty name, no brand logo and no brand switch (AprilAire, 2026-12-10).

Notices

Figure 5's "Alerts" is not described anywhere. We use it for the login notices of module 12: a count of unread ones, and the list to read them again ([Q-142](open-questions.md#Q-142), [Q-156](open-questions.md#Q-156)).

Search

The magnifying glass of Figure 5. We propose one box for a claim number, debit memo, RMA or authorization number; one match opens it straight away ([Q-157](open-questions.md#Q-157)).

Hello, name

Opens Account Management (§5.3) and Sign out. Employees also see their access group, so they know which menu they have.

6 · Special cases

## When Home is not the first page, or has little to show

### A link in an e-mail

A claim result e-mail links to the claim.

1. The user is not signed in, so sign-in opens first.
2. After sign-in they go to the claim, not to Home, if they may open it ([Q-158](open-questions.md#Q-158)).
3. Otherwise Home, with a short message.

### A manager role not yet approved

An employee asked for Tech Support Administrator.

1. Home with the basic Tech Support menu.
2. A banner: "Your request for Tech Support Administrator is waiting for approval" ([Q-12](open-questions.md#Q-12)).
3. The full menu after approval, at the next page load.

### No access group

For example "Logistics" ([Q-13](open-questions.md#Q-13)).

1. Home without menu items.
2. "Your access is not set up yet", with the support phone and e-mail ([Q-71](open-questions.md#Q-71)).

7 · Compared with WW 1.0

## Today there is no Home

| Topic | WW 1.0 today | WW 2.0 |
| --- | --- | --- |
| Customers after sign-in | Straight into the claim form. The only button is Profile; a Logout button exists but is hidden on every customer page. Customers cannot see the claims they sent | Home with recent activity, saved claims and My claims |
| Employees after sign-in | Three separate sign-in pages, one per role: open claims and authorizations, Poynette check-in, engineer review. Each leads to one page; signing in on the wrong one gives "User is not a member of …" | One sign-in for everyone; Home shows the items of the user's access group |
| Tech support start page | Three buttons: View Open Claims, View Existing Authorizations, Issue New Authorization | The same tasks, plus Submit Claim for a customer, Reference Data and the waiting lists |
| Finding a claim quickly | Through the open-claims search only | A search box in the header on every page |

### Unclear in the spec

**"As defined in section 0".** §3.3.2 points to a section 0, a broken cross-reference p.8. We read it as the access groups of §4.

**An empty heading.** §3.3.3 "Access Groups" has no text under it p.9. We read it the same way: the menu follows §4.

**Claim Lookup drawn three times.** Figure 5's employee home has three Claim Lookup buttons in three colours, one per group of the key p.8. We read it as one Claim Lookup item; what it shows depends on the group (Lookup, module 10).

**Ref Data for engineers only.** Figure 5 colours the Ref Data button as an engineer item, while §4.2.2.6 and §4.2.5.6 give reference data to TSA and BSMA as well p.28, 39. We follow §4 ([Q-155](open-questions.md#Q-155)).

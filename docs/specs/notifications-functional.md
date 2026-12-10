<!-- Generated on 2026-12-10 from artifacts/ww2-notifications.html (published page: https://claude.ai/artifact/9chCK96VC4CBayJ2j9cLto). -->

Web Warranty 2.0 · module 12 · spec §14

# User notifications: notices at login, and the serial-number reminder

When someone logs into Web Warranty, a window can show them notices written by AprilAire staff. There is one site, at warranty.researchproducts.com, so every notice is for that one site; it can be aimed at customers or employees. The same window lists the products that need a serial number on warranty claims, starting from a date. It shows those that started in the last 3 months and those that start in the next 6. Choosing such a model on a claim shows its date again. An administrator can change the standard text of that list (§14) p.99.

When

at login

The notices pop up when the user logs in (§14.1.1) p.99.

Where

one site

The spec sets notices per brand portal (§14.1.2) p.99; with one site at warranty.researchproducts.com there are no portals (AprilAire, 2026-12-10).

Serial-number list

−3 to +6 months

Products whose serial rule started up to 3 months ago or starts within 6 months (§14.2.2) p.99.

On a claim

when the model is chosen

A popup shows the date the serial number is needed from (§14.2.5) p.99.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code and data export read for comparison · Before this: [Warranty 2.0 Reference Data](reference-data-functional.md) · Technical detail: [Warranty 2.0 User Notifications Tech Spec](notifications.md) · Prepared 2026-12-03 · updated 2026-12-10: one site at warranty.researchproducts.com, no brand portals (AprilAire)

1 · The big picture

## Two sources, two moments

Notices are written by staff on the notifications screen. The serial-number list is not typed anywhere new: it is read from the Serial Number Required table, which Reference Data keeps (§13.6, §14.2.3) p.96–97, 99.

![Diagram](notifications-functional-diagram-1.png)

2 · The login window

## What a distributor sees after login

An example for 3 December 2026. First the notices staff wrote, then the serial-number list with the four columns the spec asks for: brand, product line, model and effective date (§14.2.3.3) p.99.

Web Warranty · warranty.researchproducts.com

Business customer · after login

Notices

2 new

Holiday hours

Claims submitted from 24 December to 1 January will be reviewed from 2 January. Returns received in that week are logged on 4 January.

**Serial number required** <br>The products below need a valid serial number on warranty claims from the date shown. Claims for them without one cannot be submitted.

| Brand | Product line | Model # | Effective |
| --- | --- | --- | --- |
| AprilAire | Humidifiers | 800 | 2026-10-01 |
| AprilAire | Dehumidifiers | E100 | 2027-01-15 |
| AprilAire | Ventilation | 8145 | 2027-05-01 |
| RP Filter | Filters | RPF-1625 | 2027-03-01 |

Remind me next time P

Got it P

**Black** spec

**Teal / P** proposed

Every login, or once?

The spec says the window pops up at login. Showing the same text at every login teaches people to close it without reading. We propose each notice shows until the user clicks "Got it". The serial list shows again only when it changes ([Q-142](open-questions.md#Q-142)).

Read it again later

A "Notices" link in the header keeps everything current, also what the user already closed.

Nothing to show

No notice and nothing in the serial window: no popup at all, the user goes straight to the home page (§3.3.1) p.8.

Who reads it

Customers and employees alike. A notice can be meant for customers only or employees only, and can have a first and last day ([Q-145](open-questions.md#Q-145)).

3 · The serial-number window

## From 3 months back to 6 months ahead

The list is worked out again at every login, counted from that day (§14.2.2) p.99. A product drops off 3 months after its date: by then the serial field on the claim tells the user anyway. A product appears 6 months ahead, so customers can start writing serial numbers down.

![Diagram](notifications-functional-diagram-2.png)

The dates are counted in US Central time, like every other date in Web Warranty. The table gives each product only a start date, so a product stays on the list for its whole window and then drops off.

4 · One site

## No brand portals: one list for everyone

The spec lets each brand portal show its own notices and products (§14.1.2, §14.2.3.2) p.99. AprilAire decided on 2026-12-10 that Web Warranty is one site at warranty.researchproducts.com, with no brand on the site, so those portal rules fall away.

| Part of the window | What shows | Spec |
| --- | --- | --- |
| Notices | Every current notice for the whole site, aimed only by user type (customers, employees or everyone) and by its dates ([Q-145](open-questions.md#Q-145)) | §14.1.2, read for one site |
| Serial-number list | Every brand's products in the window, as §14.2.3.2.3 already says for the Research Products portal. The Brand column stays, because each row of the table carries a brand | §14.2.3.2.3, §14.2.3.3 |

Which claims a user can see depends only on the access group and the customer numbers, never on a brand ([Q-74](open-questions.md#Q-74), settled 2026-12-10).

5 · On the claim form

## Choosing the model shows its date

"Shall popup a notification when the model # is submitted for a claim defining the effective date" (§14.2.5) p.99. Whether the serial number is required is decided by Submit Claim (§7.2.9.5.1) p.71. The popup only tells the user, in time, what that rule will do.

New claim · line 002

Business customer · claim date 2026-12-03

Product line

Dehumidifiers ▾

Model #

E100 ▾

Serial #

Install date

2026-06-12

**Serial number from 15 January 2027.** Claims for model E100 will need a valid serial number from 2027-01-15. It is not required on this claim yet; add it now if you have it.

Date still ahead

The popup gives the date; the serial number is still optional on this claim, as in the example above.

Date already passed

The popup says the serial number has been required since that date, and the serial field becomes required. Which date is compared is [Q-25](open-questions.md#Q-25).

Not on the table

No popup. The serial is asked only where other rules need it, for example an authorization (Submit Claim).

Once per line

The popup shows the first time the model is chosen on a line. After that, a short note stays under the serial field ([Q-144](open-questions.md#Q-144)).

6 · The notifications screen

## Where staff write the notices

A screen in the administration menu, next to Reference Data (Figure 4) p.8. The example shows what an administrator sees.

Notifications

Tech Support Admin

3 notices

+ New notice

| For P | Shows P | Title | State |
| --- | --- | --- | --- |
| Customers | 12-20 → 01-02 | Holiday hours | Showing |
| Everyone | 01-05 → 01-31 | New E-series dehumidifier parts | Planned |
| Everyone | 10-01 → 10-31 | Return address change | Ended |

**Standard "serial number required" text** §14.2.4

The products below need a valid serial number on warranty claims from the date shown. Claims for them without one cannot be submitted.

Last changed 2026-11-18 by Tech Support Admin

Preview the login window as… P

**Black** spec

**Teal / P** proposed

A notice

Title, text with bold, lists and links, first and last day, and who it is for. Saved notices can be edited, ended early or copied ([Q-145](open-questions.md#Q-145), [Q-146](open-questions.md#Q-146)).

The standard text

One text above the serial-number list, the same for everyone, changed only by an administrator (§14.2.4) p.99.

Preview

Shows the login window as a chosen user type would see it on a chosen day, before anything goes live.

History

Every change is kept with who made it and when, and an earlier version can be brought back, as in Reference Data.

7 · Who does what

## Everyone reads; a few people write

✓ in the spec · P proposed · – no.

| Action | Customers DUC BC BCA FSS | TS BSM INS ENG | TSA BSMA | RP Receiving | RP Admin |
| --- | --- | --- | --- | --- | --- |
| See the login window and the claim-line popup | ✓ | ✓ | ✓ | ✓ | ✓ |
| Write, edit and end notices | – | – | P | – | P |
| Change the standard serial-number text | – | – | P | – | P |
| Keep the Serial Number Required table | – | ENG | ✓ | – | ✓ |

The spec says only "an administrator" (§14.2.4) p.99. Who manages the notices is [Q-53](open-questions.md#Q-53). The table belongs to Reference Data, kept by Tech Support Admin, BSM Crawl Admin and RP Engineer (§4.2.2.6, §4.2.5.6, §4.2.8.1) p.28, 39, 46, see [Q-52](open-questions.md#Q-52). E-mails to customers are not part of §14; they are covered with the claim statuses ([Q-94](open-questions.md#Q-94), [Q-105](open-questions.md#Q-105)).

8 · Compared with WW 1.0

## What changes for the people who use it today

| Topic | WW 1.0 today | WW 2.0 |
| --- | --- | --- |
| Notices at login | None. Users go straight to the claim form | A window with the current notices for the user type |
| Changing a message | Every message is written into the program; changing one needs a developer and a new release | Staff edit notices and the standard text themselves |
| Serial number | Asked only for dehumidifiers, always, with the authorization number | Asked by product line and model, from a date, per the Serial Number Required table |
| Warning of a new serial rule | None | Listed at login 6 months ahead, and again when the model is chosen |
| Parts that cannot be claimed | 75 parts carry a flag. Choosing one shows "Warranty coverage is available for components only" for 10 seconds and clears the choice | Those parts are simply not on the parts table, so they cannot be chosen |

Notices in WW 1.0

0

No page and no data type for messages to users.

Parts with the flag

75 of 700

Filter media, whole air cleaners and upgrade kits: not covered as components.

Messages in the code

17

Browser alert boxes written into the server code of the claim and password pages, such as "Replacement Serial Number is required!".

Serial asked for

dehumidifiers

Every other product line is claimed without a serial number.

### WW 1.0 has it, the spec does not

**A message on a part.** WW 1.0 can stop a claim on a part with a fixed message. The spec has no message per part. In WW 2.0 a part that is not covered is left off the Parts Authorized for Warranty table, which stops it in the same way (§7.2.9.4) p.71.

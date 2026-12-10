<!-- Generated on 2026-12-10 from artifacts/ww2-account.html (published page: https://claude.ai/artifact/WEN1jtJhQZ1ShCYVqAV26P). -->

Web Warranty 2.0 · module 4 · spec §5.3

# Account Management: your profile, and the people you manage

Every user can keep their own name and phone up to date, change their password and ask for a new e-mail address. Homeowners also keep their address and their purchase receipts here. Managers see a table of the users they look after: they add, edit, move, reset and remove them, but never themselves (§5.3) p.56–57.

Everyone

name · phone · password

And a request to change the e-mail address (Figure 9, §5.3.3–5.3.5, §5.3.13) p.56–57.

Homeowners

address · receipts

Marked "Direct" in Figure 9 (§5.3.2, §5.3.12) p.56–57.

Managers

5 groups

BCA, TSA, BSMA, RP Engineer and RP Admin see a users table (§5.3.6) p.57.

Never yourself

no self-removal

A manager cannot remove themselves or change their own group (§5.3.8.1, §5.3.11.1) p.57.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code and profile export read for comparison · Before this: [Warranty 2.0 Sign-in & Register](sign-in-functional.md#register) · Who manages whom: [Warranty 2.0 Access Groups](access-groups.md#managers) · Technical detail: [Warranty 2.0 Account Management Tech Spec](account-management.md) · Prepared 2026-12-03 · updated 2026-12-10

1 · The big picture

## One page, three parts

Figure 8 splits users into Direct Use Customers, Group A (no one to manage) and Group B (managers) p.56. Everyone gets the first part; homeowners the second; managers the third.

![Diagram](account-management-functional-diagram-1.png)

2 · My profile

## What a homeowner sees

Figure 9 p.56: Contact Info, Security, Attach Receipts and, for managers, Users. The example is a homeowner on the one site, at warranty.researchproducts.com.

Account · Pat Lindqvist

Direct Use Consumer · customer 612577

### Contact info

Name

Pat Lindqvist

Phone

(608) 555-0143

Save

### Security

E-mail **pat.l@example.com**

Ask for a new e-mail address

Change password

2-step sign-in: off

### Address

Street

1420 Elm Ridge Dr

City, state, ZIP

Madison, WI 53711

Checked by the address service when saved ([Q-161](open-questions.md#Q-161)).

Save address

### Receipts

- receipt-humidifier-2024.pdf · 212 KB

   Remove
- installer-invoice.jpg · 1.4 MB

   Remove

Attach a receipt (pdf, jpg, png)

Proof of purchase for your claims ([Q-159](open-questions.md#Q-159)).

**Everyone**

**Green edge** homeowners ("Direct" in Figure 9)

3 · Who changes what

## Each kind of user, each field

✓ spec · P proposed · – not on their page.

| Field | Homeowner DUC | Installer FSS | Business customer BC BCA | Employee | Source |
| --- | --- | --- | --- | --- | --- |
| Name | ✓ | ✓ | ✓ | from company Okta | §5.3.5 p.57, [Q-72](open-questions.md#Q-72) |
| Phone | ✓ | ✓ | ✓ | ✓ | §5.3.4 p.57 |
| Password | ✓ | ✓ | ✓ | company process | §5.3.3 p.57, Sign-in |
| E-mail address | request | request | request | from company Okta | §5.3.13 p.57, [Q-160](open-questions.md#Q-160) |
| Address | ✓ | P | ship-to, read only | – | §5.3.12, Figure 9, [Q-18](open-questions.md#Q-18), [Q-161](open-questions.md#Q-161) |
| Receipts | ✓ | P | – | – | §5.3.2, §5.1.2.4.4 p.54, 57, [Q-159](open-questions.md#Q-159) |
| Customer number | read only | read only | read only | – | RP Admin adds more ([Q-17](open-questions.md#Q-17)) |
| 2-step sign-in | P | P | P | company Okta | §3.1.3 p.6, Sign-in |

A changed name, phone or address is used on new claims. Claims already submitted keep the details they were sent with.

4 · Users I manage

## What a Business Customer Administrator sees

Figure 9 draws a table with Name, Phone, Address, Edit and Del p.56. We add the e-mail, the access group, the status and the last sign-in, and the requests waiting for approval.

Users · customer 104512

Business Customer Administrator

Add a user

Showing active users · show removed

| Name | E-mail | Phone | Group | Status | Last sign-in |   |
| --- | --- | --- | --- | --- | --- | --- |
| Chris Moreno | c.moreno@northside-hvac.example | (414) 555-0190 | BC | Waiting for you | – | Approve · Refuse |
| Dana Wells | dana@northside-hvac.example | (414) 555-0112 | BC | Active | 2026-12-02 | Edit · Reset password · Remove |
| Sam Ortiz | sam@northside-hvac.example | (414) 555-0175 | BC | Activation sent | – | Edit · Resend · Remove |
| Lee Novak (you) | lee@northside-hvac.example | (414) 555-0101 | BCA | Active | today | your own profile |

**Name, Phone, Edit, Remove** Figure 9

**E-mail, Group, Status, Last sign-in, approvals** proposed ([Q-162](open-questions.md#Q-162))

Add a user (§5.3.7)

The registration form, with the customer number already filled in and the group limited to the ones this manager manages. A new customer gets an activation e-mail and sets a password that Web Warranty keeps p.57. A new employee gets no e-mail: the profile is linked at their first company Okta sign-in.

Edit and move (§5.3.9, §5.3.11)

Name, phone and access group, within the groups the manager manages. The e-mail address is changed only by RP Admin ([Q-162](open-questions.md#Q-162)).

Reset password (§5.3.10)

Sends the user a reset link. The manager never sees or types a password. Employees reset through the company.

Remove (§5.3.8)

The user can no longer sign in and is signed out at once. Their name stays on claims and history. AprilAire: the person may register again with the same e-mail ([Q-73](open-questions.md#Q-73)); whether the manager is told or approves is a follow-up. RP Admin or the manager can also bring them back.

Approve

An employee asking for a manager group waits for an Admin (AprilAire, [Q-12](open-questions.md#Q-12); which admin is a follow-up). Someone registering under a customer number needs no approval: the activation e-mail is the check ([Q-15](open-questions.md#Q-15); follow-up asked about a ZIP check and telling the BCA).

Not yourself

Your own row has no Edit, Move or Remove (§5.3.8.1, §5.3.11.1) p.57. Another manager or RP Admin does it.

5 · Who manages whom

## Each manager sees only their own people

From §5.3.6 p.57, as on the [Access Groups](access-groups.md#managers) page.

| Manager | Sees and manages | Spec |
| --- | --- | --- |
| BCA | BC users with the same customer number | §5.3.6.1 |
| TSA | TS and TSA | §5.3.6.2–5.3.6.3 |
| BSMA | BSM | §5.3.6.4 |
| ENG | INS and ENG | §5.3.6.5–5.3.6.7 |
| ADM | Every access group, homeowners and installers included | §5.3.6.8 |

6 · A new e-mail address

## Asked for by the user, made by RP Admin

The e-mail address is the user name, so it does not change with a simple save (§5.3.13) p.57.

### The user asks

1. Fills in the form: current address, new address twice, reason (§5.3.13.1).
2. A code goes to the new address and the user types it in, so we know the address works P.
3. The request goes to the one support e-mail address (§5.3.13.2, [Q-71](open-questions.md#Q-71)) and onto RP Admin's list P.

### RP Admin decides

1. Opens the request, checks it, approves or refuses with a reason.
2. On approval the new address becomes the user name; the user is signed out everywhere.
3. Both addresses get an e-mail saying what was done, and to contact support if it was a mistake (§5.3.13.3.1).

Whether the request is kept in Web Warranty, or only e-mailed as the spec says, is [Q-160](open-questions.md#Q-160). Employees' e-mail comes from the company Okta, so they never use this form ([Q-72](open-questions.md#Q-72)).

7 · Compared with WW 1.0

## Today: name, phone and password, nothing else

| Topic | WW 1.0 today | WW 2.0 |
| --- | --- | --- |
| Profile page | Shows the e-mail; contact name and phone can be changed; the password can be changed | The same, plus 2-step sign-in, and address and receipts for homeowners |
| New e-mail address | Not possible | Request, then RP Admin |
| Managing users | No screen. Staff create employee accounts and roles by hand in the CMS back office | Users table for the five manager groups |
| Errors on save | A failed save shows nothing; the old values just come back | A message on the field that failed |

Customer profiles

1,437

In the WW 1.0 export, created February to September 2017; 29 inactive.

Customer numbers

537

Usually 2 users per number; the largest has 30.

Same e-mail, several profiles

28

8 of them under different customer numbers: one user with several numbers in WW 2.0 ([Q-17](open-questions.md#Q-17)).

Outside the US

68

Profiles with a Canadian address.

### Unclear in the spec

**Address: Figure 8 or Figure 9?** Figure 8 lets every Group A user update their address (§5.3.12), while Figure 9 marks Address for Direct Use customers only p.56. Business addresses are ERP ship-to addresses ([Q-18](open-questions.md#Q-18)), so we follow Figure 9 and add installers, who also register a street address ([Q-161](open-questions.md#Q-161)).

**Receipts for homeowners only?** Registration offers receipts to homeowners and installers (§5.1.2.4.4) p.54; Account Management gives attachments to Direct Use customers only (Figure 8, §5.3.2) p.56–57 ([Q-159](open-questions.md#Q-159)).

**A rule cut in two.** §5.3.6.5 reads only "4.2.8" and §5.3.6.6 carries the rest: RP Engineer manages RP Inspector p.57.

**Employees in Group A.** Figure 8 sends Tech Support, BSM Crawl, RP Inspector and RP Receiving to "Change Password" p.56. Employees sign in with the company account, so their password is changed the company way (Sign-in).

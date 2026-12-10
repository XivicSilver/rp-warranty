<!-- Generated on 2026-12-10 from artifacts/ww2-roles.html (published page: https://claude.ai/artifact/GAv1Frz5kywdtgBiuHUSPA). -->

Web Warranty 2.0 · user types and access groups

# Where every access group comes from

Every person in Web Warranty 2.0 holds one access group. There are 12 groups: 4 for people outside Research Products and 8 for employees. The registration form decides the group. An employee e-mail leads to the Employee Responsibility list. Any other e-mail leads to the Customer Type list. After that, only a manager or RP Admin can add people or move them between groups. This page traces each access group back to the sentence in the specification that creates it.

12

access groups (§4)

4

external groups

8

internal groups

1

responsibility with no group

3

ways to get a group

Source: AprilAire Warranty System Specification Rev. 1.2 (final) · p.N = PDF page, printed page N−4 · Codes as in the Warranty 2.0 Access Matrix · Open questions: tracked in the [AprilAire Rebuild](https://claude.ai/artifact/BNU81WrW3mi5oVeAyxE28B) document, details in [Warranty 2.0 Open Questions](open-questions.md) · Prepared 2026-11-22 · updated 2026-12-10

Terms used on this page

## Customer type, responsibility and access group are three different things

The registration form asks for a customer type or an employee responsibility. The system turns that answer into an access group, and the access group decides what the person can do. The specification never uses the word "role".

| Term | What it is | Who sets it | Values |
| --- | --- | --- | --- |
| **Customer Type** | What an external person says they are when registering. Stored in the profile (§5.1.2.13, §5.2) p.55. Grants nothing by itself. | The person, on the form (§5.1.2.2) p.53 | Homeowner, Installer, Distributor, Authorized Reseller |
| **Employee Responsibility** | What an employee says they do when registering. Stored in the profile. Grants nothing by itself. | The employee, on the form (§5.1.2.12) p.55 | 9 options, from AprilAire Tech Support to Web Warranty Administration |
| **Access Group** | What the person can do: which menus they see (§3.3.2, §13.1.1), which data (§9.1), which claim types and actions (§4, §7.2.8) p.8, 81, 91. One per user. | The system, from the customer type or responsibility (§5.1.2.11). Later, a manager or RP Admin (§5.3.9.1, §5.3.11) p.55, 57 | The 12 groups of §4: DUC, BC, BCA, FSS, TS, TSA, BSM, BSMA, INS, ENG, REC, ADM p.10–51 |
| **Role** | Not a spec term. In WW 1.0 it means a Sitefinity role (Customer, Administrative, Engineer, Poynette). In WW 2.0 we say access group. | — | Used only for WW 1.0 ([Q-56](open-questions.md#Q-56)) |

The answer and the access group are not one to one. Distributor and Authorized Reseller both lead to BC. No answer leads to BCA. Logistics leads to no access group. The answer stays in the profile when the access group changes: a Distributor moved up to BCA is still "Distributor" in the profile. "Group" on this page always means access group.

1 · Two families

## External or internal is decided by the e-mail address

The specification splits the access groups into external (non RPC Employee) and internal (RPC Employee). The registration form makes the split using the e-mail domain. It never asks the person which family they belong to.

### External: outside Research Products

**Spec section**
§4.1 External Access (non RPC Employee) p.10

**Who**
Customers: distributors, dealers, contractors, homeowners, installers (§1 Definitions) p.5

**Recognised by**
An e-mail outside the company domains. The form then asks for Customer Type (§5.1.2.1.4, §5.1.2.2) p.53

**Customer number**
Required. Business customers enter theirs and the system checks it against the ERP. Homeowners and installers get one generated (§5.1.2.3, §5.1.2.4) p.54

**Sees**
Only data for their own customer number (§4.1.1.2, §9.1.1) p.10, 81

**Groups**
DUC

BC

BCA

FSS

### Internal: Research Products employees

**Spec section**
§4.2 Internal Access (RPC Employee) p.20

**Who**
Employees of any Research Products division who are authorised to use the system (§1 Definitions) p.5

**Recognised by**
An e-mail at aprilaire.com, researchproducts.com or rpfilter.com. RP Admin maintains this list (§5.1.2.1.3) p.53

**Customer number**
None. The form skips Customer Type and asks for Employee Responsibility instead (§5.1.2.12, Fig. 6) p.52, 55

**Sees**
All claims (§9.1.3) p.81

**Groups**
TS

TSA

BSM

BSMA

INS

ENG

REC

ADM

**Customers** sign in with their e-mail address and a password that Web Warranty keeps and resets, under the password rules of §3.1.2 (§3.1.1, §3.2.1.1, §3.2.2.1) p.6–7; no customer is in Okta. **Employees** sign in through the company Okta and have no Web Warranty password (AprilAire, 2026-12-10). For both, the e-mail address is the username, and an e-mail can be registered only once (§5.1.2.1.1, §5.1.2.1.2, §5.1.2.15) p.53, 55.

<a id="routing"></a>
2 · Registration routing

## From the Register button to an access group

This is how the form in §5.1.2 places a new user. The group is set at the last step, "Shall place the user in an access group based on their Customer Type" (§5.1.2.11) p.55. Two groups have no self-service route.

![Diagram](access-groups-diagram-1.png)

External group

Internal group

No group defined

Dashed arrow: not a self-service route

3 · Who creates the account

## Three ways to get a group, and one the spec leaves out

The same form serves every route. What changes is who fills it in and which groups they may pick.

Self-service

### The person registers

- Landing page → Register → the §5.1.2 form (§3.2.3) p.7
- Confirmation e-mail with a link, then the person sets a password (§5.1.2.8, §5.1.2.9) p.55
- Account created and group set from Customer Type or Employee Responsibility (§5.1.2.10, §5.1.2.11) p.55
- Cannot reach BCA or RP Admin

Account Management

### A manager adds the person

- "Add a User" opens the same registration form (§5.3.7, §5.3.7.1, Fig. 8) p.56–57
- Only into groups the manager manages (§5.3.7) p.57
- A BCA's customer number is filled in automatically (§5.1.2.3.1.1) p.54
- Web Warranty Administration is offered only to RP Admin (§5.1.2.12.9.1) p.55

Account Management

### A manager changes the group

- Edit a user or move them to another group the manager manages (§5.3.9.1, §5.3.11) p.57
- No one can move or remove themselves (§5.3.8.1, §5.3.11.1) p.57
- The only way to become BCA, and the usual way to become an admin

Not in the spec

### Existing WW 1.0 users

- The spec covers only new registration (§5.1.2) p.52–55
- Import or re-register: [Q-51](open-questions.md#Q-51)
- Which WW 1.0 role gets which access group: [Q-56](open-questions.md#Q-56)

4 · The groups one by one

## Each access group: where it comes from and who controls it

Click a code anywhere on the page to jump to its card.

<a id="f-all"></a>
All 12 + Logistics

<a id="f-ext"></a>
External

<a id="f-int"></a>
Internal

<a id="cards"></a>
<a id="DUC"></a>
### DUC Direct Use Consumer

A homeowner who bought a unit for their own use (§1, as "Direct Use Customer") p.5.

**How the account appears**
Registers with Customer Type **Homeowner** (§5.1.2.2.1, §5.1.2.11.1) p.53, 55.

**Customer number**
Generated by a script from AprilAire IT. The person enters a street address, which is validated, and can attach receipts (§5.1.2.4) p.54.

**Managed by**
RP Admin only (§5.3.6.8) p.57. Manages no one.

**Spec · open questions**
§4.1.1 p.10 [Q-19](open-questions.md#Q-19)

<a id="BC"></a>
### BC Business Customer

A distributor, dealer or contractor buying from any Research Products business (§1) p.5.

**How the account appears**
Registers with Customer Type **Distributor** or **Authorized Reseller** (§5.1.2.11.3–4) p.55, or is added by their BCA with the customer number filled in (§5.1.2.3.1.1, §5.3.7) p.54, 57.

**Customer number**
Enters an existing number, looked up in the ERP ship-to master rpclib/oepsh01. The person confirms the name and address (§5.1.2.3) p.54. "Does not know customer number" sends a form to the support e-mail (support@aprilaire.com in the spec, Q-71). Many users per number (§5.1.2.16) p.55.

**Managed by**
BCA with the same customer number, and RP Admin (§5.3.6.1, §5.3.6.8) p.57. Manages no one.

**Spec · open questions**
§4.1.2 p.13 [Q-14](open-questions.md#Q-14) [Q-15](open-questions.md#Q-15) [Q-16](open-questions.md#Q-16) [Q-17](open-questions.md#Q-17) [Q-60](open-questions.md#Q-60)

<a id="BCA"></a>
### BCA Business Customer Administrator

A business customer who also sets up more users for their customer number (§4.1.3.1–2) p.16.

**How the account appears**
**No registration route.** RP Admin adds the user or moves a BC into this group (§5.3.6.8, §5.3.7, §5.3.11) p.57.

**Customer number**
Same as BC: an existing ERP customer number.

**Managed by**
RP Admin only. Manages BC users with the same customer number (§5.3.6.1) p.57.

**Spec · open questions**
§4.1.3 p.16 [Q-15](open-questions.md#Q-15)

<a id="FSS"></a>
### FSS Field Service Supplier

An installer or service provider who does not buy direct from RPC (§1, as "Field Service Provider") p.5. Called "Field Service Technicians" in §5.1.1.5 p.52.

**How the account appears**
Registers with Customer Type **Installer** (§5.1.2.2.2, §5.1.2.11.2) p.53, 55.

**Customer number**
Generated by the AprilAire IT script, same as Homeowner (§5.1.2.4) p.54.

**Managed by**
RP Admin only (§5.3.6.8) p.57. Manages no one.

**Spec · open questions**
§4.1.4 p.16 [Q-14](open-questions.md#Q-14) [Q-21](open-questions.md#Q-21)

<a id="TS"></a>
### TS AprilAire Tech Support

Call-center staff who issue whole-unit authorizations, submit and look up claims (§4.2.1.1–4) p.20–21.

**How the account appears**
Employee Responsibility **AprilAire Tech Support** (§5.1.2.12.1, §5.1.2.11.5) p.55, or added by TSA or RP Admin.

**Customer number**
None.

**Managed by**
TSA and RP Admin (§5.3.6.2, §5.3.6.8) p.57. Manages no one.

**Spec · open questions**
§4.2.1 p.20 [Q-12](open-questions.md#Q-12)

<a id="TSA"></a>
### TSA Tech Support Administrator

Tech Support plus reference data administration and the serial override (§4.2.2.6, §7.2.9.5.4) p.28, 72.

**How the account appears**
Employee Responsibility **AprilAire Tech Support Supervisor** (§5.1.2.12.2, §5.1.2.11.6) p.55, or added or promoted by another TSA or RP Admin.

**Customer number**
None.

**Managed by**
TSA and RP Admin. Manages TS and TSA (§5.3.6.2–3) p.57.

**Spec · open questions**
§4.2.2 p.24 [Q-12](open-questions.md#Q-12) [Q-26](open-questions.md#Q-26) [Q-52](open-questions.md#Q-52)

<a id="BSM"></a>
### BSM Basement (BSM) Crawl

Crawl-space team who issue authorizations, submit and look up claims (§4.2.4.1–4) p.30–31.

**How the account appears**
Employee Responsibility **BSM Crawl Space** (§5.1.2.12.3, §5.1.2.11.7) p.55, or added by BSMA or RP Admin.

**Customer number**
None.

**Managed by**
BSMA and RP Admin (§5.3.6.4, §5.3.6.8) p.57. Manages no one.

**Spec · open questions**
§4.2.4 p.30 [Q-10](open-questions.md#Q-10) [Q-12](open-questions.md#Q-12) [Q-27](open-questions.md#Q-27)

<a id="BSMA"></a>
### BSMA Basement (BSM) Crawl Admin

BSM Crawl plus reference data administration (§4.2.5.6) p.39.

**How the account appears**
Employee Responsibility **BSM Crawl Space Manager** (§5.1.2.12.4, §5.1.2.11.8) p.55, or added or promoted by RP Admin.

**Customer number**
None.

**Managed by**
RP Admin only. Manages BSM (§5.3.6.4) p.57.

**Spec · open questions**
§4.2.5 p.35 [Q-12](open-questions.md#Q-12) [Q-35](open-questions.md#Q-35) [Q-52](open-questions.md#Q-52)

<a id="INS"></a>
### INS RP Inspector

Looks up and exports claims, including the internal claim view (§4.2.7.1) p.41–43. Inspection Notes and True Warranty Cost sit on claim lines (§9.3.2.3) p.86.

**How the account appears**
Employee Responsibility **Inspector** (§5.1.2.12.5, §5.1.2.11.9) p.55, or added by ENG or RP Admin.

**Customer number**
None.

**Managed by**
ENG and RP Admin (§5.3.6.5–6, §5.3.6.8) p.57. Manages no one.

**Spec · open questions**
§4.2.7 p.41 [Q-12](open-questions.md#Q-12) [Q-54](open-questions.md#Q-54)

<a id="ENG"></a>
### ENG RP Engineer

Looks up and exports claims (§4.2.8.1) p.44–46 and administers reference data (second §4.2.8.1) p.46.

**How the account appears**
Employee Responsibility **Engineer** (§5.1.2.12.6, §5.1.2.11.10) p.55, or added or promoted by another ENG or RP Admin.

**Customer number**
None.

**Managed by**
ENG and RP Admin. Manages INS and ENG (§5.3.6.5–7) p.57.

**Spec · open questions**
§4.2.8 p.44 [Q-12](open-questions.md#Q-12) [Q-52](open-questions.md#Q-52)

<a id="REC"></a>
### REC RP Receiving

Looks up claims and confirms receipt of returned parts (§4.2.10.1.5 → §9.7) p.48–50.

**How the account appears**
Employee Responsibility **Receiving** (§5.1.2.12.7, §5.1.2.11.11) p.55, or added by RP Admin.

**Customer number**
None.

**Managed by**
RP Admin only (§5.3.6.8) p.57. Manages no one.

**Spec · open questions**
§4.2.10 p.48 [Q-12](open-questions.md#Q-12) [Q-55](open-questions.md#Q-55)

<a id="ADM"></a>
### ADM RP Admin

"Shall have full access to everything" (§4.2.11.1) p.51. Maintains the employee domain list and changes e-mail addresses (§5.1.2.1.3.4, §5.3.13.3) p.53, 57.

**How the account appears**
Employee Responsibility **Web Warranty Administration** , shown only when an RP Admin starts the registration (§5.1.2.12.9.1, §5.1.2.11.12) p.55. The first ones are set up at go-live.

**Customer number**
None.

**Managed by**
RP Admin. Manages every access group (§5.3.6.8) p.57.

**Spec · open questions**
§4.2.11 p.51 [Q-56](open-questions.md#Q-56)

<a id="LOG"></a>
### LOG Logistics

Listed as an Employee Responsibility only. There is no §4 group for it.

**How the account appears**
An employee can pick it, but §5.1.2.11 maps it to no group p.55.

**Customer number**
None.

**Managed by**
Not defined.

**Spec · open questions**
§5.1.2.12.8 p.55 [Q-13](open-questions.md#Q-13)

5 · Who manages whom

## Managers can add, edit, move, remove and reset passwords

§5.3.6 lists who sees a table of users to manage p.57. Figure 8 calls these Group B and everyone else Group A p.56.

| Manager | Manages | Spec |
| --- | --- | --- |
| [BCA](#BCA) | BC with the same customer number | §5.3.6.1 p.57 |
| [TSA](#TSA) | TS TSA | §5.3.6.2–3 p.57 |
| [BSMA](#BSMA) | BSM (not other BSMA) | §5.3.6.4 p.57 |
| [ENG](#ENG) | INS ENG | §5.3.6.5–7 p.57 |
| [ADM](#ADM) | All §4 access groups | §5.3.6.8 p.57 |

How a person gets into a manager access group: [section 6](#managers). Only RP Admin manages DUC FSS BCA BSMA REC. Users change their own name, phone, address and password (§5.3.3–5.3.5, §5.3.12). An e-mail change goes through a request form to the support e-mail (support@aprilaire.com in the spec; one address for the site, [Q-71](open-questions.md#Q-71)), and RP Admin applies it (§5.3.13) p.57.

<a id="managers"></a>
6 · Becoming a manager

## How someone becomes a manager

Being a manager is not a separate setting. A person manages other users when they are in one of the five access groups that §5.3.6 gives a table of users p.57. To become a manager, a person has to get one of those access groups.

| Access group | Manages | Can register into it alone? | Who else can put someone in it |
| --- | --- | --- | --- |
| [BCA](#BCA) | BC with the same customer number | No No customer type leads to BCA (§5.1.2.11) p.55 | RP Admin only (§5.3.6.8, §5.3.11) p.57 |
| [TSA](#TSA) | TS, TSA | Yes, no approval Responsibility "AprilAire Tech Support Supervisor" (§5.1.2.12.2) p.55 | Another TSA, RP Admin (§5.3.6.3, §5.3.6.8) p.57 |
| [BSMA](#BSMA) | BSM | Yes, no approval Responsibility "BSM Crawl Space Manager" (§5.1.2.12.4) p.55 | RP Admin only (§5.3.6.8) p.57 |
| [ENG](#ENG) | INS, ENG | Yes, no approval Responsibility "Engineer" (§5.1.2.12.6) p.55 | Another ENG, RP Admin (§5.3.6.7, §5.3.6.8) p.57 |
| [ADM](#ADM) | All access groups | No "Web Warranty Administration" shows only when an RP Admin starts the registration (§5.1.2.12.9.1) p.55 | Another RP Admin. The first ones are created at go-live |

At go-live

### The order in which managers appear

1. We create the first RP Admins from the names AprilAire sends for the user migration [Q-56](open-questions.md#Q-56).
2. RP Admin adds the first BCA for each customer number, or moves an existing BC up.
3. Each BCA adds their own colleagues. Internal teams get their TSA, BSMA and ENG from RP Admin, or by registering, as the spec stands today.

Account Management

### What "Add a User" does

- Opens the registration form of §5.1.2 (§5.3.7.1) p.57.
- Places the user only in an access group the manager manages (§5.3.7) p.57.
- A BCA's customer number is filled in for them (§5.1.2.3.1.1) p.54.
- The new user gets the confirmation e-mail and sets their own password (§5.1.2.8–9) p.55.

### Any employee can make themselves a manager

An employee e-mail plus "Tech Support Supervisor", "BSM Crawl Space Manager" or "Engineer" in the dropdown gives TSA, BSMA or ENG at once. That includes override and reference-data rights, with nobody approving (§5.1.2.12, §5.1.2.11) p.55. Our proposal: new employees get the basic access group of their area, and admin access groups are given only by that group's administrator or RP Admin.

Q-12

### The form shows a manager only their own access groups

The spec restricts only "Web Warranty Administration" to RP Admin (§5.1.2.12.9.1) p.55. We read §5.3.7 "add a user to any access group they manage" as a limit on the dropdown too p.57. A TSA adding a user sees only "AprilAire Tech Support" and "AprilAire Tech Support Supervisor". A BCA adds only BC users under their own customer number.

Our reading

7 · One group, several names

## The spec names the same people differently in different sections

Each row is one access group. The build uses the §4 name. The registration labels stay as written, because users see them.

| Group | §1 Definitions p.5 | §5.1.1 Who can register p.52 | Registration label p.53, 55 |
| --- | --- | --- | --- |
| DUC Direct Use Consumer | Direct Use Customer: buys a unit on an e-commerce site for their own use | Not listed | Homeowner |
| BC Business Customer | Business Customer: distributors, dealers and contractors, for any Research Products business | AprilAire Direct Customers, Distributors, Dealers | Distributor, Authorized Reseller |
| FSS Field Service Supplier | Field Service Provider: installs and services, does not buy direct from RPC, e.g. crawlspace service providers | Field Service Technicians | Installer |
| TSA Tech Support Administrator | RPC Employee | Research Products internal users | AprilAire Tech Support Supervisor |
| BSMA BSM Crawl Admin | RPC Employee | Research Products internal users | BSM Crawl Space Manager |
| ADM RP Admin | RPC Employee | Research Products internal users | Web Warranty Administration |

Dealers, contractors and field service technicians have no label of their own in the Customer Type list. Which one they pick is [Q-14](open-questions.md#Q-14).

8 · How we read the spec

## Readings we build to unless AprilAire says otherwise

Each of these follows from the text. None needs a decision.

### BCA is given by RP Admin only

No Customer Type maps to BCA (§5.1.2.11), and no BCA can manage another BCA (§5.3.6.1). The only route is RP Admin adding the user or moving a BC up (§5.3.6.8, §5.3.11) p.55, 57. PH4 wants distributors to manage their own users p.16, so each customer needs one BCA set by RP Admin first.

### RP Engineer manages RP Inspector

§5.3.6.5 reads only "4.2.8" and §5.3.6.6 "RP Engineer shall be able to manage 4.2.7 RP Inspector". This is one rule split by an editing error p.57.

### BSM Crawl Admin does not manage other BSM Crawl Admins

TSA manages TSA and ENG manages ENG, but §5.3.6.4 gives BSMA only BSM p.57. As written, only RP Admin adds or moves a BSMA.

### The first RP Admin is set up at go-live

Web Warranty Administration appears only when an RP Admin starts the registration (§5.1.2.12.9.1) p.55, so the first RP Admin cannot register. We create the first RP Admins from the names AprilAire sends for the user migration.

Q-56

### One group per user

The form places a user in one access group (§5.1.2.11) p.55, and a manager moves them between groups (§5.3.11) p.57. The spec never gives a user two groups. Several customer numbers per user is a "should" (§5.1.2.17) p.55.

Q-17

Q-60

<!-- Generated on 2026-12-10 from artifacts/ww2-questions.html (published page: https://claude.ai/artifact/9k5NtbQyDxqpwYmH1uhG2Z). -->

Web Warranty 2.0 · for AprilAire

# Warranty 2.0 Open Questions

These questions came out of our review of the AprilAire Warranty System Specification, Rev. 1.2. The blockers stop us from fixing the data model or the ERP interfaces. Please answer those first.

Spec **Rev. 1.2, 11-16-2026**

Prepared **2026-11-19** , updated **2026-12-10**

Page refs **p.N = PDF page N** (printed footer page = N − 4)

Each question quotes the section and page it comes from, says why it matters for the build, and gives the assumption we will work with until you answer. If the assumption is right, a short "Confirmed" is enough.

AprilAire's answers of 2026-12-07 are shown under each question, with how we apply them. On 2026-12-10 AprilAire decided: customers have their own Web Warranty accounts (no Okta), employees use Okta, and everything is one site at warranty.researchproducts.com with no brand, except possibly a brand dropdown on the claim line; the affected answers show that update. A few answers raise a short follow-up question; filter on Status → Follow-up to see them.

<a id="strip"></a>
166

questions

23

with an AprilAire reply

5

Follow-up asked

5

Blocker

37

High

80

Medium

44

Low

Priority

Status

Topic

Search

<a id="count"></a>
166 of 166 shown

<a id="list"></a>
## Scope

<a id="Q-04"></a>
Q-04

High

What does "The system shall support an Extended Warranty" mean?

**Spec says**
§3 item 7 p.6 . No other section mentions extended warranty: no coverage periods, plans, data source or rules.

**Why it matters**
It could change eligibility checks, pricing, claim types and the data we need from registration. As written it can't be built or tested.

**Our assumption**
It can only be built once you define it. The data model leaves room for a coverage type on each claim line.

AprilAire answer: not answered yet.

<a id="Q-06"></a>
Q-06

High

How exactly is a customer charged for a part that is not returned within 45 business days?

**Spec says**
§10.2.1: the customer is "charged for the Part, Shipping, & Handling" when the part is not received within 45 business days. PH31: "Need more business process defined for this feature". PH32: "Need to define these cost" p.89 . Status 8.7 follows (Figure 17) p.76 .

**Why it matters**
§10.2 and status 8.7 are built with everything else, but the amounts, the approval step and the way the charge reaches the ERP are not defined.

**Our assumption**
After 45 business days in 8.6 the line moves to 8.7 and a charge is prepared: part cost from the ERP plus fixed shipping and handling amounts kept as reference data. It goes to the ERP automatically as a charge order for the claim's customer number; Tech Support Admin, BSM Crawl Admin or RP Admin can reverse it afterwards with a reason. Homeowners are not charged automatically (Q-124). Please confirm the amounts, and say if someone must approve each charge before it is sent.

AprilAire answer: not answered yet.

<a id="Q-07"></a>
Q-07

Medium

Which carrier or service creates the return label?

**Spec says**
§10.1.4–10.1.6 require an auto-generated return label with the RMA number, a stored tracking number, and download and print p.89 . PH30 marks 10.1 "Must Have". No carrier or account is named.

**Why it matters**
Label generation needs a carrier API account, service levels and a payer, all of which are set up outside our team.

**Our assumption**
The label comes from the carrier AprilAire already uses for returns, through its API: label with the RMA number, tracking number stored, download and print. Please name the carrier, the account and who pays.

AprilAire answer: not answered yet.

<a id="Q-152"></a>
Q-152

Low

Comment PH45 on §15.2 says “This will be a maintenance item”. What does it mean for the timeline?

**Spec says**
Reviewer comment PH45 beside §15.2 says "This will be a maintenance item" p.100 .

**Why it matters**
What it refers to is not clear.

**Our assumption**
We build the timeline with the rest of the system. Please tell us if the comment asks for something else, for example a way to keep Figure 17 up to date.

AprilAire answer: not answered yet.

<a id="Q-153"></a>
Q-153

Medium

What should “Recent Activity” on Home show?

**Spec says**
Figure 5 draws a Recent Activity box on both home pages, "(user)" on the employee one p.8 . Its content is not described.

**Why it matters**
Home's main box has no defined content.

**Our assumption**
Customers: the 10 latest claims of their customer number, with where each stands. Employees: the 10 latest claims and authorizations they created, changed or commented on.

AprilAire answer: not answered yet.

<a id="Q-154"></a>
Q-154

Medium

Figure 4 has no entry for receiving returns (§9.7) or for the lists of returns and orders that need a person. Should Home lead to them?

**Spec says**
Figure 4 lists seven menu items p.8 ; receiving (§9.7) sits inside Lookup p.88 , and returns and credits end in exception lists.

**Why it matters**
Receiving and administrators have no starting point for their daily work.

**Our assumption**
A Receiving item for RP Receiving and RP Admin, and a "Waiting for you" panel with the count of each list for the groups that work it.

AprilAire answer: not answered yet.

<a id="Q-156"></a>
Q-156

Low

What is the “Alerts” item in both menus of Figure 5?

**Spec says**
Figure 5 shows an Alerts item in both menus p.8 ; it is not described anywhere.

**Why it matters**
A menu item with no defined purpose.

**Our assumption**
The login notices of module 12: a count of unread ones, and the list to read them again (Q-142).

AprilAire answer: not answered yet.

<a id="Q-157"></a>
Q-157

Low

What should the search icon in Figure 5 search?

**Spec says**
Figure 5 has a magnifying glass in both menus p.8 ; what it searches is not said.

**Why it matters**
A header element with no defined behaviour.

**Our assumption**
One box for claim number, debit memo, RMA or authorization number, exact match, within what the user may see. One match opens it.

AprilAire answer: not answered yet.

## Brands and portals

<a id="Q-08"></a>
Q-08

High

What are RP Filter's rules?

**Spec says**
The spec has Warranty.RPFilter.com p.7 , an RPFilter.com internal domain p.53 and an "RP Filter Customer Support #" with no number p.54 . Brand rules (§7.2.9.17) p.74 and portal notifications (§14.2.3.2) p.99 only cover AprilAire and Research Products.

**Why it matters**
Every brand needs its domain, branding, support number, product lines, parts and rules for claim type and brand.

**Our assumption**
RP Filter works like AprilAire from the start: its own address, brand table entry, product lines, parts and notifications, with the same claim rules unless you tell us which differ. Please send the RP Filter support number.

AprilAire answer: not answered yet.

<a id="Q-09"></a>
Q-09

Medium

Answered

How should the Research Products portal and its brand picker work?

**Spec says**
Figure 3: on Warranty.ResearchProducts.com the user picks RP Corporation, AprilAire or RP Filter after login p.7 . Brand and notifications depend on the portal (§7.2.9.17, §14.1.2) p.74, 99 .

**Why it matters**
We need to know whether the choice holds for the whole session, whether external users may use this portal, and what "RP Corporation" means for claims.

**Our assumption**
The choice holds for the session and can be switched from the menu (where the user lands after choosing is Q-76). RP Corporation shows all brands and makes brand a dropdown on each claim line.

Answered

AprilAire answer, 2026-12-07, updated 2026-12-10

**AprilAire said**
N/a answered above.<br>1. One Site<br>2. Multiple Brand Logos<br>3. Need the meeting with Branding to Define

**AprilAire, 2026-12-10**
No brand on the site.

**How we apply it**
There is no brand picker, nothing to remember after sign-in and no "RP Corporation" choice: One site at warranty.researchproducts.com, with no brand on it: no brand logos, no brand choice, one look, one e-mail sender, one support contact.

<a id="Q-10"></a>
Q-10

Medium

Do BSM Crawl claims always carry the AprilAire brand, and does BSM Crawl have its own call-center number?

**Spec says**
§7.2.9.17.2.5–6 assign AprilAire to BSM Crawl groups p.74 . Call-center lists name only "AprilAire for the AprilAire Portal" p.71–72 . §13.8 says the Send Parts table is "for a small group of BSM Crawl Distributors" p.98 .

**Why it matters**
Rejection and authorization messages show a phone number per portal.

**Our assumption**
BSM Crawl claims are AprilAire, and messages show the AprilAire tech support number.

AprilAire answer: not answered yet.

<a id="Q-60"></a>
Q-60

High

Answered

Is a customer number shared by all brands, or does each brand have its own?

**Spec says**
A Business Customer "can be for any Research Products Business" (§1) p.5 . Customer numbers come from one ERP ship-to master, rpclib/oepsh01, which has no brand field (§5.1.2.3.2.1) p.54 , and registration shows a separate AprilAire and RP Filter support number p.54 . Brand comes from the access group and the portal signed in to (§7.2.9.17) p.74 . Notifications are per portal (§14.1.2) p.99 , and the Send Parts table is keyed on customer # + zip only (§13.8) p.98 . An e-mail can be registered only once (§5.1.2.1.2) p.53 . The spec never says whether customer numbers or users are tied to a brand.

**Why it matters**
This decides how data access is scoped (customer # alone, or customer # + brand), whether a distributor selling AprilAire and RP Filter sees one claim list or two, and whether the Send Parts and credit rules differ by brand.

**Our assumption**
One customer number per customer across all brands, as in the single ERP customer master. Access is scoped by customer #, not by brand. The portal sets the brand on new claim lines and filters notifications, and claim lists show a Brand column. Whether one sign-in works on every portal is Q-77.

Answered

AprilAire answer, 2026-12-07

**AprilAire said**
Yes

**How we apply it**
Confirmed: one customer number per customer for all brands; access is scoped by customer number.

<a id="Q-61"></a>
Q-61

Medium

Is Santa Fe a brand in WW 2.0, and if so, how is it handled?

**Spec says**
Rev. 1.2 never mentions Santa Fe. The brand portals are Warranty.ResearchProducts.com, Warranty.AprilAire.com and Warranty.RPFilter.com (§3.2.4) p.7 , and §2.1 names AprilAire first, then other RP businesses p.5 . WW 1.0 sends its authorization and receiving e-mails as "AprilAire/Santa-Fe" and keeps a Santa Fe do-not-warrant list of serials (sf-do-not-warrant.csv).

**Why it matters**
Brand drives the Brand table (§13.3), claim-line brand (§7.2.9.17), call-center numbers and login notifications (§14.1.2) p.74, 93, 99 . The Santa Fe do-not-warrant serials would belong in the Not Eligible table (§13.9) p.98 .

**Our assumption**
Santa Fe is a brand in the Brand table, shown inside the AprilAire portal with the same accounts, authorization and return rules and support number. The Santa Fe do-not-warrant serials are loaded into the Not Eligible table.

AprilAire answer: not answered yet.

<a id="Q-74"></a>
Q-74

Medium

Answered

Should a brand portal show only that brand's claims and authorizations?

**Spec says**
The portal sets the brand on new claim lines (§7.2.9.17) p.74–75 and picks the notifications and the serial-required products shown (§14.1.2, §14.2.3.2) p.99 . Claim Lookup (§9) and Authorization (§6) never filter by portal. Brand is a field on each claim line, so one claim can hold lines of several brands.

**Why it matters**
If the AprilAire portal hid RP Filter claims, a customer would see a different list on each portal, and a claim with lines of both brands would have no clear place.

**Our assumption**
No filter. Which claims and authorizations a user sees depends only on the access group and the customer numbers. The brand context sets the brand on new lines, the notifications, the call-center number and the logo. Lists show a Brand column the user can filter on. "RP Corporation" only means no single brand is pre-set.

Answered

AprilAire answer, 2026-12-07, updated 2026-12-10

**AprilAire said**
Customers can see all their claims<br>No need to limit employees to brands

**AprilAire, 2026-12-10**
No brand on the site.

**How we apply it**
No brand filter and no brand context. What a user sees depends only on the access group and the customer numbers. A claim line keeps its brand as data, so lists may still show and filter a Brand column for lines.

<a id="Q-75"></a>
Q-75

High

Answered

Please confirm the three separate web addresses: Warranty.ResearchProducts.com, Warranty.AprilAire.com and Warranty.RPFilter.com. Will a brand added in the future get its own subdomain in the same form (Warranty.<Brand>.com)?

**Spec says**
§3.2.4: the landing page address is Warranty.ResearchProducts.com, and Warranty.AprilAire.com and Warranty.RPFilter.com "shall take the user to the Landing Page" p.7 . WW 1.0 has a single address and no brand portals.

**Why it matters**
Each address needs its own DNS entry, certificate, sign-in domain, e-mail sender and brand look, and most brand rules (claim line brand, notifications, support numbers) hang on which address the user came in through.

**Our assumption**
Yes, all three, with one system behind them. Each address shows its own brand. The current WW 1.0 address keeps working and forwards to the new one. A brand added later gets its own Warranty.<Brand>.com on the same system, set up by configuration (new DNS entry, certificate, e-mail sender and brand look), with no new code.

Answered

AprilAire answer, 2026-12-07, updated 2026-12-10

**AprilAire said**
Perhaps Research Products or AprilAire - requires discussion with Branding<br>1. One Site<br>2. Multiple Brand Logos<br>3. Need the meeting with Branding to Define

**AprilAire, 2026-12-10**
All of Web Warranty 2.0 is on rpfilter.com; there is no brand any more.

**How we apply it**
One site, with no brand on it: no brand logos, no brand choice, one look, one e-mail sender, one support contact. The address is warranty.researchproducts.com, the landing page address of §3.2.4 (set 2026-12-10). Warranty.AprilAire.com, Warranty.RPFilter.com and per-brand subdomains are dropped.

<a id="Q-76"></a>
Q-76

High

Answered

On Warranty.ResearchProducts.com, does choosing AprilAire or RP Filter in "Select brand" take the user to Warranty.AprilAire.com or Warranty.RPFilter.com?

**Spec says**
Figure 3 shows a "Select brand" dropdown (RP Corporation, AprilAire, RP Filter) after login on Warranty.ResearchProducts.com p.7 . §3.2.4.1 says the brand addresses "shall take the user to the Landing Page" p.7 . Neither says where the user is after the choice.

**Why it matters**
If the choice moves the user to the brand address, they must arrive there still signed in. If it does not, the brand addresses and the picker do the same job in two ways.

**Our assumption**
Yes: AprilAire and RP Filter take the user to their own address, still signed in (WW passes the sign-in over with a single-use code valid for a few seconds, so nobody types the password again). RP Corporation stays on Warranty.ResearchProducts.com and covers all brands.

Answered

AprilAire answer, 2026-12-07, updated 2026-12-10

**AprilAire said**
Yes and/or identified by model number (etc) or brand selection

**AprilAire, 2026-12-10**
No brand on the site; possibly only a brand dropdown on the claim line.

**How we apply it**
No brand choice exists, so there is nothing to redirect or hand over. The only place a brand may appear is the claim line (Q-79).

<a id="Q-79"></a>
Q-79

High

Pending AprilAire

On a brand portal, should every user's claim lines get that brand automatically, with no brand dropdown?

**Spec says**
§7.2.9.17: "The User's Access Group and/or warranty portal logged into shall define the Brand". AprilAire is set for Business Customer and Business Customer Administrator on the AprilAire portal, and for Tech Support, Tech Support Admin, BSM Crawl and BSM Crawl Admin on any portal; every other case gets a dropdown from the Brand table (§7.2.9.17.2–7.2.9.17.4) p.74–75 . Brand is a field on each line item (§7.2.9) p.71 .

**Why it matters**
Read literally, a homeowner or installer on Warranty.AprilAire.com, and every user on Warranty.RPFilter.com, picks the brand on each line, although the portal already says which brand it is.

**Our assumption**
On Warranty.AprilAire.com and Warranty.RPFilter.com every line gets the portal's brand, with no dropdown, for every user. Tech Support, Tech Support Admin, BSM Crawl and BSM Crawl Admin always get AprilAire, as the spec says. The brand dropdown on each line appears only on Warranty.ResearchProducts.com when RP Corporation is chosen.

Pending AprilAire

AprilAire answer, 2026-12-07, updated 2026-12-10

**AprilAire said**
N/A

**AprilAire, 2026-12-10**
Possibly only a brand dropdown on the claim line.

**How we apply it**
The only place a brand may appear is a Brand dropdown on the claim line (§7.2.9.17), listing the Brand table (§13.3). Our proposal: prefilled from the product line's brand (§13.4.1.1, §13.5.1.1); it filters the Product Line and Model lists. Still to confirm whether the dropdown is shown at all.

<a id="Q-143"></a>
Q-143

Medium

On Warranty.ResearchProducts.com, after the user picks AprilAire or RP Filter, should the serial list still show every brand?

**Spec says**
§14.2.3.2.3 shows all products on the Research Products portal p.99 ; Figure 3 lets the user pick a brand there p.7 .

**Why it matters**
After a brand pick, the user may see rules for other brands, or miss their own.

**Our assumption**
RP Corporation shows every brand, as the spec says. Picking AprilAire or RP Filter shows that brand only, the same as its own portal.

AprilAire answer: not answered yet.

## Users, registration and access

<a id="Q-11"></a>
Q-11

High

Answered

Will external customers also be Okta users, and which groups need MFA?

**Spec says**
§3.1.1 "Shall use Okta to manage access to web warranty", §3.1.3 2FA can be turned on p.6 . Registration ends with the user setting a password (§5.1.2.9) p.55 . PH1: may move to "latest Madison Air Password Requirements".

**Why it matters**
If customers live in Okta, our registration form has to create Okta users through the Okta API, and we need an Okta tenant, app and API token from AprilAire IT.

**Our assumption**
Employees sign in through the company Okta. Customers were assumed to be in a separate customer Okta; decided otherwise on 2026-12-10: customers have Web Warranty accounts (e-mail user name, password hashed by Web Warranty), and Web Warranty sends every e-mail. MFA is required for employees; for customers see Q-68.

Answered

AprilAire answer, 2026-12-10

**AprilAire said**
External users do not have Okta: they have their e-mail as user name and a password directly in the system. Internal users stay with Okta.

**How we apply it**
Customers (BC, BCA, DUC, FSS) have Web Warranty accounts: the e-mail is the user name and Web Warranty keeps the password, hashed with Argon2id. Web Warranty sends every account e-mail (activation, reset, 2-step code). No Okta tenant, app or API token is needed for customers. Employees use the company Okta. MFA: Q-68.

<a id="Q-12"></a>
Q-12

Blocker

Answered

Follow-up

Should internal roles need approval instead of being picked by the employee?

**Spec says**
An internal e-mail domain skips customer type, and the employee picks a responsibility from a dropdown that includes Supervisor, Manager and Engineer roles p.53, 55 . Only Web Warranty Administration is restricted to RP Admin (§5.1.2.12.9.1).

**Why it matters**
Anyone with a company e-mail could give themselves override and reference-data rights. PH42 suggests Active Directory groups p.95 .

**Our assumption**
New internal users get Tech Support or the lowest role in their area. Admin roles are granted by the group's administrator or RP Admin. If Okta or AD groups exist, we map them instead.

Answered

AprilAire answer, 2026-12-07

**AprilAire said**
Admin will need to approve access

**How we apply it**
Confirmed: a manager role chosen at sign-up stays pending until an administrator approves it.

**Follow-up**
Which administrator approves: RP Admin only, or also the administrator of that area (Tech Support Administrator for Tech Support, BSM Crawl Admin for BSM Crawl)?

<a id="Q-13"></a>
Q-13

Medium

Answered

Which access group does the "Logistics" responsibility get?

**Spec says**
Logistics is in the dropdown (§5.1.2.12.8) p.55 , but not in the group mapping (§5.1.2.11) or in §4.

**Why it matters**
A user who picks it would have no permissions. WW 1.0 e-mails Logistics when a dehumidifier line needs a return, so someone relies on that today.

**Our assumption**
Remove Logistics as a role until its rights are defined. The dehumidifier-return e-mail goes to a configurable address.

Answered

AprilAire answer, 2026-12-07

**AprilAire said**
Phil to confirm <br>§5.1.2.12.8 Logistics (Shall be deleted, it was somehow missed as we have no Logistics user group)

**How we apply it**
Logistics is removed from the responsibility dropdown. The e-mail WW 1.0 sends to Logistics when a dehumidifier must be returned goes to a configurable address.

<a id="Q-14"></a>
Q-14

High

Answered

Follow-up

Which customer type should dealers and field service technicians choose?

**Spec says**
§5.1.1.4–5.1.1.5 require registering dealers and field service technicians p.52 . The dropdown offers Homeowner, Installer, Distributor and Authorized Reseller p.53 .

**Why it matters**
Customer type decides the access group, the claim type and whether a customer number is looked up or generated.

**Our assumption**
Dealer = Authorized Reseller (existing customer #). Field service technician = Installer (generated customer #).

Answered

AprilAire answer, 2026-12-07

**AprilAire said**
Allow for reg and goal would be to sign up on partners

**How we apply it**
Dealers and field service technicians can register. Until clarified: dealer = Authorized Reseller, field service technician = Installer.

**Follow-up**
What is "partners": a separate AprilAire partner site where they should sign up instead, or something inside WW 2.0? Which customer type should they pick in the registration dropdown?

<a id="Q-15"></a>
Q-15

High

Answered

Follow-up

How do we check that a person registering under a customer number really works for that customer?

**Spec says**
A Distributor/Reseller enters a customer #, sees the name and address from the ship-to master, and confirms (§5.1.2.3) p.54 . Nothing else is checked. WW 1.0 also asks for the ZIP code at this step.

**Why it matters**
Anyone who knows a customer number would see that customer's claims, addresses and credits.

**Our assumption**
The registrant must also enter a zip code that matches a ship-to address. If the customer already has a Business Customer Administrator, that administrator approves the new user.

Answered

AprilAire answer, 2026-12-07

**AprilAire said**
Email verfication - yes<br>§5.1.2.8: Shall Send out and E-mail confirmation with a complete registration link

**How we apply it**
Registration under a customer number is confirmed by e-mail. The ZIP check and the administrator approval we proposed are not built unless you agree to the follow-up.

**Follow-up**
The e-mail proves the address belongs to the person, not that the person works for that business: anyone who knows a customer number could see its claims, addresses and credits. May we also require a ZIP code that matches one of the customer's ship-to addresses (WW 1.0 already asks for it) and notify the Business Customer Administrator when someone joins their customer number?

<a id="Q-16"></a>
Q-16

Medium

What happens when a distributor's address is not in the ship-to list?

**Spec says**
§5.1.2.3.2.3.2 says: "If the address is not on the address list the system shall follow requirement 5.1.2.3.2.3.2", which points to itself p.54 .

**Why it matters**
Business addresses drive orders, so this path needs a defined outcome.

**Our assumption**
The user is sent to customer support (same message as §5.1.2.3.3.2).

AprilAire answer: not answered yet.

<a id="Q-17"></a>
Q-17

Medium

In Xivic Review

Who links a user to several customer numbers, and how?

**Spec says**
§5.1.2.17 "Should provide the ability for a user account to have multiple customer numbers" p.55 . §7.2.2.2 lets users with several numbers choose one when submitting p.66 .

**Why it matters**
Self-service linking has the same risk as Q-15.

**Our assumption**
Only RP Admin adds extra customer numbers to a user.

In Xivic Review

AprilAire answer, 2026-12-07

**AprilAire said**
we need the ability to cover this use case & managed from admin <br>May need to create customer numbers for consumers who file claims directly. It’s still open whether that data must be live or could be stored in AWS and updated regularly; Xivic to come back with more

**How we apply it**
Extra customer numbers are added by an administrator (RP Admin). Xivic owes a proposal: how a user asks for another number, customer numbers for consumers (Q-19), and live ERP lookup versus a copy in AWS refreshed on a schedule.

<a id="Q-18"></a>
Q-18

Medium

Can business customers add a new address in WW 2.0, and how would it reach the ERP?

**Spec says**
Users can change their address (§5.3.12) p.57 and add a new one while submitting (§7.2.4.1.2) p.67 . Business addresses come from the ship-to master p.54 .

**Why it matters**
Orders to AS400 need a ship-to code. An address that exists only in WW 2.0 can't be shipped to or credited.

**Our assumption**
Business customers pick from ERP ship-to addresses only. Free addresses are allowed for homeowners and installers and as the alternate return address (§7.2.9.11).

AprilAire answer: not answered yet.

<a id="Q-19"></a>
Q-19

High

For homeowner and installer registration, how does the customer number script work, which address validation service should we use, and what happens when an address fails the check?

**Spec says**
§5.1.2.4.1.1: "talk to a script provided by AprilAire IT that will provide the customer number" p.54 . §5.1.2.4.3 says only "validate the street address" p.54 ; §7.2.4.2.1 gives the claim a suggested address with Use / Don't use p.67 . Neither names a provider or says what happens at registration when the address is not found.

**Why it matters**
We need the interface (API, stored procedure, file), whether it creates the customer in the ERP, and a validation provider and account. Free parts ship to this address (Q-121), and registration must not stop when the service is down.

**Our assumption**
Homeowner and installer registration is built with everything else, so we need the script interface from AprilAire IT and a validation provider now. Until the script exists we build against a stand-in that returns a test number. Address check: the Web Warranty API calls a service that covers the US and Canada (for example Smarty, Loqate or Google Address Validation; USPS covers only the US). A close match: the user picks the suggestion or keeps what they typed. No match: the user corrects the address. Service not answering: the address is saved and the profile is marked unchecked for tech support. The same check runs when a homeowner or installer changes their address (Q-161) and on the claim (§7.2.4.2.1).

AprilAire answer: not answered yet.

<a id="Q-53"></a>
Q-53

Low

Who manages login notifications and the standard serial-required message?

**Spec says**
§14.1 lets the system create login popups per brand portal. §14.2.4 gives "an administrator" the right to edit the standard message p.99 . No group is named.

**Why it matters**
A notification reaches every user of a portal, so the right should go to a small group.

**Our assumption**
RP Admin, Tech Support Admin and BSM Crawl Admin.

AprilAire answer: not answered yet.

<a id="Q-54"></a>
Q-54

Medium

Can RP Inspector edit claims, and who enters Inspection Notes and True Warranty Cost?

**Spec says**
§4.2.7 gives RP Inspector lookup and export only p.41–43 . §9.6.2.1.6 lists RP Inspector among the internal users who edit claims p.87 . §9.3.2.3 adds Inspection Notes and True Warranty Cost per line p.86 .

**Why it matters**
The two sections give the same group different rights.

**Our assumption**
Inspector and Engineer can edit claims, and they enter Inspection Notes and True Warranty Cost.

AprilAire answer: not answered yet.

<a id="Q-55"></a>
Q-55

Low

Is it intended that RP Receiving can neither export nor edit claims?

**Spec says**
§4.2.10.1.5 lists 9.7 Confirming Receipt where the other groups list 9.5 Export p.50 . RP Receiving is not among the editors in §9.6.2.1 p.87 .

**Why it matters**
Receiving may need a list of expected returns to work from.

**Our assumption**
As written: Receiving looks up claims and confirms receipt only. We add a read-only "expected returns" filter in the lookup.

AprilAire answer: not answered yet.

<a id="Q-68"></a>
Q-68

Medium

Pending AprilAire

Should customers have to use 2-step verification, and with which methods?

**Spec says**
§3.1.3 asks only for "the ability to turn on 2 Factor Authentication" p.6 . Who must use it, and with which methods, is not said.

**Why it matters**
A Business Customer Administrator manages other users and their claims, so a taken-over account there does more harm. SMS codes can be stolen by moving a phone number to another SIM.

**Our assumption**
Optional for every customer, required for Business Customer Administrators. Methods: a code by e-mail or an authenticator app; no SMS or voice calls.

Pending AprilAire

AprilAire answer, 2026-12-07

**AprilAire said**
MIke to confirm if 2FA is a requirement but move forward with 2FA

**How we apply it**
2-step verification is built as optional for every customer, Business Customer Administrators included, with a code by e-mail (decided 2026-12-10), until Mike confirms.

<a id="Q-69"></a>
Q-69

Medium

Are the proposed session and safety limits acceptable?

**Spec says**
The spec sets no session length, lockout or link lifetime; §3.1.2 covers only the password itself p.6 .

**Why it matters**
These limits balance convenience against risk on shared and field devices, and they shape what support hears about.

**Our assumption**
Customers stay signed in up to 14 days without use and enter their password at least every 30 days; employees 10 hours. 10 wrong passwords pause the account for 30 minutes. Activation links last 72 hours and reset links 60 minutes, both single use. Unfinished registrations are deleted after 30 days.

AprilAire answer: not answered yet.

<a id="Q-70"></a>
Q-70

Low

Pending AprilAire

Who writes the customer e-mails, and which sender does each brand use?

**Spec says**
§5.1.2.8 requires a confirmation e-mail p.55 and §5.3.13.3.1 confirmations of an e-mail change p.57 . Wording and sender are not defined.

**Why it matters**
Customers act on these e-mails (activate, reset), so they must look like the brand and come from an address mail servers trust.

**Our assumption**
Six customer e-mails (activate, reset, password changed, 2-step on or off, e-mail changed, sign-in code) plus the employee approval e-mails, one template per brand, sent from the brand's domain. AprilAire supplies or approves the wording. Q-67 asks the same for the authorization e-mail.

Pending AprilAire

AprilAire answer, 2026-12-07

**AprilAire said**
AprilAire to confirm<br>1. Need the meeting with Branding to Define

**How we apply it**
E-mail wording and sender wait for the Branding meeting.

<a id="Q-71"></a>
Q-71

Low

Answered

Which support e-mail and phone number do the RP Filter and Research Products portals show during registration?

**Spec says**
"Does not know customer number" shows 800-334-6011 and sends the form to support@aprilaire.com (§5.1.2.3.1.2); the wrong-information message lists an AprilAire and an RP Filter support number (§5.1.2.3.3.2) p.54 .

**Why it matters**
Without a rule, a customer on the RP Filter portal is sent to AprilAire support.

**Our assumption**
Each portal shows its own brand's support e-mail and number, kept by RP Admin with the portal list. The Research Products portal uses AprilAire's until told otherwise.

Answered

AprilAire answer, 2026-12-07

**AprilAire said**
1. It is one support group for AprilAire, Santa Fe, EWC, RP FIlter<br>2. Phone Number is Accurate<br>3. Need the meeting with Branding to Define what they want for e-mail address

**How we apply it**
Every page shows the same support contact: 800-334-6011 and one e-mail, chosen with Branding. Santa Fe and EWC go into the Brand table (§13.3).

<a id="Q-72"></a>
Q-72

Low

For employees, can name and e-mail changes come automatically from the company Okta?

**Spec says**
§5.3.13 describes an e-mail change request sent to support and carried out by RP Admin p.57 , written for accounts Web Warranty manages.

**Why it matters**
Employee accounts belong to company IT; a separate request in Web Warranty would repeat what IT already did.

**Our assumption**
Employees' name and e-mail are refreshed from the company Okta at every sign-in. §5.3.13 applies to customers only.

AprilAire answer: not answered yet.

<a id="Q-73"></a>
Q-73

Low

Answered

Follow-up

Can a removed customer come back on their own?

**Spec says**
§5.3.8 lets a manager remove a user p.57 . Coming back is not described, and an e-mail can be registered only once (§5.1.2.1.2) p.53 .

**Why it matters**
The removed account still holds the e-mail, so registering again would be refused as "already registered".

**Our assumption**
Only RP Admin or the customer's manager reactivates a removed account. The registration form tells the person to contact support.

Answered

AprilAire answer, 2026-12-07

**AprilAire said**
§5.1.2.1.2 Shall check if the e-mail address is already currently registered<br> 1. That e-mail address is allowed to come back if it was removed.<br>§5.3.8 Shall have the ability to remove a user they manage

**How we apply it**
A removed user can register again by themselves with the same e-mail; only active accounts block an e-mail. The removed profile stays in the history.

**Follow-up**
With e-mail-only verification (Q-15), a person removed by their Business Customer Administrator can join the same customer number again right away. Should that administrator be notified, or approve the return?

<a id="Q-77"></a>
Q-77

High

Answered

Should every user, customer or employee, have one account that works on every brand portal?

**Spec says**
The e-mail address is the user name and can be registered only once; for a registered e-mail the form "shall provide a pop up notification that the e-mail address is already registered" and send the user back to the Login page (§5.1.2.1.2) p.53 . A Business Customer "can be for any Research Products Business" (§1) p.5 . Employees are recognised by their company e-mail domain (§5.1.2.1.3) p.53 and sign in through Okta (§3.1.1) p.6 . Nothing says whether an account made on one brand portal works on the others.

**Why it matters**
For employees one account comes naturally: they sign in with their company Okta account, the same on every portal, unless some brands' staff are in another Okta tenant (Q-78). For customers it is not obvious: a customer who registered on Warranty.AprilAire.com and later tries Warranty.RPFilter.com with the same e-mail would be told the address is already registered, without knowing that the two brands belong to the same company. Separate accounts avoid that, but mean two passwords and two profiles for the same person.

**Our assumption**
Yes, for everyone. Employees: their company Okta account works on all three portals, with one Web Warranty profile and one access group. Customers: one account for every portal, called a "Research Products warranty account". The required "already registered" pop-up explains it: "This e-mail already has a Research Products warranty account, the same one used on Warranty.AprilAire.com and Warranty.RPFilter.com. Sign in with that password, or use Forgot password", then the Login page. Pages and e-mails say "<Brand>, a Research Products company".

Answered

AprilAire answer, 2026-12-07, updated 2026-12-10

**AprilAire said**
Yes

**AprilAire, 2026-12-10**
External users have an e-mail user name and a password in Web Warranty; internal users use Okta.

**How we apply it**
One account per person on the one site. Customers: e-mail user name and a password kept by Web Warranty, no Okta. Employees: company Okta.

<a id="Q-78"></a>
Q-78

Medium

Answered

Is aprilaire.okta.com the company Okta for employees of every brand?

**Spec says**
§3.1.1 "Shall use Okta to manage access to web warranty" p.6 . Employees are recognised by the AprilAire.com, ResearchProducts.com and RPFilter.com e-mail domains (§5.1.2.1.3) p.53 . The spec does not name the Okta tenant.

**Why it matters**
Employees sign in through the company Okta. If RP Filter or Research Products staff are in a different Okta tenant, WW needs one connection per tenant and a rule for which e-mail domain goes where.

**Our assumption**
Yes: aprilaire.okta.com holds every employee with an aprilaire.com, researchproducts.com or rpfilter.com address, and WW connects to it once. Customers are not in Okta (Q-11, decided 2026-12-10).

Answered

AprilAire answer, 2026-12-07, updated 2026-12-10

**AprilAire said**
AprilAire to follow up with the SSO of choice

**AprilAire, 2026-12-10**
Internal users stay with Okta.

**How we apply it**
Employees sign in through the company Okta (OpenID Connect code flow with PKCE, run on the server). Customers are not in Okta (Q-11).

<a id="Q-142"></a>
Q-142

Medium

Should a login notice pop up at every login, or only until the user has read it?

**Spec says**
§14.1.1 says the notification "pops up when the user logs into Web Warranty" p.99 ; §14.2.1 shows serial rule changes the same way. How often is not said.

**Why it matters**
Every login trains users to close the box unread; once only makes it easy to miss.

**Our assumption**
Each notice shows at every login until the user clicks "Got it". The serial list shows again only when it changes. Everything current stays under a "Notices" link in the header.

AprilAire answer: not answered yet.

<a id="Q-145"></a>
Q-145

Low

Can a login notice have a first and last day, and be aimed at customers only or employees only?

**Spec says**
§14.1 gives only the brand portal for a login notification p.99 .

**Why it matters**
Without dates, notices are removed by hand; without an audience, everyone sees everything.

**Our assumption**
Yes: a first day, an optional last day, and an audience of everyone, customers or employees.

AprilAire answer: not answered yet.

<a id="Q-146"></a>
Q-146

Low

Is the standard serial-required text one text for all portals, and can notices use formatting and links?

**Spec says**
§14.2.4 speaks of "the standard message" an administrator can edit p.99 .

**Why it matters**
One text or one per portal, and whether formatting and links are allowed, are not said.

**Our assumption**
One text for all portals. Notices and the standard text allow bold, lists and links, with no pictures or attachments.

AprilAire answer: not answered yet.

<a id="Q-150"></a>
Q-150

Low

Should customers see any part of the timeline?

**Spec says**
§15.1.1 makes the timeline visible to internal users p.100 . Customers see status and rejection message in Lookup.

**Why it matters**
Whether customers get any history, and that comments stay internal, is not stated.

**Our assumption**
No. Customers keep the status, its date and the rejection message. Comments are never shown to customers or put in e-mails.

AprilAire answer: not answered yet.

<a id="Q-151"></a>
Q-151

Low

Which internal groups see timelines and can add comments?

**Spec says**
§15.1.1 says "Internal Users as defined in section 4.2" p.100 ; no group section in §4.2 mentions the timeline p.20–51 .

**Why it matters**
Which employee groups read and comment is not set.

**Our assumption**
Every internal group that can open the claim or authorization, RP Inspector and RP Receiving included. Hiding a comment: RP Admin only.

AprilAire answer: not answered yet.

<a id="Q-155"></a>
Q-155

Low

Figure 5 shows the Ref Data button for engineers only, while §4.2.2.6 and §4.2.5.6 give reference data to Tech Support Admin and BSM Crawl Admin as well. Which is right?

**Spec says**
Figure 5 colours Ref Data as an engineer item p.8 ; §4.2.2.6 and §4.2.5.6 give reference data to TSA and BSMA p.28, 39 .

**Why it matters**
Figure and text disagree on who sees the Reference Data menu.

**Our assumption**
Follow §4: Tech Support Admin, BSM Crawl Admin, RP Engineer and RP Admin see Reference Data. Which tables each maintains is Q-52.

AprilAire answer: not answered yet.

<a id="Q-158"></a>
Q-158

Low

§3.3.1 sends the user to Home after every sign-in. When sign-in starts from a link to a claim, for example in an e-mail, should the user land on that claim instead?

**Spec says**
§3.3.1 sends the user to Home after every sign-in p.8 . Sign-in started from a link to a page is not covered.

**Why it matters**
Links in e-mails lose their target after sign-in.

**Our assumption**
Yes, if they may open it; otherwise Home with a short message.

AprilAire answer: not answered yet.

<a id="Q-159"></a>
Q-159

Medium

What are the receipts in Account Management for, and who may add them?

**Spec says**
§5.3.2 and Figure 8 give attachments to Direct Use customers p.56–57 ; registration offers receipts to homeowners and installers (§5.1.2.4.4) p.54 .

**Why it matters**
What receipts are for, and who may add them later, is not said.

**Our assumption**
Proof of purchase for homeowners and installers. A claim line can point to one; Tech Support sees it with the claim.

AprilAire answer: not answered yet.

<a id="Q-160"></a>
Q-160

Medium

§5.3.13.2 e-mails the e-mail change request to support@aprilaire.com, and RP Admin makes the change. Should the request also be kept in Web Warranty, and should the new address be confirmed first?

**Spec says**
§5.3.13 sends the request form to support@aprilaire.com; RP Admin makes the change p.57 .

**Why it matters**
Requests live only in a mailbox, and the new address is never checked.

**Our assumption**
A code to the new address, then a list in Web Warranty for RP Admin to approve or refuse. Support still gets the e-mail, at the brand's address.

AprilAire answer: not answered yet.

<a id="Q-161"></a>
Q-161

Medium

Who may change their own address? Figure 8 lets Group A users update it (§5.3.12); Figure 9 marks Address for Direct Use customers only.

**Spec says**
Figure 8 lets Group A users update their address (§5.3.12); Figure 9 marks Address for Direct Use only p.56 .

**Why it matters**
The figures disagree; business addresses come from the ERP (Q-18).

**Our assumption**
Homeowners and installers, re-checked by the address service. Business customers see their ERP ship-to addresses, read only.

AprilAire answer: not answered yet.

<a id="Q-162"></a>
Q-162

Low

What does a manager’s users table show, and what may a manager change when editing a user?

**Spec says**
Figure 9 shows Name, Phone #, Address, Edit and Del p.56 ; §5.3.9 says "edit a user they manage" p.57 .

**Why it matters**
The fields a manager may see and change are not listed.

**Our assumption**
Columns: name, e-mail, phone, group, status, last sign-in. Edit: name, phone and group within the groups managed. E-mail and customer numbers by RP Admin only (Q-17).

AprilAire answer: not answered yet.

## Claims

<a id="Q-20"></a>
Q-20

Blocker

What exactly is the claim number format?

**Spec says**
§7.2.1.1 "10 digits long", §7.2.1.4 "C#########", §7.2.1.3 "start where the previous system ended"; PH21 asks "Is this still required" p.66 . WW 1.0 uses plain 9-digit numbers starting at 900000001.

**Why it matters**
The format reaches the Order Header/Line tables, RMA numbers (§10.1.1) and AS400. It must be fixed before the first order is written.

**Our assumption**
C + 9 digits, continuing after the last WW 1.0 number (e.g. C900612346). Please confirm the AS400 field length accepts 10 characters.

AprilAire answer: not answered yet.

<a id="Q-21"></a>
Q-21

High

Which claim type does a Field Service Supplier (installer) get, and do any rules depend on the portal?

**Spec says**
§7.2.8.4–7.2.8.5 cover BC, BCA and DUC but not FSS, and mention "warranty portal logged into" without a rule p.67–71 . §7.2.2 also leaves FSS out of the automatic customer number p.66 .

**Why it matters**
Claim type decides credit or replacement part, statuses and orders.

**Our assumption**
FSS gets Part claims and its customer number filled in automatically, like DUC. Claim type does not depend on the portal.

AprilAire answer: not answered yet.

<a id="Q-22"></a>
Q-22

High

Is a whole-unit replacement a Part claim, with no separate "Product Claim" type?

**Spec says**
§1 defines Product Claim (replacement unit shipped) p.5 , but §7.2.8.2 lists only Credit and Part p.67 . §7.2.9.6.1.2 enters the model # as the part # for a whole unit p.72 .

**Why it matters**
A third type would add statuses and order logic.

**Our assumption**
Two types only. A whole unit is a Part (or Credit) claim line whose part # equals its model #.

AprilAire answer: not answered yet.

<a id="Q-23"></a>
Q-23

High

On Warranty.ResearchProducts.com, how is the brand set on claim lines for the users §7.2.9.17 does not list?

**Spec says**
§7.2.9.17.2 fixes AprilAire for BC/BCA on the AprilAire portal and for TS, TSA, BSM, BSMA. Everyone else gets a brand dropdown p.74–75 .

**Why it matters**
Q-79 covers the brand portals. On the Research Products portal it is not said whether the dropdown has a default, which brands it offers, or whether the brand chosen at Select brand applies.

**Our assumption**
A brand dropdown on each line, preset to the brand chosen at Select brand; with RP Corporation nothing is preset.

AprilAire answer: not answered yet.

<a id="Q-24"></a>
Q-24

Blocker

Which products does the Serial Number Birth Certificate table cover, where does it live, and who builds it by when?

**Spec says**
Serial validation, model and build date come from it (§6.2.7, §7.2.9.5.2) p.59, 71 . Figure 15 calls it "Dehum Serial # Birth Certificate (IT to Develop)" p.65 . PH22, on §7.2.9.5.2.1 ("location provided by AprilAire IT"): "AprilAire IT needs to build this table" p.71 . PH25: "as defined on EPS 342 Or We need to build this table" p.73 .

**Why it matters**
Authorization and claim acceptance depend on it. If it covers only dehumidifiers, serial-required products of other types can never pass validation.

**Our assumption**
AprilAire IT provides a read-only view (serial, model, build date) for every serial-required product before testing starts. Until it exists, an unknown serial produces a warning, not a rejection.

AprilAire answer: not answered yet.

<a id="Q-25"></a>
Q-25

Medium

Which date is compared with the Serial Number Required effective date?

**Spec says**
§13.6.1.4 has an Effective Date p.97 , and §14.2 uses it for notices p.99 . §7.2.9.5.1 makes the serial required by product line and model only p.71 .

**Why it matters**
Comparing with claim date, install date or build date gives different results for the same unit.

**Our assumption**
Serial is required when the claim date is on or after the effective date.

AprilAire answer: not answered yet.

<a id="Q-26"></a>
Q-26

Medium

Who besides Tech Support Administrator can override the serial checks?

**Spec says**
Only TSA can override "serial not valid" and "already replaced" (§7.2.9.5.4, §7.2.9.9.3) p.72–73 . BSM Crawl Admin can override rejected authorizations (§6.4.1) p.62 .

**Why it matters**
BSM Crawl claims would need a Tech Support Administrator for every serial exception.

**Our assumption**
TSA, BSM Crawl Admin and RP Admin.

AprilAire answer: not answered yet.

<a id="Q-27"></a>
Q-27

Medium

Should BSM Crawl users also go straight to the authorization screen when a claim needs one?

**Spec says**
§7.2.9.8.4 sends only TS and TSA to §6 p.72 , but BSM and BSMA can create authorizations (§6.1) p.58 .

**Why it matters**
Otherwise BSM Crawl staff get the external message telling them to call the call center.

**Our assumption**
Yes, all four groups that can authorize are sent to the authorization screen.

AprilAire answer: not answered yet.

<a id="Q-28"></a>
Q-28

Medium

What is the debit memo rule: who must enter it, and does a repeat warn or block?

**Spec says**
§7.2.9.14: a Debit Memo field and "Informational notification that the Debit / Memo has been used" p.73 . The field is not marked required.

**Why it matters**
We need the scope of the duplicate check (same customer or all customers) and whether it stops submission.

**Our assumption**
Optional. A duplicate within the same customer number shows a warning and does not block.

AprilAire answer: not answered yet.

<a id="Q-29"></a>
Q-29

Medium

Are reason codes really kept per model + part, and where does the first data set come from?

**Spec says**
§13.2: Reason Code table with Model #, Part # and Reason Code, all required p.92 . §7.2.9.12.2 filters by model + part p.73 . Sub-series may replace model (§13.5.1.3 note) p.95 .

**Why it matters**
Per model + part, the table can grow to tens of thousands of rows. WW 1.0 keeps reason codes per product category.

**Our assumption**
Model # accepts a sub-series. The first load is converted from WW 1.0 reason codes, which you then review.

AprilAire answer: not answered yet.

<a id="Q-30"></a>
Q-30

Low

Where is the warranty registration table that holds install dates, and how do we read it?

**Spec says**
§7.2.9.13.2: "from the Warranty Registration table in our datalake, AprilAire IT will need to provide the location" p.73 . It is also used for address and customer lookup p.67 .

**Why it matters**
Install date is required on every line, and the data lake fill saves users a lot of typing.

**Our assumption**
Read-only access to a data lake view keyed by serial. If it isn't ready at go-live, the field is filled in manually.

AprilAire answer: not answered yet.

<a id="Q-31"></a>
Q-31

Low

When are "Replacement Serial #" and "Prod Pick Up Address" captured on a claim, and by whom?

**Spec says**
Both appear in the claim wireframe (Figure 16) p.66 . Replacement Serial # can be edited (§9.6.4.7) p.88 but isn't described in §7.2.

**Why it matters**
We need to know whether internal users enter them at submittal or after the replacement ships.

**Our assumption**
Internal-only fields, editable after submittal. Pickup address is copied from the authorization.

AprilAire answer: not answered yet.

<a id="Q-57"></a>
Q-57

Medium

Is the Debit Memo entered once per claim or on each line?

**Spec says**
§7.2.9.14 puts the Debit Memo among the line fields p.73 , and §11.6.1 links claim, line and debit memo on each order line p.90 . The summary view shows one Debit/Memo per claim (§9.1.3) p.81 , and WW 1.0 stores one per claim.

**Why it matters**
Distributors usually send one debit memo for a whole claim. Asking for it on every line adds typing.

**Our assumption**
Entered once on the claim and copied to each line, with an internal option to change it per line.

AprilAire answer: not answered yet.

<a id="Q-58"></a>
Q-58

Medium

When an external user's claim is saved because the authorization is missing, who finishes it once tech support issues the authorization?

**Spec says**
§7.2.9.8.5: the claim is saved, the user is told authorization is required and is given the call-center number p.72 . §7.1 lets users reopen saved claims p.65 . The authorization is found by serial number (§7.2.9.8.3) p.72 .

**Why it matters**
If nobody owns the next step, claims stay unsubmitted and the 6-month expiry voids the authorization (§6.8.1).

**Our assumption**
The customer reopens it from Saved Claims, where the authorization number fills in automatically from the serial. Tech Support can also finish it on the customer's behalf (§7.2.3).

AprilAire answer: not answered yet.

<a id="Q-59"></a>
Q-59

Medium

What happens to a line whose serial is not valid or is on the Not Eligible list: rejected, or only a warning?

**Spec says**
For an already replaced serial the claim is "saved and rejected" (§7.2.9.9.2) p.73 . For a not-eligible serial the system "shall inform the user" and gives external users the call-center number with the claim and line number (§7.2.9.5.3) p.71–72 . For a serial missing from the birth certificate table (§7.2.9.5.2) no outcome is given p.71 .

**Why it matters**
This decides whether a user can submit the rest of the claim and whether Tech Support sees these lines as rejected.

**Our assumption**
All three cases save the line as Rejected with the reason, the same as an already replaced serial. Tech Support Admin can override.

AprilAire answer: not answered yet.

<a id="Q-85"></a>
Q-85

Medium

Answered

When a claim is saved because the authorization is missing, how does the customer get back to it and finish it?

**Spec says**
§7.2.9.8.5 saves the claim and gives the call-center number p.72 . §7.1 lets users reopen saved claims from Saved Incomplete Claims p.65 , and the claim line finds the authorization by serial (§7.2.9.8.3) p.72 . Nothing tells the customer when the authorization is issued, and if the serial on the claim differs from the one tech support used, the lookup finds nothing.

**Why it matters**
Customers wait without knowing when to come back, a typo in the serial leaves the claim stuck with no explanation, and the 6-month expiry runs while the claim is only saved (§6.8.1) p.64 .

**Our assumption**
The authorization e-mail also says "go back to your saved claim", with a link straight to it when the claim exists. Every time a saved claim is opened, the line looks up the authorization by serial again. If nothing is found, the line also accepts the number from the e-mail: the system shows the last four characters of the serial it was issued for and asks whether to correct the serial on the line; the line is linked only when both match.

Answered

AprilAire answer, 2026-12-07

**AprilAire said**
1. §7.2.9.8.3 Shall use the Serial Number to look up the Authorization number in the 6.6 Authorization Table.<br> a. When the claim is opened the system shall populate that claim with the Authorization Number for that serial Number<br>2. §6.3.2.1 Shall Provide the user the ability to email that Authorization Number

**How we apply it**
Each time a saved claim is opened, the line looks up the authorization by serial and fills the number. Tech support can e-mail the number. No link to the saved claim and no serial-mismatch prompt.

<a id="Q-86"></a>
Q-86

High

How long is the warranty for each product, counted from which date, and is it checked when a claim is filed?

**Spec says**
Every claim line carries an install date (§7.2.9.13) p.73 and §3 item 7 mentions an extended warranty p.6 , but no warranty period is given anywhere. WW 1.0 allows 66 months from install for every product, checked only in the browser.

**Why it matters**
Without terms per product, WW 2.0 cannot stop a claim for a unit that is out of warranty.

**Our assumption**
A term in months per product line or model in reference data, counted from install date to submit date. A line past it is rejected with the reason, and TSA can override. 66 months for all until you give the terms.

AprilAire answer: not answered yet.

<a id="Q-87"></a>
Q-87

High

Should a part line have a quantity, so one line can claim several identical parts?

**Spec says**
In §7.2.9 each claim line describes one item and has no quantity field p.71–75 . WW 1.0 allows a quantity from 1 to 99 on each line.

**Why it matters**
A distributor returning many identical parts would add one line per unit, and every order and credit (§11.6) p.90 would carry one unit.

**Our assumption**
Quantity 1–99 on part lines without a serial; 1 for lines with a serial and for whole units.

AprilAire answer: not answered yet.

<a id="Q-88"></a>
Q-88

High

Which contact and dealer details should a claim keep?

**Spec says**
WW 1.0 keeps a contact name, phone and e-mail on each claim and a dealer name and ZIP on each line. §7.2 has none of these fields p.65–75 .

**Why it matters**
Without them, tech support has no one to call about a claim and no record of which dealer installed the unit; migrated WW 1.0 claims have this data with no place to show it.

**Our assumption**
Contact name, phone and e-mail on the claim, filled from the user's profile and editable; dealer or installer name and ZIP per line, optional.

AprilAire answer: not answered yet.

<a id="Q-89"></a>
Q-89

High

When a claim with a rejected line is submitted again, should the lines already accepted be left as they are?

**Spec says**
Status is kept per line (§8) p.76 , but §7.2.9.16.4.4 p.74 and Figure 17 p.76 send "the claim" back to the user when it is rejected.

**Why it matters**
If submitting again checks every line once more, lines that already have a credit or a shipped part could be credited or shipped twice.

**Our assumption**
Only rejected and new lines are checked again; accepted lines are locked and change only through the claim edit of §9.6.

AprilAire answer: not answered yet.

<a id="Q-90"></a>
Q-90

Medium

When a whole unit is replaced, should the new unit's serial be recorded, and does its warranty count from the first unit's install date?

**Spec says**
Figure 16 shows a "Replacement Serial #" field with no rules p.66 . §7.2.9.9 stops claims for a serial already replaced, and §7.2.9.13.3 copies the install date only for the same serial p.73 . WW 1.0 records the replacement serial and shows the whole chain.

**Why it matters**
With no link between the old and the new serial, a replacement unit starts a fresh warranty and its history is lost.

**Our assumption**
Replacement serial on whole-unit lines, required when a unit was replaced. The new serial is linked to the first unit, inherits its install date, and its history shows the whole chain, as in WW 1.0.

AprilAire answer: not answered yet.

<a id="Q-91"></a>
Q-91

Medium

When one line waits for an authorization, must the other lines of the claim wait too?

**Spec says**
When a whole-unit line has no authorization, §7.2.9.8.5.1 saves the whole claim instead of submitting it p.72 .

**Why it matters**
Lines that need no authorization, such as parts, are held back until the authorization is issued.

**Our assumption**
The claim is saved with all lines; the user may remove the waiting line and submit the rest, or wait.

AprilAire answer: not answered yet.

<a id="Q-92"></a>
Q-92

Low

Who can see a saved (not yet submitted) claim, can it be deleted, and how long is it kept?

**Spec says**
§7.1 lets users save a claim and reopen it later p.65 . WW 1.0 has no saved claims: an unfinished claim is lost when the session ends.

**Why it matters**
Without rules, Saved Claims fills up with abandoned drafts, and customers may see claims an employee started for them.

**Our assumption**
Seen by its creator, the customer's administrator and internal users; a customer does not see an employee's unfinished claim; the creator can delete it; untouched for 90 days, it is deleted after an e-mail warning.

AprilAire answer: not answered yet.

<a id="Q-93"></a>
Q-93

Low

May a customer attach photos or documents to a claim line?

**Spec says**
The spec allows files only with overrides, as notes and pictures (§7.2.9.5.4, §7.2.9.9.3) p.72–73 .

**Why it matters**
Customers cannot send a photo of a damaged part or a receipt with their claim, so evidence travels by e-mail outside the claim.

**Our assumption**
Optional files on any line: pdf, jpg or png, up to 10 MB each, 5 per line.

AprilAire answer: not answered yet.

<a id="Q-94"></a>
Q-94

Medium

Which e-mail should the customer get after submitting a claim?

**Spec says**
§7 sends no e-mail on submit, and §14 covers notices shown in the application p.99 . WW 1.0 e-mails the customer what to return and what not to, and sends a notice to Logistics.

**Why it matters**
Customers would have to sign in to see which lines were accepted and what to ship back, so fewer parts come back in time.

**Our assumption**
One e-mail per submit with each line's result, return instructions and the label link; the Logistics notice comes from returns (§10).

AprilAire answer: not answered yet.

<a id="Q-129"></a>
Q-129

Medium

Can customers export their own claims to Excel?

**Spec says**
§4 gives "9.5 Exporting Data" to homeowners, business customers and installers p.12–18 ; Figure 19 draws Export in the internal-only colour p.80 .

**Why it matters**
The two disagree, so it is not clear whether customers get an Export button.

**Our assumption**
Yes, their own claims, with the customer columns only (no part cost, inspection notes or true warranty cost).

AprilAire answer: not answered yet.

<a id="Q-130"></a>
Q-130

Medium

What is “Location” in the internal claim search?

**Spec says**
§9.3.1.6 asks for a search "by Location" p.86 . No claim field is called location.

**Why it matters**
It could mean the customer's city and state, a branch or the return location (§13.10).

**Our assumption**
The city, state or ZIP of the claim address, plus a separate return-location filter for internal users.

AprilAire answer: not answered yet.

<a id="Q-131"></a>
Q-131

Medium

Which columns should the summary list of claims show?

**Spec says**
§9.1.3 lists four summary fields: claim number, debit memo, claim date, submitter name p.81 .

**Why it matters**
No customer, brand, line count or status, so users must open each claim to know whose it is or where it stands.

**Our assumption**
Add customer number, customer name (employees only), brand, number of lines, claim status and last change.

AprilAire answer: not answered yet.

<a id="Q-132"></a>
Q-132

Medium

What exactly does the Excel export contain, and how large can it be?

**Spec says**
§9.5.1 says only "export a table into excel" p.87 .

**Why it matters**
Which table, which columns, all rows or one page, and what happens with very large lists are all open.

**Our assumption**
Every row matching the filters, in the chosen view, with the columns that user sees. Up to 20,000 rows at once; larger exports prepared in the background and kept 7 days.

AprilAire answer: not answered yet.

<a id="Q-133"></a>
Q-133

Low

Should both claim lists search by claim number and RMA?

**Spec says**
Figure 19 shows a "Claim #" filter p.80 ; §9.3.1 and §9.4 list neither claim number nor RMA p.86–87 .

**Why it matters**
The most common search could be left out because the text does not ask for it.

**Our assumption**
Yes: claim number and RMA for everyone, plus brand and authorization number.

AprilAire answer: not answered yet.

<a id="Q-134"></a>
Q-134

Low

When a claim has rejected lines, does it open in the claim form or in the claim view?

**Spec says**
§9.1.4.1 opens claims "accepted or beyond" in the view p.81 ; §9.1.4.2 opens incomplete ones in the form p.82 . A claim with rejected lines is neither.

**Why it matters**
Users may not find how to fix and resubmit a rejected line.

**Our assumption**
The claim view, with the rejected lines marked and a "Fix and resubmit" action that opens them in the form.

AprilAire answer: not answered yet.

<a id="Q-135"></a>
Q-135

Low

What should the claim list show before any filter is set, and can users save their searches?

**Spec says**
§9.1, §9.3 and §9.4 list filters but no starting view and no saved searches p.81–87 .

**Why it matters**
An unfiltered internal list is long, and people repeat the same searches every day.

**Our assumption**
Customers: all their claims, newest first. Employees: the last 90 days. Saved searches, private to each user.

AprilAire answer: not answered yet.

<a id="Q-144"></a>
Q-144

Medium

What should the serial popup on a claim line say, and when should it appear?

**Spec says**
§14.2.5 asks for a popup "when the model # is submitted for a claim defining the effective date" p.99 . §7.2.9.5.1 makes the serial required by line and model p.71 .

**Why it matters**
Wording for a passed date and how often it shows are not given; the popup and the required field can disagree.

**Our assumption**
Shown when the model is chosen. Date ahead: "serial number needed from ", still optional. Date passed: "required since ", and the field becomes required. Once per line, then a note under the field.

AprilAire answer: not answered yet.

<a id="Q-147"></a>
Q-147

Medium

Is there one timeline per claim, holding all its lines, or one timeline per claim line?

**Spec says**
§15.2 speaks of a "Claim Events Timeline" p.100 ; statuses are set per line (Figure 17, §8) p.76 .

**Why it matters**
A claim with several lines has several histories; whether they show together is not said.

**Our assumption**
One per claim, each entry tagged with its line, with a line filter. Opened from a line, it shows that line only.

AprilAire answer: not answered yet.

<a id="Q-148"></a>
Q-148

Medium

Can a timeline comment be edited or deleted after it is saved?

**Spec says**
§15.1.4 asks for free-text comments with date, time and user name p.100 . Changing or removing them is not covered.

**Why it matters**
An editable history is not a history; a fixed one keeps mistakes and personal data forever.

**Our assumption**
No edit or delete; a correction is a new comment. RP Admin can hide a comment with a reason, and the timeline shows who hid it and when.

AprilAire answer: not answered yet.

<a id="Q-164"></a>
Q-164

Medium

Should the reason code list on a claim line offer “Other” with a short explanation, as WW 1.0 does?

**Spec says**
§7.2.9.12 makes the reason code a required dropdown from the Reason Code table p.73, 92 . WW 1.0 offers "Other" with free text; 1,836 of 11,177 WW 1.0 lines (16%) use it.

**Why it matters**
Users must pick a listed reason even when none fits, and 16% of the migrated lines have no matching code.

**Our assumption**
"Other" at the end of every reason list, with a required explanation of up to 250 characters. Engineering sees the explanations in Lookup and the export; migrated WW 1.0 lines keep theirs.

AprilAire answer: not answered yet.

<a id="Q-168"></a>
Q-168

Low

Should customers see clearer names for the line statuses “Accepted” and “Rejected”, while the spec names stay in the system and in reports?

**Spec says**
§8.1 and §8.2 name the line statuses Accepted and Rejected p.76 ; Figure 17 uses the same names.

**Why it matters**
Customers may read Accepted as an approved credit, and Rejected as final.

**Our assumption**
Keep the spec names in the system, in reports and for employees. Customers see "In process" for Accepted and "Needs correction" for Rejected, with the exact message.

AprilAire answer: not answered yet.

<a id="Q-169"></a>
Q-169

Medium

Which addresses can a user pick on a claim: does the address chosen at registration limit them, can homeowners and installers keep more than one address, and who may use “find address by serial”?

**Spec says**
§7.2.4.1 lists addresses "from the data stored in 5.2 Warranty Profile Storage" and lets the user add one p.67 ; registration stores a single address p.54 . §7.2.4.2 finds an address by serial from a registration or an earlier claim p.67 .

**Why it matters**
The list has a single entry, the add screen does not exist, and customers could see other people's addresses through the serial lookup.

**Our assumption**
Business customers pick from every ERP ship-to of the customer number; the one chosen at registration is preselected, not a limit. Homeowners and installers start with their profile address; "Add a new address" saves a further address to the profile after the address check (Q-19). Find by serial is for TS, TSA, BSM, BSMA and RP Admin only; customers see only addresses of their own customer number.

AprilAire answer: not answered yet.

## Authorization

<a id="Q-32"></a>
Q-32

Medium

How should WW 1.0 authorizations be imported, and what happens to the ones never used?

**Spec says**
§6.5.4: "Shall have current systems previously generated authorization numbers imported" p.62 . WW 1.0 already uses the same format, A + 6 random digits. It has only the statuses New and Used and no expiry, while §6.8.1 voids an authorization not used within 6 months p.64 . The WW 1.0 export in the repository also has 9 numbers issued twice, on different serials.

**Why it matters**
Imported as Approved, years-old unused authorizations would be voided by the expiry job on the first night, or stay valid for ever if the rule is skipped. Numbers issued twice clash with a unique number.

**Our assumption**
Numbers imported unchanged, with their serial. Used → Approved and used, linked to the claim line with the same number and serial. New and created within the last 6 months → Approved, expiring 6 months after creation; older → Void with "Void, Authorization not Submitted within 6 months", which Tech Support can bring back if a customer turns up with it. Numbers issued twice keep both rows, flagged, and new numbers never repeat an imported one.

AprilAire answer: not answered yet.

<a id="Q-33"></a>
Q-33

Medium

What is the final list of authorization fields?

**Spec says**
§6.2 has customer e-mail, pickup address and expected return date p.59 . MC24 asks for return and delivery addresses, customer e-mail, internal e-mail and expected return date. PH23 asks to fill the alternate address from the authorization p.73 .

**Why it matters**
The return label address order (§10.1.4) depends on these fields.

**Our assumption**
Add the delivery address and internal e-mail as optional fields. The claim's alternate address is filled from the authorization pickup address.

AprilAire answer: not answered yet.

<a id="Q-34"></a>
Q-34

Low

Should the authorization reason be a dropdown, and where does the Call ID come from?

**Spec says**
PH19: "Should this be a dropdown box?" on §6.2.11 p.59 . Call ID is required for Tech Support (§6.2.10) and its source isn't named.

**Why it matters**
A dropdown needs a maintained list. Call ID could be validated if it comes from a phone system.

**Our assumption**
Reason is a dropdown plus a free-text note. Call ID is free text.

AprilAire answer: not answered yet.

<a id="Q-35"></a>
Q-35

Low

Can BSM Crawl Admin also restore expired authorizations?

**Spec says**
§6.8.2.1 allows TSA and TS p.64 . §6.7.2.9 says "an authorized user" p.64 .

**Why it matters**
This keeps the BSM groups in line with Tech Support.

**Our assumption**
TS, TSA, BSMA and RP Admin.

AprilAire answer: not answered yet.

<a id="Q-62"></a>
Q-62

Medium

If a claim that used an authorization is rejected or deleted, can the authorization be used again?

**Spec says**
§6.3.1.2 rejects a new authorization when the serial's authorization "has been submitted for a claim for a whole unit claim" p.60 . §6.7.2.4–5 record whether, and on which claim, it was submitted p.63 . Nothing says what happens when that claim is rejected or deleted.

**Why it matters**
This decides whether tech support needs an override (TSA or BSMA only) to help a customer whose claim was rejected for a fixable reason, such as a missing document.

**Our assumption**
A deleted claim frees the authorization. A rejected claim keeps it used, and a new authorization for that serial needs an override.

AprilAire answer: not answered yet.

<a id="Q-63"></a>
Q-63

Low

When an expired authorization is restored, does it get another 6 months?

**Spec says**
§6.8.1 voids an authorization not used within 6 months of being Approved, and §6.8.2 lets TS and TSA set it back to Approved p.64 . The time limit after a restore isn't defined.

**Why it matters**
If the original approval date still counts, the daily expiry check voids the restored authorization again the next day.

**Our assumption**
A new 6 months, counted from the restore.

AprilAire answer: not answered yet.

<a id="Q-64"></a>
Q-64

Medium

What happens when AS400 has no disposition for the serial, or AS400 cannot be reached?

**Spec says**
§6.2.2 looks up the disposition in RPCLIB/SERNUMDSP p.59 , and §7.2.9.10.4 uses it to decide Return Required on an authorized claim line p.73 . No outcome is given when nothing is found.

**Why it matters**
Without a rule, a missing row or an AS400 outage stops tech support from issuing authorizations.

**Our assumption**
No row: the authorization is issued with the disposition marked "not found", and Return Required is set by the user on the claim line. AS400 unreachable: retry, then issue with a warning and fill in the disposition later.

AprilAire answer: not answered yet.

<a id="Q-65"></a>
Q-65

Low

Should the authorization form refuse serials whose model does not need an authorization?

**Spec says**
§13.5.1.12 sets Authorization Required to Yes only when the model number equals the part number and the product line contains "dehum" p.95–96 . §6.2.6 checks that the serial is real, not that it needs an authorization p.59 .

**Why it matters**
Authorizations for units that never need one clutter Lookup and can block later requests for the same serial (§6.3.1).

**Our assumption**
Warn, but allow: tech support may know better than the table.

AprilAire answer: not answered yet.

<a id="Q-66"></a>
Q-66

Medium

Which authorization fields can be edited from Lookup, and by whom?

**Spec says**
§6.7.2.10 "Shall make the Authorization data modifiable", in the table or in a form p.64 , with no limit on fields or groups.

**Why it matters**
Editing the number, serial or status directly would bypass the checks in §6.3 and the events in §15.3 p.60, 101 .

**Our assumption**
Customer e-mail, addresses, expected return date, Call ID and reason: TS, TSA, BSM, BSMA and RP Admin. Number, serial and status: never directly; the status changes only through void, override and restore. Every edit is logged.

AprilAire answer: not answered yet.

<a id="Q-67"></a>
Q-67

Low

What should the authorization e-mail say, and which sender does each brand use?

**Spec says**
§6.3.2 and §6.7.2.6 send the authorization number by e-mail p.61, 63 . The content and the sender are not defined.

**Why it matters**
Customers act on this e-mail: it needs the number, the serial and the next steps, from a brand they recognise.

**Our assumption**
The WW 1.0 template, reworded: number, serial, model, valid for 6 months, next steps, sent from the portal's brand address.

AprilAire answer: not answered yet.

<a id="Q-80"></a>
Q-80

Medium

Answered

Should tech support still be able to mark an authorization "Do not issue credit", as in WW 1.0?

**Spec says**
WW 1.0 has a "Do not issue credit" box on the authorization; the claim for that unit then goes out with no credit. 64 of the 2,470 authorizations in the WW 1.0 export have it. §6.2 has no such field p.59–60 .

**Why it matters**
Without it, every authorized dehumidifier claim gives credit, and tech support loses a way it uses today to refuse credit while still taking the unit back.

**Our assumption**
Keep it as an optional field on the authorization, for the groups that create authorizations. It carries to the claim line and sets it to no credit; the timeline shows who set it.

Answered

AprilAire answer, 2026-12-07

**AprilAire said**
1. The system allows for both credits and parts sent for warranty<br> a. So an authorization status is either Approved, Void, or Rejected<br>2. Checking and Documenting Authorization is Section §6.3<br>3. Updating: §6.3.1.2 Shall Reject Authorization for the following:<br> a.§6.3.1.2.1 Shall Reject the authorization if the serial number has already been authorized and has been submitted for a claim for a whole unit claim<br> b Added: §6.3.1.2. Shall Reject an authorization if the serial number is on the 13.9 Serial Numbers not Eligible for Warranty Table<br>4. Added: §6.3.1.3 When an Authorization is Rejected, it shall be documented as follows:<br> a. §6.3.1.3.1 Shall document the Authorization Status Field as Rejected<br> b. §6.3.1.3.2 Shall document the reason for rejection in the Rejection field<br> c. §6.3.1.3.3 Shall notify the user the reason for rejection

**How we apply it**
"Do not issue credit" is not built. The authorization gets the status Rejected, a Rejection reason field, and the user is told the reason. The 64 WW 1.0 authorizations with the flag keep it as a note in their history.

<a id="Q-81"></a>
Q-81

High

Who decides whether an authorized unit is returned or scrapped in the field: the disposition in AS400, or tech support?

**Spec says**
§7.2.9.10.4 takes Return Required for an authorized line from the disposition in RPCLIB/SERNUMDSP p.73 . In WW 1.0 tech support chooses "Dehumidifier Return Required" or "Field Scrap" on each authorization, about half each way.

**Why it matters**
This decides who sends a unit back, which return label is made, and whether the 45-day charge applies (§10.2) p.89 . It also needs the list of disposition values and what each one means.

**Our assumption**
The disposition decides by default. Tech Support Administrator and BSM Crawl Admin can change Return Required on the authorization with a reason, shown on the timeline. AprilAire IT provides the disposition values and whether each means return or scrap.

AprilAire answer: not answered yet.

<a id="Q-82"></a>
Q-82

Medium

Answered

Before giving a number, should the authorization form show the serial's history and check the Not Eligible list and the age of the unit?

**Spec says**
§6 checks only that the serial is real and its earlier authorizations (§6.2.6, §6.3.1) p.59–60 . The Not Eligible list is checked only on the claim line (§7.2.9.5.3) p.71 . WW 1.0 has a "Check Related Claims" button on the authorization form: it lists the earlier claims of the unit, including the units it replaced, highlights those past 5 years from the original install, refuses serials on its do-not-warrant list and asks for confirmation after 5 years. §6 has none of this.

**Why it matters**
Without it, tech support issues a number without seeing the unit's past claims, and the customer can be refused later on the claim after being told on the phone that all was fine.

**Our assumption**
After the serial is entered, the form shows a read-only history: earlier authorizations and claims for that serial, WW 1.0 ones included, with install date and age. A serial on the Not Eligible list is refused; Tech Support Administrator and BSM Crawl Admin can override with a reason. A build date older than the warranty term shows a warning but allows the number. Following a unit across replacements needs a link between the original and the replacement serial, which the spec does not keep; it is raised with the claim questions.

Answered

AprilAire answer, 2026-12-07

**AprilAire said**
1. Added the the "Not Elgible list" (§13.9) to section §6.3 (See Question above)<br>2. §6.3.1.2.1 Shall Reject the authorization if the serial number has already been authorized and has been submitted for a claim for a whole unit claim<br>3. The 5Yr warranty starts on the install date. We only have the build date. So it is hard to give that warning when it can take up to 3 years to get installed<br>4. We could add the install date to the data gathered.<br> a. We need to include the lookup of prior claims with that serial number to populate that install date if a previuos warranty claim was made

**How we apply it**
The form refuses serials on the Not Eligible list and serials already authorized and claimed. No warning based on the build date. A new optional Install Date field, prefilled from earlier claims for the serial, which the form also lists.

<a id="Q-83"></a>
Q-83

Medium

Answered

Follow-up

After an authorization is overridden for a serial that was already claimed, can the new claim pass the claim checks too?

**Spec says**
An override approves an authorization for a serial already used on a whole-unit claim (§6.3.1.2, §6.4) p.60–62 . The claim still needs a serial with no approved whole-unit claim (§8.1.4) p.76 , and the serial went on the Not Eligible list when the first claim was accepted (§13.9.2.1.1) p.98 .

**Why it matters**
Read literally, the override gives a number that no claim can use, so the override does nothing.

**Our assumption**
Yes: an overridden authorization lets the claim line for that serial pass §8.1.4 and the Not Eligible check. The claim timeline shows the override and who made it.

Answered

AprilAire answer, 2026-12-07

**AprilAire said**
Tech can override

**How we apply it**
Confirmed: an overridden authorization lets the claim line pass §8.1.4 and the Not Eligible check.

**Follow-up**
§6.4 gives the override to Tech Support Administrator and BSM Crawl Admin. Does "Tech" mean every Tech Support user, or only those administrators?

<a id="Q-84"></a>
Q-84

Low

Answered

What happens when the serial on the authorization form is not in the Serial Number Birth Certificate table?

**Spec says**
§6.2.6 asks the system to check that the serial is real, and §6.2.7–8 fill model and build date from the Birth Certificate table p.59 . No outcome is given when the serial is missing; the table itself is still to be built by AprilAire IT (Fig. 15) p.65 .

**Why it matters**
Units built before the table existed, or missing from it, would get no authorization at all.

**Our assumption**
Refused by default. Tech Support Administrator and BSM Crawl Admin can override with a reason and type the model number; the build date stays empty.

Answered

AprilAire answer, 2026-12-07

**AprilAire said**
Note: Authorizations are only done by Tech Support or Basement Crawl Sales<br>1. The Table will go back in time to have all possible serial numbers<br> a. For items before our 10in6 system it will use the print out of serial numbers and that actually has issued numbers that were not used<br>2. Though no system is perfect so there is a low probability of occurance so we need to allow an Override as defined in §6.4 Overriding a Rejected Authorization (I'll look to update the specification for this)

**How we apply it**
Confirmed: a serial missing from the table is refused and can be overridden (§6.4). The table will cover past serials, which partly answers Q-24.

<a id="Q-163"></a>
Q-163

Medium

Should an authorization number work only for the customer it was given to?

**Spec says**
§7.2.9.8.3 looks up the authorization by serial only p.72 ; §6.2 records the customer e-mail but no customer number p.59 . WW 1.0 also checks only the number against the serial.

**Why it matters**
A customer who has the serial can use an authorization given to someone else, and receive its credit.

**Our assumption**
An optional customer number on the authorization, filled in by tech support. When it is set, only users of that customer number, and employees filing for it, can use the authorization on a claim. When it is empty, the serial alone is enough, as the spec says.

AprilAire answer: not answered yet.

## Statuses, returns, credits and ERP

<a id="Q-36"></a>
Q-36

Blocker

How will WW 2.0 learn what happened in the ERP after an order or credit is placed?

**Spec says**
Statuses 8.5–8.8 need to know that a part shipped or a credit posted p.76–78 . The detail view shows credit date, PO/credit #, RP invoice #, ship date, invoice #, tracking # and carrier (§9.2.1.3.5–6) p.82–84 . The spec only describes writing to the Order Header/Line tables.

**Why it matters**
Without this feed, claims never move past Accepted on their own, and §11.7 (link PO number to claim line) can't be done.

**Our assumption**
AprilAire IT provides a read-only view or table keyed by claim # + line # with order #, PO/credit #, invoice #, ship date, tracking # and carrier. WW 2.0 polls it every 15 minutes.

AprilAire answer: not answered yet.

<a id="Q-37"></a>
Q-37

Blocker

What is the "PO System" for credits, and where does the credit price come from?

**Spec says**
§11.4: credit at "customer purchase price on date of credit is placed in the PO System". §11.5–11.6: populate the Order Header and Order Line tables p.90 . PH34 and PH36: "Will Need AA IT Support".

**Why it matters**
We need to know whether a credit is an order type in the same WarrantyAS400 tables or a separate system, and whether WW 2.0 or the ERP sets the price.

**Our assumption**
A credit is a credit-memo order in the existing Order Header/Line tables. The ERP prices it, and WW 2.0 does not calculate amounts.

AprilAire answer: not answered yet.

<a id="Q-38"></a>
Q-38

High

What is the "standard AprilAire Form" for no-charge orders, and what changes for shipments outside the US?

**Spec says**
§12.3: "automate filling out the information on the order form in the standard AprilAire Form", with shipping in and outside the US (§12.3.1–2) p.90 .

**Why it matters**
We can't tell whether this is a document, a screen or the Order Header/Line record.

**Our assumption**
The "form" is the Order Header/Line record. Non-US orders carry the country and a flag for the order desk.

AprilAire answer: not answered yet.

<a id="Q-39"></a>
Q-39

High

Can the Order Line table take new columns for claim #, line # and debit memo?

**Spec says**
§11.6.1/§12.5.1 "shall be linked" and §11.6.2/§12.5.2 "should be added" p.90 . WW 1.0 writes only the claim number.

**Why it matters**
Adding columns changes the AS400 import job, which AprilAire IT owns.

**Our assumption**
AprilAire IT adds claim_line and debit_memo columns. Until then, we put claim # + line in an existing reference field.

AprilAire answer: not answered yet.

<a id="Q-40"></a>
Q-40

Medium

Is the return window 45 business days everywhere, and which holiday calendar applies?

**Spec says**
§8.7.5 says "45 days" p.78 . §8.8.3, §8.9.3 and §10.2.1 say "45 business days" p.78–79, 89 .

**Why it matters**
This sets when credits are denied (8.9) and parts are charged (8.7).

**Our assumption**
45 business days everywhere, Monday to Friday, excluding US federal holidays.

AprilAire answer: not answered yet.

<a id="Q-41"></a>
Q-41

Medium

How should claim-level status, cancelled claims and the Awaiting Return status work?

**Spec says**
Status is per line (§8) p.76 . Claims can be cancelled (§9.6.4.18) but §8 has no Cancelled status p.88 . 8.3 Awaiting Return overlaps 8.4 and 8.6. "Approved" is used for claims in §8.1.4 and §13.9.2.2.3 p.76, 98 . The summary view has no status column (§9.1.3) p.81 .

**Why it matters**
Lists, filters and reports need one status per claim, and every line state must be unambiguous.

**Our assumption**
Add "Cancelled" as a line status. 8.3 is shown as a label for lines in 8.4 or 8.6, not stored separately. "Approved" means Accepted. The claim shows a roll-up (e.g. "2 of 3 lines closed"), and the summary gets a status column.

AprilAire answer: not answered yet.

<a id="Q-42"></a>
Q-42

Medium

Should changes after a credit or shipment be automatic or handled by the order desk?

**Spec says**
§9.6.2.2.3: after a credit, debit the original and submit a new credit; after a shipment, "issue an RGA" and a new no-charge order p.87 .

**Why it matters**
Automatic reversals need a reversal order type in the ERP, and RGA isn't defined anywhere (the spec otherwise says RMA).

**Our assumption**
Automatic: WW 2.0 writes the debit of the original and the new credit or no-charge order to the ERP tables, using reversal order types agreed with AprilAire IT. RGA is read as RMA.

AprilAire answer: not answered yet.

<a id="Q-43"></a>
Q-43

Medium

Where do part cost and true warranty cost come from, and how are part, shipping and handling charges calculated?

**Spec says**
§9.3.2.2 "cost per each part" and §9.3.2.3.2 "True Warranty Cost" p.86 . §10.2.1 charges part, shipping and handling (PH32: "Need to define these cost") p.89 .

**Why it matters**
Costs must come from the ERP or a formula. We shouldn't invent them.

**Our assumption**
Part cost is read from the ERP. True warranty cost is entered by Inspector or Engineer. Charges for unreturned parts use the part cost plus the shipping and handling amounts in Q-06.

AprilAire answer: not answered yet.

<a id="Q-44"></a>
Q-44

Low

Which return locations should the location list start with?

**Spec says**
§9.7.3 requires a location from the Warranty Return Location table (§13.10) p.88, 98 .

**Why it matters**
Receiving can't check in parts with an empty list.

**Our assumption**
Please send the list of RPC facilities that receive returns.

AprilAire answer: not answered yet.

<a id="Q-95"></a>
Q-95

High

When does the 45-business-day return clock start, and is a part received on day 45 in time?

**Spec says**
§10.2.1 starts the 45 business days at "sending out the part" for Part Claims p.89 . §8.8.3 and §8.9.3 use the same window for credit lines that wait for a return p.78–79 .

**Why it matters**
For Credit Claims no start is given, and it is not said whether day 45 still counts. Credits are denied and parts charged on this date.

**Our assumption**
Credit: at acceptance, when the label is issued. Part: at the ERP ship date. Day 45 counts; the receipt date is the day Receiving ticks it.

AprilAire answer: not answered yet.

<a id="Q-96"></a>
Q-96

High

What moves a line to Closed after the credit is sent, and after a replacement part ships with no return required?

**Spec says**
§8.5.3 and §8.8.4 state the same condition, so a line could be "Credit Submitted" and "Closed" at once p.77–78 . For a replacement part with no return, no closing event is given.

**Why it matters**
Lines stay open for ever, or close before the customer has the credit.

**Our assumption**
Closed when the ERP returns the credit number, or the ship date for a part. Until then 8.5, or "order placed".

AprilAire answer: not answered yet.

<a id="Q-97"></a>
Q-97

High

What should happen when the ERP or the order desk refuses a credit or a no-charge order, or the order cannot be written?

**Spec says**
§8 and §11 assume every credit and no-charge order goes through p.76–90 . WW 1.0 does receive "Declined" back from the ERP for some orders.

**Why it matters**
There is no status or step for a refused or failed order, so the line would look done when nothing was sent.

**Our assumption**
The line keeps its status, is flagged with the reason and listed for TSA, BSMA and RP Admin, who fix and resend or cancel.

AprilAire answer: not answered yet.

<a id="Q-98"></a>
Q-98

High

"Modify Claim Status" (§9.6.4.12): which status changes are allowed, by whom, and do they place orders?

**Spec says**
§9.6.4.12 lists "Modify Claim Status" among the claim edits, with no further rules p.88 .

**Why it matters**
A status could say Credit Submitted when no credit was sent, or any internal user could move any line anywhere.

**Our assumption**
Only Rejected → Accepted, Credit Denied → Credit Submitted, Charged → Closed, return waived, and Cancel; by TSA, BSMA and RP Admin, with a reason. A change that implies an order places it.

AprilAire answer: not answered yet.

<a id="Q-99"></a>
Q-99

High

Which edits after a credit or a shipment should trigger a correction in the ERP?

**Spec says**
§9.6.2.2.3 debits the original and sends a new credit, or issues an RGA and a new no-charge order, but only for a changed part p.87 . The editable fields in §9.6.4 do not include Part Number p.87–88 .

**Why it matters**
Other edits, such as model, serial or customer number, are not covered, so the claim and the ERP disagree after an edit.

**Our assumption**
Part, model or serial: debit and new credit, or RGA and new no-charge order. Customer number: debit, and credit to the new customer. Closed lines: record only. Part Number added to the §9.6.4 list.

AprilAire answer: not answered yet.

<a id="Q-100"></a>
Q-100

High

What may a customer change on a claim after submitting it?

**Spec says**
§9.6.1 lets customers edit their claims p.87 , but the field list in §9.6.4 is written for internal users.

**Why it matters**
Customers either cannot fix simple mistakes, or can change fields that already drove a credit or an order.

**Our assumption**
Rejected lines, and credit lines still waiting for their part: part, model, serial, reason, install date, debit memo, invoice and address, checked again. Never status, return, customer number, claim type or price.

AprilAire answer: not answered yet.

<a id="Q-101"></a>
Q-101

Medium

What does "Cancel Claim" (§9.6.4.18) do to credits already sent, parts already shipped, the Not Eligible list and the authorization?

**Spec says**
§9.6.4.18 lets internal users cancel a claim p.88 , but §8 has no Cancelled status and no effects are described.

**Why it matters**
A cancelled claim would leave credits, shipments, Not Eligible entries and a used authorization that nobody undoes.

**Our assumption**
Per line or whole claim. Nothing sent: cancelled. Credit sent: debit. Part shipped: RGA unless waived. Not Eligible row voided, authorization released. Not on closed lines.

AprilAire answer: not answered yet.

<a id="Q-102"></a>
Q-102

Medium

What should happen when Return Required is changed after a line is accepted?

**Spec says**
§9.6.4.13 lets internal users change Return Required on a submitted claim p.88 .

**Why it matters**
It is not said whether the credit then goes out, whether the label is voided, or when the clock starts if a return is added later.

**Our assumption**
Yes → No: the credit goes out, or a part line closes; label voided. No → Yes: the line waits for the part, clock from the change. TSA, BSMA, RP Admin, with a reason.

AprilAire answer: not answered yet.

<a id="Q-103"></a>
Q-103

Medium

What is "Claim Amount – Price Adjustment" (§9.6.4.17), and how does it reach the ERP?

**Spec says**
§9.6.4.17 lists a Claim Amount – Price Adjustment edit p.88 , but claims have no amount in §7, and the ERP prices credits (§11.4) p.90 .

**Why it matters**
It is not said what is adjusted, by whom, or whether it becomes an extra credit or debit.

**Our assumption**
An extra credit or debit on a credit line, with a reason, sent to the ERP as its own line; allowed on closed lines.

AprilAire answer: not answered yet.

<a id="Q-104"></a>
Q-104

Medium

A part arrives after its line moved to 8.7 (not returned, charged) or 8.9 (credit denied). Is the charge dropped or the credit given?

**Spec says**
Lines move to 8.7 or 8.9 after 45 business days without a return (§8.7, §8.9) p.78–79 . Receiving can still confirm a part (§9.7) p.88 .

**Why it matters**
There is no rule for a part that arrives after the deadline, and customers will dispute the charge or the denied credit.

**Our assumption**
Receiving records it as late; the status stays; an administrator decides, and the change goes on the timeline.

AprilAire answer: not answered yet.

<a id="Q-105"></a>
Q-105

Medium

Which status e-mails should the customer get after Submit?

**Spec says**
§14 covers notices shown in the application; no e-mail is sent after Submit p.99 . WW 1.0 sends a receipt notice only.

**Why it matters**
Customers are not told when a part ships, a credit is posted, a return is due or a charge is made, so more returns are late.

**Our assumption**
Return reminders 15 and 5 business days before the due date; part shipped, with tracking; credit posted; line moved to 8.7 or 8.9.

AprilAire answer: not answered yet.

<a id="Q-106"></a>
Q-106

Medium

Does receiving the part release the credit by itself, even if the wrong part came back?

**Spec says**
A credit line waits in 8.4 until the part is received (§8.4) p.77 and the credit then goes out (§11.3) p.90 . Receiving confirms the part on the claim line (§9.7) p.88 .

**Why it matters**
There is no step for checking that the right part came back, so credits could be paid for the wrong parts.

**Our assumption**
Yes, unless Receiving marks it as the wrong part, which holds the credit and lists the line for an administrator.

AprilAire answer: not answered yet.

<a id="Q-107"></a>
Q-107

Low

Should every edit to a claim appear on its timeline, with a reason?

**Spec says**
§15.2 lists status changes as timeline events p.100 .

**Why it matters**
Edits that are not status changes, such as a changed serial or a price adjustment, leave no trace of who changed what.

**Our assumption**
Every edit with old and new value, user and time; a reason required for status, return, price, cancel and unsubmit.

AprilAire answer: not answered yet.

<a id="Q-108"></a>
Q-108

Low

When may a submitted claim be set back to Unsubmitted (§9.6.4.14), and by whom?

**Spec says**
§9.6.4.14 lets internal users set a claim back to Unsubmitted p.88 .

**Why it matters**
It is not said what happens if a credit or order was already sent; a claim could be resubmitted and paid twice.

**Our assumption**
Only while no line has an order; TSA or RP Admin; the authorization is released.

AprilAire answer: not answered yet.

<a id="Q-109"></a>
Q-109

Medium

If part lines get a quantity (Q-87), what happens when only some of the units come back?

**Spec says**
If part lines get a quantity (Q-87), one line may expect several parts back (§8.4, §10.2) p.77, 89 .

**Why it matters**
Statuses are kept per line, so there is no rule for a line where only some units arrive.

**Our assumption**
Credit or no charge for the units received; the missing ones are denied or charged at the due date.

AprilAire answer: not answered yet.

<a id="Q-110"></a>
Q-110

Low

Can a rejected line stay rejected for ever?

**Spec says**
In Figure 17 a rejected line (8.2) can only leave by being submitted again p.76 .

**Why it matters**
There is no expiry and no way to close a rejected line nobody will fix, so rejected lists grow for ever.

**Our assumption**
No automatic expiry; the submitter or an internal editor can cancel it.

AprilAire answer: not answered yet.

<a id="Q-111"></a>
Q-111

High

Where does a returned part go, and which address goes on its return label?

**Spec says**
§10.1.4 requires a generated return label for each line that needs a return p.89 . The Warranty Return Location table (§13.10) has only a name p.98 . WW 1.0 prints the Poynette address on every RMA form, although each part carries a plant for return, 1 or 2.

**Why it matters**
Without an address per location and a location per part, no label can be made, or every part goes to Poynette whatever its plant.

**Our assumption**
Each return location has an address. Each part on the warranty parts list has a default return location, and one location is the default for all other parts. Please send the locations with their addresses and say which parts go where.

AprilAire answer: not answered yet.

<a id="Q-112"></a>
Q-112

High

How does a whole unit come back: with a parcel label, or picked up by freight?

**Spec says**
§10.1.4–10.1.6 give every line that needs a return a generated label p.89 , and the authorization holds a pickup address (§6.2.4) p.59 . For dehumidifiers WW 1.0 e-mails Logistics the pickup address and records nothing after that.

**Why it matters**
A whole unit does not ship with a parcel label. With no freight step, whole-unit returns stay outside the system and their 45-day clock cannot be followed.

**Our assumption**
No parcel label for whole units. WW sends a pickup request to a Logistics mailbox with the RMA, pickup address, model, serial and expected return date. Logistics enters the carrier and PRO number. The clock starts at acceptance.

AprilAire answer: not answered yet.

<a id="Q-113"></a>
Q-113

High

Which date decides whether a part came back in time: the carrier's delivery date, or the day Receiving ticks it?

**Spec says**
§9.7.4 sets the received date on the day Receiving ticks the line p.89 ; §10.2.1 charges the customer when the part is not back within 45 business days p.89 .

**Why it matters**
A box delivered on day 44 and ticked on day 47 would be charged, so the customer pays for a delay at AprilAire's dock.

**Our assumption**
The received date stays the tick date, as the spec says. The in-time test uses the earlier of the carrier's delivery date and the tick date. Boxes delivered more than 3 business days ago and not yet ticked go on a list for Receiving.

AprilAire answer: not answered yet.

<a id="Q-114"></a>
Q-114

Medium

One return label for each claim line, or one box for each claim?

**Spec says**
§10.1 gives each claim line its own RMA number and its own label p.89 .

**Why it matters**
Returning four parts from one claim means four labels and four parcels, with the shipping cost of each.

**Our assumption**
An RMA for each line, as in the spec. Lines of one claim that need a return at the same time, from the same address to the same location, share one label, with a packing slip listing every RMA.

AprilAire answer: not answered yet.

<a id="Q-115"></a>
Q-115

Medium

Can a receipt be undone, and by whom?

**Spec says**
§9.7.2 has a checkbox to confirm receipt and nothing about unticking it p.88 .

**Why it matters**
The tick sends the credit, so a tick on the wrong line pays the wrong line and can only be fixed outside the system.

**Our assumption**
The user who ticked it can undo it the same business day, while the credit is not yet sent. After that, only RP Admin, with a reason, and only while no order has been written. The undo stays on the timeline.

AprilAire answer: not answered yet.

<a id="Q-116"></a>
Q-116

Medium

What does Receiving do with a box that has no RMA, matches no claim, or holds a part that needs no return?

**Spec says**
§9.7 covers only parts that arrive for a known claim line p.88–89 . WW 1.0 adds such a part to the claim as a new line, "not on original claim".

**Why it matters**
Boxes that match nothing have no place in the system, so they are tracked on paper or create made-up claim lines.

**Our assumption**
Receiving records it in a list of unmatched parts. Tech support links it to a return or closes it with a reason. No claim line is created at receiving.

AprilAire answer: not answered yet.

<a id="Q-117"></a>
Q-117

Medium

What must Receiving check at receipt besides the location, for example the serial number or the part number?

**Spec says**
At receipt Receiving ticks the line and picks a location (§9.7.2–9.7.4) p.88–89 . No other check is asked for.

**Why it matters**
The wrong part or unit can be ticked and credited.

**Our assumption**
For whole units, Receiving scans the serial and the system compares it with the claim. A mismatch is a "wrong part" and holds the credit (Q-106). For parts, a visual check and the "wrong part" option.

AprilAire answer: not answered yet.

<a id="Q-118"></a>
Q-118

Low

Return Required is No for claims outside the United States (§7.2.9.10.2). Which address decides that?

**Spec says**
"Outside the United States" sets Return Required to No (§7.2.9.10.2) p.73 . WW 1.0 uses the country on the user's profile.

**Why it matters**
The customer number's address, the pickup address and the profile can be in different countries, so the rule can give different answers.

**Our assumption**
On the customer number's address, the same one used for the claim.

AprilAire answer: not answered yet.

<a id="Q-119"></a>
Q-119

Low

What is the expected return date on the authorization (§6.2.5) used for, and does it change the 45-business-day clock?

**Spec says**
§6.2.5 has an "expected return date" on the authorization p.59 ; nothing in the spec uses it.

**Why it matters**
If it is meant to move the 45-business-day due date (§10.2) p.89 , the due-date job must read it.

**Our assumption**
Information only. It goes in the pickup request and onto Receiving's expected list, and it does not move the due date.

AprilAire answer: not answered yet.

<a id="Q-120"></a>
Q-120

High

Can AS400 take more than one order for the same claim?

**Spec says**
§11.2 credits each claim line p.90 ; lines are credited on different days, and corrections add debits and new credits (§9.6.2.2.3) p.87 . WW 1.0 writes one header per claim and skips any later one.

**Why it matters**
If the AS400 order job also expects one header per claim, only the first order of a claim is ever sent.

**Our assumption**
One header per order, with its own key (e.g. C900612346-002-CR1). AprilAire IT confirms the AS400 order job accepts several headers per claim number.

AprilAire answer: not answered yet.

<a id="Q-121"></a>
Q-121

High

Where does a no-charge order ship to?

**Spec says**
§12.3 asks the system to fill in the order and automate shipping in and outside the US p.90 , but names no ship-to address.

**Why it matters**
Without a rule the part may go to the wrong place, or every order needs a call.

**Our assumption**
The claim's address: the business customer's ship-to code, or the homeowner's validated address. Tech support can change it until the order is written, and the customer is told.

AprilAire answer: not answered yet.

<a id="Q-122"></a>
Q-122

Medium

What ships when the replacement part is itself obsolete, missing or inactive?

**Spec says**
§12.2.1 ships the Replacement Part # when the part is Obsolete p.90 ; status and replacement are on the parts list (§13.5.1.6–7) p.95 . The text covers one step only.

**Why it matters**
A replacement that is obsolete too, or missing, leaves the system with nothing valid to ship.

**Our assumption**
Follow the chain up to 5 steps to the first active part. A loop or a dead end holds the order and puts it on the tech support list to pick a part.

AprilAire answer: not answered yet.

<a id="Q-123"></a>
Q-123

Medium

How does a no-charge order ship: which service level, and freight for whole units?

**Spec says**
§12.3.1–12.3.2 say only "automate shipping in US" and "out of US" p.90 .

**Why it matters**
No service level and no rule for whole units, which cannot ship like a small part.

**Our assumption**
Standard by default; expedited chosen by tech support with a reason; freight for whole units. The warehouse picks the carrier.

AprilAire answer: not answered yet.

<a id="Q-124"></a>
Q-124

Medium

How is a homeowner charged for a part not returned within 45 business days?

**Spec says**
§10.2.1 charges "the Customer ID for that claim" for part, shipping and handling p.89 . Homeowners get a customer number at registration (§5.1.2.4.1.1) p.54 but have no account terms.

**Why it matters**
An automatic invoice to a consumer may never be paid and may come as a surprise.

**Our assumption**
No automatic charge for homeowners. The line goes on the TSA list, and TSA either sends the charge or waives it, with a reason.

AprilAire answer: not answered yet.

<a id="Q-125"></a>
Q-125

Medium

Do credits and no-charge orders for every brand go to the same AS400 order tables?

**Spec says**
§12.3 mentions the order form "for AprilAire product" only p.90 , while claims come from three brand portals.

**Why it matters**
Orders for other brands may land in the wrong company or not be processed.

**Our assumption**
One set of tables, with the brand on each order, unless AprilAire names another company or division code.

AprilAire answer: not answered yet.

<a id="Q-126"></a>
Q-126

Low

After a substitution, which part comes back, and which part is charged if it does not?

**Spec says**
§12.2 ships a replacement for an obsolete part p.90 ; §10.2.1 charges for "the Part" if the return does not come back p.89 .

**Why it matters**
With two part numbers on the line, the RMA and the charge could point to different parts.

**Our assumption**
The claimed part comes back under the line's RMA. A charge uses the part that was shipped.

AprilAire answer: not answered yet.

<a id="Q-127"></a>
Q-127

Low

What price does a credit use when the customer has no price in AS400 for the part on that day?

**Spec says**
§11.4 credits the customer's purchase price on the date the credit is placed p.90 . An obsolete part may have no current price.

**Why it matters**
With no fallback, such credits stop in AS400 or are priced differently each time.

**Our assumption**
The order desk prices it by hand. WW 2.0 waits for the amount in the feed and does not calculate one.

AprilAire answer: not answered yet.

<a id="Q-128"></a>
Q-128

Low

Should customers see the credit amount on the claim line?

**Spec says**
§9.2.1.3.5 shows customers the credit date and numbers, not the amount p.82–84 .

**Why it matters**
It is not clear whether the amount is left out on purpose.

**Our assumption**
Internal users always see it. Customers see it once the credit has posted.

AprilAire answer: not answered yet.

<a id="Q-165"></a>
Q-165

Medium

WW 1.0 tells customers that every credit over $2,000 is reviewed before it is issued. Does that review still happen, and should Web Warranty 2.0 show it or apply it?

**Spec says**
WW 1.0 shows "All credits exceeding $2,000 are reviewed prior to credit being issued" on the claim page; its code never checks the amount. WW 2.0 accepts lines automatically (§8.1) and applies credit (§11) with no limit p.76, 90 .

**Why it matters**
Large credits may go out unchecked, or the review continues in AS400 without the customer being told.

**Our assumption**
Keep the review in AS400, which knows the price (§11.4). Web Warranty shows the same sentence on the claim, and the line stays Credit Submitted until AS400 returns the credit.

AprilAire answer: not answered yet.

## Reference data

<a id="Q-45"></a>
Q-45

High

Will reference data be maintained in WW 2.0 or in RP Lighthouse?

**Spec says**
Figure 1: "Admin of data can be handled in RP Lighthouse … Tables either need to be in WW 2.0 or location where WW 2.0 can reference" p.6 . PH37 asks for this discussion early p.91 .

**Why it matters**
§13.1 describes a full admin interface (grid edit, import/export, undo). Building it in WW 2.0 is a large share of the effort.

**Our assumption**
Maintained in WW 2.0 as §13 describes, unless you tell us otherwise by the end of discovery.

AprilAire answer: not answered yet.

<a id="Q-46"></a>
Q-46

Medium

Should a mass update really void every row that is not in the imported file?

**Spec says**
§13.1.8.6.4: "Rows that were in the table and are not in the imported table are recorded as voided rows" p.92 .

**Why it matters**
If someone uploads a filtered export (§13.1.8.4.1 allows that), every other row gets voided.

**Our assumption**
Voiding missing rows is a checkbox that is off by default, and the import shows a preview of the changes before saving.

AprilAire answer: not answered yet.

<a id="Q-47"></a>
Q-47

Medium

Who builds and maintains the Business Customers Send Parts table, and what is the first list?

**Spec says**
§13.8 defines it "for a small group of BSM Crawl Distributors", with customer number and ZIP p.98 . §7.2.8.4–7.2.8.5 use it to decide Credit or Part for business customers p.67–71 . No section says who builds or maintains it.

**Why it matters**
It decides Credit or Part for business customers, so it must exist on day one.

**Our assumption**
It is a WW 2.0 reference table maintained by TSA, BSMA and RP Admin. Please send the first list of customer number + zip pairs.

AprilAire answer: not answered yet.

<a id="Q-48"></a>
Q-48

Medium

Where does the first load of reference data come from?

**Spec says**
§13.2–13.11 define 10 tables p.92–98 . WW 1.0 has parts, product categories and reason codes in its own format.

**Why it matters**
Parts Authorized for Warranty alone drives product line, model, part, return and authorization rules.

**Our assumption**
We convert WW 1.0 data into the new tables and AprilAire reviews it through the Excel export before go-live.

AprilAire answer: not answered yet.

<a id="Q-49"></a>
Q-49

Low

Where should the "Who Requested" list come from?

**Spec says**
§13.5.1.11 "Should be a drop down", required p.95 . PH42 asks about an Active Directory list.

**Why it matters**
An AD or Okta group would remove manual upkeep.

**Our assumption**
Internal users of WW 2.0, picked from a dropdown.

AprilAire answer: not answered yet.

<a id="Q-52"></a>
Q-52

Medium

Do Tech Support Admin, BSM Crawl Admin and RP Engineer each maintain all 10 reference tables, or only some of them?

**Spec says**
All three "administer the Administration of Reference Data" (§4.2.2.6, §4.2.5.6, §4.2.8.1) p.28, 39, 46 . §13.1.1: users see only the menu items their group can access p.91 , but no per-table rights are given.

**Why it matters**
Some tables touch many products at once (Parts Authorized, Serial Number Required), others belong to one team (Business Customers Send Parts, Return Locations).

**Our assumption**
All three groups and RP Admin maintain all 10 tables, and every change is logged with the user.

AprilAire answer: not answered yet.

<a id="Q-136"></a>
Q-136

High

What goes in Model # on a row of the parts table: one model, a sub-series, or every model of the product line?

**Spec says**
§13.5.1.3 requires a Model # on every parts row and allows a sub-series p.95 . WW 1.0 parts have no model: they belong to product categories, and 381 of 700 sit in two or more.

**Why it matters**
Listing every part for every model needs data that does not exist and multiplies the rows.

**Our assumption**
A model, a sub-series, or * for every model of the product line. WW 1.0 parts load with *, and AprilAire narrows them where needed.

AprilAire answer: not answered yet.

<a id="Q-137"></a>
Q-137

Medium

Should the not-eligible table keep a reason, and should WW 1.0’s 232,221 do-not-warrant serials load as they are?

**Spec says**
§13.9 has serial, model, effective date and user, no reason p.98 . WW 1.0's list has 232,221 serials with reasons: 164,284 "built before 1/1/2018", 44,475 "warranted – scrapped", 23,462 "purchased before 1/1/2020".

**Why it matters**
Without a reason nobody can say why a serial is refused; two reasons are date rules, not unit events.

**Our assumption**
Add a reason column; load every row with its reason; keep the date-rule rows as rows, since a lookup by serial stays instant.

AprilAire answer: not answered yet.

<a id="Q-138"></a>
Q-138

Medium

What is Claim Cause for, next to Reason Code, and what are its values?

**Spec says**
Each line has a Claim Cause dropdown (§7.2.9.2) p.71 from §13.7 p.97 , besides Reason Code (§7.2.9.12) p.73 . WW 1.0 has no claim cause.

**Why it matters**
Its purpose, its difference from reason codes and its values are not given.

**Our assumption**
A short list of why the claim is made (for example failed in use, dead on arrival, damaged in shipping), separate from the part's failure reason. Please send the values.

AprilAire answer: not answered yet.

<a id="Q-139"></a>
Q-139

Low

How far back should “undo any modification” of reference data reach?

**Spec says**
§13.1.8.3.5 requires "the ability to undo any modification" p.91 .

**Why it matters**
Last edit, any past change or a whole import: the reach is not given.

**Our assumption**
Unsaved grid edits undone on screen; any saved change revertible from the history; a whole import revertible while its rows are untouched.

AprilAire answer: not answered yet.

<a id="Q-140"></a>
Q-140

Low

Should WW 2.0 keep WW 1.0’s list of test results that engineers pick on returned parts?

**Spec says**
WW 1.0 engineers pick two test results from a list of 21. The spec has inspection notes and true warranty cost (§9.3.2.3) p.86 but no test result list.

**Why it matters**
Without a list, outcomes become free text and cannot be counted.

**Our assumption**
Yes, as an 11th reference table, used in the internal claim view; old values migrate.

AprilAire answer: not answered yet.

<a id="Q-141"></a>
Q-141

Low

Should the “Product Line contains dehum” rule become a flag on the product line?

**Spec says**
§13.5.1.12.4–5 defaults Authorization Required to Yes when model = part and the line name contains "dehum" p.96 . WW 1.0 uses a flag on its categories.

**Why it matters**
A name-based rule breaks on renamed or new whole-unit lines.

**Our assumption**
Yes: a "whole unit needs authorization by default" flag on the product line, preset from the name and editable.

AprilAire answer: not answered yet.

<a id="Q-166"></a>
Q-166

Medium

WW 1.0 can make a product category private to one customer number, so only that customer sees its parts. Is this still used, and how should it carry over to the Parts Authorized table?

**Spec says**
WW 1.0 can tie a product category to one customer number; only that customer's users see it, everyone else does not. §13.5 has no customer field p.94–95 .

**Why it matters**
Private parts either become visible to every customer, or cannot be claimed by their owner.

**Our assumption**
An optional customer number on a Parts Authorized row. Rows with one are shown only to that customer number and to employees. WW 1.0 private categories become such rows.

AprilAire answer: not answered yet.

<a id="Q-170"></a>
Q-170

Medium

How should EWC be loaded into the warranty tables from its Item Master: which products are covered, what are its product lines and models, and do EWC products need a serial?

**Spec says**
AprilAire IT sent the EWC Item Master, a copy of ERP table ORD.ITEM: 2,716 finished products (2,275 active, 441 deleted) plus 3,413 BOM components in a Part Master. Each Parts Authorized row needs Brand, Product Line, Model #, Part #, name, status, replacement part, return and authorization (§13.5) p.94–95 ; PH41 asks whether it can come from the master part table p.95 .

**Why it matters**
The file gives only Part #, name and status. The product line code is 13 for 2,706 of 2,716 products, an EWC damper is both model and part, 1,999 products have price 0, and serials are not mentioned, so EWC cannot be loaded as §13.5 expects.

**Our assumption**
Load only the active finished products, no BOM components. The sales analysis groups (SALCD) become the EWC product lines: motorized dampers (6705), bypass (6605), zone controls (6205), dampers (6755), accessories (6905), slip-in dampers (6655), thermostats (0605, 6525) and VCM (8125). Each product is its own model (Model # = Part #). Return Required and Authorization Required are No until AprilAire sets them. EWC is not in Serial Number Required. Credits use the customer purchase price from the PO System (§11.4), not the Item Master price.

AprilAire answer: not answered yet.

## Migration from WW 1.0

<a id="Q-50"></a>
Q-50

High

All WW 1.0 data is migrated: how do the old claim statuses map to the new ones?

**Spec says**
All WW 1.0 data moves to WW 2.0. Several rules read that history: "serial already replaced" (§7.2.9.9.2), past claims for customer and address lookup (§7.2.3.1, §7.2.4.2), install date from a past claim (§7.2.9.13.3), past authorizations (§6.3.1) p.60, 67, 73 . WW 1.0 keeps one status per claim: AUTHORIZED, ProductReturnExpected, DOWNLOADED, APPROVED, DECLINED, NOCREDIT.

**Why it matters**
Every migrated claim needs a WW 2.0 status (§8) so that lookups, reports and the history checks treat it correctly. WW 2.0 keeps a status per line, and some old statuses have no single match.

**Our assumption**
Migrate users, claims, lines and authorizations for every brand (WW 1.0 keeps no attachments). Map APPROVED → 8.8 Closed; DOWNLOADED → 8.5 Credit Submitted; AUTHORIZED → 8.5 if the order is in AS400, else a review list; ProductReturnExpected → 8.4 waiting for return, due 45 business days after migration, with lines older than a year and the claim's other lines on a review list; DECLINED and NOCREDIT → Closed with that reason; anything else → review list.

AprilAire answer: not answered yet.

<a id="Q-51"></a>
Q-51

Medium

All WW 1.0 users are migrated: can we get their password hashes from Sitefinity, so they keep their password?

**Spec says**
The spec describes only new registration (§5.1.2) p.52–55 . All WW 1.0 users and data move to WW 2.0; the accounts and their password hashes live in Sitefinity.

**Why it matters**
With the hashes, a migrated customer signs in with the old password and notices nothing. Without them, every migrated customer must set a new password from an e-mail before the next claim.

**Our assumption**
AprilAire IT gives us the Sitefinity user table with the hashes and the hashing settings. At each user's first sign-in the old password is checked and Web Warranty then re-hashes it with Argon2id; users who have not signed in after a set period get a "set your password" e-mail. Employees need no password: they use the company sign-in.

AprilAire answer: not answered yet.

<a id="Q-56"></a>
Q-56

High

Which WW 1.0 users get which new access group?

**Spec says**
WW 1.0 has the roles Warranty - Customer, Administrative, Engineer and Poynette, plus the Sitefinity back-end admin. §4 defines 12 groups p.10–51 . Administrative has to be split into Tech Support, Tech Support Admin and RP Admin.

**Why it matters**
Wrong mappings give people override or admin rights they should not have, or lock them out on day one.

**Our assumption**
Customer → Business Customer; Engineer → RP Engineer; Poynette → RP Receiving; Administrative → Tech Support, with AprilAire naming who becomes Tech Support Admin and RP Admin. Users of any other WW 1.0 role are not migrated. Please send the list of names.

AprilAire answer: not answered yet.

<a id="Q-149"></a>
Q-149

Medium

WW 1.0 keeps only each claim’s creation date, its current status and undated notes. Is it acceptable that a migrated claim’s timeline starts with one “Migrated from WW 1.0” entry, followed by its old notes as comments marked “date and author not recorded”?

**Spec says**
WW 1.0 keeps one creation date and one current status per claim. Notes have no author or date: 203 of 8,093 claims, 1,043 of 11,177 lines, 731 of 2,470 authorizations. §15.1.3 expects a date and time for every event p.100 .

**Why it matters**
Most of the WW 1.0 history was never stored, so migrated timelines are short.

**Our assumption**
One "Migrated from WW 1.0" entry at the creation date with the old and new status, then the notes as comments marked "date and author not recorded". If AprilAire IT still has Sitefinity's version history, we load it too.

AprilAire answer: not answered yet.

<a id="Q-167"></a>
Q-167

Low

WW 1.0 writes its errors to a table in its database. Does anyone at AprilAire read it, and who should be told when Web Warranty 2.0 has an error?

**Spec says**
WW 1.0 saves failures (for example an e-mail that could not be sent) in a CapturedErrors table. The spec does not mention error logging or alerts.

**Why it matters**
No one is named to watch for errors in the AS400 orders, the feed, carrier labels or e-mails.

**Our assumption**
The WW 1.0 rows move with the rest of the data, read only. WW 2.0 errors go to the application log; failed AS400 orders, a stalled feed and failed e-mails also send an alert to an address AprilAire IT names.

AprilAire answer: not answered yet.

<a id="corrections"></a>
## How we read the editing errors in Rev. 1.2

Rev. 1.2 is the final specification; no corrected revision will follow. These are editing errors that need no decision, and we build to the reading shown. Answer only if you disagree with a line.

| Where | How we read it | Page |
| --- | --- | --- |
| Whole document | Cross-references that print as "section 0", and the two that print as "Eroare! Fără sursă de referință" (§7.2.9.16.3, §9.2.1.3.4), are read from the surrounding text. Each one we rely on is cited with its real section in our review. | p.8–88 |
| §4.2.2.6, §4.2.5.6, §4.2.8.1 | "Administration of Reference Data as defined in section 12.5" means §13. | p.28, 39, 46 |
| §4.2.2.7, §4.2.5.7, §4.2.8.2 | The Order Line Table sentences pasted from §11.6 into the access group sections are ignored there; §11.6 governs. | p.28, 39, 46 |
| §5.3.6.5–6 | The split lines read as one: "4.2.8 RP Engineer shall be able to manage 4.2.7 RP Inspector". | p.57 |
| Fig. 7 | "Adulterized Reseller" means Authorized Reseller; "Distributer" means Distributor. | p.53 |
| Fig. 15 | Box labels 7.2.10.1 and 7.2.10.9 mean 7.2.9.1.1 and 7.2.9.9. | p.65 |
| §7.2.9.16.1 | On submit, "not add additional line" means "not submit the claim". | p.74 |
| §8.2.1 | "Authorized a Claim Requirements" means the acceptance criteria in §8.1. | p.76 |
| §9.7.2 | "Customer Number – Line item level" means Claim Number – Line Item level. | p.88 |
| §1, §4, §5 | One name per role: Direct Use Consumer (also called Customer or Homeowner) and Field Service Supplier (also called Provider, Technician or Installer). | p.5, 10, 16, 52 |

Source: AprilAire Warranty System Specification, Rev. 1.2, prepared and approved by Phil Hammerand. Comment tags such as PH20 or MC24 refer to the reviewer comments printed in the spec margins.

<!-- Generated on 2026-12-10 from artifacts/ww2-home-tech.html (published page: https://claude.ai/artifact/FMnYqddtf2jzWdEs7ZHmqM). -->

Web Warranty 2.0 · module 2 · spec §3.3 · technical

# Home: how it is built

Home is one React route that every signed-in user reaches. It owns no business data. The API tells React who the user is and which menu items to draw; a second call returns the recent activity and the counts of the lists waiting for the user's group. Every count and every list comes from the modules that own the data. Hiding a menu item is never the protection: each endpoint checks the permission again.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code: aprilaire-warranty-old/Website, paths below are relative to it · Functional view: [Warranty 2.0 Home](home-functional.md) · Prepared 2026-12-03 · updated 2026-12-10 · Draft, local

1 · Decisions

## What the spec fixes and what we propose

| # | Decision | Status |
| --- | --- | --- |
| HM1 | Home is the page after every sign-in (§3.3.1) p.8. There is no brand choice before it: one site at warranty.researchproducts.com with no brand on it (AprilAire, 2026-12-10). The login notices of module 12 open over Home once it has loaded. | Spec |
| HM2 | One React route `/` with two layouts, external and internal (Figure 5) p.8. The layout follows `session.is_internal`, never the web address. | Spec detail: Proposed |
| HM3 | The menu is built from permissions (§3.3.2) p.8. `GET /api/me` returns the user, the access group, the support contact, the permission list and the menu items in order. React draws only what it receives. | Spec detail: Proposed |
| HM4 | Permissions are a fixed catalogue in code, mapped to access groups in table `access_group_permission`, seeded from §4 and §5.3.6. Every endpoint declares the permission it needs and the API checks it on each call. A change to the mapping is a release, not a screen. | Proposed |
| HM5 | Menu items: the seven of Figure 4 p.8, plus Receiving for RP Receiving and RP Admin and Notices for everyone ([Q-154](open-questions.md#Q-154), [Q-156](open-questions.md#Q-156)). Order: Home, Authorize, New claim, Saved claims, Claim lookup, Receiving, Reference data, Notifications, Notices. | Spec + Proposed |
| HM6 | Recent activity, customers: the 10 latest claims of the user's customer numbers, ordered by last change, each with the line summary of Claim Processing ("1 credited, 1 rejected") ([Q-153](open-questions.md#Q-153)). | Proposed |
| HM7 | Recent activity, employees ("Recent Activity (user)", Figure 5): the 10 latest claims and authorizations this user created, changed or commented on, read from `claim_event` and `authorization_event` by `actor_id` ([Q-153](open-questions.md#Q-153)). | Our reading |
| HM8 | Waiting for you: counts of the work lists defined in Returns and Credits, shown only to the groups that work them. Each count links to its list with the filter set. A count of zero is still shown, so the user knows the list is empty ([Q-154](open-questions.md#Q-154)). | Proposed |
| HM9 | Notices (Figure 5 "Alerts"): a header link with the number of current notices the user has not yet acknowledged; it opens the list from module 12 ([Q-142](open-questions.md#Q-142), [Q-156](open-questions.md#Q-156)). | Proposed |
| HM10 | Header search (Figure 5, magnifying glass): exact match on claim number, WW 1.0 claim number, debit memo, RMA or authorization number. One hit opens it; several open Lookup with the search filled in. Same visibility rules as Lookup ([Q-157](open-questions.md#Q-157)). | Proposed |
| HM11 | Back to the page asked for: when sign-in starts from a link, the app path is kept and opened after sign-in if the user may open it; otherwise Home with a message ([Q-158](open-questions.md#Q-158)). Only relative paths of the app's own routes are accepted. | Proposed |
| HM12 | No access group (for example "Logistics", [Q-13](open-questions.md#Q-13)): an empty permission list, Home with no items and the support contact. | Proposed |
| HM13 | A manager role waiting for approval ([Q-12](open-questions.md#Q-12)): the permissions of the basic group of that area, plus a `pending_group` field that React shows as a banner. After approval the new session ID and the new menu come with the next request (Sign-in, session rules). | Proposed |
| HM14 | One look for every user: the site name, the support phone 800-334-6011 and the one support e-mail ([Q-71](open-questions.md#Q-71)) come from configuration. No brand logo, no brand switch and no brand in the session: one site at warranty.researchproducts.com (AprilAire, 2026-12-10). | Spec detail: Proposed |
| HM15 | Speed: two calls to draw Home, `/api/me` and `/api/home`, each under 200 ms. The counts run as indexed `count(*)` queries, one per list the group sees; no cache, so a count is never stale after an action. | Proposed |
| HM16 | Accessibility and phones: a `nav` landmark with a skip link, menu items as links, counts written as text ("3 waiting"), a "Menu" button below 760 px. Works at 400 px. | Proposed |

2 · Components

## Two calls, data from the modules that own it

![Diagram](home-diagram-1.png)

Home never writes. Its only state of its own is the permission mapping, which belongs to the whole API.

3 · Permissions

## The catalogue and who gets what

Seeded from Figure 4 and §4 p.8, 10–51. ✓ spec · P proposed · – none. The menu item each permission shows is in the second column.

| Permission | Menu item | DUC BC FSS | BCA | TS BSM | TSA BSMA | INS | ENG | REC | ADM |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| claim.submit | New claim · Saved claims | ✓ | ✓ | ✓ | ✓ | – | – | – | ✓ |
| claim.lookup | Claim lookup (customers: My claims) | own | own | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| authorization.manage | Authorize | – | – | ✓ | ✓ | – | – | – | ✓ |
| receiving.check_in | Receiving | – | – | – | – | – | – | ✓ | ✓ |
| returns.decide · orders.resolve | none; Waiting for you | – | – | – | P | – | – | – | P |
| refdata.edit | Reference data | – | – | – | ✓ | – | ✓ | – | ✓ |
| notices.manage | Notifications | – | – | – | P | – | – | – | ✓ |
| users.manage | Account → Users | – | ✓ | – | ✓ | – | ✓ | – | ✓ |
| account.self · notices.read | Hello, name · Notices | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |

Only the permissions that draw a menu item are listed. Finer rights inside a module (override, unvoid, edit after shipment, price adjustment) are in that module's tech page and use the same catalogue. `refdata.edit` for TSA and BSMA follows §4.2.2.6 and §4.2.5.6, not Figure 5 ([Q-155](open-questions.md#Q-155), [Q-52](open-questions.md#Q-52)). `notices.manage` for TSA and BSMA is [Q-53](open-questions.md#Q-53).

### access_group_permission

| Column | Type | Notes |
| --- | --- | --- |
| access_group | varchar FK | DUC, BC, BCA, FSS, TS, TSA, BSM, BSMA, INS, ENG, REC, ADM |
| permission | varchar | From the catalogue in code; unknown codes are refused at start-up |
| key | `(access_group, permission)`. Seeded by a migration script. The app's database role can read it, not change it (HM4) |   |

4 · Code

## Building the menu and the home data

```
me(session):                                                      -- GET /api/me
  user = load_user(session.user_id); require user.active        else 401
  perms = SELECT permission FROM access_group_permission WHERE access_group = user.group   -- HM4
  return {name, email, group, is_internal, pending_group,         -- HM13
          support: {phone, email} from config,                   -- HM14
          permissions: perms, menu: MENU.filter(i -> i.permission in perms)}            -- HM3, HM5

MENU = [home(always), authorize(authorization.manage), new_claim(claim.submit),
        saved_claims(claim.submit), claim_lookup(claim.lookup), receiving(receiving.check_in),
        reference_data(refdata.edit), notifications(notices.manage), notices(notices.read)]

home(session):                                                    -- GET /api/home
  if not session.is_internal:                                     -- HM6
    recent = SELECT c.*, line_summary(c.id) FROM claim c
             WHERE c.customer_no = ANY(:session.customer_nos) AND c.submitted_at IS NOT NULL
             ORDER BY c.last_change_at DESC LIMIT 10
    saved = count(claim WHERE state = 'draft' AND visible_draft(session, claim))
    return {recent, saved}
  recent = SELECT subject, subject_id, max(at) AS at, last(type) FROM (       -- HM7
             SELECT 'claim', claim_id, at, type FROM claim_event WHERE actor_id = :user
             UNION ALL
             SELECT 'authorization', authorization_id, at, type FROM authorization_event WHERE actor_id = :user)
           GROUP BY subject, subject_id ORDER BY at DESC LIMIT 10
  waiting = []                                                    -- HM8
  if can('receiving.check_in'): waiting += [returns_expected_today(), delivered_not_received(3)]
  if can('returns.decide'):     waiting += [return_decisions_open()]
  if can('orders.resolve'):     waiting += [orders_needing_person(), homeowner_charges_open()]
  if can('claim.submit'):       waiting += [saved_claims(session)]
  return {recent, waiting: waiting.map(w -> {code, label, count, link})}

after_sign_in(session, return_to):                                -- HM11
  if return_to and is_app_route(return_to) and starts_with(return_to, '/') and not starts_with(return_to, '//'):
    return redirect(return_to)       -- the target screen checks access; 404 → Home with a message
  return redirect('/')
```

The count functions are owned by Returns and Credits; Home only calls them. `line_summary()` is the list summary of Claim Processing. New index for HM7: `(actor_id, at DESC)` on both event tables.

5 · Flows

## Step by step, with the calls

<a id="flows"></a>
<a id="S1"></a>
S1

### A business customer signs in

Distributor, customer 104512

1. user

   Signs in (module 1)
2. WW

   Session created; redirect to /
3. user

   React calls GET /api/me
4. WW

   Group BC: claim.submit, claim.lookup (own), account.self, notices.read → menu Home, New claim, Saved claims, My claims, Notices
5. user

   GET /api/home
6. WW

   10 latest claims of 104512 with line summaries; 2 saved claims
7. WW

   GET /api/notices/login: one unread notice pops up

**Customer Home** with only their own claims.

<a id="S2"></a>
S2

### A Tech Support Administrator signs in

Company Okta, group TSA

1. user

   Signs in through the company Okta
2. WW

   GET /api/me: menu with Authorize, New claim, Saved claims, Claim lookup, Reference data, Notifications (Q-53), Notices
3. WW

   GET /api/home: recent claims and authorizations by actor_id; counts of return decisions, orders needing a person, homeowner charges

**Employee Home** with the lists waiting for TSA.

<a id="S3"></a>
S3

### RP Receiving starts the day

Group REC

1. user

   Signs in
2. WW

   Menu: Claim lookup, Receiving, Notices
3. WW

   Counts: returns expected today; parcels delivered more than 3 business days ago and not checked in
4. user

   Clicks a count
5. WW

   Opens the Receiving list with that filter (Returns module)

**One click** from sign-in to the parcels to check in.

<a id="S4"></a>
S4

### Sign-in from a link in an e-mail

Claim result e-mail links to /claims/C900612350

1. user

   Opens the link; no session
2. WW

   Sign-in starts with return_to=/claims/C900612350
3. WW

   after_sign_in(): a relative app route → redirect
4. WW

   Claim screen: can_open passes

**Lands on the claim** , not on Home ([Q-158](open-questions.md#Q-158)).

<a id="S5"></a>
S5

### A link the user may not open

Same link, opened by another customer

1. user

   Signs in with return_to=/claims/C900612350
2. WW

   Claim screen: can_open fails → 404
3. WW

   React goes to / with "That page is not available to your account"

**Home** ; nothing revealed about the claim.

<a id="S6"></a>
S6

### Header search

Tech Support types an RMA from a box label

1. user

   Types C900612350-001
2. WW

   GET /api/search?q=…: exact match on RMA, within Lookup visibility
3. WW

   One result: the claim line
4. user

   React opens the claim at line 001

**Straight to the line** ; several matches would open Lookup.

<a id="S7"></a>
S7

### Manager role waiting for approval

New employee picked Tech Support Supervisor (Q-12)

1. user

   First sign-in
2. WW

   GET /api/me: group TS permissions, pending_group TSA
3. WW

   Banner "Your request for Tech Support Administrator is waiting for approval"
4. user

   Approved later by a TSA
5. WW

   Sessions revoked; next request: TSA menu

**Works at once** with the basic menu.

<a id="S8"></a>
S8

### No access group

Employee who chose Logistics (Q-13)

1. user

   Signs in
2. WW

   GET /api/me: permissions []
3. WW

   Home: "Your access is not set up yet" and the support contact
4. user

   Types /claims in the address bar
5. WW

   Every claim endpoint: 403

**No access** until a group is given.

6 · API

## Endpoints

Same conventions as the other modules: JSON, signed-in session, the user comes from the session and never from the request.

| Method and path | Who | Does |
| --- | --- | --- |
| GET /api/me | every signed-in user | User, group, pending group, support contact, permissions, menu (HM3, HM13, HM14) |
| GET /api/home | every signed-in user | Recent activity and the waiting-for-you counts of the user's group (HM6–HM8) |
| GET /api/search?q= | every signed-in user | Exact matches within what the user may open: `{kind, id, label}`; one result → React opens it (HM10) |
| GET /api/notices/login · /api/notices | every signed-in user | Module 12; the unread count for the header comes with `/api/me` (HM9) |

7 · Security

## Controls

| Risk | Control |
| --- | --- |
| A user opens a screen whose menu item is hidden | The menu is not the control. Every endpoint declares its permission and the API refuses with 403, or 404 for a record the user may not open. An automated test calls every endpoint with every access group and compares with the catalogue |
| Permissions edited in the browser | React's copy only draws the screen. The API reads the permissions from the database on every request, through the session |
| Open redirect after sign-in | `return_to` must be a relative path of a known app route; anything else goes to Home (HM11) |
| Counts reveal other customers' data | Customer queries always filter on the session's customer numbers; employee counts only exist for internal sessions |
| Search used to probe numbers | Exact match only, within the user's visibility; no "not yours" answer, just no result. 60 searches a minute per user |
| Stale menu after a group change | A group change revokes the sessions (Sign-in, account changes); the next request brings the new menu |

8 · WW 1.0 code

## What it does today, and what is wrong with it

| Topic | WW 1.0 | Where |
| --- | --- | --- |
| Customer sign-in | Clears the claim held in the session, then redirects straight to the claim form. No home page | Customer/Login.aspx.cs:36-42 |
| Customer navigation | The claim form shows one button, Profile; the profile page shows Submit a Claim. A Logout button is on every customer page but set to Visible="false" and never shown. Customers have no list of their claims | Customer/Claim.aspx:12-14 · Customer/Profile.aspx:9-10 · Customer/ClaimConfirmation.aspx:10 |
| Employee sign-in | One login page with `?return=authorization\|poynette\|engineer`. Each value needs one Sitefinity role and leads to one page; another role gets "User is not a member of …" | Administrative/Login.aspx.cs:23-34, 52-78 |
| Tech support start page | Three buttons: View Open Claims, View Existing Authorizations, Issue New Authorization | Administrative/Selection.aspx:11-23 · Selection.aspx.cs:19-32 |
| Access checks | Each page checks the role in `Page_Load` and redirects to its own login URL | Selection.aspx.cs:12-13 · PoynetteCheckIn.aspx.cs:43 · EngineerReview.aspx.cs:40 · ViewOpenclaims.aspx.cs:64-66 |

### Faults

| # | Fault | Where | WW 2.0 |
| --- | --- | --- | --- |
| F1 | Sign-in switches Sitefinity's permission checks off and saves the user manager before the password is checked | Administrative/Login.aspx.cs:58-60 · Customer/Login.aspx.cs:32-34 | Sign-in module (Web Warranty password, or company Okta for employees); no save at sign-in |
| F2 | An employee with two roles has to know which login URL leads where; there is no page that shows everything they may do | Administrative/Login.aspx.cs:23-34 | One Home, menu from permissions (HM3) |
| F3 | Access is decided page by page with copied checks; the migration pages have none (Reference F6) | Selection.aspx.cs:12 · ViewOpenclaims.aspx.cs:64 | Permission declared per endpoint, tested for every group |
| F4 | Customers cannot see the claims they submitted after the confirmation page | Customer/*.aspx | Recent activity and My claims (HM6) |

9 · Migration

## Nothing to move

Home has no data of its own. Migrated users get the menu of the access group they are given ([Q-56](open-questions.md#Q-56)). Their WW 1.0 claims appear in Recent activity once loaded; employees' recent activity starts empty, because WW 1.0 did not record who changed what (Timeline, F1).

10 · Spec mapping

## Where each part of the spec lands

| Spec | Lands in |
| --- | --- |
| Figure 1, "Home Page (3.3)" p.6 | This module |
| Figure 4 p.8 | HM5, the permission table |
| Figure 5 p.8 | HM2, HM6–HM10 |
| §3.3.1 p.8 | HM1, HM11 |
| §3.3.2 p.8 | HM3, HM4, `me()` |
| §3.3.3 p.9 | R2 |
| §4.1–4.2, §5.3.6 p.10–51, 57 | The permission table |

11 · Readings

## Where the text is wrong or unclear, and how we read it

| # | Text | Our reading |
| --- | --- | --- |
| R1 | 3.3.2 "as defined in section 0" p.8 | A broken cross-reference; the access groups of §4 |
| R2 | 3.3.3 "Access Groups", a heading with no text p.9 | Same as R1 |
| R3 | Figure 5: three Claim Lookup buttons in three colours | One Claim Lookup item; Lookup shows what the group may see |
| R4 | Figure 5: Ref Data coloured for engineers only | §4.2.2.6 and §4.2.5.6 also give it to TSA and BSMA p.28, 39; §4 wins ([Q-155](open-questions.md#Q-155)) |
| R5 | Figure 5: "Recent Activity (user)" on the employee home | What this user did (HM7, [Q-153](open-questions.md#Q-153)) |
| R6 | Figure 5: "History" on the customer home | Lookup Claims limited to the customer's own claims, shown as "My claims" |
| R7 | Figure 4 key: RP Admin not drawn in Figure 5's key | "Full access to everything" (§4.2.11.1) p.51: every menu item |

12 · Open points

## Questions already asked, and new ones proposed

### Already in Open Questions

[Q-12](open-questions.md#Q-12) approval of manager roles · [Q-13](open-questions.md#Q-13) Logistics · [Q-52](open-questions.md#Q-52) reference data per group · [Q-53](open-questions.md#Q-53) who writes notices · [Q-56](open-questions.md#Q-56) groups of migrated users · [Q-142](open-questions.md#Q-142) notices until read

### New for this module, added to Open Questions

| # | Question | Severity | Our proposal |
| --- | --- | --- | --- |
| [Q-153](open-questions.md#Q-153) | What should "Recent Activity" on Home show? Figure 5 draws the box on both layouts, "(user)" on the employee one, with no rule p.8. | Medium | Customers: the 10 latest claims of their customer number, with where each stands. Employees: the 10 latest claims and authorizations they created, changed or commented on. |
| [Q-154](open-questions.md#Q-154) | Figure 4 has no entry for the work that later sections create: receiving returns (§9.7), and the lists of returns and orders that need a person. Should Home lead to them? | Medium | Yes: a Receiving item for RP Receiving and RP Admin, and a "Waiting for you" panel with the count of each list for the groups that work it. |
| [Q-155](open-questions.md#Q-155) | Figure 5 shows the Ref Data button for engineers only, while §4.2.2.6 and §4.2.5.6 give reference data to Tech Support Admin and BSM Crawl Admin as well p.8, 28, 39. Which is right? | Low | §4: Tech Support Admin, BSM Crawl Admin, RP Engineer and RP Admin see Reference Data; which tables each maintains is Q-52. |
| [Q-156](open-questions.md#Q-156) | What is the "Alerts" item in both menus of Figure 5? It is not described anywhere p.8. | Low | The login notices of module 12: a count of unread ones, and the list to read them again (Q-142). |
| [Q-157](open-questions.md#Q-157) | What should the search icon in Figure 5 search? p.8 | Low | One box for claim number, debit memo, RMA or authorization number, exact match, within what the user may see; one match opens it. |
| [Q-158](open-questions.md#Q-158) | §3.3.1 sends the user to Home after every sign-in p.8. When sign-in starts from a link to a claim, for example in an e-mail, should the user land on that claim instead? | Low | Yes, if they may open it; otherwise Home with a short message. |

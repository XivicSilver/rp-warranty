<!-- Generated on 2026-12-10 from artifacts/ww2-account-tech.html (published page: https://claude.ai/artifact/BA4sFUuwj3szdcG74ueQjQ). -->

Web Warranty 2.0 · module 4 · spec §5.3 · technical

# Account Management: how it is built

Account Management works on the profile that registration creates (§5.2) p.55. It adds receipts, e-mail change requests, an approval list and an audit trail of every change to a user. Sign-in, passwords, 2-step and sessions stay in the Sign-in module; this page calls them. Every manager action is checked against the manager's scope on the server, row by row.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code: aprilaire-warranty-old/Website, paths below are relative to it · Functional view: [Warranty 2.0 Account Management](account-management-functional.md) · Password and session calls: [Sign-in Tech Spec, account changes](sign-in.md#account-changes) · Prepared 2026-12-03 · updated 2026-12-10 · Draft, local

1 · Decisions

## What the spec fixes and what we propose

| # | Decision | Status |
| --- | --- | --- |
| AM1 | The page reads and writes the warranty profile stored by registration (§5.3.1, §5.2.1) p.55–56. No second copy of the user's data. | Spec |
| AM2 | Field rights by kind of user, enforced by the API (table in section 3). Name and e-mail of employees come from the company Okta and are read only ([Q-72](open-questions.md#Q-72)). | Spec detail: Proposed |
| AM3 | Name 1–100 characters; phone as 10 digits for the US and Canada plus an optional extension, stored in one format. Each block saves on its own (contact, address); Figure 9's single Submit is read as one per block. | Proposed |
| AM4 | Address for homeowners and installers ([Q-161](open-questions.md#Q-161)): checked by the same address service as registration ([Q-19](open-questions.md#Q-19)) before it is saved. Business customers see their ERP ship-to addresses read only ([Q-18](open-questions.md#Q-18)). | Proposed |
| AM5 | Receipts (§5.3.2) p.57: pdf, jpg, png; up to 10 MB each and 20 per profile; type checked from the file content, virus-scanned before it can be opened; kept in private storage. Seen by the owner and by employees who can open the owner's claims. A claim line can point to one of them ([Q-159](open-questions.md#Q-159)). | Spec formats; limits: Proposed |
| AM6 | Removing a receipt hides it from the profile. A receipt already used on a submitted claim stays on that claim. | Proposed |
| AM7 | Change own password (§5.3.3) and 2-step: the Sign-in flows; other sessions are revoked. | Spec |
| AM8 | E-mail change (§5.3.13) p.57: the form fields of §5.3.13.1; a 6-digit code sent to the new address must be typed in; the request is stored as `email_change_request`, e-mailed to the one support address (§5.3.13.2, [Q-71](open-questions.md#Q-71)) and listed for RP Admin, who approves or refuses ([Q-160](open-questions.md#Q-160)). | Spec + Proposed |
| AM9 | On approval: the new address becomes the user name and e-mail of the profile in Web Warranty, every session is revoked, and both addresses get the confirmation of §5.3.13.3.1. An address already used by another user is refused. | Spec |
| AM10 | Scope: `managed_groups(manager)` from §5.3.6 p.57; a BCA also only sees users who share one of their customer numbers. Every list and every action filters on scope in SQL; a user outside scope answers 404. | Spec |
| AM11 | Add a user (§5.3.7): the registration form (§5.3.7.1) with the group list limited to the managed groups and, for a BCA, the customer number set. The profile is created with status `invited`; for a customer the activation e-mail follows (Sign-in F1 step 6); an employee gets no e-mail and the profile is linked at the first company Okta sign-in. | Spec |
| AM12 | Edit (§5.3.9) and move (§5.3.11): name, phone, access group within the managed groups. A customer moves only between customer groups and an employee only between employee groups, because the kind of account (a Web Warranty account with a password, or the company Okta account) does not change. Not one's own group (§5.3.11.1). E-mail only through AM8; customer numbers only by RP Admin ([Q-17](open-questions.md#Q-17), [Q-162](open-questions.md#Q-162)). A group change revokes the user's sessions. | Spec + Proposed |
| AM13 | Remove (§5.3.8) = deactivate: status `inactive`, sessions revoked, so the password no longer signs in. Not oneself (§5.3.8.1). The e-mail is freed: the person may register again by themselves, which creates a new pending profile while the old one stays as history (AprilAire, [Q-73](open-questions.md#Q-73); follow-up: tell or ask the manager). Reactivation by the manager or RP Admin stays possible. The last active RP Admin cannot be removed or moved. | Spec + Proposed |
| AM14 | Reset password (§5.3.10): customers only, starts the Sign-in reset flow; resend activation for `invited` users; reset 2-step. Employees have no Web Warranty password. | Spec |
| AM15 | Approvals: employee requests for a manager group appear at the top of the approver's users table; an Admin decides (AprilAire, [Q-12](open-questions.md#Q-12)). Registrations under a customer number need no approval (AprilAire, [Q-15](open-questions.md#Q-15)); if the follow-up adds a notice to the BCA, it lands here. | Proposed |
| AM16 | Every change to a user writes a `user_event`: who, what, old and new value, reason where given. Shown on the user's History tab to their managers and RP Admin. | Proposed |
| AM17 | Users table columns ([Q-162](open-questions.md#Q-162)): name, e-mail, phone, group, status (waiting for approval, invited, active, inactive), last sign-in; address for customers. Sort and filter by status; 50 per page. | Spec + Proposed |
| AM18 | Concurrency: each profile has a `version`; a save with an old version gets 409 and the current values. | Proposed |

2 · Components

## Account service in the API, passwords and sessions through the Sign-in module

![Diagram](account-management-diagram-1.png)

3 · Rights and data

## Who edits which field, and the tables

✓ own profile · M also by their manager · – read only or absent.

| Field | DUC | FSS | BC · BCA | Employees | Rule |
| --- | --- | --- | --- | --- | --- |
| Name | ✓ M | ✓ M | ✓ M | – | AM2, AM3 |
| Phone | ✓ M | ✓ M | ✓ M | ✓ M | AM3 |
| Address | ✓ | ✓ ([Q-161](open-questions.md#Q-161)) | – | – | AM4 |
| Receipts | ✓ | ✓ ([Q-159](open-questions.md#Q-159)) | – | – | AM5, AM6 |
| E-mail | request | request | request | – | AM8, AM9; RP Admin |
| Access group | M | M | M | M | AM12; never one's own |
| Customer numbers | – | – | – | – | RP Admin (Q-17) |
| Status | M | M | M | M | AM13 |

### Columns added to profile · new tables

| Table and columns | Type | Notes |
| --- | --- | --- |
| profile: status · version · address_validated_at · last_sign_in_at | enum · int · timestamptz · timestamptz | Status `pending_approval`, `invited`, `active`, `inactive` (AM13, AM15, AM17, AM18). The rest of the profile is defined in Sign-in |
| profile_receipt: id · profile_id · file_key · file_name · content_type · size · scan_state · uploaded_at · removed_at | bigint · FK · text · text · varchar · int · enum · timestamptz · timestamptz null | AM5, AM6. `scan_state`: pending, clean, refused. Only clean files can be opened |
| claim_line.receipt_id | FK profile_receipt null | The receipt chosen on a line ([Q-159](open-questions.md#Q-159)); the file is never deleted while a line points to it |
| email_change_request: id · profile_id · current_email · requested_email · reason · code_hash · code_confirmed_at · status · decided_by · decided_at · decision_note · created_at | bigint · FK · citext · citext · text · bytea · timestamptz · enum · FK · timestamptz · text · timestamptz | AM8, AM9. Status: awaiting_code, open, approved, refused, cancelled. One open request per profile |
| user_event: id · profile_id · type · data · actor_id · actor_name · at | bigint · FK · varchar · jsonb · FK · text · timestamptz | AM16. Types: created, invited, approved, refused, edited, group_changed, deactivated, reactivated, password_reset_sent, two_step_reset, receipt_added, receipt_removed, email_changed. Insert-only |

4 · Code

## Scope, editing a user, the e-mail change

```
MANAGES = {BCA: [BC], TSA: [TS, TSA], BSMA: [BSM], ENG: [INS, ENG], ADM: ALL_GROUPS}      -- §5.3.6

in_scope(manager, target):                                         -- AM10
  if target.id == manager.id: return false                         -- §5.3.8.1, §5.3.11.1
  if target.group not in MANAGES[manager.group]: return false
  if manager.group == BCA: return shares_customer_number(manager, target)
  return true

edit_user(session, user_id, changes, version):                     -- PATCH /api/users/{id}
  target = load_profile(user_id); require in_scope(session.user, target)   else 404
  require target.version == version                                else 409    -- AM18
  allowed = {name, phone, group}                                   -- AM12; no e-mail, no customer numbers
  require changes.keys ⊆ allowed
  if 'group' in changes: require changes.group in MANAGES[session.user.group]
  if is_last_active_admin(target) and changes.group != ADM:        refuse 'last RP Admin'   -- AM13
  BEGIN
    UPDATE profile SET …changes, version = version + 1 WHERE id = :user_id
    INSERT user_event(type = 'edited' | 'group_changed', data = old → new, actor = session)
    if 'group' in changes: revoke_sessions(target)                 -- new menu at next request
  COMMIT

request_email_change(session, current, requested, confirm, reason):   -- POST /api/me/email-change-requests
  require not session.is_employee                                  -- Q-72
  require current == session.email and requested == confirm and requested != current
  require no active profile with email = requested                 -- AM9
  code = random_6_digits(); store sha256(code), status 'awaiting_code', expires in 30 min
  outbox.send(requested, 'email_change_code', code)                -- AM8

confirm_code(session, request_id, code):
  require hash(code) matches and not expired; 5 tries
  status = 'open'; outbox.send(config.support_email, 'email_change_request', request)   -- §5.3.13.2

decide(session, request_id, approve, note):                        -- RP Admin
  require session.is(ADM)
  if approve:
    BEGIN
      UPDATE profile SET email = requested                          -- the e-mail is the user name
      revoke_sessions(profile); INSERT user_event('email_changed', old → new)
      outbox.send([current, requested], 'email_changed_notice')     -- §5.3.13.3.1
    COMMIT
  else: status = 'refused', outbox.send(current, 'email_change_refused', note)
```

Customer accounts live in Web Warranty (AprilAire, 2026-12-10), so a change of user name is one database transaction; if it fails, nothing changes and the user sees "try again". The outbox sends e-mails only after commit.

5 · Flows

## Step by step, with the calls

<a id="flows"></a>
<a id="S1"></a>
S1

### A homeowner updates the phone

Direct Use Consumer, own profile

1. user

   Changes the phone, Save
2. WW

   PATCH /api/me/profile {phone, version}: field allowed for DUC, format checked
3. WW

   Profile saved; user_event edited

**Saved** ; new claims use the new phone.

<a id="S2"></a>
S2

### A homeowner attaches a receipt

Same user, a pdf of the store receipt

1. user

   Attach a receipt, picks the file
2. WW

   POST /api/me/receipts: size and type from content; stored privately, scan_state pending
3. job

   Virus scan: clean
4. WW

   Shown in the list; can be picked on a claim line ([Q-159](open-questions.md#Q-159))

**Ready** as proof of purchase.

<a id="S3"></a>
S3

### A customer asks for a new e-mail address

Business customer moving to a new company domain

1. user

   Fills the form: current, new twice, reason
2. WW

   Checks; new address unused; code sent to it
3. mail

   Code e-mail to the new address
4. user

   Types the code
5. WW

   Request open; copy to the support address; on RP Admin's list

**Waiting** for RP Admin.

<a id="S4"></a>
S4

### RP Admin approves the change

Request from S3

1. user

   RP Admin opens the request, Approve
2. WW

   decide(): user name and profile e-mail updated in one transaction; sessions revoked
3. mail

   Notice to the old and the new address (§5.3.13.3.1)

**New user name** ; the customer signs in again with it.

<a id="S5"></a>
S5

### A BCA adds a colleague

Business Customer Administrator, customer 104512

1. user

   Add a user: name, e-mail, phone; group fixed to BC
2. WW

   POST /api/users: customer number from the BCA; status invited; user_event created
3. mail

   Activation e-mail (Sign-in F1)
4. user

   Colleague sets the password (F2)

**Active** BC user under 104512.

<a id="S6"></a>
S6

### A TSA promotes a Tech Support user

Tech Support Administrator

1. user

   Edit, group TS → TSA
2. WW

   in_scope: TS is managed by TSA; TSA is in MANAGES[TSA]
3. WW

   group_changed event; the user's sessions revoked
4. user

   The user's next page shows the TSA menu

**Moved** (§5.3.11).

<a id="S7"></a>
S7

### A manager tries to edit someone else's user

BCA of 104512 calls PATCH on a user of 220877

1. user

   PATCH /api/users/{id}
2. WW

   in_scope: no shared customer number → 404

**Nothing changed** , nothing revealed.

<a id="S8"></a>
S8

### An engineer removes an inspector who left

RP Engineer

1. user

   Remove, reason "left the company"
2. WW

   Status inactive; sessions revoked; user_event deactivated
3. WW

   Employee: the company Okta account is not touched

**No access** ; the name stays on claims and history.

<a id="S9"></a>
S9

### Two managers edit the same user

TSA and RP Admin at the same time

1. user

   Both open the user (version 7)
2. WW

   First save: version 8
3. WW

   Second save with version 7 → 409 with the current values

**No silent overwrite** .

6 · API

## Endpoints

Same conventions as the other modules: JSON, signed-in session, the user comes from the session and never from the request.

| Method and path | Who | Does |
| --- | --- | --- |
| GET · PATCH /api/me/profile | everyone | Own profile; PATCH with the fields allowed for this kind of user and `version` (AM2–AM4) |
| GET · POST /api/me/receipts · DELETE /api/me/receipts/{id} | DUC, FSS ([Q-159](open-questions.md#Q-159)) | List, upload (multipart), remove (AM5, AM6) |
| GET /api/receipts/{id}/file | owner; employees who can open the owner's claims | Redirect to a link valid for 5 minutes; only for clean files |
| POST /api/me/password · /api/me/two-step | customers | Sign-in module (AM7) |
| POST /api/me/email-change-requests · POST …/{id}/confirm · DELETE …/{id} | customers | Request, confirm with the code, cancel (AM8) |
| GET /api/email-change-requests?status= · POST …/{id}/decision | RP Admin | List and approve or refuse (AM9) |
| GET /api/users?status=&q=&page= | BCA, TSA, BSMA, ENG, ADM | Users in scope, approvals first (AM10, AM15, AM17) |
| POST /api/users | same | Add a user in a managed group; returns the invited profile (AM11) |
| GET · PATCH /api/users/{id} | same, in scope | Detail with History; edit name, phone, group (AM12, AM16) |
| POST /api/users/{id}/deactivate · /reactivate | same, in scope | AM13 |
| POST /api/users/{id}/reset-password · /resend-activation · /reset-two-step | same, in scope; customers only | AM14 |
| POST /api/users/{id}/approval | the approver of that request | `{approve, note}` (AM15) |

7 · Security

## Controls

| Risk | Control |
| --- | --- |
| A manager edits someone outside their scope by changing the id | `in_scope()` in the SQL of every list and action; 404 outside scope. An automated test tries every manager group against every other group |
| A manager gives someone more rights than they have | The target group must be in `MANAGES[manager.group]`; the request body cannot name a group outside it |
| Self-promotion or self-removal | `in_scope()` is false for one's own profile (§5.3.8.1, §5.3.11.1) |
| Account takeover by changing the e-mail | Code to the new address, RP Admin decision, sessions revoked, notice to the old address (AM8, AM9) |
| Harmful or wrong files as receipts | Type from content, size limits, virus scan before use, private storage, short-lived links, `Content-Disposition: attachment` |
| Old access after a group change or removal | Sessions revoked in the same transaction (AM12, AM13) |
| No trace of who changed a user | `user_event`, insert-only (AM16) |
| Locking out the system | The last active RP Admin cannot be removed or moved (AM13) |
| Mass changes by script | 60 changes a minute per manager; 10 code tries per hour per request |

8 · WW 1.0 code

## What it does today, and what is wrong with it

| Topic | WW 1.0 | Where |
| --- | --- | --- |
| Profile page | Shows the e-mail as text; contact name and phone in text boxes; Save Changes | Customer/Profile.aspx:43-63 · Customer/Profile.aspx.cs:36-56 |
| Saving name and phone | Sets the two values on the Sitefinity profile | Warranty/API/Helpers/WarrantyUserManager.cs:73-91 |
| Password change | Old, new and confirm; a "new password" e-mail after success | Customer/Profile.aspx.cs:58-81 · WarrantyUserManager.cs:93-111 |
| Creating users | Only self-registration creates customer users; employees and roles are set up in the CMS back office | WarrantyUserManager.cs:53-71 |
| Profile data | Contact name, customer number, phone, wholesaler name, address, ship-to code, active | CSVs/profile_export.csv |

### Faults

| # | Fault | Where | WW 2.0 |
| --- | --- | --- | --- |
| F1 | Saving the profile switches Sitefinity's permission checks off and never switches them back on for that manager | WarrantyUserManager.cs:78 | Permission and scope checks on every call |
| F2 | Any error while saving returns `null`; the page then shows nothing and the old values come back | WarrantyUserManager.cs:86-89 · Profile.aspx.cs:48-56 | Field errors returned and shown |
| F3 | A password change error is swallowed and shown as "There was an error…", whatever the cause | WarrantyUserManager.cs:107-110 · Profile.aspx.cs:75-79 | The real reason shown (password rules, wrong old password) |
| F4 | The e-mail address cannot be changed at all | Customer/Profile.aspx:43 | AM8, AM9 |
| F5 | The same user name has several profiles, one per customer number | CSVs/profile_export.csv | One profile, several customer numbers (Q-17) |

9 · Migration

## What comes over from WW 1.0

Counts from the WW 1.0 profile export. Personal values are not shown on this page.

| WW 1.0 | WW 2.0 |
| --- | --- |
| 1,437 customer profiles, created 2017-02-03 to 2017-09-06 | Profiles of group BC ([Q-56](open-questions.md#Q-56)), status `active` or `inactive` from `Active` (1,408 true, 29 false) |
| 1,364 distinct user names; 28 have several profiles, 8 of them under different customer numbers | One profile per user name, with every customer number found ([Q-17](open-questions.md#Q-17)); the values of the most recent profile win; each merge listed for review |
| 537 customer numbers; median 2 users each, at most 30 | Kept as they are; no BCA is created by the migration (BCA comes from RP Admin, Access Groups) |
| Address fields and ship-to code on every profile; 68 Canadian | Business customers: the ship-to code links to the ERP address; the WW 1.0 copy is kept on the profile for reference only |
| Passwords | Sign-in, M3 then M2 ([Q-51](open-questions.md#Q-51)) |
| Employees | Profiles created in advance with the group from the role mapping; linked at their first company sign-in (Sign-in, E3) |

10 · Spec mapping

## Where each part of the spec lands

| Spec | Lands in |
| --- | --- |
| Figure 8, Figure 9 p.56 | Section 3 table; R1–R3 |
| §5.3.1 p.56 | AM1 |
| §5.3.2 p.57 | AM5, AM6 |
| §5.3.3–5.3.5 p.57 | AM3, AM7 |
| §5.3.6–5.3.6.8 p.57 | AM10, `MANAGES` |
| §5.3.7–5.3.7.1 | AM11 |
| §5.3.8–5.3.8.1 | AM13, `in_scope()` |
| §5.3.9–5.3.9.1, §5.3.11–5.3.11.1 | AM12, `edit_user()` |
| §5.3.10 | AM14 |
| §5.3.12 | AM4 |
| §5.3.13–5.3.13.3.1 | AM8, AM9, `request_email_change()`, `decide()` |

11 · Readings

## Where the text is wrong or unclear, and how we read it

| # | Text | Our reading |
| --- | --- | --- |
| R1 | Figure 8 lets Group A update the address (§5.3.12); Figure 9 marks Address "Direct" p.56 | Homeowners and installers edit; business addresses are ERP ship-tos ([Q-161](open-questions.md#Q-161), Q-18) |
| R2 | Figure 8: attachments for Direct Use customers only; §5.1.2.4.4 offers receipts to installers too p.54 | Both, as proof of purchase ([Q-159](open-questions.md#Q-159)) |
| R3 | Figure 9: one Submit button for the whole page | One save per block (AM3) |
| R4 | §5.3.6.5 "4.2.8" with nothing after it p.57 | Joined with §5.3.6.6: RP Engineer manages RP Inspector |
| R5 | Figure 8: employees in Group A go to "Change Password" | Company password; no Web Warranty password for employees (AM14) |
| R6 | §5.3.8 "remove a user" | Deactivate; the name stays on claims and history (AM13) |
| R7 | §5.3.13.2 "send the request form to support@aprilaire.com" | The one support address of the site ([Q-71](open-questions.md#Q-71)); the request is also kept for RP Admin (AM8, [Q-160](open-questions.md#Q-160)) |

12 · Open points

## Questions already asked, and new ones proposed

### Already in Open Questions

[Q-12](open-questions.md#Q-12) approval of manager roles (answered: an Admin; follow-up) · [Q-15](open-questions.md#Q-15) checking a registration under a customer number (answered: e-mail only; follow-up) · [Q-17](open-questions.md#Q-17) several customer numbers · [Q-18](open-questions.md#Q-18) business addresses · [Q-19](open-questions.md#Q-19) address validation · [Q-51](open-questions.md#Q-51) passwords of migrated users · [Q-56](open-questions.md#Q-56) groups of migrated users · [Q-71](open-questions.md#Q-71) the one support e-mail address · [Q-72](open-questions.md#Q-72) employees' name and e-mail · [Q-73](open-questions.md#Q-73) bringing back a removed user (answered: may register again; follow-up)

### New for this module, added to Open Questions

| # | Question | Severity | Our proposal |
| --- | --- | --- | --- |
| [Q-159](open-questions.md#Q-159) | What are the receipts in Account Management for, and who may add them? §5.3.2 gives attachments to Direct Use customers p.57; registration offers receipts to homeowners and installers (§5.1.2.4.4) p.54. | Medium | Proof of purchase for homeowners and installers. A claim line can point to one; Tech Support sees it with the claim. |
| [Q-160](open-questions.md#Q-160) | §5.3.13.2 e-mails the e-mail change request to support@aprilaire.com, and RP Admin makes the change p.57. Should the request also be kept in Web Warranty, and should the new address be confirmed first? | Medium | Yes: a code to the new address, then a list for RP Admin to approve or refuse; support still gets the e-mail, at the one support address. |
| [Q-161](open-questions.md#Q-161) | Who may change their own address? Figure 8 lets Group A users update it (§5.3.12); Figure 9 marks Address for Direct Use customers only p.56. | Medium | Homeowners and installers, re-checked by the address service. Business customers see their ERP ship-to addresses, read only. |
| [Q-162](open-questions.md#Q-162) | What does a manager's users table show, and what may a manager change when editing a user? Figure 9 shows Name, Phone, Address, Edit and Del; §5.3.9 says "edit a user" p.56–57. | Low | Columns: name, e-mail, phone, group, status, last sign-in. Edit: name, phone and group within the groups managed. E-mail by RP Admin only; customer numbers by RP Admin (Q-17). |

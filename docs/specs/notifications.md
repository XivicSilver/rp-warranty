<!-- Generated on 2026-12-10 from artifacts/ww2-notifications-tech.html (published page: https://claude.ai/artifact/ToAVncJx4H8gzrhppBp2kP). -->

Web Warranty 2.0 · module 12 · spec §14 · technical

# User notifications: how it is built

The app builds the login window with one call after sign-in. It picks the notices that are current, meant for the user's type, and not yet closed by the user. It then lists the Serial Number Required rows of every brand whose effective date falls between 3 months before and 6 months after the login day. There is one site, at warranty.researchproducts.com, and no brand portal (AprilAire, 2026-12-10). Those rows come from the Reference Data read API, so nothing is copied. The claim form asks the same API about one model. That answer comes from `serial_rule()`, the function Submit Claim uses to make the serial field required, so the popup and the rule always agree. Administrators keep notices and the standard text. The insert-only change log of Reference Data records every change. This page holds the decisions, the components, the tables, the code, the flows, the endpoints, what WW 1.0 does today and the open points. The plain-language version is [Warranty 2.0 User Notifications](notifications-functional.md). The serial table and its read API are in the [Reference Data](reference-data.md) tech spec, and the serial field rules are in the [Submit Claim](submit-claim.md) tech spec.

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · WW 1.0 code: aprilaire-warranty-old/Website, paths below are relative to it · Prepared 2026-12-03 · updated 2026-12-10: one site at warranty.researchproducts.com, no brand portals (AprilAire) · Draft, local

1 · Decisions

## What the spec fixes and what we propose

| # | Decision | Status |
| --- | --- | --- |
| ND1 | A notice is one row: title, body, first day, optional last day, audience and version (§14.1.1) p.99. §14.1.2 sets a notice per brand portal; with one site at warranty.researchproducts.com there is no portal column (AprilAire, 2026-12-10). Several notices can be current at once; the window shows them newest first. | Spec extra: Proposed |
| ND2 | The window is built once per session, right after sign-in. The React app calls `GET /api/notices/login`. If that call fails, the user simply lands on the home page (§3.3.1) p.8; sign-in never waits on notices. | Proposed |
| ND3 | When a notice shows ([Q-142](open-questions.md#Q-142)). It shows at every login until the user clicks "Got it" for its current version; "Remind me next time" and Esc close the window without recording anything. The serial list shows when a hash of its rows differs from the one the user last acknowledged. A new row, a changed date or a row entering the window shows the list again. | Proposed |
| ND4 | Serial window (§14.2.2) p.99: `effective_date BETWEEN d − 3 months AND d + 6 months`, both ends included, where `d` is the login day in America/Chicago. Months are calendar months; PostgreSQL date arithmetic moves the 31st to the last day of a shorter month. | Spec detail: Proposed |
| ND5 | The rows come from `serial_required` through the Reference Data read API (Reference TD18), never copied. Columns: brand, product line, model, effective date (§14.2.3.3) p.99. Sorted by effective date, then brand, line and model. Only active rows. | Spec |
| ND6 | No brand filter. §14.2.3.2 filters the list by brand portal p.99; with one site at warranty.researchproducts.com and no brand on the site, every user gets every brand's rows, as §14.2.3.2.3 says for the Research Products portal (AprilAire, 2026-12-10). The Brand column stays (ND5). | Spec one site: decided |
| ND7 | Model values are shown as stored. A row whose model is a sub-series shows the sub-series. A row with `*` shows "All models" (Reference [Q-136](open-questions.md#Q-136)). | Our reading |
| ND8 | Claim line (§14.2.5) p.99. Once a line has product line and model (and the line's brand, where the claim line shows one: Submit Claim, [Q-79](open-questions.md#Q-79)), the form calls `GET /api/serial-required/check`. The answer comes from `serial_rule()`, the function Submit uses to require the serial (§7.2.9.5.1) p.71: `required` if the claim date is on or after the effective date ([Q-25](open-questions.md#Q-25)), `upcoming` if it is later, `none` if the model is not on the table. The popup shows the first time a model is chosen on a line; after that a note stays under the serial field ([Q-144](open-questions.md#Q-144)). | Spec detail: Proposed |
| ND9 | The standard message is one `notice_setting` row, `serial_required_message`, shown above the serial list for everyone and changed only by an administrator (§14.2.4) p.99. One text ([Q-146](open-questions.md#Q-146)). | Spec |
| ND10 | Text format ([Q-146](open-questions.md#Q-146)): a small Markdown subset (bold, italic, bullet and numbered lists, links) is stored as written. On save, the server turns it into HTML and passes it through an allowlist sanitizer. Links must be `https:` or `mailto:`. Limits: title 120 characters, body 2,000. | Proposed |
| ND11 | Audience ([Q-145](open-questions.md#Q-145)): `all`, `customers` (external access groups) or `employees` (internal groups), read from the session's access group. | Proposed |
| ND12 | Dates ([Q-145](open-questions.md#Q-145)): `starts_on` is required and `ends_on` optional; the state (planned, showing, ended) follows from them. "End now" sets `ends_on` to the day before. Fixing a typo keeps the version. "Show again to everyone" raises it, so users who closed the notice see it once more. | Proposed |
| ND13 | Rights: every signed-in user reads. RP Admin, Tech Support Admin and BSM Crawl Admin write notices and the standard text ([Q-53](open-questions.md#Q-53)). The menu item "Notifications" sits beside "Reference Data" in the administration menu (Figure 4) p.8. The rights live in the same per-group configuration as Reference TD12. | Proposed |
| ND14 | History: every create, edit, end and message change writes a `reference_change` row (Reference TD5) with entity `notice` or `notice_setting`. Restoring an old version writes a new change (Reference TD6). Nothing is deleted. | Proposed |
| ND15 | Preview: the administrator picks an audience and a day. The server runs `login_notices()` for that context and returns the window. Nothing is written and no real user's acknowledgements are read. | Proposed |
| ND16 | Notices panel: a header link opens everything currently showing for the user, acknowledged or not, with the serial list. Its badge counts what is not yet acknowledged. | Proposed |
| ND17 | Cost: one indexed query on `notice` and `notice_ack`, plus the serial table from the read API cache (Reference TD13). Target under 50 ms; on error the call answers an empty window and logs the error. | Proposed |
| ND18 | Accessibility: `role="dialog"` with `aria-modal`, focus on the title and kept inside the window, Esc behaves as "Remind me next time", and the window works at 400 px with its table scrolling sideways. | Proposed |

2 · Components

## Who touches the notices

![Diagram](notifications-diagram-1.png)

No worker and no e-mail: §14 covers notices shown inside the application. E-mails to customers belong to the claim statuses ([Q-94](open-questions.md#Q-94), [Q-105](open-questions.md#Q-105)).

3 · Data

## Tables

Adds to the tables of the earlier modules. Names are proposals.

### notice

| Column | Type | Notes |
| --- | --- | --- |
| id | bigint | System key |
| audience | enum | `all`, `customers`, `employees` (ND1, ND11) |
| title · body_source · body_html | varchar(120) · text · text | Markdown as typed; sanitized HTML made on save (ND10) |
| starts_on · ends_on | date · date null | Check `ends_on >= starts_on` (ND12) |
| version | int | Raised by "Show again to everyone" (ND12) |
| created_by/at · updated_by/at · row_version | user id · timestamptz · int | Conflict check on save, as Reference TD11 |
| index | (starts_on, ends_on) and (audience) |   |

### notice_ack · notice_serial_seen · notice_setting

| Column | Type | Notes |
| --- | --- | --- |
| notice_ack: user_id · notice_id · version · acked_at | user id · bigint · int · timestamptz | Primary key (user_id, notice_id). A higher notice version makes the row stale (ND3) |
| notice_serial_seen: user_id · rows_hash · acked_at | user id · char(64) · timestamptz | Primary key (user_id); one list for everyone (ND6) |
| notice_setting: key · body_source · body_html · updated_by/at · row_version | varchar · text · text · user id · int | One row today, `serial_required_message` (ND9) |

### Read, not owned

| Table | Columns used | Owner |
| --- | --- | --- |
| serial_required | brand_id, product_line_id, model, effective_date, status | Reference Data (§13.6) p.96–97, read API TD18 |
| sub_series_model | sub_series, model | Reference Data (§13.11) p.98, used by `serial_rule()` |
| reference_change | entity, row, old, new, user, time | Reference Data TD5, shared log |

4 · Code

## The login window, the serial rule and saving a notice

```
login_notices(session, d = today_in('America/Chicago')):          -- GET /api/notices/login
  audience = audience_of(session)      -- ND11: customers or employees, from the access group
  notices = SELECT n.* FROM notice n
    WHERE n.starts_on <= d AND (n.ends_on IS NULL OR n.ends_on >= d)
      AND n.audience IN ('all', audience)
      AND NOT EXISTS (SELECT 1 FROM notice_ack a
                      WHERE a.user_id = session.user AND a.notice_id = n.id AND a.version = n.version)
    ORDER BY n.starts_on DESC, n.id DESC                                -- ND1, ND3
  rows = reference.read('serial_required', status = 'Active')     -- ND5, ND6: every brand
           WHERE effective_date BETWEEN d - interval '3 months' AND d + interval '6 months'  -- ND4
           ORDER BY effective_date, brand, product_line, model
  hash = sha256(rows.map(r => r.id || ':' || r.effective_date).join(','))
  seen = notice_serial_seen(session.user)
  serial = rows ? {message: setting('serial_required_message'), rows, hash,
                   show: seen IS NULL OR seen.rows_hash != hash} : null
  return {notices, serial, show_window: notices OR serial?.show}

serial_rule(brand, product_line, model, claim_date):               -- ND8, used by the popup and by Submit
  r = reference.read('serial_required', brand, product_line,
                     model IN (model, sub_series_of(model), '*'))     -- exact model first, then sub-series, then *
  if r IS NULL: return {status: 'none'}
  return {status: claim_date >= r.effective_date ? 'required' : 'upcoming',     -- Q-25
          effective_date: r.effective_date}

acknowledge(session, notice_id, version):   UPSERT notice_ack(session.user, notice_id, version, now())
acknowledge_serial(session, hash):          UPSERT notice_serial_seen(session.user, hash, now())

save_notice(actor, input):                                         -- POST · PATCH /api/admin/notices
  require actor.group IN notice_writers                             -- ND13, Q-53
  check title ≤ 120, body ≤ 2,000, ends_on ≥ starts_on, links https: or mailto:     -- ND10
  body_html = sanitize(render_markdown(input.body_source), allow = [p, br, strong, em, ul, ol, li, a[href]])
  if input.show_again: version = version + 1                        -- ND12
  UPDATE … WHERE id = :id AND row_version = :row_version            -- 409 on conflict
  INSERT reference_change(entity = 'notice', row = id, old, new, actor, now())   -- ND14
```

5 · Flows

## Step by step, with the calls

<a id="flows"></a>
<a id="S1"></a>
S1

### A distributor logs in

Business customer, 3 December 2026

1. user

   Signs in
2. WW

   login_notices(): audience customers; "Holiday hours" current and not acknowledged
3. WW

   Serial rows of every brand with effective dates 2026-09-03 to 2027-06-03: 800, E100, 8145; hash differs from last time
4. user

   Reads the window, clicks "Got it"
5. WW

   notice_ack for "Holiday hours" v1; notice_serial_seen = hash

**Home page** ; the next login shows nothing new.

<a id="S2"></a>
S2

### The same user the next day

Business customer, 4 December 2026

1. user

   Signs in
2. WW

   login_notices(): no unacknowledged notice; serial hash unchanged
3. WW

   show_window = false

**Straight to the home page** ; the header link still lists both items.

<a id="S3"></a>
S3

### A model is added to Serial Number Required

Tech Support Admin adds AprilAire Dehumidifiers E130, effective 2027-04-01

1. user

   Saves the row in Reference Data
2. WW

   reference_change written; read API cache for serial_required cleared (Reference TD13)
3. user

   A customer signs in later that day
4. WW

   E130 is inside the window; the hash changes; the list shows again

**Every user** sees the new model at the next login.

<a id="S4"></a>
S4

### An employee signs in

Tech Support user, through the company Okta

1. user

   Signs in
2. WW

   login_notices(): audience employees; notices for everyone and for employees
3. WW

   Serial rows of every brand in the window; the same list a customer sees (ND6)

**One list for everyone** ; only the notices differ by audience.

<a id="S5"></a>
S5

### An administrator plans a notice

Tech Support Admin, holiday hours for customers

1. user

   New notice: audience customers, 2026-12-20 to 2027-01-02, text with a bold line and a link
2. WW

   save_notice(): rights, lengths, dates, https link; Markdown → sanitized HTML; reference_change
3. user

   Preview as customers, 2026-12-21
4. WW

   login_notices() for that context; nothing written

**Planned** ; it starts showing on 20 December by itself.

<a id="S6"></a>
S6

### Model chosen with a date still ahead

Business customer, claim date 2026-12-03, line 002 E100

1. user

   Chooses Dehumidifiers, E100
2. WW

   GET /api/serial-required/check → upcoming, 2027-01-15 (serial_rule)
3. user

   Popup: serial needed from 2027-01-15, optional today; closes it
4. WW

   Note stays under the serial field

**Claim submitted** without a serial; the user knows what is coming.

<a id="S7"></a>
S7

### Model chosen with a date already passed

Business customer, line 003 Humidifiers 800, effective 2026-10-01

1. user

   Chooses Humidifiers, 800
2. WW

   check → required, 2026-10-01; serial field becomes required
3. user

   Tries to submit without a serial
4. WW

   Submit runs the same serial_rule(); line stays in the form with "Serial # required since 2026-10-01"

**Popup and rule agree** , because both call one function.

<a id="S8"></a>
S8

### The standard text is changed

RP Admin rewrites the serial message

1. user

   PUT the new text
2. WW

   Sanitized; row_version checked; reference_change with old and new text
3. WW

   Acknowledgements untouched: the rows did not change

**New text** from the next time the list shows.

<a id="S9"></a>
S9

### Script pasted into a notice

Notice body containing <script> and a javascript: link

1. user

   Saves the notice
2. WW

   Sanitizer drops the script; the javascript: link is refused with a message
3. user

   Preview shows plain text

**Nothing runs** in any user's browser.

6 · API

## Endpoints

Same conventions as the other modules: JSON, signed-in session, the user comes from the session and never from the request.

| Method and path | Who | Does |
| --- | --- | --- |
| GET /api/notices/login | everyone | The login window: notices not yet acknowledged, the serial list and whether to show it (ND2–ND6) |
| GET /api/notices/current | everyone | Everything currently showing, acknowledged or not, for the Notices panel (ND16) |
| POST /api/notices/{id}/ack | everyone | `{version}` → 204 (ND3) |
| POST /api/notices/serial/ack | everyone | `{hash}` → 204 (ND3) |
| GET /api/serial-required/check?brand=&product_line=&model=&claim_date= | everyone who submits claims | `{status, effective_date}` from `serial_rule()` (ND8) |
| GET · POST /api/admin/notices · PATCH /api/admin/notices/{id} | notice writers (ND13) | List, create, edit; `show_again` raises the version (ND12) |
| POST /api/admin/notices/{id}/end | notice writers | Sets `ends_on` to the day before (ND12) |
| GET · PUT /api/admin/notice-settings/serial_required_message | notice writers | The standard text (ND9) |
| POST /api/admin/notices/preview | notice writers | `{audience, day}` → the window as it would show (ND15) |
| GET /api/admin/notices/{id}/history · POST …/restore | notice writers | Change log and restore (ND14) |

7 · Security

## Controls

| Risk | Control |
| --- | --- |
| Script stored in a notice and run in every user's browser | The server builds the HTML from Markdown and passes it through an allowlist; the content security policy allows no inline script. One React component renders notice HTML, and nothing else renders raw HTML |
| A notice used for phishing ("log in again here") | Only the writers of ND13 can save; links limited to `https:` and `mailto:`, and off-site links open in a new tab with `rel="noopener"`; every change logged with its author (ND14) |
| A user acknowledges for someone else | The user id comes from the session; the request carries only the notice id and version |
| Personal data in a notice | Notices go to every user of the audience; the editor warns against names, e-mails or claim details, and the preview shows exactly who will see it |
| Script built from user input (WW 1.0 F2) | No server code writes JavaScript; every message reaches the browser as data and is shown as text |
| Probing the serial table | The check endpoint needs a session and answers only for one product line and model; rate-limited with the other claim-form calls |

8 · WW 1.0 code

## What it does today, and what is wrong with it

| Topic | WW 1.0 | Where |
| --- | --- | --- |
| Notices at login | None. No page and no Sitefinity type holds a message for users; the only settings type holds the claim number counter | mods/WarrantySettings (ClaimIdentityNumber) · Customer/Claim2022.aspx.cs:1304 |
| Messages | 17 `alert()` boxes written into server code: 7 on the claim page, 7 on the older claim page, 3 on forgot-password. Plus fixed blocks of text in the markup | Customer/Claim2022.aspx.cs · Customer/Claim.aspx.cs · Customer/ForgotPassword.aspx.cs · Customer/Claim2022.aspx:146-150 |
| Part message | A yes/no `DisplayMessage` on each part, set on 75 of 700. Choosing such a part shows "Warranty coverage is available for components only" for 10 seconds and resets the dropdown | Warranty/DatabaseMigrate/Models.cs:347 · Customer/Claim2022.aspx.cs:1262 · Warranty/Scripts/warranty-2023.js:46, 72-78 |
| Serial number | Required only for dehumidifier categories, together with the authorization number; no table, no effective date | Warranty/Scripts/warranty-2023.js:450-454, 488-494 |
| E-mail | Claim e-mails go out from the address in the `NotificationSender` setting; nothing is shown in the application | Warranty/API/Helpers/MailManager.cs:115 |

### Faults

| # | Fault | Where | WW 2.0 |
| --- | --- | --- | --- |
| F1 | Every message to users is in the code. Changing a word, or warning users about anything, needs a developer and a release | Customer/Claim2022.aspx.cs, Claim2022.aspx | ND1, ND9 |
| F2 | The serial number the user typed is pasted into a JavaScript `alert('…')` without encoding. A serial containing a quote breaks out of the string and runs script in the page | Customer/Claim2022.aspx.cs:265 | Messages sent as data (section 7) |
| F3 | The part flag gives one fixed text for every flagged part, hides it after 10 seconds and silently clears the user's choice | Warranty/Scripts/warranty-2023.js:72-78 | Not on the parts table (section 9) |
| F4 | The serial rule is fixed in code to dehumidifiers. A new rule cannot be dated or announced in advance | Warranty/Scripts/warranty-2023.js:488-494 | ND4–ND8 |
| F5 | Nothing records which messages a user was shown | – | `notice_ack`, `notice_serial_seen` |

9 · Migration

## What comes over from WW 1.0

There are no notices to migrate. Two things touch this module.

| WW 1.0 | WW 2.0 |
| --- | --- |
| The 75 parts with `DisplayMessage` = true: filter media, whole air cleaners and upgrade kits | Not loaded into Parts Authorized for Warranty, so they cannot be chosen (§7.2.9.4) p.71. The Reference Data first load (Reference TD20) lists them in its review file for AprilAire to confirm |
| Serial required for dehumidifiers | No WW 1.0 table to convert. AprilAire fills Serial Number Required before go-live (Reference [Q-48](open-questions.md#Q-48)); until then no product shows in the list |
| Standard text | Loaded with our draft: "The products below need a valid serial number on warranty claims from the date shown. Claims for them without one cannot be submitted." AprilAire can change it (ND9) |

10 · Spec mapping

## Where each part of the spec lands

| Spec | Lands in |
| --- | --- |
| Figures 1 and 4, "Admin User Notifications" p.6, 8 | ND13, the administration menu |
| §14.1.1 p.99 | ND1–ND3, `login_notices()` |
| §14.1.2 p.99 | ND1: no portals, one site (AprilAire, 2026-12-10) |
| §14.2.1–14.2.2 p.99 | ND3, ND4 |
| §14.2.3, §14.2.3.1 p.99 | ND4, ND5 |
| §14.2.3.2 p.99 | ND6: every brand, no portal filter |
| §14.2.3.3 p.99 | ND5, ND7 |
| §14.2.4 p.99 | ND9, ND13, ND14 |
| §14.2.5 p.99 | ND8, `serial_rule()` |
| §13.6 p.96–97, §7.2.9.5.1 p.71 | Read through Reference TD18; the same rule in Submit |

11 · Readings

## Where the text is wrong or unclear, and how we read it

| # | Text | Our reading |
| --- | --- | --- |
| R1 | 14.1.1 "a user notification that pops up when the user logs into Web Warranty" p.99 | One window per session, after sign-in, holding every current notice and the serial list (ND2) |
| R2 | 14.2.2 "all products that will have the serial number required … 6 months in future … 3 months in past from the date of user log in" | Rows whose effective date is between login − 3 months and login + 6 months, the login day in US Central (ND4) |
| R3 | 14.2.3.1 "Effective Date Field to define required date range" | The effective date is the day the serial becomes required; the table has no end date |
| R4 | 14.2.3.2.3 "If the Brand Portal is Research Products it shall display all products" | Every brand's rows, for every user: there is one site and no brand pick (AprilAire, 2026-12-10) |
| R5 | 14.1.2 and 14.2.3.2 speak of brand portals | No brand portals: one site at warranty.researchproducts.com (AprilAire, 2026-12-10). Portal rules are read as "the site" |
| R6 | 14.2.3.3 "Effective data" | Effective date |
| R7 | 14.2.4 "update the standard message" | One editable text shown above the serial list (ND9) |
| R8 | 14.2.5 "when the model # is submitted for a claim defining the effective date" | When the model is chosen on a claim line, not when the claim is submitted; the popup gives that model's effective date (ND8, [Q-144](open-questions.md#Q-144)) |
| R9 | PH44: "useful to provide notifications of changes" p.99 | General notices (§14.1) are the place to announce changes to the program or the rules |

12 · Open points

## Questions already asked, and new ones proposed

### Already in Open Questions

[Q-25](open-questions.md#Q-25) which date is compared with the effective date · [Q-48](open-questions.md#Q-48) first load of the reference tables · [Q-52](open-questions.md#Q-52) who maintains which table · [Q-53](open-questions.md#Q-53) who manages notices and the standard text · [Q-94](open-questions.md#Q-94), [Q-105](open-questions.md#Q-105) customer e-mails · [Q-136](open-questions.md#Q-136) what goes in Model #

### New for this module, added to Open Questions

| # | Question | Severity | Our proposal |
| --- | --- | --- | --- |
| [Q-142](open-questions.md#Q-142) | Should the login notices pop up at every login, or only until the user has read them? §14.1.1 says the notification "pops up when the user logs into Web Warranty" p.99; it does not say how often. | Medium | Each notice shows at every login until the user clicks "Got it". The serial list shows again only when it changes. Everything current stays available from a "Notices" link in the header. |
| [Q-143](open-questions.md#Q-143) | Should the serial list follow a brand picked after login? §14.2.3.2.3 says the Research Products portal shows all products p.99. | Settled | Settled by AprilAire on 2026-12-10: one site at warranty.researchproducts.com, no brand pick, so the list shows every brand's rows to everyone. |
| [Q-144](open-questions.md#Q-144) | What should the claim-line popup say, and when? §14.2.5 asks for a popup "when the model # is submitted for a claim defining the effective date" p.99, without saying what happens when the date has already passed. | Medium | When the model is chosen. Date ahead: "serial number needed from <date>", still optional. Date passed: "required since <date>", and the serial field becomes required. Shown once per line, then a note under the field. |
| [Q-145](open-questions.md#Q-145) | Can a notice have a first and last day, and be aimed at customers only or employees only? §14.1 gives only the brand portal p.99, and there are no portals any more. | Low | Yes: a first day, an optional last day, and an audience of everyone, customers or employees. |
| [Q-146](open-questions.md#Q-146) | Is the standard serial text one text for everyone, and can notices use formatting and links? §14.2.4 speaks of "the standard message" p.99. | Low | One text. Notices and the standard text allow bold, lists and links, with no pictures or attachments. |

# Users: sign-in, registration and account management · proposed database schema

Proposal of 2026-12-11 for PostgreSQL: every table of sign-in, registration and account management. It follows the Sign-in, Account Management and Access Groups pages and the decisions of 2026-12-10:
- customers have Web Warranty accounts, with the e-mail as user name and a password;
- employees sign in through the company Okta;
- there is one site and no brand.

The full DDL is in [ww2-signin-schema.sql](ww2-signin-schema.sql). It was applied to a local PostgreSQL 18 and its constraints were tested. In the project each table arrives as a Doctrine migration.

## Diagram

```mermaid
erDiagram
    access_groups ||--o{ users : "holds"
    access_groups ||--o{ managed_access_groups : "manager"
    access_groups ||--o{ managed_access_groups : "managed"
    users ||--o{ user_customers : ""
    users ||--o| user_addresses : "homeowner, installer"
    customer_accounts ||--o{ user_customers : ""
    erp_ship_tos |o--o{ user_customers : "preselected ship-to"
    users ||--o| user_credentials : "customers"
    users ||--o{ previous_passwords : ""
    users ||--o{ user_tokens : ""
    users ||--o{ two_step_methods : ""
    users ||--o{ two_step_codes : ""
    users ||--o| employee_identities : "employees"
    users ||--o{ role_approval_requests : ""
    users ||--o{ user_sessions : ""
    users ||--o{ auth_events : ""
    users ||--o{ ww1_user_mappings : ""
    users ||--o{ user_receipts : "homeowner, installer"
    users ||--o{ email_change_requests : ""
    users ||--o{ user_events : ""

    users {
        bigint id PK
        user_kind kind "customer | employee"
        citext email "user name, unique while not inactive"
        text full_name
        varchar phone
        customer_type customer_type "customers"
        employee_responsibility employee_responsibility "employees"
        varchar access_group_code FK
        user_status status "pending | invited | active | inactive"
        int session_version
        int version
    }
    customer_accounts {
        bigint id PK
        varchar customer_number "CNBR; one row per ERP number"
        varchar postal_code "generated numbers only"
        customer_number_source source "erp | generated"
        text business_name
    }
    user_customers {
        bigint user_id PK
        bigint customer_account_id PK
        varchar customer_number
        numeric ship_to_code FK "SHADDR"
        bool is_primary
    }
    erp_ship_tos {
        varchar customer_number PK "CNBR"
        numeric ship_to_code PK "SHADDR"
        text name
        text address_line1
        text city
        varchar postal_code
        bool is_active
        timestamptz synced_at
        timestamptz removed_at
    }
    user_addresses {
        bigint user_id PK
        char country
        varchar street_number
        text street_name
        text city
        varchar state_province
        varchar postal_code
        address_source source "registration | account_change | ww1_copy"
        timestamptz validated_at
    }
    user_credentials {
        bigint user_id PK
        text password_hash "Argon2id"
        smallint failed_attempts
        timestamptz locked_until
        text legacy_hash "WW 1.0, M3"
    }
    user_tokens {
        bigint id PK
        token_purpose purpose "activation | password_reset"
        bytea token_hash "SHA-256"
        timestamptz expires_at
        timestamptz used_at
    }
    two_step_methods {
        bigint user_id PK
        two_step_method_type method PK "email | totp"
        bytea totp_secret_enc
    }
    two_step_codes {
        bigint id PK
        code_purpose purpose
        bytea code_hash
        smallint attempts
    }
    employee_identities {
        bigint user_id PK
        text issuer
        text subject "Okta user id"
    }
    role_approval_requests {
        bigint id PK
        varchar requested_group_code FK
        request_status status
        bigint decided_by FK
    }
    user_sessions {
        bytea id PK "SHA-256 of session id"
        sign_in_method method
        inet ip
        timestamptz ended_at
    }
    auth_events {
        bigint id PK
        auth_event_type event
        bytea email_hmac "unknown addresses"
        inet ip
    }
    access_groups {
        varchar code PK
        user_kind kind
        bool is_manager
        bool needs_approval
    }
    managed_access_groups {
        varchar manager_code PK
        varchar managed_code PK
    }
    previous_passwords {
        bigint id PK
        text password_hash
    }
    user_receipts {
        bigint id PK
        text file_key
        text file_name
        varchar content_type "pdf, jpg, png"
        scan_state scan_state "pending | clean | refused"
        timestamptz removed_at
    }
    email_change_requests {
        bigint id PK
        citext current_email
        citext requested_email
        text reason
        bytea code_hash
        email_change_status status
        bigint decided_by FK
    }
    user_events {
        bigint id PK
        user_event_type type
        jsonb data
        bigint actor_id FK
        timestamptz at
    }
    ww1_user_mappings {
        varchar ww1_profile_id PK
        bigint user_id FK
        bool merged
    }
```

Outside the diagram:
- `employee_domains`: the employee domains, maintained by RP Admin.
- `sessions`: Symfony's own session table.
- `customer_number_help_requests`: the "does not know customer number" form.
- `claim_lines.receipt_id` (Submit Claim) points to `user_receipts`; claim tables are not part of this schema.

## Tables

| Table | What it holds | Spec |
| --- | --- | --- |
| users | Every person, customer or employee: e-mail as user name, name, phone, customer type or employee responsibility, access group, status, `session_version`, `version`. Each field in its own column. | §5.1.2.1–6, §5.1.2.11–13, §5.1.2.15 p.53–55 |
| customer_accounts | Customer numbers; claims are scoped by them. An ERP number (distributor, reseller) is one row per number and owns all its ship-tos; the ZIP typed at registration is checked against `erp_ship_tos`. A generated number (homeowner, installer) keeps the number + ZIP pair. | §5.1.2.14, §5.1.2.3.2.1, §5.1.2.4.1.1, §7.1.2 |
| user_customers | Many users per customer number and many numbers per user. `ship_to_code` is the ERP ship-to chosen at registration: preselected on new claims, not a limit. `customer_number` repeats the account's number so the database checks that the ship-to belongs to it. | §5.1.2.16–17, §5.1.2.3.2.3.1, Q-18 |
| erp_ship_tos | Read-only copy of the ERP ship-to master `rpclib/oepsh01`: customer number (CNBR), ship-to code (SHADDR), name and address, active flag. Refreshed every night, plus a live read of one number at registration if AprilAire IT offers one. Rows are never deleted; a ship-to gone from the ERP gets `removed_at`. | §5.1.2.3.2, §7.2.3.1, §13.8, Q-17, Q-18 |
| user_addresses | Street address of a homeowner or installer, one row per user, each part in its own column: typed at registration, checked by the address service, changed later from My account and checked again. Business customers use the ERP ship-tos of their numbers; their WW 1.0 address is kept here as a reference copy. Employees have no row. | §5.1.2.4.2–3, §5.3.12, AM4, Q-161 |
| access_groups · managed_access_groups | The 13 groups; which manager group manages which group. | §4, §5.3.6–7 p.57 |
| employee_domains | aprilaire.com, researchproducts.com, rpfilter.com, maintained by RP Admin. | §5.1.2.1.3 p.53 |
| user_credentials | Customers only: Argon2id hash (empty until activation), failed attempts and lock, WW 1.0 hash for M3. | §3.1.2, D6, D7, Q-51 |
| previous_passwords | Last 4 hashes for the reuse rule. | §3.1.2 as applied on Sign-in |
| user_tokens | Activation (72 h) and reset (60 min) links, SHA-256 only, at most one open per purpose. | §5.1.2.8–9, §3.2.2.1 |
| two_step_methods · two_step_codes | Methods turned on; e-mailed codes as hashes, 10 minutes, 5 tries. | §3.1.3, Q-68 |
| employee_identities | Okta issuer + user id; empty for a profile created in advance until the first sign-in. | D9, E3 |
| role_approval_requests | Request for TSA, BSMA or ENG; one open request per user; an Admin decides. | Q-12, D12, AM15 |
| sessions · user_sessions | Symfony's session table; one row per sign-in with method, IP, browser and end reason. | D16 |
| auth_events | Sign-in audit, 12 months, insert-only; an HMAC of the e-mail for unknown addresses. | Sign-in section 10 |
| customer_number_help_requests | The "does not know customer number" form; the spec only asks for the e-mail to support, so keeping a row is our proposal. | §5.1.2.3.1.2 p.54 |
| user_receipts | Receipts of homeowners and installers (pdf, jpg, png), uploaded at registration or from My account; only files that passed the virus scan open; a receipt a claim line uses is never deleted. | §5.1.2.4.4, §5.3.2, AM5, AM6, Q-159 |
| email_change_requests | Request to change the e-mail: current and new address, reason, code sent to the new address (hash), then RP Admin approves or refuses; one open request per user. | §5.3.13, AM8, AM9, Q-160 |
| user_events | History of each account shown in Account Management: created, invited, approved, edited, group changed, deactivated, receipt added, e-mail changed…, with who did it. Insert-only. | AM16 |
| ww1_user_mappings | WW 1.0 profile → WW 2.0 user; 28 user names merge several profiles. | D17, Q-17 |

## Choices in this proposal

| # | Choice | Why |
| --- | --- | --- |
| S1 | One `users` table for customers and employees, with `kind` and a check that customer type and responsibility match it. | Claims, timeline, audit and Account Management point to one user id; the manager table lists both kinds. |
| S2 | Customer secrets in `user_credentials`, not in `users`. | Profile reads, user lists and exports never load a hash; the database role of the reports can be denied that table. |
| S3 | The e-mail is unique only among accounts that are not inactive (partial index, case ignored). | A removed account stays as history and frees the address (Q-73). |
| S4 | Customer number + ZIP is its own table, linked many-to-many to users. | §5.1.2.14 and §5.1.2.16–17; claims and saved claims are scoped by this association. |
| S5 | Status `pending`, `invited`, `active`, `inactive`. "Waiting for approval" is an open `role_approval_requests`, not a status: the employee is active in the base group meanwhile. | Account Management lists `pending_approval` as a status (AM13, AM17). This version replaces it and needs that page aligned. |
| S6 | 2-step as a table of methods, with `email` and `totp`. | Q-68 is still open (e-mail only, or also an app; required for BCA or not). Either answer fits without a migration. |
| S7 | Nothing secret in clear: Argon2id for passwords, SHA-256 for tokens, hashes for codes, session ids stored hashed, an HMAC instead of unknown e-mails. | D8. |
| S8 | One access group per user, as a column. | Access Groups, "One group per user". |
| S9 | The street address in `user_addresses`, not in `users`. | Only homeowners and installers type one; in `users` those columns would be empty for every business customer and employee. It also gives the WW 1.0 address of business customers a place (`ww1_copy`) without mixing it with checked addresses. |
| S10 | The three Account Management tables join this schema under plural names and point to `users`: `profile_receipt` becomes `user_receipts`, `email_change_request` becomes `email_change_requests`, `user_event` becomes `user_events`. | Receipts are uploaded at registration (§5.1.2.4.4), so they belong here; the Account Management page needs the same names. |
| S11 | `user_events` and `auth_events` stay apart. | `user_events` is the account history people read in Account Management; `auth_events` is the security log of sign-ins, including failures for unknown addresses, with its own 12-month retention. |
| S12 | ERP ship-to addresses live in `erp_ship_tos`, a read-only copy of `rpclib/oepsh01`, and are never copied into `user_addresses`. Users point at a ship-to by (customer number, ship-to code); claims and orders keep the code and their own copy of the address (Submit Claim C5, Credits OD7). | Registration, the ZIP check, Submit Claim, the employee customer search, Lookup and the §13.8 send-parts check all need fast queries that still work when AS400 does not answer. AS400 is reached only through the Madison middleware, which today only writes. A copy also stops a later ERP change from rewriting old claims. |
| S13 | Customer numbers are `varchar(6)` and ship-to codes `numeric(4)` everywhere. | They are AS400 CNBR and SHADDR, as in Submit Claim and Credits; the previous `varchar(10)` did not match. |

## Still open

- Q-68: which 2-step methods, and whether BCA must use one. This changes only the data and the code, not the tables.
- Q-51: the format of the WW 1.0 password hashes, for `legacy_format`.
- Q-17: whether RP Admin adds further customer numbers to a user, and the ERP read: live lookup or a copy in AWS. `erp_ship_tos` proposes the copy. AprilAire IT still has to say:
  - how we can read `rpclib/oepsh01` (view, nightly export, or a read endpoint in the middleware);
  - its columns, so `erp_ship_tos` can follow them;
  - how a ship-to is marked inactive or deleted;
  - whether one customer number can be read live at registration, so a customer created in the ERP today can register today.
- Whether the AprilAire IT script that creates homeowner and installer numbers (Q-19) also creates them in the ERP. If it does, their ship-to appears in `erp_ship_tos`, but their validated address in `user_addresses` stays the source for them.
- A homeowner or installer who moves to another ZIP: does the customer number + ZIP association in `customer_accounts` change with it, or do they get a new customer number? Neither the spec nor Q-161 says. Until then the address change leaves the association as it is.
- The base group of an Engineer waiting for approval: the seed proposes RP Inspector.
- Whether `auth_events` stays its own table or joins the general audit table of the engineering plan. Keeping it apart lets it hold failed sign-ins of unknown addresses and have its own 12-month retention.
- Audit of data changes with auditor-bundle (`damienharper/auditor-bundle`), proposed.
  - What it does: it records every Doctrine change (insert, update, delete), with old and new values, who made it, the IP and the time, in one `*_audit` table per entity. That is what the engineering plan's audit log asks for.
  - What it does not record: sign-ins, failed sign-ins and 2-step events change no entity, so they stay in `auth_events`, filled from the Symfony Security events and the scheb/2fa events.
  - `user_events`: it stays as the readable account history. Field changes can come from `users_audit`.
  - Version: checked on Packagist on 2026-12-11.

    | auditor-bundle | Symfony | PHP |
    | --- | --- | --- |
    | 7.x and 8.x | ^8.0 / ^8.1 only | ^8.4 |
    | 6.3.2 (2026-11-23) | ^5.4, ^6.4, ^7.0, ^8.0 | ≥ 8.2 |

    - With Symfony 7.4 the version to use is 6.3.2. It comes with `damienharper/auditor` 3.4, which declares Symfony ^7.4, Doctrine ORM ^2.13/^3.2 and DBAL ^3.2/^4.0.
    - The 6.x line is still maintained; 6.3.2 came out alongside 7.x and 8.x.
    - Moving to Symfony 8 later also means moving to auditor-bundle 7 or 8, where the Doctrine part is a separate package (`auditor-doctrine-provider`).
  - Still to confirm in the project: that 6.3.2 installs and passes its tests on PHP 8.5. Packagist only shows "≥ 8.2".
  - Left to us:
    - only changes made through Doctrine entities are recorded, so bulk DQL or plain SQL updates need their own audit;
    - the copy to CloudWatch;
    - making the audit tables append-only through database roles.

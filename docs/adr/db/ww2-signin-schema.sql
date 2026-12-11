-- Web Warranty 2.0 · Users: sign-in, registration and account management · proposed PostgreSQL schema
-- Proposal of 2026-12-11. Built on the Sign-in, Account Management and Access Groups pages
-- and the 2026-12-10 decisions: customers have Web Warranty accounts (e-mail + password),
-- employees sign in through the company Okta, one site, no brand.
-- In the real project every change is a Doctrine migration; this file is the reviewed target.

CREATE EXTENSION IF NOT EXISTS citext;

-- ---------------------------------------------------------------- enums
CREATE TYPE user_kind               AS ENUM ('customer', 'employee');
CREATE TYPE user_status             AS ENUM ('pending', 'invited', 'active', 'inactive');
CREATE TYPE customer_type           AS ENUM ('homeowner', 'installer', 'distributor', 'authorized_reseller');          -- §5.1.2.2
CREATE TYPE employee_responsibility AS ENUM ('tech_support', 'tech_support_supervisor', 'bsm_crawl_space',
                                             'bsm_crawl_space_manager', 'inspector', 'engineer', 'receiving',
                                             'logistics', 'web_warranty_administration');                           -- §5.1.2.12
CREATE TYPE address_source          AS ENUM ('registration', 'account_change', 'ww1_copy');
CREATE TYPE customer_number_source  AS ENUM ('erp', 'generated');      -- ERP ship-to (§5.1.2.3.2.1) or AprilAire IT script (§5.1.2.4.1.1)
CREATE TYPE token_purpose           AS ENUM ('activation', 'password_reset');
CREATE TYPE two_step_method_type    AS ENUM ('email', 'totp');         -- totp only if Q-68 keeps the authenticator app
CREATE TYPE code_purpose            AS ENUM ('sign_in', 'enable', 'disable', 'reauth');
CREATE TYPE request_status          AS ENUM ('open', 'approved', 'refused', 'cancelled');
CREATE TYPE scan_state              AS ENUM ('pending', 'clean', 'refused');
CREATE TYPE email_change_status     AS ENUM ('awaiting_code', 'open', 'approved', 'refused', 'cancelled');
CREATE TYPE user_event_type         AS ENUM ('created', 'invited', 'approved', 'refused', 'edited', 'group_changed',
                                             'deactivated', 'reactivated', 'password_reset_sent', 'two_step_reset',
                                             'receipt_added', 'receipt_removed', 'email_changed');
CREATE TYPE sign_in_method          AS ENUM ('password', 'password_and_code', 'okta');
CREATE TYPE session_end_reason      AS ENUM ('sign_out', 'expired', 'revoked');
CREATE TYPE auth_event_type         AS ENUM ('register', 'invite', 'activate', 'sign_in_ok', 'sign_in_failed', 'locked',
                                             'code_sent', 'code_failed', 'reset_requested', 'reset_done',
                                             'password_changed', 'two_step_on', 'two_step_off', 'two_step_reset',
                                             'sign_out', 'okta_sign_in', 'okta_link', 'okta_deactivated');

-- ---------------------------------------------------------------- reference
-- The 13 access groups (Access Groups page). One group per user.
CREATE TABLE access_groups (
    code             varchar(4)  PRIMARY KEY,                -- DUC, BC, BCA, FSS, TS, TSA, BSM, BSMA, INS, ENG, REC, ADM, LOG
    name             text        NOT NULL,
    kind             user_kind   NOT NULL,                   -- external groups = customer, internal = employee
    is_manager       boolean     NOT NULL DEFAULT false,     -- Group B of Figure 8 (§5.3)
    needs_approval   boolean     NOT NULL DEFAULT false,     -- TSA, BSMA, ENG wait for an Admin (Q-12, D12)
    base_group_code  varchar(4)  REFERENCES access_groups(code)  -- group held while the approval is open
);

-- Which manager group may add, edit and move users of which group (§5.3.7, §5.3.11).
CREATE TABLE managed_access_groups (
    manager_code     varchar(4)  NOT NULL REFERENCES access_groups(code),
    managed_code     varchar(4)  NOT NULL REFERENCES access_groups(code),
    PRIMARY KEY (manager_code, managed_code)
);

-- Employee e-mail domains, maintainable by RP Admin (§5.1.2.1.3.4).
CREATE TABLE employee_domains (
    domain           citext      PRIMARY KEY,                -- aprilaire.com, researchproducts.com, rpfilter.com
    added_by         bigint,
    added_at         timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------- people
-- Every person: customers and employees. Each registration field in its own column (§5.1.2.13).
CREATE TABLE users (
    id                       bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    kind                     user_kind   NOT NULL,
    email                    citext      NOT NULL,           -- the user name (§5.1.2.1.1, §5.1.2.15)
    full_name                text        NOT NULL,           -- §5.1.2.5; employees: refreshed from Okta
    phone                    varchar(20),                    -- §5.1.2.6, stored as E.164
    customer_type            customer_type,                  -- customers only (§5.1.2.2)
    employee_responsibility  employee_responsibility,        -- employees only (§5.1.2.12)
    access_group_code        varchar(4)  NOT NULL REFERENCES access_groups(code),   -- §5.1.2.11
    status                   user_status NOT NULL,
    registered_by            bigint      REFERENCES users(id),   -- manager who added the user (§5.3.7); null = self
    registered_at            timestamptz NOT NULL DEFAULT now(),
    activated_at             timestamptz,
    last_sign_in_at          timestamptz,
    deactivated_at           timestamptz,
    session_version          integer     NOT NULL DEFAULT 1, -- raised to end every session of the user
    version                  integer     NOT NULL DEFAULT 1, -- optimistic lock behind If-Match (AM18)
    created_at               timestamptz NOT NULL DEFAULT now(),
    updated_at               timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT kind_fields CHECK (
        (kind = 'customer' AND customer_type IS NOT NULL AND employee_responsibility IS NULL) OR
        (kind = 'employee' AND employee_responsibility IS NOT NULL AND customer_type IS NULL))
);
-- One live account per e-mail; a removed (inactive) profile stays as history and frees the address (Q-73).
CREATE UNIQUE INDEX users_email_live ON users (email) WHERE status <> 'inactive';
CREATE INDEX users_group      ON users (access_group_code, status);

ALTER TABLE employee_domains ADD FOREIGN KEY (added_by) REFERENCES users(id);

-- Street address of a homeowner or installer (§5.1.2.4.2), one row per user, each part in its own column
-- (§5.1.2.13). Business customers use the ERP ship-tos of their numbers (erp_ship_tos); their WW 1.0 address
-- is kept here only as a reference copy (source ww1_copy). Employees have no row.
CREATE TABLE user_addresses (
    user_id          bigint      PRIMARY KEY REFERENCES users(id),
    country          char(2)     NOT NULL,                   -- US, CA; MX and Europe "should" (§5.1.1.8–10)
    street_number    varchar(20),                            -- null only in a WW 1.0 copy that has no separate number
    street_name      text        NOT NULL,
    city             text        NOT NULL,
    state_province   varchar(3),                             -- dropdown for US and Canada, filled from ZIP + city when unique
    postal_code      varchar(10) NOT NULL,
    source           address_source NOT NULL,
    validated_at     timestamptz,                            -- address service (§5.1.2.4.3, Q-19); null for a WW 1.0 copy
    validation_ref   text,                                   -- id returned by the address service
    updated_at       timestamptz NOT NULL DEFAULT now(),
    CHECK (source = 'ww1_copy' OR (validated_at IS NOT NULL AND street_number IS NOT NULL))
);

-- Read-only copy of the ERP ship-to master rpclib/oepsh01 (§5.1.2.3.2.1). Only the ERP sync writes it:
-- a full refresh in the 01:00 nightly job, plus a live read of one number at registration if AprilAire IT
-- offers one (Q-17). Rows are never deleted: a ship-to gone from the ERP gets removed_at, because users,
-- claims and orders point at it. Claims and orders also keep their own copy of the address (Submit Claim C5,
-- Credits OD7), so a later ERP change does not rewrite history. Columns to confirm once IT gives the layout.
CREATE TABLE erp_ship_tos (
    customer_number  varchar(6)  NOT NULL,                   -- AS400 CNBR
    ship_to_code     numeric(4)  NOT NULL,                   -- AS400 SHADDR
    name             text        NOT NULL,
    address_line1    text,
    address_line2    text,
    city             text,
    state_province   varchar(3),
    postal_code      varchar(10),
    country          char(2),
    is_active        boolean     NOT NULL,                   -- inactive in the ERP: still shown, not offered for new claims
    first_seen_at    timestamptz NOT NULL DEFAULT now(),
    synced_at        timestamptz NOT NULL,                   -- last refresh that found the row
    removed_at       timestamptz,                            -- no longer in the ERP
    PRIMARY KEY (customer_number, ship_to_code)
);
CREATE INDEX erp_ship_tos_zip ON erp_ship_tos (postal_code);

-- Customer numbers (§5.1.2.14). Claims are scoped by them (§7.1.2).
-- ERP numbers (distributor, reseller): one row per number. The ZIP typed at registration must match an active
-- ship-to of the number in erp_ship_tos, and every ship-to of the number belongs to the account.
-- Generated numbers (homeowner, installer, §5.1.2.4.1.1) keep the number + ZIP pair.
CREATE TABLE customer_accounts (
    id               bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_number  varchar(6)  NOT NULL,                   -- AS400 CNBR, as on claims and orders
    postal_code      varchar(10),                            -- generated numbers only
    source           customer_number_source NOT NULL,
    business_name    text,                                   -- name confirmed at registration (§5.1.2.3.2.2), copied
    created_at       timestamptz NOT NULL DEFAULT now(),
    UNIQUE (id, customer_number),                            -- target of the user_customers ship-to check
    CHECK ((source = 'erp') = (postal_code IS NULL))
);
CREATE UNIQUE INDEX customer_accounts_erp ON customer_accounts (customer_number) WHERE source = 'erp';
CREATE UNIQUE INDEX customer_accounts_generated ON customer_accounts (customer_number, postal_code) WHERE source = 'generated';

-- Users of a customer number (§5.1.2.16) and customer numbers of a user (§5.1.2.17).
CREATE TABLE user_customers (
    user_id              bigint      NOT NULL REFERENCES users(id),
    customer_account_id  bigint      NOT NULL REFERENCES customer_accounts(id),
    customer_number      varchar(6)  NOT NULL,               -- the account's number, repeated so both checks below hold
    ship_to_code         numeric(4),                         -- AS400 SHADDR chosen at registration (§5.1.2.3.2.3.1):
                                                             -- preselected, not a limit; null for generated numbers
    is_primary           boolean     NOT NULL DEFAULT false,
    added_by             bigint      REFERENCES users(id),   -- null = registration; RP Admin adds more (Q-17)
    added_at             timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, customer_account_id),
    FOREIGN KEY (customer_account_id, customer_number) REFERENCES customer_accounts (id, customer_number),
    FOREIGN KEY (customer_number, ship_to_code) REFERENCES erp_ship_tos (customer_number, ship_to_code)
);
CREATE UNIQUE INDEX user_customers_one_primary ON user_customers (user_id) WHERE is_primary;
CREATE INDEX user_customers_by_account ON user_customers (customer_account_id);

-- ---------------------------------------------------------------- customer credentials
-- Kept out of users so profile reads, lists and exports never load a hash.
CREATE TABLE user_credentials (
    user_id              bigint      PRIMARY KEY REFERENCES users(id),
    password_hash        text,                               -- Argon2id; null until activation (D6)
    password_changed_at  timestamptz,
    failed_attempts      smallint    NOT NULL DEFAULT 0,
    locked_until         timestamptz,                        -- 10 failures lock for 30 minutes (D7)
    legacy_hash          text,                               -- WW 1.0 hash for M3 (Q-51); deleted at the first sign-in
    legacy_format        varchar(30)
);

-- Last 4 hashes for the reuse rule (§3.1.2 as applied on the Sign-in page).
CREATE TABLE previous_passwords (
    id               bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id          bigint      NOT NULL REFERENCES users(id),
    password_hash    text        NOT NULL,
    created_at       timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX previous_passwords_user ON previous_passwords (user_id, created_at DESC);

-- Activation and reset links: only the SHA-256 of the token is stored.
CREATE TABLE user_tokens (
    id               bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id          bigint      NOT NULL REFERENCES users(id),
    purpose          token_purpose NOT NULL,
    token_hash       bytea       NOT NULL UNIQUE,
    expires_at       timestamptz NOT NULL,                   -- activation 72 h, reset 60 min
    used_at          timestamptz,
    cancelled_at     timestamptz,                            -- a new token cancels the old one
    created_by       bigint      REFERENCES users(id),    -- manager who sent a reset (§5.3.10)
    created_at       timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX user_tokens_one_open ON user_tokens (user_id, purpose) WHERE used_at IS NULL AND cancelled_at IS NULL;

-- 2-step methods a customer has turned on (§3.1.3). Q-68 decides whether totp rows exist
-- and whether BCA must have one; neither changes the table.
CREATE TABLE two_step_methods (
    user_id          bigint      NOT NULL REFERENCES users(id),
    method           two_step_method_type NOT NULL,
    totp_secret_enc  bytea,                                  -- encrypted with a key from the vault; totp only
    enabled_at       timestamptz NOT NULL DEFAULT now(),
    last_used_at     timestamptz,
    PRIMARY KEY (user_id, method),
    CHECK ((method = 'totp') = (totp_secret_enc IS NOT NULL))
);

-- E-mailed codes: 6 digits, 10 minutes, once, at most 5 tries; only the hash is stored.
CREATE TABLE two_step_codes (
    id               bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id          bigint      NOT NULL REFERENCES users(id),
    purpose          code_purpose NOT NULL,
    code_hash        bytea       NOT NULL,
    expires_at       timestamptz NOT NULL,
    attempts         smallint    NOT NULL DEFAULT 0,
    used_at          timestamptz,
    created_at       timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX two_step_codes_open ON two_step_codes (user_id, purpose) WHERE used_at IS NULL;

-- ---------------------------------------------------------------- employees
-- Link to the company Okta. A profile created in advance (§5.3.7 or WW 1.0) has no row until the first sign-in (E3).
CREATE TABLE employee_identities (
    user_id          bigint      PRIMARY KEY REFERENCES users(id),
    issuer           text        NOT NULL,                   -- the company Okta
    subject          text        NOT NULL,                   -- Okta user id (sub)
    linked_at        timestamptz NOT NULL DEFAULT now(),
    last_sign_in_at  timestamptz,
    UNIQUE (issuer, subject)
);

-- Request for a manager group (TSA, BSMA, ENG); an Admin decides (Q-12, D12, AM15).
CREATE TABLE role_approval_requests (
    id                    bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id               bigint      NOT NULL REFERENCES users(id),
    requested_group_code  varchar(4)  NOT NULL REFERENCES access_groups(code),
    status                request_status NOT NULL DEFAULT 'open',
    requested_at          timestamptz NOT NULL DEFAULT now(),
    decided_by            bigint      REFERENCES users(id),
    decided_at            timestamptz,
    decision_note         text
);
CREATE UNIQUE INDEX role_approval_requests_one_open ON role_approval_requests (user_id) WHERE status = 'open';

-- ---------------------------------------------------------------- account management
-- Receipts of homeowners and installers (pdf, jpg, png): at registration (§5.1.2.4.4) and from My account
-- (§5.3.2, AM5, AM6). Only files the virus scan passed can be opened. A claim line may point to one
-- (claim_lines.receipt_id, Q-159); a receipt a claim line uses is never deleted.
CREATE TABLE user_receipts (
    id               bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id          bigint      NOT NULL REFERENCES users(id),
    file_key         text        NOT NULL UNIQUE,            -- key in the private file store
    file_name        text        NOT NULL,                   -- name as uploaded, shown to the user
    content_type     varchar(50) NOT NULL,                   -- application/pdf, image/jpeg, image/png
    size_bytes       integer     NOT NULL,
    scan_state       scan_state  NOT NULL DEFAULT 'pending',
    uploaded_at      timestamptz NOT NULL DEFAULT now(),
    removed_at       timestamptz,                            -- removed from My account; the file stays while a claim line uses it
    CHECK (content_type IN ('application/pdf', 'image/jpeg', 'image/png'))
);
CREATE INDEX user_receipts_user ON user_receipts (user_id) WHERE removed_at IS NULL;

-- E-mail change (§5.3.13, AM8, AM9, Q-160): a code confirms the new address, then RP Admin approves or refuses.
CREATE TABLE email_change_requests (
    id                 bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id            bigint      NOT NULL REFERENCES users(id),
    current_email      citext      NOT NULL,                 -- §5.3.13.1.1
    requested_email    citext      NOT NULL,                 -- §5.3.13.1.2–3
    reason             text        NOT NULL,                 -- §5.3.13.1.4
    code_hash          bytea,                                -- 6-digit code sent to the new address; hash only
    code_expires_at    timestamptz,
    code_confirmed_at  timestamptz,
    status             email_change_status NOT NULL DEFAULT 'awaiting_code',
    decided_by         bigint      REFERENCES users(id),     -- RP Admin (§5.3.13.3)
    decided_at         timestamptz,
    decision_note      text,
    created_at         timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX email_change_requests_one_open ON email_change_requests (user_id) WHERE status IN ('awaiting_code', 'open');

-- History of each account, shown in Account Management (AM16). Insert-only.
-- auth_events is the security log of sign-ins; this is what happened to the account and who did it.
CREATE TABLE user_events (
    id               bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id          bigint      NOT NULL REFERENCES users(id),
    type             user_event_type NOT NULL,
    data             jsonb       NOT NULL DEFAULT '{}',      -- e.g. old and new group, changed fields
    actor_id         bigint      REFERENCES users(id),       -- null = the system
    actor_name       text,                                   -- kept as it was at the time
    at               timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX user_events_user ON user_events (user_id, at DESC);

-- ---------------------------------------------------------------- sessions and audit
-- Symfony PdoSessionHandler table; its layout is fixed by Symfony.
CREATE TABLE sessions (
    sess_id          varchar(128) PRIMARY KEY,
    sess_data        bytea       NOT NULL,
    sess_lifetime    integer     NOT NULL,
    sess_time        integer     NOT NULL
);
CREATE INDEX sessions_sess_lifetime_idx ON sessions (sess_lifetime);

-- One row per sign-in: who, how, from where; lets us list and end a user's sessions.
CREATE TABLE user_sessions (
    id               bytea       PRIMARY KEY,                -- SHA-256 of the session id, never the id itself
    user_id          bigint      NOT NULL REFERENCES users(id),
    method           sign_in_method NOT NULL,
    keep_signed_in   boolean     NOT NULL DEFAULT false,
    started_at       timestamptz NOT NULL DEFAULT now(),
    last_seen_at     timestamptz NOT NULL DEFAULT now(),
    ip               inet,
    user_agent       text,
    ended_at         timestamptz,
    end_reason       session_end_reason
);
CREATE INDEX user_sessions_user ON user_sessions (user_id) WHERE ended_at IS NULL;

-- Sign-in audit, 12 months, insert-only. A failed sign-in for an unknown address has no user:
-- an HMAC of the e-mail lets us count attempts without storing the address.
CREATE TABLE auth_events (
    id               bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    at               timestamptz NOT NULL DEFAULT now(),
    event            auth_event_type NOT NULL,
    user_id          bigint      REFERENCES users(id),
    email_hmac       bytea,
    actor_id         bigint      REFERENCES users(id),    -- manager or RP Admin acting for the user
    ip               inet,
    user_agent       text,
    request_id       uuid,
    detail           jsonb       NOT NULL DEFAULT '{}'       -- never a password, code, token or cookie
);
CREATE INDEX auth_events_user  ON auth_events (user_id, at DESC);
CREATE INDEX auth_events_email ON auth_events (email_hmac, at DESC) WHERE user_id IS NULL;

-- ---------------------------------------------------------------- forms and migration
-- "Does not know customer number" form (§5.1.2.3.1.2). The spec only asks for the e-mail to support;
-- keeping a row is our proposal, so support can find it and we can resend it.
CREATE TABLE customer_number_help_requests (
    id               bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name             text        NOT NULL,
    email            citext      NOT NULL,
    business_name    text        NOT NULL,
    business_address text        NOT NULL,
    phone            varchar(20) NOT NULL,
    sent_at          timestamptz,
    created_at       timestamptz NOT NULL DEFAULT now()
);

-- WW 1.0 profile → WW 2.0 user. 28 WW 1.0 user names have several profiles that merge into one user.
CREATE TABLE ww1_user_mappings (
    ww1_profile_id   varchar(64) PRIMARY KEY,
    ww1_user_name    citext      NOT NULL,
    user_id          bigint      NOT NULL REFERENCES users(id),
    merged           boolean     NOT NULL DEFAULT false,
    imported_at      timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------- seed: access groups
INSERT INTO access_groups (code, name, kind, is_manager, needs_approval) VALUES
 ('DUC',  'Direct Use Consumer',                    'customer', false, false),
 ('BC',   'Business Customer',                      'customer', false, false),
 ('BCA',  'Business Customer Administrator',        'customer', true,  false),
 ('FSS',  'Field Service Supplier',                 'customer', false, false),
 ('TS',   'AprilAire Tech Support',                 'employee', false, false),
 ('TSA',  'AprilAire Tech Support Administrator',   'employee', true,  true),
 ('BSM',  'Basement (BSM) Crawl',                   'employee', false, false),
 ('BSMA', 'Basement (BSM) Crawl Admin',             'employee', true,  true),
 ('INS',  'RP Inspector',                           'employee', false, false),
 ('ENG',  'RP Engineer',                            'employee', true,  true),
 ('REC',  'RP Receiving',                           'employee', false, false),
 ('ADM',  'RP Admin',                               'employee', true,  false),
 ('LOG',  'Logistics',                              'employee', false, false);
UPDATE access_groups SET base_group_code = 'TS'  WHERE code = 'TSA';
UPDATE access_groups SET base_group_code = 'BSM' WHERE code = 'BSMA';
UPDATE access_groups SET base_group_code = 'INS' WHERE code = 'ENG';

INSERT INTO managed_access_groups (manager_code, managed_code) VALUES
 ('BCA', 'BC'),                      -- only BC of the BCA's own customer number (§5.3.6.1), checked in code
 ('TSA', 'TS'), ('TSA', 'TSA'), ('BSMA', 'BSM'), ('ENG', 'INS'), ('ENG', 'ENG'),
 ('ADM', 'DUC'), ('ADM', 'BC'), ('ADM', 'BCA'), ('ADM', 'FSS'), ('ADM', 'TS'), ('ADM', 'TSA'),
 ('ADM', 'BSM'), ('ADM', 'BSMA'), ('ADM', 'INS'), ('ADM', 'ENG'), ('ADM', 'REC'), ('ADM', 'ADM'), ('ADM', 'LOG');

INSERT INTO employee_domains (domain) VALUES ('aprilaire.com'), ('researchproducts.com'), ('rpfilter.com');

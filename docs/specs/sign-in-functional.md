<!-- Generated on 2026-12-10 from artifacts/ww2-signin-register.html (published page: https://claude.ai/artifact/VW3jybfRBeKPjBUMx6FLcJ). -->

Web Warranty 2.0 · sign-in and registration

# How customers and employees register and sign in

Everyone starts on the Warranty website, one site on rpfilter.com, with their e-mail address. **Customers** have a Web Warranty account: their e-mail is the user name and Web Warranty keeps their password itself. **Employees** use the company Okta sign-in they already know from other company apps (§3.1.1) p.6. Both decided by AprilAire on 2026-12-10.

Details in [Warranty 2.0 Sign-in Tech Spec](sign-in.md) · updated 2026-12-10 · Draft

The way in · everyone

## The e-mail address decides

The first page asks only for the e-mail. Company addresses (aprilaire.com, researchproducts.com, rpfilter.com) are employees and go to the company Okta (§5.1.2.1.3) p.53. Every other address is a customer and stays on our password page.

![Diagram](sign-in-functional-diagram-1.png)

### What the screens look like

1 · Everyone

warranty site · rpfilter.com

Web Warranty

E-mail

name@example.com

Continue

New customer? Register

Employees: use your company e-mail; you continue to the company Okta.

2a · Customer address

warranty site · rpfilter.com

Web Warranty

jane@contractor.com · change

Password

••••••••

Sign in

Forgot password?

Still our page. Web Warranty checks the password against its own account. If 2-step is on, our code page comes next.

2b · Company address

company Okta sign-in

Company sign-in (Okta)

Username

john@aprilaire.com

Password

••••••••

Sign in

then the company's second step

The page employees already use for other company apps. Skipped when they are already signed in today. Then back to Home; the first time, "Complete your profile" once.

**Register** opens our registration form for customers. An employee who clicks it and enters a company address simply takes the sign-in path above. Employees see no "Forgot password?": their password is the company's and is reset through company IT.

<a id="brand"></a>
### One site, no brand choice

### One address

Web Warranty is one site on rpfilter.com, the same for every customer and employee (AprilAire, 2026-12-10). There are no brand portals, no brand logos to pick from and no brand asked at or after sign-in ([Q-75](open-questions.md#Q-75), [Q-76](open-questions.md#Q-76), [Q-09](open-questions.md#Q-09)).

### One account per person

One account works for everything, for customers and employees alike ([Q-77](open-questions.md#Q-77)). Which claims you see depends only on who you are and your customer numbers ([Q-74](open-questions.md#Q-74)).

### One look, one contact

One look, one e-mail sender and one support contact on every page: 800-334-6011 and one support e-mail, still to be named ([Q-71](open-questions.md#Q-71)). A brand may appear only on a claim line, as a dropdown; whether it is shown is still to confirm ([Q-79](open-questions.md#Q-79)).

A · Customers

any other e-mail address

A1 · The big picture

## One website in front: it keeps the accounts, with two services behind it

![Diagram](sign-in-functional-diagram-2.png)

<a id="register"></a>
A2 · Register

## A new account in five steps

1. PAGE

   Fill in the form

   E-mail, customer type, customer number or address, name, phone (§5.1.2) p.52–55.

   Customer number checked or created in the ERP. An e-mail with an active account is refused; a removed account does not block it ([Q-73](open-questions.md#Q-73)).
2. PAGE

   "Check your e-mail"

   Profile saved, waiting for activation.
3. E-MAIL

   Activate your account

   The link works once, for 72 hours.

   Sent by Web Warranty.
4. PAGE

   Choose a password

   On the Warranty website.

   Web Warranty checks the rules and keeps only a hash of the password, never the password itself.
5. PAGE

   Signed in

   Home page.

   Access set from the customer type.

Homeowners get Direct Use Consumer access, installers Field Service Supplier, distributors and resellers Business Customer (§5.1.2.11) p.55. The activation e-mail is the only check for a business customer (AprilAire, [Q-15](open-questions.md#Q-15)); we asked whether a ship-to ZIP may be required and the Business Customer Administrator notified. Dealers and field service technicians can register; which type they pick, and what AprilAire's "partners" means, is a follow-up ([Q-14](open-questions.md#Q-14)).

A3 · Sign in

## Every later visit

1. PAGE

   E-mail and password

   On the Warranty website.

   Web Warranty checks the password against its stored hash.
2. PAGE

   Code, if 2-step is on

   By e-mail or from an authenticator app (§3.1.3) p.6.

   Web Warranty creates and checks the code; an e-mail code works once, for 10 minutes. The e-mail looks like every other Warranty e-mail.
3. PAGE

   Home

   Web Warranty loads the customer's access.

After 10 wrong tries Web Warranty pauses the account for 30 minutes. 2-step is optional for customers and proposed as required for Business Customer Administrators; AprilAire said to go ahead while Mike confirms ([Q-68](open-questions.md#Q-68)).

A4 · Forgot password

## Back in within minutes

1. PAGE

   Enter your e-mail

   Same answer for any address, so nobody learns who has an account.

   Robot check.
2. E-MAIL

   Reset your password

   The link works once, for 60 minutes.

   Sent by Web Warranty.
3. PAGE

   Choose a new password

   Then a "password changed" e-mail.

   Web Warranty stores the new password as a hash; other sessions are signed out.

A5 · E-mails and rules

## What the customer receives, and the basic rules

### E-mails (wording and sender name: [Q-70](open-questions.md#Q-70))

All sent by Web Warranty, from one sender. Activate your account · Reset your password · Password changed · 2-step turned on or off · E-mail address changed · Sign-in code (2-step).

### Password

At least 8 characters, with an uppercase letter, a lowercase letter and a number or a symbol. The last 4 passwords cannot be reused (§3.1.2) p.6. Web Warranty checks these rules itself.

### Later changes

Change password, reset by a manager, new e-mail address, removal: all on the Warranty website, from Account Management (§5.3) p.56–57.

B · Employees

aprilaire.com · researchproducts.com · rpfilter.com

B1 · The big picture

## One company sign-in for every company app

Every employee with a company address can use Web Warranty. They sign in through the company Okta with their company password and second step, on the sign-in page they already use (§3.1.1) p.6. Web Warranty never asks them for a password of its own. AprilAire confirmed Okta on 2026-12-10 ([Q-78](open-questions.md#Q-78)).

![Diagram](sign-in-functional-diagram-3.png)

<a id="employee-first-time"></a>
B2 · First time

## "Register" is just the first sign-in

The company already knows every employee, so there is no confirmation e-mail and no password to choose. Register and Sign in lead to the same place.

1. PAGE

   Company e-mail

   On the Warranty website.

   The address is a company one.
2. COMPANY

   Company sign-in

   Only if not already signed in today.

   The company Okta checks password and second step.
3. PAGE

   Complete your profile

   Name and e-mail already filled in. Add a phone number and pick your job responsibility (§5.1.2.12) p.55.

   Only on the very first visit.
4. PAGE

   Home

   With the access for that responsibility.

   Manager roles wait for approval, see B3.

**Added in advance** by a manager or RP Admin, or **moved over from WW 1.0** : no profile page. The first sign-in goes straight to Home.

B3 · Manager roles

## Three responsibilities need someone's yes

Otherwise anyone at the company could pick a manager role for themselves. AprilAire: "Admin will need to approve access" ([Q-12](open-questions.md#Q-12)). These three wait for approval; the others start at once.

| Responsibility picked | Starts with | Approved by |
| --- | --- | --- |
| AprilAire Tech Support · BSM Crawl Space · Inspector · Receiving | Their access, at once | No approval |
| AprilAire Tech Support Supervisor | Tech Support access | An Admin: RP Admin, or also a Tech Support Administrator (follow-up) |
| BSM Crawl Space Manager | BSM Crawl Space access | An Admin: RP Admin, or also a BSM Crawl Admin (follow-up) |
| Engineer | Inspector access | An Admin: RP Admin, or also an Engineer (follow-up) |
| Web Warranty Administration | Not offered: only RP Admin can give it (§5.1.2.12.9.1) p.55 | – |

The approvers get an e-mail and decide in Account Management; the employee gets an e-mail with the answer. Approvers follow who manages whom in §5.3.6 p.57. Logistics is no longer offered: AprilAire removed it from §5.1.2.12.8 ([Q-13](open-questions.md#Q-13)).

B4 · Later

## Signing out, changes and leaving

### Sign out

Signs out of Web Warranty only. The employee stays signed in to the other company apps.

### Password and e-mail

The company password and address. Changes go through company IT; Web Warranty picks up a new address at the next sign-in.

### Leaving the company

When IT closes the company account, Web Warranty access ends at once. Claims and history keep the name.

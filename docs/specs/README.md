# Specs

The Warranty 2.0 specs, one module per file. Section numbers (§) and page numbers (p.N) refer to the AprilAire Warranty System Specification Rev. 1.2 in [`source/`](source/). p.N is the PDF page, not the printed page number.

Each module has two files:

- **`<module>.md`** is the technical spec: decisions, data model, API, flows, security, open points. Build from this file. Tests and pull requests cite its sections.
- **`<module>-functional.md`** is the same module in plain language, for AprilAire and for reviewing behaviour.

The diagrams sit next to them as `<module>-diagram-N.png`. The clickable prototype and one image per screen are in [`../wireframes/`](../wireframes/).

## Modules

| # | Module | Spec | Technical | Functional | Screens |
| --- | --- | --- | --- | --- | --- |
| 1, 3 | Sign-in and registration | §3.1–3.2, §5.1 | [sign-in.md](sign-in.md) | [sign-in-functional.md](sign-in-functional.md) | [sign-in](../wireframes/sign-in/) |
| 2 | Home | §3.3 | [home.md](home.md) | [home-functional.md](home-functional.md) | [sign-in](../wireframes/sign-in/) |
| 4 | Account management | §5.3 | [account-management.md](account-management.md) | [account-management-functional.md](account-management-functional.md) | [sign-in](../wireframes/sign-in/) |
| 5 | Whole-unit authorization | §6 | [authorization.md](authorization.md) | [authorization-functional.md](authorization-functional.md) | [authorization](../wireframes/authorization/) |
| 6 | Submit claim | §7 | [submit-claim.md](submit-claim.md) | [submit-claim-functional.md](submit-claim-functional.md) | [submit-claim](../wireframes/submit-claim/) |
| 7 | Claim processing | §8, §9.6 | [claim-processing.md](claim-processing.md) | [claim-processing-functional.md](claim-processing-functional.md) | [claim-processing](../wireframes/claim-processing/) |
| 8 | Returns and receiving | §9.7, §10, §13.10 | [returns.md](returns.md) | [returns-functional.md](returns-functional.md) | [returns](../wireframes/returns/) |
| 9 | Credits and no-charge orders | §11, §12 | [credits-and-orders.md](credits-and-orders.md) | [credits-and-orders-functional.md](credits-and-orders-functional.md) | [credits-and-orders](../wireframes/credits-and-orders/) (empty) |
| 10 | Claim lookup and export | §9.1–9.5 | [claim-lookup.md](claim-lookup.md) | [claim-lookup-functional.md](claim-lookup-functional.md) | [claim-lookup](../wireframes/claim-lookup/) |
| 11 | Reference data | §13 | [reference-data.md](reference-data.md) | [reference-data-functional.md](reference-data-functional.md) | [reference-data](../wireframes/reference-data/) |
| 12 | User notifications | §14 | [notifications.md](notifications.md) | [notifications-functional.md](notifications-functional.md) | [reference-data](../wireframes/reference-data/) |
| 13 | Timeline | §15 | [timeline.md](timeline.md) | [timeline-functional.md](timeline-functional.md) | [claim-processing](../wireframes/claim-processing/) |

Across all modules:

- [access-groups.md](access-groups.md): the user types and access groups, and where each comes from (§4).
- [open-questions.md](open-questions.md): every question asked of AprilAire, with its status and answer. A spec line that depends on an open question names it (Q-xx).

## Decisions that apply everywhere (AprilAire, 2026-12-10)

- **One site at warranty.researchproducts.com, with no brand on it.** There are no brand logos, no brand choice and no brand-specific look, e-mail sender or support contact. Only the access group and the customer numbers decide what a user sees.
- **Customers have Web Warranty accounts.** The user name is their e-mail address. Web Warranty stores the password (Argon2id hash), checks it, sends every e-mail and runs 2-step sign-in. No customer is in Okta.
- **Employees sign in with the company Okta.** They have no registration form and no Web Warranty password.
- **The claim line is the only place a brand may appear.** It is a Brand dropdown filled in from the product line (§7.2.9.17). Whether it is shown at all is still open (Q-79).

## Where these files come from

The files were generated on 2026-12-10 from the module pages published as Claude artifacts. The first line of each file links its page. From now on, change behaviour here first, in the same pull request as the code (see [engineering-plan.md](../engineering-plan.md)).

# Wireframes

**[prototype.html](prototype.html)** is the clickable prototype of Warranty 2.0. It is one HTML file with sample data and no dependencies, so it opens straight from disk in a browser.

- Pick the user in **Signed in as** to see each access group's menus and rights.
- The **Spec notes** column explains each numbered item on the screen, with the spec section (§), the PDF page and the open question (Q-xx) it depends on.

Each module folder holds one image per screen of the prototype. A screen with several images is shown for different users.

The images go in the module folders that were already in the repository. Screens whose module has no folder of its own sit with the closest module.

| Folder | Screens | Spec |
| --- | --- | --- |
| [sign-in](sign-in/) | sign-in by e-mail, customer password, employee Okta, registration (01–04); Home for customers and employees (05–06); Account for a customer, a BCA with their users, an employee admin (07–09) | [sign-in.md](../specs/sign-in.md), [home.md](../specs/home.md), [account-management.md](../specs/account-management.md) |
| [authorization](authorization/) | new authorization, authorization lookup | [authorization.md](../specs/authorization.md) |
| [submit-claim](submit-claim/) | claim form for customers and employees, saved claims | [submit-claim.md](../specs/submit-claim.md) |
| [claim-processing](claim-processing/) | claim detail (01), claim timeline (02) | [claim-processing.md](../specs/claim-processing.md), [timeline.md](../specs/timeline.md) |
| [returns](returns/) | receiving check-in | [returns.md](../specs/returns.md) |
| [claim-lookup](claim-lookup/) | claim lookup and export, for customers and employees | [claim-lookup.md](../specs/claim-lookup.md) |
| [reference-data](reference-data/) | reference data grid (01), login notices admin (02) | [reference-data.md](../specs/reference-data.md), [notifications.md](../specs/notifications.md) |
| [credits-and-orders](credits-and-orders/) | none yet: credits have no screen of their own in the prototype | [credits-and-orders.md](../specs/credits-and-orders.md) |

Where a wireframe and its spec disagree, the spec wins and the wireframe is corrected. The images were generated from `prototype.html` on 2026-12-10. Regenerate them whenever the prototype changes.

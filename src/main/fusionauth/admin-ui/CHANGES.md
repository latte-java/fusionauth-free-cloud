# Changes to FusionAuth's admin UI

This overlay targets the **FusionAuth 1.72.0** distribution. Paths below are relative to
`src/main/fusionauth/admin-ui/web` unless they start with `src/`. The overlay also changes setup pages
and the username autocomplete hint on the default OAuth login form.

## Fixes to stock behavior

| Area | Change | Where to review |
|---|---|---|
| Users and Entities | If a browser extension such as iCloud Passwords cancels Enter in the query field or on the submit button, request a form submission. Remove the previous wait overlay before starting another search. | `static/js/admin/AJAXSearchForm.js` |
| Entity search | Skip the entity type selector when advanced controls are unavailable, including installations without Elasticsearch. | `static/js/admin/entity/AdvancedEntitySearch.js` |
| Login Records | Submit the search when a user is chosen from autocomplete. | `static/js/admin/LoginRecordSearch.js` |
| Pagination | Give First and Last their own accessible labels. Wrap the page-size select in its label so two pagers don't duplicate the `location` ID. | `templates/_utils/search.ftl` |
| Manage User → Recent logins | Disable Previous at the start and stop offering Next after a short or empty batch. A full batch of ten can still lead to one empty page because the total is unknown. | `templates/ajax/user/recent-logins.ftl` |
| Event Log and Login Records | Span the empty message across the table. Login Records uses the maximum of seven columns, including optional Location. | `templates/admin/system/{event-log,login-record}/index.ftl` |
| Applications | Make Delete work on newly added roles. Hide the empty Advanced toggle on Inactive Applications when there's only one tenant. | `templates/admin/application/_macros.ftl`, `templates/admin/application/inactive/index.ftl` |
| Tenant → Family | Correct the child registration switch's target and unhide the alternate panel before measuring it. | `templates/admin/tenant/_macros.ftl`, `static/js/ui/SlideOpen.js` |
| SMTP test | Read the URL from the button so clicks on its padding also work. Keep the button on one line next to the tenant email description. | `static/js/admin/SMTPTestDialog.js`, `templates/_utils/admin-button.ftl`, `templates/admin/tenant/_macros.ftl` |
| First Time Setup | Make the entire highlighted area of each available step clickable. | `templates/admin/_macros.ftl` |
| Redirect URLs | Let the suggestions list size to its contents up to its maximum height so the Add URL row stays reachable. | `src/main/tailwind/admin.css` |
| Avatars and two-factor setup | Crop non-square avatars to fill their circle. Scale the QR code to stay within its box. | `templates/_utils/helpers.ftl`, `templates/ajax/user/two-factor/_macros.ftl` |
| About | Number cluster nodes starting at one. | `templates/admin/system/about.ftl` |
| Default OAuth login | Remove the duplicate `autocomplete="on"` argument so the login ID renders with `autocomplete="username"`. Submission and Enter handling are unchanged. | `templates/oauth2/authorize.ftl` |
| Charts | Use whole-number tick precision on count axes. | `static/js/ui/ChartTheme.js` |
| Scrollbars | Only scroll tabs and vertical scroll regions when content overflows. Reserve the page scrollbar gutter when a dialog locks a scrollable page. | `templates/_components/controls.ftl`, `src/main/tailwind/admin.css`, `static/js/ui/AdminLayout.js` |
| Confirmations | Give property fieldsets the full form width. Email template, entity type permission and identity provider link deletion share the affected pattern. Long values can still wrap. | `src/main/tailwind/admin.css` |
| Detail dialogs | Allow final data columns such as tenant durations, scope descriptions and webhook IDs to share the table width. Keep action columns compact. Move the scroll track to the dialog edge. | `templates/_utils/form.ftl`, `src/main/tailwind/admin.css` |

## Layout and interaction

- The admin stylesheet uses locally served Inter, a 14px root size and the account app's colors, shadows and corners. Shared controls, cards, notices, headings, property labels and preview blocks use the same palette. Success notices use teal.
- The header has a submit button inside search, a runtime badge, two pause bars and separate hover and keyboard focus labels for the Help and Logout Heroicons. On mobile the menu button and search field are separated by space.
- The sidebar shows a custom logo only when configured. Desktop folders are saved per tab in session storage. A preloaded script runs after the sidebar markup, restores folders and reuses FusionAuth's saved scroll offset before the main content renders.
- Ctrl+A or Cmd+A selects the open dialog's contents. Inputs, text areas, selects and editable content inside the dialog keep native selection.
- Field tooltips use regular 13px text on slate, width limits of 44ch or 56ch, and scrolling for long descriptions. The arrow tracks the hovered trigger. A 350ms close delay lets the pointer cross to the tooltip and select its text.

## Listings and search

- Main listing rows start at 49px and grow when needed. Headings use small gray capitals. Row hover highlights the background and name link. Select has a light outline, standalone View uses a white button, and verification key tables have compact Add and Delete controls.
- `static/js/ui/TableRows.js` adds copy controls to eligible ID cells and links names or fallback text cells to enabled Edit actions. One observer handles new rows in search results and dialogs. The copy control appears on hover or focus, accepts Enter and Space, and announces the copied state.
- Dense listings use the width of the named `listing` container, accounting for the sidebar and card padding. Matching header and cell classes progressively hide secondary columns on API Keys, Keys, application roles, fields, forms, entities, entity types, identity providers, CIMD domains, lambdas, messengers, webhooks and system logs.
- API Keys puts Name first. Description, Key Manager, Expiration and Tenant disappear in that order as space narrows. The masked value and lock stay together in the listing and View dialog.
- Login Records lets you expand the login identifier to see fields hidden at the current width. The Token Exchange Log toggle is last. Event Log messages use the space left by the timestamp and View button. Audit Log messages and API key descriptions show up to two lines, with full text in View.
- Shared search forms place Search, Clear and optional Advanced controls inside the field. Advanced filters expand below it. Clearing an AJAX search returns focus to the field. A progress bar and pulsing placeholder rows appear after 300ms.
- Pagination groups the result count, navigation and page-size selector in a shaded band. The page-size selector appears from the medium breakpoint. Known totals use up to seven page numbers with boundary controls. Unknown totals and searches beyond the result window have separate navigation rules. Recent logins uses a range with Previous and Next.

## Forms and setup

- Standard single-line fields start at 35px. Most field rows are capped at 44rem. On Add and Edit Webhook, the multiline Description field follows the same limit as the URL and timeout rows. Other text areas, including certificates, as well as editors, tables and the application Base URL can use the full width. Labels, input add-ons, multi-value fields, file pickers, checkboxes and radio buttons share updated spacing. Required markers and errors are more prominent. Error and info SVGs use stock's 16px size.
- CodeMirror editors, including Lambda bodies and email and message templates, use 13px monospace text and matching line numbers.
- `static/js/ui/SlideOpen.js` measures panels at transition time and animates height over 300ms. It groups standalone switches with adjacent panels using stock switch styling, including SAML and breached password detection. Nested groups use a white background.
- Application → Identities keeps the responsive grid. Base URL spans the grid and empty desktop template choices reserve the same height as a 35px select. Tenant → Connectors uses an inline “Tell me more” disclosure with a saved state.
- Password rules start in a neutral color. Theme template links use the form label size. The message template dialog shows the template type.
- Setup uses a branded background and a responsive card. First Time Setup uses the shared page heading, left-aligned steps and a 44rem content column. Steps move above the form on small screens. SMTP fields stack on phones. Send a test email uses the same secondary button as Tenant → Email. Next Steps aligns its details and actions with the other steps.

## Dashboard, reports and help

- The dashboard uses a branded band, icon cards and change indicators. While First Time Setup is incomplete its progress panel gets the pattern and the figures use a plain gradient. Recent login IP addresses use the body font.
- The line and bar controls appear on hover or keyboard focus for fine pointers with hover support. They stay visible otherwise. Report filters wrap and stack. Report charts estimate available height at initialization with a 200px target minimum.
- `static/js/ui/ChartTheme.js` sets Chart.js defaults for typography, whole counts, value-axis grid lines, smooth lines and filled bars up to 28px wide. Single-series charts omit the legend. Hovering a column shows the label and localized series counts.
- Plan & Features groups Features and Support into collapsed sections with visible feature counts and tier labels where applicable. The layout stacks on small screens.
- Get Started and Documentation retain their links and card grids with violet, teal and orange accents. Integration cards lift on hover and respect reduced motion.
- Listing descriptions and Learn more links move into page headings where supplied. Message changes include the Plan & Features heading, API key “Not retrievable” wording, a shorter Identity Providers description and the new `results-per-page-option` label.

## Reviewing against stock

Run this in Bash from the repository root after local setup. It compares just the files the overlay supplies, including
new files. Review `src/main/tailwind/admin.css` for stylesheet changes. The compiled CSS is generated.

```bash
(
  source src/main/fusionauth/admin-ui/lib.sh
  stock=$(stock_web "$VERSION") || exit 1
  cd "$OVERLAY" || exit 1
  find . -type f ! -name .DS_Store ! -path "./$STYLESHEET" | sort |
  while IFS= read -r file; do
    base="$stock/$file"
    test -f "$base" || base=/dev/null
    diff -u -L "stock/${file#./}" -L "overlay/${file#./}" "$base" "$file" || [ "$?" -eq 1 ] || exit 1
  done
)
```

For an upstream PR, review individual fixes independently of shared styling. Use the upstream asset build and
versioning for a source merge. The overlay imports the distributed stylesheet and stamps admin asset URLs
with a hash. Non-production admin pages and pages using `templates/_layouts/user.ftl` also timestamp the CSS URL.

The added assets are four Inter fonts, the background pattern and four scripts under `static/js/ui/`.
`AdminLayout.js` handles the sidebar, dialog selection, scrollbar gutter and tooltip positioning.
`TableRows.js`, `SlideOpen.js` and `ChartTheme.js` handle the behaviors described above.
See [README.md](README.md) for asset ownership and the local build workflow.

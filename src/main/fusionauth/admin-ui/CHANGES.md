# Changes to FusionAuth's admin UI

This overlay targets the **FusionAuth 1.72.0** distribution. Paths below are relative to
`src/main/fusionauth/admin-ui/web` unless they start with `src/`. The overlay also changes setup pages
and the username autocomplete hint on the default OAuth login form. The first table describes issues in
the stock distribution. The sections that follow describe the overlay’s design and interaction changes.

## Fixes to stock behavior

| Area | Change | Where to review |
|---|---|---|
| Users and Entities | If a browser extension such as iCloud Passwords cancels Enter in the query field or on the submit button, request a form submission. Remove the previous wait overlay before starting another search. | `static/js/admin/AJAXSearchForm.js` |
| Entity search | Skip the entity type selector when advanced controls are unavailable, including installations without Elasticsearch. | `static/js/admin/entity/AdvancedEntitySearch.js` |
| Login Records | Submit the search when a user is chosen from autocomplete. | `static/js/admin/LoginRecordSearch.js` |
| Settings → User Actions | In stock FusionAuth 1.72.0, turning on “Make action time-based” locks the switch because the form opens the panel before the shared switch handler can run its completion callback. Let the shared handler open and close the panel. | `static/js/admin/UserActionForm.js`, `templates/admin/user-action/_macros.ftl` |
| Pagination | Give First and Last their own accessible labels. Wrap the page-size select in its label so two pagers don't duplicate the `location` ID. | `templates/_utils/search.ftl` |
| Manage User → Recent logins | Disable Previous at the start and stop offering Next after a short or empty batch. A full batch of ten can still lead to one empty page because the total is unknown. | `templates/ajax/user/recent-logins.ftl` |
| Event Log and Login Records | Span the empty message across the table. Login Records uses six columns, or seven when Location is enabled. | `templates/admin/system/{event-log,login-record}/index.ftl` |
| Applications | Make Delete work on newly added roles. Hide the empty Advanced toggle on Inactive Applications when there's only one tenant. | `templates/admin/application/_macros.ftl`, `templates/admin/application/inactive/index.ftl` |
| Tenant → Family | Correct the misspelled `child-regsitration` target to `child-registration` and unhide the alternate panel before measuring it. | `templates/admin/tenant/_macros.ftl`, `static/js/ui/SlideOpen.js` |
| Tenant → Identities | Remove an unclosed wrapper when phone templates are missing. Check the SMS template list for the phone help icon. Stock checks the email list for both channels. | `templates/admin/tenant/_macros.ftl` |
| Add Form | Update the empty message inside its cell when the form type changes. Stock replaces the contents of the row, removing the cell and its styling. | `static/js/admin/FormForm.js` |
| SMTP test | Read the dialog URL from the registered link. Looking for a parent link fails when the user clicks the link’s own padding. | `static/js/admin/SMTPTestDialog.js` |
| First Time Setup | Make the entire highlighted area of each available step clickable. | `templates/admin/_macros.ftl` |
| Redirect URLs | Let the suggestions list size to its contents up to its maximum height so the Add URL row stays reachable. | `src/main/tailwind/admin.css` |
| Avatars and two-factor setup | Crop non-square avatars to fill their circle. Scale the QR code to stay within its box. | `templates/_utils/helpers.ftl`, `templates/ajax/user/two-factor/_macros.ftl` |
| About | Number cluster nodes starting at one. | `templates/admin/system/about.ftl` |
| Default OAuth login | Remove the duplicate `autocomplete="on"` argument so the login ID renders with `autocomplete="username"`. Submission and Enter handling are unchanged. | `templates/oauth2/authorize.ftl` |
| Charts | Use whole-number tick precision on count axes. | `static/js/ui/ChartTheme.js` |
| Scrollbars | Only scroll tabs and vertical scroll regions when content overflows. Reserve the page scrollbar gutter when a dialog locks a scrollable page. | `templates/_components/controls.ftl`, `src/main/tailwind/admin.css`, `static/js/ui/AdminLayout.js` |
| Confirmations | Give property fieldsets the full form width. Email template, entity type permission and identity provider link deletion share the affected pattern. Long values can still wrap. | `src/main/tailwind/admin.css` |
| Detail dialogs | Allow final data columns such as tenant durations, scope descriptions and webhook IDs to share the table width. Keep action columns compact. | `templates/_utils/form.ftl`, `src/main/tailwind/admin.css` |

## Layout and interaction

- The admin stylesheet uses locally served Inter, a 14px root size and the account app's colors, shadows and corners. Shared controls, cards, notices, headings, property labels and preview blocks use the same palette. Success notices use teal.
- The header has a submit button inside search, a runtime badge, two pause bars and separate hover and keyboard focus labels for the Help and Logout Heroicons. On mobile the menu button and search field are separated by space.
- The sidebar shows a custom logo only when configured. Desktop folders are saved per tab in session storage. A preloaded script runs after the sidebar markup, restores folders and reuses FusionAuth's saved scroll offset before the main content renders.
- View dialogs put the scrollbar at the edge of the dialog. Below 1024px, dialogs center with at least 12px of space around them. The body scrolls within the dynamic viewport height, the header close button has a larger touch target, and long property values can wrap.
- Ctrl+A or Cmd+A selects the open dialog's contents. Inputs, text areas, selects and editable content inside the dialog keep native selection.
- Field tooltips use regular 13px text on slate, width limits of 44ch or 56ch, and scrolling for long descriptions. The arrow tracks the trigger. Field info icons have a larger touch target. Tap once to open and again or outside to dismiss. A 350ms close delay lets the pointer cross to the tooltip and select its text.

## Listings and search

- Listing cards align the first visible column with search and pagination at all widths. The table extends 7px into the card padding on each side to leave room for focus rings. Below 640px the card padding drops from 28px to 14px. Long log messages can shrink to keep actions visible in WebKit.
- Main listing rows start at 49px and grow when needed. Headings use small gray capitals. Row hover highlights the background and name link. Select has a light outline, standalone View uses a white button, and verification key tables have compact Add and Delete controls.
- `static/js/ui/TableRows.js` adds copy controls to eligible ID cells and links names or fallback text cells to enabled Edit actions. One observer handles new rows in search results and dialogs. The copy control appears on hover or focus, accepts Enter and Space, and announces the copied state. Manage User also shows the shared copy icon beside the profile ID.
- Dense listings use the width of the named `listing` container, accounting for the sidebar and card padding. Matching header and cell classes progressively hide secondary columns on API Keys, Keys, application roles, fields, forms, entities, entity types, identity providers, CIMD domains, lambdas, messengers, webhooks and system logs.
- API Keys puts Name first. Description, Key Manager, Expiration and Tenant disappear in that order as space narrows. The masked value and lock stay together in the listing and View dialog.
- In Login Records, a disclosure appears when columns are hidden. Selecting the login identifier reveals those fields in a separate row, keeping the summary aligned. IDs sit below the user and application names when both are visible. On phones the details stack. Location still requires active threat detection.
- The Token Exchange Log toggle is last. Event Log messages use the space left by the timestamp and View button. Audit Log messages and API key descriptions show up to two lines, with full text in View.
- Shared search forms place Search, Clear and optional Advanced controls inside the field. Autocomplete results use the same text size and weight as other list entries. Advanced filters expand below it. Clearing an AJAX search returns focus to the field. A progress bar and pulsing placeholder rows appear after 300ms.
- Pagination groups the result count, navigation and page-size selector in a shaded band. The page-size selector appears from the medium breakpoint. Known totals use up to seven page numbers with boundary controls. Unknown totals and searches beyond the result window have separate navigation rules. Recent logins uses a range with Previous and Next.

## Forms and setup

- Standard single-line fields start at 35px. Most field rows are capped at 44rem. On Add and Edit Webhook, the multiline Description field follows the same limit as the URL and timeout rows. Other text areas, including certificates, as well as editors, tables and the application Base URL can use the full width. Labels, input add-ons, multi-value fields, file pickers, checkboxes and radio buttons share updated spacing. Required markers and errors are more prominent. Error and info SVGs use stock's 16px size.
- On devices with a coarse primary pointer, admin search and form fields use 16px text to reduce automatic zoom on focus. The pagination selector retains the table text size. Pinch zoom remains available. On narrow screens, fieldsets can shrink around scrollable tables and multi-value inputs fit their rows.
- Identity provider application overrides reserve space only when expanded. Overrides and Login Records use a right-facing chevron that turns down when expanded. The rotation respects reduced motion.
- Tenant → Email places Send test email after the SMTP settings, following the Twilio and Kafka test actions. It opens the existing recipient dialog.
- Tenant → Identities shows each missing template channel once and keeps its hidden form values. Available email and phone selectors share a responsive grid with one label per event. Tenant and Application template selectors have accessible names combining the event and channel.
- CodeMirror editors, including Lambda bodies and email and message templates, use 13px monospace text and matching line numbers. The SCIM schema editor uses narrower line-number padding while retaining its JSON lint markers.
- `static/js/ui/SlideOpen.js` measures panels at transition time and animates height over 300ms. The shared FreeMarker macros in `templates/_components/layout.ftl` group switches with their panels using stock switch styling, including SAML and breached password detection. Nested groups use a white background.
- Application → Identities keeps the responsive grid. Base URL spans the grid and empty desktop template choices reserve the same height as a 35px select. Tenant → Connectors uses an inline “Tell me more” disclosure with a saved state.
- Password rules start in a neutral color. Theme template links use the form label size. The message template dialog shows the template type.
- Setup uses a branded background and a responsive card. First Time Setup uses the shared page heading, left-aligned steps and a 44rem content column. Steps move above the form on small screens. SMTP fields stack on phones. Send a test email uses a secondary button. Next Steps aligns its details and actions with the other steps.

## Dashboard, reports and help

- The dashboard uses a branded band, icon cards and change indicators. While First Time Setup is incomplete its progress panel gets the pattern and the figures use a plain gradient. Recent login IP addresses use the body font.
- The line and bar controls appear on hover or keyboard focus for fine pointers with hover support. They stay visible otherwise. Report charts estimate available height at initialization with a 200px target minimum.
- Report filters wrap and stack. Login report user search occupies a separate row. Editing a selected user clears the old ID and refreshes the chart once while preserving the new text. Its reset button shares the table search hover and focus styles. It clears the search text and selected user ID, closes suggestions and returns focus to the input. `static/js/ui/AutoComplete.js` retains the stock clear control for forms without a custom reset button.
- `static/js/ui/ChartTheme.js` sets Chart.js defaults for typography, whole counts, value-axis grid lines, smooth lines and filled bars up to 28px wide. Single-series charts omit the legend. Hovering a column shows the label and localized series counts.
- Plan & Features groups Features and Support into collapsed sections with visible feature counts and tier labels where applicable. The layout stacks on small screens.
- Get Started and Documentation retain their links and card grids with violet, teal and orange accents. Integration cards lift on hover and respect reduced motion.
- Listing descriptions and Learn more links move into page headings where supplied. Message changes include the Plan & Features heading, API key “Not retrievable” wording, a shorter Identity Providers description and the new `results-per-page-option` label.

## Regression checks

The [admin UI browser checks](../../../../e2e/admin-ui-mobile.mjs) exercise dialog sizing and scrolling,
form overflow, input sizes, touch tooltips, listing alignment, Login Records disclosures, pagination, report search and reset,
Manage User ID copying, the Add Form empty row, template selector names, tenant template notices and the SMTP dialog. The checks open and cancel the
dialog without sending email. See the [test commands and phone checklist](README.md#mobile-review)
for local setup and the checks that need a physical phone.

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

## Adapting the overlay for an upstream PR

Review individual fixes independently of shared styling. FusionAuth 1.72.0 ships compiled admin CSS without
its Tailwind sources. Our [admin.css](../../tailwind/admin.css) imports that CSS and generates utilities again,
so the distribution build contains duplicate rules. In the FusionAuth source tree, use the existing admin build.

1. Skip the overlay imports, local `@source` paths and copied “FusionAuth's own tokens” block. Start with
   “The account app's tokens” and merge the changed values into the upstream theme.
2. Review the rules under “FusionAuth's own markup” against the upstream components. Put shared styles in
   existing components and use utilities in templates where practical. Keep CSS for generated markup and
   browser fixes that still need it.
3. Use upstream asset versioning. Omit the overlay hash and the CSS timestamps in the admin and user layouts.
4. Compile once with the upstream build and run the regression checks above. Check the resulting styles on
   desktop and mobile because changing the CSS layer order can change which rules win.

The added assets are four Inter fonts, the background pattern and four scripts under `static/js/ui/`.
`AdminLayout.js` handles the sidebar, dialog selection, scrollbar gutter, tooltip positioning and touch input.
`TableRows.js`, `SlideOpen.js` and `ChartTheme.js` handle the behaviors described above.
See [README.md](README.md) for asset ownership and the local build workflow.

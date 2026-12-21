# FusionAuth admin UI overlay

The files under `web` are FusionAuth's admin UI files, changed to look like the account app. The Docker image of the
customer instances copies them over the files that FusionAuth ships.

## Copyright

The files under `web` are copyright FusionAuth, All Rights Reserved. The MIT license of this repository does not
cover them.

These files under `web` are not FusionAuth's:

| File                                        | Whose                                                  |
|---------------------------------------------|--------------------------------------------------------|
| `static/fonts/Inter-*.woff2`                | The Inter Project Authors, SIL Open Font License 1.1   |
| `static/images/rotating-pattern.svg`        | This project                                           |
| `static/js/ui/AdminLayout.js`               | This project                                           |
| `static/js/ui/ChartTheme.js`                | This project                                           |
| `static/js/ui/SlideOpen.js`                 | This project                                           |
| `static/js/ui/TableRows.js`                 | This project                                           |

`static/css/entrypoints/fusionauth-admin.css` is built from FusionAuth's stylesheet and `src/main/tailwind/admin.css`.

## Files

| File             | What it is                                                                     |
|------------------|--------------------------------------------------------------------------------|
| `web`            | The overlay. `collect.sh` writes it, so do not edit it by hand                 |
| `CHANGES.md`     | What the overlay changes and why, with FusionAuth's bugs listed first          |
| `VERSION`        | The FusionAuth version the overlay is made for                                 |
| `Dockerfile`     | The image: stock FusionAuth of `VERSION`, with `web` copied over it            |
| `kickstart.json` | Creates the local admin and test users in `.fusionauth`. Not in the image      |
| `setup.sh`       | Fills `.fusionauth` with stock FusionAuth plus the overlay                     |
| `collect.sh`     | Copies the changes made in `.fusionauth` into the overlay                      |
| `upgrade.sh`     | Moves the overlay to another FusionAuth version                                |
| `tag.sh`         | Prints the tag of the image                                                    |

The project README says how to use them.

## Mobile review

Run these checks when changing the layout, shared controls, dialogs or Tailwind styles, and when upgrading
FusionAuth. Use the [local admin UI setup](../../../../README.md#fusionauth-admin-ui) and the demo database.
Edit styles in `src/main/tailwind/admin.css`. Run `collect.sh` and reload before the final check so the browser
gets the updated asset hash.

### Quick regression check

With the local admin UI running on port 9031, run the following from the repository root. The first two
commands install the test dependencies and browser binaries once.

```sh
(cd e2e && npm ci)
(cd e2e && npx playwright install chromium webkit)
node e2e/admin-ui-mobile.mjs
node e2e/admin-ui-mobile.mjs webkit
```

The [standalone check](../../../../e2e/admin-ui-mobile.mjs) signs in with the local kickstart admin. It opens
Application and Tenant views, changes the viewport while each is open, scrolls to the end and taps Close.
It also checks Applications, Users, Add Webhook and the Login report for overflow and small input text.
It checks first-column alignment and table overflow in Applications, Audit Log and Keys at 320, 390 and
1360px, including when the first column is hidden.
It taps a field tooltip to open and dismiss it. At 320, 390 and 844px it expands a Login Records row,
checks the summary height and text styles, and counts detail fields against hidden columns. It checks pagination
and ID alignment at 844px and hides duplicate details at 1440px. The test needs one login record.
It verifies that copying the Manage User ID writes only the UUID to a simulated clipboard.
It also selects, edits and clears a Login report user and checks the reset button's hover style in a separate
desktop context. It checks the Add Form empty cell and tenant template notices, verifies template selector names, then opens the SMTP
recipient dialog from the button padding and closes it.
It does not submit any admin changes or require the full cloud stack.

### Checks for reviewers and coding agents

- Compare a suspected bug with the same file in the unmodified distribution for the version in `VERSION`.
  A Git diff against the previous overlay cannot establish stock behavior. Reserve the first table in
  [CHANGES.md](CHANGES.md) for confirmed stock defects. Describe intentional differences in the relevant
  design section. Omit regressions introduced and corrected entirely within the overlay.
- Check the rendered page after JavaScript initializes. For dynamic messages, verify that the expected cell
  still exists. Exercise zero, one and multiple items. In Tenant Identities, check no templates, email only
  and both channels. Empty notices should appear once and hidden values should survive.
- Compare related controls in the same browser. Check typeface, size and weight against a nearby reference.
  Look just above and below breakpoints with both mouse and touch. A narrow desktop can have a fine pointer.
- Test both states of a disclosure. A collapsed detail row should occupy no space. Check the icon direction,
  summary height, field alignment and visibility again after expanding and resizing.
- Type, select, clear and repeat the same search. Check the hidden filter value, focus, results popover
  and button bounds. Test the icon and its padding, plus keyboard activation. For test actions, open and
  cancel the dialog without sending a message or saving settings.

### Check on a phone

Open [the local UI](http://localhost:9031/admin/) on the development machine. On a phone on the same trusted
Wi-Fi, replace `localhost` with the computer's private LAN address. On macOS, `ipconfig getifaddr en0` prints
the address if Wi-Fi uses `en0`. Use only the local demo credentials over this HTTP connection.

| Test | What to look for |
|---|---|
| Narrow phone at 320 CSS px and a typical phone around 390px | No sideways scrolling of the page. Check both edges of cards, long labels, validation messages, tab strips and action buttons. |
| Applications → Select → View, Tenant View and a short Audit Log View | The heading and close button are visible immediately. Phone dialogs fill the width with 12px side gaps. Scroll to the last field. The heading and footer stay reachable and the background stays still. |
| Rotate the open dialog to landscape, then back | The dialog recenters. Try 844×390 and a short 375×320 viewport. Check the close target and that the body can still scroll. |
| Open Add role or another dialog with fields | Focus the last field, type, dismiss the keyboard and cancel. Check that the focused field and actions are reachable. Test with Safari's address bar both expanded and collapsed. |
| Users search, header search, Advanced filters and Add Webhook | Tap and type without an automatic zoom. Pinch zoom must still work. Check selects, timeout units and the Description field. |
| Add Webhook info icons | Tap to read the tooltip. The arrow points to the icon. Tap again or outside to dismiss. Dragging to scroll should not open one. |
| System → Login Records | Tap a user. The extra fields span the table underneath the summary. Rotate with the row open and check that each field appears once. |
| Edit Application and API Keys | Try a long redirect URL and long names. The tag, input and clear control stay inside the card. Secondary columns may disappear as space shrinks. The name and action menu remain usable. |
| Desktop at 1280px or wider | Check that desktop field sizes, dialog widths, positioning and sidebar behavior still work. Repeat with browser zoom increased. |

Chromium and WebKit emulation catch layout regressions. A physical iPhone is the check for Safari's actual focus
zoom, browser chrome and software keyboard. Record the device, browser, viewport, route and steps when reporting a failure.

### Layout rules

- **Focus zoom.** Use at least 16 CSS px for the computed text size of editable inputs, selects and textareas
  on phones. The compact rows-per-page selector is an exception and stays at the table text size. The overlay's root is 14px, so `1rem` is too small here. Inspect the focused control itself.
  CodeMirror's visible code and line numbers can stay at 13px. Keep browser zoom enabled. See
  [Safari input sizing](https://danburzo.ro/css-safari-zoom-inputs/) and [viewport accessibility](https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/meta/name/viewport).
- **Overflow.** Compare `scrollWidth` with `clientWidth` on the document root, dialog body and the affected card.
  More than one pixel of difference warrants inspection. A parent with `overflow: hidden` can clip controls even
  when the page fits. Let fieldsets and flex or grid children shrink. Wrap long values. Wide data grids and tab
  strips may scroll inside their own containers. See [WCAG reflow guidance](https://www.w3.org/WAI/WCAG22/Understanding/reflow.html).
- **Dialogs.** Check the rendered bounds after opening, scrolling and resizing. Prime can write inline positions.
  Use the dynamic viewport height for the mobile limit and keep scrolling in the body. Verify that the first
  and last fields are reachable, including on confirmation forms with focus rings.
- **Listings.** Use the available table width when hiding secondary columns. Apply the same breakpoint to the
  header and every matching data cell. Keep hidden information accessible through View or expandable details.

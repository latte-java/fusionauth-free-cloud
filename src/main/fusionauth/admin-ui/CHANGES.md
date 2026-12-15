# Changes to FusionAuth's admin UI

What the overlay changes in FusionAuth's admin UI, and why, compared with stock. FusionAuth's bugs come first, since
they're worth reporting upstream, then the look and feel. Add to it when you change the overlay. Fixes to our own
restyle aren't listed. Neither is the restyle from before this file was started, such as the app's font, colors and
cards; the diff below shows it.

To see every line we changed, diff the overlay against stock. The working copy keeps the stock zip after `setup.sh`:

```bash
v=$(cat src/main/fusionauth/admin-ui/VERSION); cd src/main/fusionauth/admin-ui/web && find . -type f ! -name .DS_Store ! -name fusionauth-admin.css | sort | while read -r f; do f=${f#./}; unzip -p "$OLDPWD/.fusionauth/fusionauth-app-$v.zip" "fusionauth-app/web/$f" 2>/dev/null | diff -u --label "stock/$f" --label "overlay/$f" - "$f"; done; cd "$OLDPWD"
```

A file stock doesn't have shows as all new, except the fonts, which print "Binary files ... differ". The stylesheet is left out, because it's built from `src/main/tailwind/admin.css`.

## FusionAuth bugs we fixed

These are in stock 1.72.0 too.

| Bug | Fix | File |
|---|---|---|
| Enter doesn't search Users or Entities in Chrome or Brave with Apple's iCloud Passwords extension. The extension takes the "email, name or username" field for a login and cancels Enter, and the page only searches on a submit | When something cancels Enter in the search field or on the Search button, submit the form | `static/js/admin/AJAXSearchForm.js` |
| Pressing Enter twice quickly on Users leaves the first search's wait overlay behind, and it blocks clicks on the table | Remove the old overlay before starting a search | `static/js/admin/AJAXSearchForm.js` |
| On Login Records, Enter in the user field looks up users, so choosing a user doesn't run the search | Choosing a user submits the form | `static/js/admin/LoginRecordSearch.js` |
| Entities throws on load without Elasticsearch, because the entity type select only exists with the advanced controls | Skip the select when it's missing | `static/js/admin/entity/AdvancedEntitySearch.js` |
| Add Application > Roles: Delete does nothing on a row added with "Add role". The row template lacks the `delete-button` class | Add the class | `templates/admin/application/_macros.ftl` |
| About numbers the nodes from 0 | Number them from 1 | `templates/admin/system/about.ftl` |
| Screen readers announce the First and Last page links as "Previous" and "Next" | Use the First and Last labels | `templates/_utils/search.ftl` |
| A page with pagination above and below its table has two elements with `id="location"` | The label wraps the select, so it needs no id | `templates/_utils/search.ftl` |
| Charts show fractional ticks, such as 0.5 logins | Whole-number ticks | `static/js/ui/ChartTheme.js` |
| The "No results" row of Event Log and Login Records fills one column of three, or of seven | `colspan=3` and `colspan=7` | `templates/admin/system/event-log/index.ftl`, `templates/admin/system/login-record/index.ftl` |
| Inactive Applications shows the Advanced toggle with one tenant, where it reveals nothing | Show it only with more than one tenant | `templates/admin/application/inactive/index.ftl` |
| The 2FA QR code is drawn at 256px in a 192px box, so it spills over the fields below | It's scaled to fit the box | `templates/ajax/user/two-factor/_macros.ftl` |
| A user image that isn't square is squashed into the round avatar in the left nav, the Users table and the family members list | Crop it to fill the circle, with `object-cover` | `templates/_utils/helpers.ftl` |
| On Manage User > Recent logins, Previous and Next never look disabled, since their `disabled` class has no style, and Next on the last page keeps loading empty "No login data" pages | A link that leads nowhere is a dimmed span that can't be clicked, as on the index pages | `templates/ajax/user/recent-logins.ftl` |
| A tab bar leaves room for a horizontal scroll bar under its tabs when they all fit, wherever scroll bars are always shown: Windows, Linux, and macOS with a mouse. It shows on First Time Setup > Next Steps, whose bar has one tab | The bar only scrolls when its tabs don't fit, with `overflow-x-auto` | `templates/_components/controls.ftl` |
| The "Add URL" row under Authorized redirect URLs is cut off as you type, on First Time Setup and on Add and Edit Application. The script sets the list's height without its padding and border, and the list always draws both scroll bars | The list is as tall as its rows, up to its `max-h-60`, and only scrolls past that | `src/main/tailwind/admin.css` |
| "Send test email" does nothing when the click lands on the button's padding rather than its text, and logs a `TypeError`. The script looks for the link above the element that was clicked | Read the address from the button | `static/js/admin/SMTPTestDialog.js` |
| "Send test email" on Edit Tenant > Email wraps onto two lines, because the description beside it takes the width | The button never wraps or shrinks | `templates/_utils/admin-button.ftl`, `templates/admin/tenant/_macros.ftl` |
| Opening a dialog moves the page sideways wherever scroll bars are always shown, because the dialog takes the page's scroll bar away | Keep the scroll bar's room, with `scrollbar-gutter: stable` | `src/main/tailwind/admin.css` |
| A First Time Setup step lights up under the pointer across its whole row, but only its text is a link | The row is the link | `templates/admin/_macros.ftl` |

## Look and feel

Pagination:

- The count is on the left and the page links on the right, followed by the rows per page ("25 per page").
- When there's more than one page, First, Previous, Next and Last are always there, dimmed when they lead nowhere. The window is 7 page links when there are that many pages. So nothing moves from page to page.
- The controls are quiet until the pointer or keyboard focus is in the row. Only the current page has a shape at rest.
- The row sits on stock's band, slate-50 across the card, above the table and, when there's more than one page, below it.
- Manage User > Recent logins has the same row, with the logins shown on the left ("11–20") and Previous and Next on the right. It has no page numbers, since FusionAuth doesn't count a user's logins. Its band is as tall and as far above the table as the index pages', but only as wide as the table, and hangs from the rule under the tab's description. Stock has a bordered button group there.

Tables:

- Headings are small gray capitals over a line, where stock has dark semibold text.
- Rows are 49px, and the name link is dark until hovered. Every table's rows light up under the pointer, not only those built with `tableRow`.
- A row's only action, such as View on the Audit Log, matches the Select button of a row menu.
- The Users table's names match the other tables.
- On API Keys, Name is the first column and Key the second, like the other index pages. Stock puts Key first.
- The Token Exchange Log toggle moved to the last column.

Searching:

- While a search runs, a thin bar runs along the top of the card and the rows turn into pulsing gray bars, after 300ms. This replaces the bouncing-balls image.
- The search field holds its buttons: search on the left, like the search in the header, and clear and Advanced on the right. They replace stock's Search and Reset buttons and its Advanced drawer under the field. The icons are slate-500, which passes WCAG AA. Clearing puts the cursor back in the field.

Charts:

- The bar and line switch is one segmented control.
- A single series has no legend, since it repeated the card title.
- Grid lines are on the value axis only. Bars are solid and at most 28px wide.
- One tooltip covers the whole column and formats the count like the axis.
- Report charts are 3:1, so they fit under their controls.

First Time Setup:

- The page starts with the header of every other page, so its title and description match theirs.
- The steps look like the left nav: left aligned with the mark first, 35px tall and 3.5px apart. Stock right-aligns them 14px apart, which showed as a gap between the rows on hover. A finished step is dimmed, and no longer has the background of the current step.
- The copy is regular weight, like the descriptions on the other forms. Stock's is medium. The note under a field is slate-500.
- The heading, the copy and the fields share one column of 44rem, the width of a form field elsewhere. Stock let the host and port run wider than the security select below them.
- Configure email server is one grid: a wide host beside a short port, the security select across, then two pairs. The rule above the buttons is gone. Below 640px it's one column.
- "Send a test email" is a white button without an icon, here and on Edit Tenant > Email, since it doesn't submit the form. The plane icon is drawn in white, so it can't sit on a white button.
- On Next Steps, the details table starts 32px under its tab, where stock's extra margin made it 46px, and the buttons are 21px under the copy, as on the other steps. Stock pulled them up to 10px.
- Below 768px the steps sit above the form.

Elsewhere:

- The copy icon on an id shows on row hover or focus. A click shows a green check and a "Copied!" bubble, announced to screen readers.
- Toggled sections no longer get a tinted box, which only some of them had.
- The left nav has no logo unless one is set in System > UI, so it starts with the account menu. A logo that is set is 28px tall and left aligned, above the account menu.
- The magnifier in the header search is a button, like the one on the index pages, so a click searches.
- Left nav items are 35px, like our form fields.
- Menu items in a row's Select menu match the button's color.
- Tooltips are narrower and left aligned.
- Rendered text blocks, such as a message template's preview, are slate-50.
- The dashboard has the brand band behind its figures, and its IP addresses use the body font. While First Time Setup shows, only its panel has the pattern.
- Entity Types puts its description in the page header, like the other pages.
- Theme template links are 12.25px, like the form labels. Stock's are 10.5px.
- Password rules on a form are no longer red before anything is typed.
- The message template view shows the template's type.
- A field that holds several values, such as an application's redirect URLs, is 35px tall like the other fields. Our own 35px rule for fields had made it 46px.
- With the left nav collapsed, the menu button, the line beside it and the search are 10.5px apart. They were 21px apart, as far as the button is from the edge.

Wording, in `messages/`:

- The Reactor page heading says "Plan & Features", matching its menu item and breadcrumb.
- "Not retrievable" rather than "Not Retrievable" on API keys.
- The Identity Providers description is shorter and no longer names the "Add Apple" button.
- `results-per-page-option` is new, for "25 per page".

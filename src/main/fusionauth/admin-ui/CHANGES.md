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

Wording, in `messages/`:

- The Reactor page heading says "Plan & Features", matching its menu item and breadcrumb.
- "Not retrievable" rather than "Not Retrievable" on API keys.
- The Identity Providers description is shorter and no longer names the "Add Apple" button.
- `results-per-page-option` is new, for "25 per page".

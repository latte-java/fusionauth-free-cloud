# Changes to FusionAuth's admin UI

What the overlay changes in FusionAuth's admin UI, and why. FusionAuth's bugs come first, since they're worth reporting
upstream, then bugs in our restyle, then the look and feel. Add to it when you change the overlay.

To see every line we changed, diff the overlay against stock. The working copy keeps the stock zip after `setup.sh`:

```bash
v=$(cat src/main/fusionauth/admin-ui/VERSION); cd src/main/fusionauth/admin-ui/web && find . -type f ! -name .DS_Store ! -name fusionauth-admin.css | sort | while read -r f; do f=${f#./}; unzip -p "$OLDPWD/.fusionauth/fusionauth-app-$v.zip" "fusionauth-app/web/$f" 2>/dev/null | diff -u --label "stock/$f" --label "overlay/$f" - "$f"; done; cd "$OLDPWD"
```

A file stock doesn't have shows as all new. The stylesheet is left out, because it's built from `src/main/tailwind/admin.css`.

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
| Event Log's "No results" row fills one column of three | `colspan=3` | `templates/admin/system/event-log/index.ftl` |
| Inactive Applications shows the Advanced toggle with one tenant, where it reveals nothing | Show it only with more than one tenant | `templates/admin/application/inactive/index.ftl` |
| A user image that isn't square is squashed into the round avatar in the left nav, the Users table and the family members list | Crop it to fill the circle, with `object-cover` | `templates/_utils/helpers.ftl` |

## Bugs in our restyle we fixed

| Bug | Fix | Where |
|---|---|---|
| Browsers keep the stylesheet and scripts for a week under `?version=<FusionAuth version>`. After a new overlay ships on the same FusionAuth version, admins could get new templates with the old stylesheet and scripts | `collect.sh` writes a hash of the overlay's static files into `admin.ftl`, which adds it to their addresses | `collect.sh`, `lib.sh`, `templates/_layouts/admin.ftl` |
| Clearing a search with the × in the field lost the cursor, because the button hides itself once the field is empty | The cursor goes back to the field | `static/js/admin/AJAXSearchForm.js` |
| Fields revealed by a toggle, such as Add User's passwords, were 902px wide instead of the 616px of every other field | The width cap covers them | `admin.css` |
| Add User's Languages field was wider than the other fields | Removed the multi-select's own width | `admin.css` |
| Labels from `controlLabel` and `checkboxGroup` were 10.5px against 12.25px for the rest | Same size as the rest | `templates/_utils/wrappers.ftl`, `templates/_components/controls.ftl` |
| Table headers with a sort arrow were taller than those without | Even header heights | `admin.css` |
| The Regenerate button by a client secret had its arrow icon cut off | The button is text only, like the other buttons in a form | `admin.css` |
| The 2FA QR code didn't fill its box | It fills it | `templates/ajax/user/two-factor/_macros.ftl` |
| An empty list moved its table down, because it had no pagination row | The row above the table always shows | `templates/_utils/form.ftl`, `templates/admin/email/template/index.ftl` |

## Look and feel

Pagination:

- The count is on the left and the page links on the right, followed by the rows per page ("25 per page").
- First, Previous, Next and Last are always there, dimmed when they lead nowhere. The window is always 7 page links. So nothing moves from page to page.
- The controls are quiet until the pointer or keyboard focus is in the row. Only the current page has a shape at rest.
- The row sits on stock's band, slate-50 across the card, above the table and, when there's more than one page, below it.

Tables:

- Headings are small gray capitals over a line, with no band.
- Rows are 49px, light up under the pointer, and the name link is dark until hovered.
- A row with only a View action shows one button rather than a menu.
- The Users table's names match the other tables.
- The Token Exchange Log toggle moved to the last column.

Searching:

- While a search runs, a thin bar runs along the top of the card and the rows turn into pulsing gray bars, after 300ms. This replaces the bouncing-balls image.
- The search, Advanced and clear icons are slate-500, which passes WCAG AA. They were slate-400.

Charts:

- The bar and line switch is one segmented control.
- A single series has no legend, since it repeated the card title.
- Grid lines are on the value axis only. Bars are solid and at most 28px wide.
- One tooltip covers the whole column and formats the count like the axis.
- Report charts are 3:1, so they fit under their controls.

Elsewhere:

- The copy icon on an id shows on row hover or focus. A click shows a green check and a "Copied!" bubble, announced to screen readers.
- Toggled sections no longer get a tinted box, which only some of them had.
- Left nav items are 35px, like stock and our form fields.
- Menu items in a split button match the button's color.
- Tooltips are narrower and left aligned.
- Property panels and code blocks are slate-50.
- The dashboard has the brand band, and its IP addresses use the body font.
- Entity Types puts its description in the page header, like the other pages.
- Theme template links are 14px, like the rest of the menu.
- Password rules on a form are no longer red before anything is typed.
- The message template view shows the template's type.

Wording, in `messages/`:

- The Reactor page heading says "Plan & Features", matching its menu item and breadcrumb.
- "Not retrievable" rather than "Not Retrievable" on API keys.
- The Identity Providers description is shorter and no longer names the "Add Apple" button.
- `results-per-page-option` is new, for "25 per page".

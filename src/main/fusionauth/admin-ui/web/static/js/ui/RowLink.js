/*
 * FusionAuth Free Cloud: makes the name cell of each listing row a link to the row's Edit action.
 *
 * The Edit item of the row menu carries data-row-edit (see actionMenuItem in admin-button.ftl). The name cell is the
 * one under the heading whose data-key is "name". When there is no such heading, it is the first cell that has no
 * control of its own.
 */
(function() {
  'use strict';

  var UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
  var CONTROLS = 'a, button, input, select, textarea, label, el-dropdown';

  function nameCell(row, edit) {
    var cells = Array.prototype.slice.call(row.children);
    var table = row.closest('table');
    var heads = table ? table.querySelectorAll('thead tr:last-child > th') : [];
    if (heads.length === cells.length) {
      for (var i = 0; i < heads.length; i++) {
        if (heads[i].getAttribute('data-key') === 'name' && !cells[i].contains(edit)) {
          return cells[i];
        }
      }
    }

    for (var j = 0; j < cells.length; j++) {
      if (!cells[j].contains(edit) && cells[j].querySelector(CONTROLS) === null && cells[j].textContent.trim() !== '' && !UUID.test(cells[j].textContent.trim())) {
        return cells[j];
      }
    }

    return null;
  }

  function link(edit) {
    var row = edit.closest('tr');
    if (row === null || row.hasAttribute('data-row-linked')) {
      return;
    }

    row.setAttribute('data-row-linked', 'true');
    var cell = nameCell(row, edit);
    if (cell === null || cell.querySelector(CONTROLS) !== null) {
      return;
    }

    // The link comes from the form.link macro, so it looks like every other link.
    var template = document.getElementById('row-link-template');
    var a = template ? template.content.querySelector('a').cloneNode(false) : document.createElement('a');
    a.href = edit.getAttribute('href');
    a.classList.add('fa-row-link');
    while (cell.firstChild) {
      a.appendChild(cell.firstChild);
    }
    cell.appendChild(a);

    // Edit actions that open a dialog are handled by the menu item, so pass the click on to it.
    if (edit.hasAttribute('data-ajax-form') || edit.hasAttribute('data-ajax-view')) {
      a.addEventListener('click', function(event) {
        event.preventDefault();
        edit.click();
      });
    }
  }

  function scan(root) {
    if (root.querySelectorAll) {
      root.querySelectorAll('td a[data-row-edit]').forEach(link);
    }
  }

  document.addEventListener('DOMContentLoaded', function() {
    scan(document);

    // Search results and dialogs add rows after the page loads.
    new MutationObserver(function(mutations) {
      mutations.forEach(function(mutation) {
        mutation.addedNodes.forEach(scan);
      });
    }).observe(document.body, {childList: true, subtree: true});
  });
})();

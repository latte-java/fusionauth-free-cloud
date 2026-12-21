/*
 * Add copy controls to ID cells and link names to enabled Edit actions.
 * Both use the templates in admin.ftl and apply to rows loaded by AJAX.
 */
(function() {
  'use strict';

  var UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
  var CONTROLS = 'a, button, input, select, textarea, label, el-dropdown, [data-widget="copy-button"]';
  var counter = 0;

  function headers(element) {
    var table = element.closest('table');
    return table ? table.querySelectorAll('thead tr:last-child > th') : [];
  }

  function inIdColumn(cell) {
    var heads = headers(cell);
    if (heads.length !== cell.parentNode.children.length) {
      return false;
    }

    var key = heads[cell.cellIndex].getAttribute('data-key') || '';
    return key === 'id' || /\.id$/.test(key);
  }

  function addCopyButton(cell) {
    if (cell.hasAttribute('data-copy-id')) {
      return;
    }

    var text = cell.textContent.trim();
    if (text.length < 2 || cell.querySelector(CONTROLS) !== null) {
      return;
    }

    if (!UUID.test(text) && !(/^\S+$/.test(text) && inIdColumn(cell))) {
      return;
    }

    var template = document.getElementById('copy-icon-template');
    if (template === null) {
      return;
    }

    cell.setAttribute('data-copy-id', 'true');
    var value = document.createElement('span');
    value.id = 'copy-id-' + (++counter);
    while (cell.firstChild) {
      value.appendChild(cell.firstChild);
    }

    var icon = template.content.querySelector('[data-widget="copy-button"]').cloneNode(true);
    icon.setAttribute('data-copy-source', value.id);

    var wrapper = document.createElement('span');
    wrapper.className = 'fa-copy-id';
    wrapper.appendChild(value);
    wrapper.appendChild(icon);
    cell.appendChild(wrapper);
  }

  function nameCell(row, edit) {
    var cells = Array.prototype.slice.call(row.children);
    var heads = headers(row);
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

  function addEditLink(edit) {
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

  // The copy icon is not a real button, so make Enter and Space work on it.
  document.addEventListener('keydown', function(event) {
    if ((event.key === 'Enter' || event.key === ' ') && event.target.matches && event.target.matches('i[role="button"][data-widget="copy-button"]')) {
      event.preventDefault();
      event.target.click();
    }
  });

  // FusionAuth's script shows a copy only by turning the icon into a check. Say "Copied" to screen readers as well, when
  // the check appears. This covers every copy icon, not only those in tables.
  var status = null;
  document.addEventListener('click', function(event) {
    var button = event.target.closest ? event.target.closest('[data-widget="copy-button"]') : null;
    if (button === null) {
      return;
    }

    var observer = new MutationObserver(function() {
      if (!button.classList.contains('fa-check')) {
        return;
      }

      observer.disconnect();
      if (status === null) {
        status = document.createElement('span');
        status.className = 'sr-only';
        status.setAttribute('role', 'status');
        document.body.appendChild(status);
      }

      status.textContent = button.getAttribute('data-tooltip-value') || '';
      setTimeout(function() {
        status.textContent = '';
      }, 1000);
    });
    observer.observe(button, {attributes: true, attributeFilter: ['class']});
    setTimeout(function() {
      observer.disconnect();
    }, 2000);
  });

  function visit(root, selector, callback) {
    if (root.matches(selector)) {
      callback(root);
    }
    root.querySelectorAll(selector).forEach(callback);
  }

  function scan(root) {
    if (root.nodeType === Node.ELEMENT_NODE) {
      // Add copy controls first so a fallback Edit link never wraps one.
      visit(root, 'tbody td', addCopyButton);
      visit(root, 'td a[data-row-edit]', addEditLink);
    }
  }

  document.addEventListener('DOMContentLoaded', function() {
    scan(document.body);
    new MutationObserver(function(mutations) {
      mutations.forEach(function(mutation) {
        mutation.addedNodes.forEach(scan);
      });
    }).observe(document.body, {childList: true, subtree: true});
  });
})();

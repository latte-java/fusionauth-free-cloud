/*
 * FusionAuth Free Cloud: adds a copy icon to every id cell in a table.
 *
 * A cell is an id cell when it sits under a heading whose data-key is "id" (or ends in ".id"), or when its whole text
 * is a UUID. The icon comes from the details.copyIcon macro (see the copy-icon-template in admin.ftl) and the copy
 * itself is done by CopyToClipboard.js.
 */
(function() {
  'use strict';

  var UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
  var CONTROLS = 'a, button, input, select, textarea, label, el-dropdown, [data-widget="copy-button"]';
  var counter = 0;

  function inIdColumn(cell) {
    var table = cell.closest('table');
    var heads = table ? table.querySelectorAll('thead tr:last-child > th') : [];
    if (heads.length !== cell.parentNode.children.length) {
      return false;
    }

    var key = heads[cell.cellIndex].getAttribute('data-key') || '';
    return key === 'id' || /\.id$/.test(key);
  }

  function decorate(cell) {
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

  function scan(root) {
    if (root.nodeType !== 1) {
      return;
    }

    if (root.matches('tbody td')) {
      decorate(root);
    }

    root.querySelectorAll('tbody td').forEach(decorate);
  }

  // The copy icon is not a real button, so make Enter and Space work on it.
  document.addEventListener('keydown', function(event) {
    if ((event.key === 'Enter' || event.key === ' ') && event.target.matches && event.target.matches('.fa-copy-id [data-widget="copy-button"]')) {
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

  document.addEventListener('DOMContentLoaded', function() {
    scan(document.body);

    // Search results and dialogs add rows after the page loads.
    new MutationObserver(function(mutations) {
      mutations.forEach(function(mutation) {
        mutation.addedNodes.forEach(scan);
      });
    }).observe(document.body, {childList: true, subtree: true});
  });
})();

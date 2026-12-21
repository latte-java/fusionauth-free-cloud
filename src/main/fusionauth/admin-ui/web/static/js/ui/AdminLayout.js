/* Run as soon as the sidebar is parsed. Main.js normally waits for DOMContentLoaded. */
(function() {
  'use strict';

  const sidebar = document.querySelector('.app-sidebar:not(dialog *)');
  if (sidebar) {
    // Restore the expanded folders before scrolling so the saved offset fits.
    const expanded = (sessionStorage.getItem('nav.expanded') || '').split(' ');
    for (const folder of sidebar.querySelectorAll('el-disclosure')) {
      if (expanded.includes(folder.id)) {
        folder.hidden = false;
        folder.setAttribute('open', '');
      }
    }
    scrollMenuItemToVisible();
    window.addEventListener('pagehide', () => {
      if (sidebar.offsetWidth) {
        const open = sidebar.querySelectorAll('el-disclosure[open]');
        sessionStorage.setItem('nav.expanded', Array.from(open, folder => folder.id).join(' '));
      }
    });
  }

  // A tap can synthesize mouseenter and then dismiss the popover before click.
  // Remember the initial state, but only toggle on a completed tap, never a scroll.
  let tap;
  document.addEventListener('pointerdown', event => {
    tap = null;
    if (event.pointerType !== 'touch' && event.pointerType !== 'pen') {
      return;
    }

    const trigger = event.target.closest('svg.tooltip-icon[popovertarget]');
    const tip = trigger && document.getElementById(trigger.getAttribute('popovertarget'));
    if (tip?.matches('fa-tooltip')) {
      tap = {trigger, tip, open: !tip.matches(':popover-open')};
    }
  }, true);

  document.addEventListener('click', event => {
    if (tap && tap.trigger.contains(event.target)) {
      tap.tip.togglePopover(tap.open);
    }
    tap = null;
  }, true);

  // The popover can flip or shift at a viewport edge. Aim the arrow at the trigger after
  // FusionAuth positions it, and again whenever the position changes while it is open.
  document.addEventListener('toggle', event => {
    const tip = event.target;
    if (event.newState !== 'open' || !tip.matches('fa-tooltip')) {
      return;
    }

    const selector = `[popovertarget="${CSS.escape(tip.id)}"]`;
    const trigger = document.querySelector(selector + ':hover') || document.querySelector(selector);
    if (!trigger) {
      return;
    }

    const bubble = tip.firstElementChild;
    function pointAtTrigger() {
      const target = trigger.getBoundingClientRect();
      const box = bubble.getBoundingClientRect();
      bubble.style.setProperty('--arrow-x', (target.left + target.width / 2 - box.left) + 'px');
      bubble.style.setProperty('--arrow-y', box.top > target.top ? '0%' : '100%');
    }

    pointAtTrigger();
    const observer = new MutationObserver(pointAtTrigger);
    observer.observe(tip, {attributes: true, attributeFilter: ['style']});
    // FusionAuth closes on mouseleave. Give the pointer time to cross the gap to the text.
    const listeners = new AbortController();
    const {signal} = listeners;
    let timer;
    function scheduleClose() {
      clearTimeout(timer);
      timer = setTimeout(() => {
        if (!trigger.matches(':hover') && !tip.matches(':hover')) {
          tip.hidePopover();
        }
      }, 350);
    }

    trigger.addEventListener('mouseleave', event => {
      event.stopImmediatePropagation();
      scheduleClose();
    }, {capture: true, signal});
    tip.addEventListener('mouseleave', scheduleClose, {signal});
    tip.addEventListener('beforetoggle', () => {
      clearTimeout(timer);
      listeners.abort();
      observer.disconnect();
    }, {once: true});
  }, true);

  // Prime locks body scrolling when a dialog opens. Only replace a scrollbar that was actually needed.
  const root = document.documentElement;
  new MutationObserver(() => {
    const locked = document.body.style.overflow === 'hidden';
    root.style.scrollbarGutter = locked && root.scrollHeight > root.clientHeight ? 'stable' : '';
  }).observe(document.body, {attributes: true, attributeFilter: ['style']});

  // Prime dialogs share the document selection with the page behind them.
  document.addEventListener('keydown', event => {
    if (event.defaultPrevented || !(event.ctrlKey || event.metaKey) || event.altKey || event.shiftKey ||
        event.key.toLowerCase() !== 'a') {
      return;
    }

    const dialog = Array.from(document.querySelectorAll('.prime-dialog.open')).pop();
    if (!dialog || (dialog.contains(event.target) &&
        (event.target.matches('input, textarea, select') || event.target.isContentEditable))) {
      return;
    }

    event.preventDefault();
    window.getSelection().selectAllChildren(dialog);
  });
})();

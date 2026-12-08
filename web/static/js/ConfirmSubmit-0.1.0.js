// Confirm submit — a form with a data-confirm message asks the user to confirm before it is submitted.

class ConfirmSubmit {
  static SELECTOR = 'form[data-confirm]';

  static attach() {
    document.addEventListener('submit', (e) => {
      const form = e.target.closest(ConfirmSubmit.SELECTOR);
      if (!form) return;
      if (!window.confirm(form.getAttribute('data-confirm'))) {
        e.preventDefault();
      }
    });
  }
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', () => ConfirmSubmit.attach());
} else {
  ConfirmSubmit.attach();
}

// Copy buttons — clicking copies the data-copy value to the clipboard and shows a check mark for a moment.

class CopyButton {
  static SELECTOR = 'button[data-copy]';
  static REVERT_MS = 1200;

  static attach() {
    document.addEventListener('click', (e) => {
      const btn = e.target.closest(CopyButton.SELECTOR);
      if (!btn) return;
      CopyButton.copy(btn);
    });
  }

  static async copy(btn) {
    const text = btn.getAttribute('data-copy') || '';
    try {
      await navigator.clipboard?.writeText(text);
    } catch (e) {
    }

    const icon = btn.querySelector('i');
    if (!icon) return;
    const previous = icon.className;
    icon.className = 'fas fa-check';
    setTimeout(() => {
      icon.className = previous;
    }, CopyButton.REVERT_MS);
  }
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', () => CopyButton.attach());
} else {
  CopyButton.attach();
}

// Layout flip — swaps the form and the branding panel of the split layout, and keeps the choice in the browser.
// The FusionAuth theme has the same control. It is served from another origin, so it keeps its own copy of the choice.

class LayoutFlip {
  static ATTRIBUTE = 'data-fafc-flip';
  static KEY = 'fusionauth-free-cloud-login-flip';
  static SELECTOR = '#fafc-flip-button';

  // Runs while the head loads, so a flipped layout does not show the default order first.
  static apply() {
    try {
      if (window.localStorage.getItem(LayoutFlip.KEY) === 'true') {
        document.documentElement.setAttribute(LayoutFlip.ATTRIBUTE, 'true');
      }
    } catch (e) {
      // Storage is blocked. The default order is used.
    }
  }

  static attach() {
    const root = document.documentElement;
    const button = document.querySelector(LayoutFlip.SELECTOR);
    if (!button) return;

    button.setAttribute('aria-pressed', root.getAttribute(LayoutFlip.ATTRIBUTE) === 'true' ? 'true' : 'false');
    button.addEventListener('click', () => {
      const flipped = root.getAttribute(LayoutFlip.ATTRIBUTE) !== 'true';
      if (flipped) {
        root.setAttribute(LayoutFlip.ATTRIBUTE, 'true');
      } else {
        root.removeAttribute(LayoutFlip.ATTRIBUTE);
      }

      button.setAttribute('aria-pressed', flipped ? 'true' : 'false');
      try {
        window.localStorage.setItem(LayoutFlip.KEY, flipped ? 'true' : 'false');
      } catch (e) {
        // Storage is blocked. The choice lasts until the page is left.
      }
    });
  }
}

LayoutFlip.apply();
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', () => LayoutFlip.attach());
} else {
  LayoutFlip.attach();
}

// Side navigation — expands the sub-menus and opens and closes the navigation on small screens.

class Navigation {
  static OPEN_CLASS = 'h-[calc(100vh-60px)]';
  static TRANSITION_MS = 500;

  static attach() {
    document.querySelectorAll('[data-widget="sub-menu"]').forEach((item) => {
      item.querySelector('[data-widget="sub-menu-button"]').addEventListener('click', (e) => {
        e.preventDefault();
        item.querySelector('ul').classList.toggle('hidden');
        item.querySelector('.fa-caret-right').classList.toggle('rotate-90');
      });
    });

    const nav = document.getElementById('nav');
    const button = document.getElementById('mobile-nav-button');
    if (!nav || !button) return;
    button.addEventListener('click', (e) => {
      e.preventDefault();
      Navigation.toggle(nav, button);
    });
  }

  static toggle(nav, button) {
    if (nav.classList.contains(Navigation.OPEN_CLASS)) {
      nav.classList.add('overflow-hidden', 'h-0');
      nav.classList.remove(Navigation.OPEN_CLASS);
      button.classList.remove('bg-gray-500');
      document.body.classList.remove('overflow-hidden');
      setTimeout(() => {
        nav.style.top = '0px';
      }, Navigation.TRANSITION_MS);
    } else {
      nav.style.top = (document.documentElement.scrollTop + 60) + 'px';
      button.classList.add('bg-gray-500');
      nav.classList.remove('h-0');
      nav.classList.add(Navigation.OPEN_CLASS);
      document.body.classList.add('overflow-hidden');
      setTimeout(() => {
        nav.classList.remove('overflow-hidden');
      }, Navigation.TRANSITION_MS);
    }
  }
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', () => Navigation.attach());
} else {
  Navigation.attach();
}

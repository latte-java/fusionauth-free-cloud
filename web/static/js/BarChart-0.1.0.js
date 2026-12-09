// Bar charts — gives each bar its length. A bar states it as a percent in data-bar-width or data-bar-height, because
// the content security policy of the app does not let a page set a style in its HTML.

class BarChart {
  static attach() {
    document.querySelectorAll('[data-bar-width]').forEach((bar) => {
      bar.style.width = bar.getAttribute('data-bar-width') + '%';
    });
    document.querySelectorAll('[data-bar-height]').forEach((bar) => {
      bar.style.height = bar.getAttribute('data-bar-height') + '%';
    });
  }
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', () => BarChart.attach());
} else {
  BarChart.attach();
}

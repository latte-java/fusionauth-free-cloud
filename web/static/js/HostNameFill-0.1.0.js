// Host name fill — as the user types the organization name, fills in the host name with the lowercase name, a dash
// in place of each space, and no characters that a DNS name can't have. It stops once the user types a different host
// name.

class HostNameFill {
  static SELECTOR = 'input[data-fill-from]';

  static attach() {
    document.querySelectorAll(HostNameFill.SELECTOR).forEach((target) => {
      const source = document.getElementById(target.getAttribute('data-fill-from'));
      if (source) new HostNameFill(source, target);
    });
  }

  constructor(source, target) {
    this.source = source;
    this.target = target;
    this.sync();
    source.addEventListener('input', () => this.fill());
    target.addEventListener('input', () => this.sync());
  }

  // Filling stays on only while the host name still matches the organization name.
  sync() {
    this.filling = this.target.value === this.convert();
  }

  fill() {
    if (this.filling) this.target.value = this.convert();
  }

  convert() {
    let value = this.source.value.toLowerCase().replace(/\s+/g, '-').replace(/[^a-z0-9-]/g, '');
    const max = this.target.maxLength;
    if (max > 0) value = value.substring(0, max);
    // A DNS name can't start or end with a dash.
    return value.replace(/^-+|-+$/g, '');
  }
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', () => HostNameFill.attach());
} else {
  HostNameFill.attach();
}

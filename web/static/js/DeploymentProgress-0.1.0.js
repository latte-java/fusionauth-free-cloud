// Deployment progress — polls the deployment status, updates the list of steps, and goes to the account home page
// when the deployment is done.

class DeploymentProgress {
  static SELECTOR = '[data-widget="deployment-progress"]';
  static POLL_MS = 2000;
  static DONE_DELAY_MS = 1200;
  // The same classes that the server renders. See DeploymentView.StepStatus.
  static STATUSES = {
    active: {className: 'is-active', icon: 'far fa-fw fa-circle-notch fa-spin'},
    done: {className: 'is-done', icon: 'fas fa-fw fa-circle-check'},
    pending: {className: 'is-pending', icon: 'far fa-fw fa-circle'}
  };

  static attach() {
    const list = document.querySelector(DeploymentProgress.SELECTOR);
    if (!list) return;
    new DeploymentProgress(list).schedule();
  }

  constructor(list) {
    this.list = list;
    this.steps = Array.from(list.querySelectorAll('li[data-state]'));
    this.statusURL = list.getAttribute('data-status-url');
    this.doneURL = list.getAttribute('data-done-url');
  }

  schedule() {
    setTimeout(() => this.poll(), DeploymentProgress.POLL_MS);
  }

  async poll() {
    try {
      const response = await fetch(this.statusURL, {cache: 'no-store', redirect: 'manual'});

      // A redirect means the login has expired. Reloading the page sends the user through login and back here.
      if (response.type === 'opaqueredirect') {
        window.location.reload();
        return;
      }

      if (response.ok) {
        const status = await response.json();
        if (this.render(status.state)) {
          setTimeout(() => {
            window.location.href = this.doneURL;
          }, DeploymentProgress.DONE_DELAY_MS);
          return;
        }
      }
    } catch (e) {
      // The network or the server failed. Keep the steps as they are and try again.
    }

    this.schedule();
  }

  // Updates the steps for the given state. Returns true if the deployment is done.
  render(state) {
    const current = this.steps.findIndex((step) => step.getAttribute('data-state') === state);
    if (current === -1) return false;

    const done = current === this.steps.length - 1;
    this.steps.forEach((step, index) => {
      const name = done || index < current ? 'done' : index === current ? 'active' : 'pending';
      const status = DeploymentProgress.STATUSES[name];
      step.className = status.className;
      step.querySelector('i').className = status.icon;
    });

    return done;
  }
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', () => DeploymentProgress.attach());
} else {
  DeploymentProgress.attach();
}

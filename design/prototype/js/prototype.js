/*
 * FusionAuth Free Cloud clickable prototype.
 *
 * Nothing here talks to a server. State is kept in localStorage so the pages can hand the email and
 * cloud id to each other. The password is never stored.
 */
(function() {
  'use strict';

  var DOMAIN = 'fusionauth-free.cloud';
  var STORE_KEY = 'fusionauth-free-cloud-prototype';
  var DEFAULTS = {email: 'you@example.com', cloudId: 'acme'};

  // Login page layouts. Kept under its own key so "Restart prototype" does not reset the choice.
  var LAYOUT_KEY = 'fusionauth-free-cloud-prototype-login-layout';
  var LAYOUTS = [
    {id: 'card', label: 'Card', title: 'Centered card (production)'},
    {id: 'split-50', label: '50 / 50', title: 'Branding 50%, login 50%'},
    {id: 'split-40', label: '40 / 60', title: 'Branding 40%, login 60%'},
    {id: 'split-60', label: '60 / 40', title: 'Branding 60%, login 40%'}
  ];

  function readLayout() {
    var id = new URLSearchParams(window.location.search).get('layout');
    if (!id) {
      try {
        id = window.localStorage.getItem(LAYOUT_KEY);
      } catch (e) {
        // Ignore
      }
    }
    return LAYOUTS.some(function(layout) {
      return layout.id === id;
    }) ? id : 'card';
  }

  function applyLayout(id) {
    document.documentElement.setAttribute('data-login-layout', id);
  }

  // Flipped puts the form on the left of a split layout. ?flip=1 or ?flip=0 overrides the stored choice.
  var FLIP_KEY = 'fusionauth-free-cloud-prototype-login-flip';

  function readFlip() {
    var flip = new URLSearchParams(window.location.search).get('flip');
    if (flip === null) {
      try {
        flip = window.localStorage.getItem(FLIP_KEY);
      } catch (e) {
        // Ignore
      }
    }
    return flip === '1' || flip === 'true';
  }

  function applyFlip(flipped) {
    document.documentElement.setAttribute('data-login-flip', flipped ? 'true' : 'false');
  }

  // Primary button color in the split layouts. ?accent=orange or ?accent=purple overrides the stored choice.
  var ACCENT_KEY = 'fusionauth-free-cloud-prototype-login-accent';

  function readAccent() {
    var accent = new URLSearchParams(window.location.search).get('accent');
    if (!accent) {
      try {
        accent = window.localStorage.getItem(ACCENT_KEY);
      } catch (e) {
        // Ignore
      }
    }
    return accent === 'orange' ? 'orange' : 'purple';
  }

  function applyAccent(accent) {
    document.documentElement.setAttribute('data-login-accent', accent);
  }

  // Set before the body renders so the page does not flash the card layout first.
  applyLayout(readLayout());
  applyFlip(readFlip());
  applyAccent(readAccent());

  // Cloud ids that the mock availability check reports as taken.
  var TAKEN = ['account', 'admin', 'api', 'app', 'auth', 'cloud', 'demo', 'fusionauth', 'login', 'test', 'www'];
  var FREE_EMAIL_DOMAINS = ['gmail', 'googlemail', 'yahoo', 'hotmail', 'outlook', 'icloud', 'me', 'aol', 'proton', 'protonmail', 'live', 'msn'];

  // ---------- State ----------

  var store = {
    read: function() {
      try {
        return JSON.parse(window.localStorage.getItem(STORE_KEY)) || {};
      } catch (e) {
        return {};
      }
    },
    write: function(patch) {
      var state = this.read();
      Object.keys(patch).forEach(function(key) {
        state[key] = patch[key];
      });
      try {
        window.localStorage.setItem(STORE_KEY, JSON.stringify(state));
      } catch (e) {
        // Storage can be blocked for file:// pages. The query string covers the cloud id in that case.
      }
      return state;
    },
    clear: function() {
      try {
        window.localStorage.removeItem(STORE_KEY);
      } catch (e) {
        // Ignore
      }
    }
  };

  function currentState() {
    var state = store.read();
    var params = new URLSearchParams(window.location.search);
    return {
      email: state.email || DEFAULTS.email,
      cloudId: params.get('cloudId') || state.cloudId || DEFAULTS.cloudId,
      createdAt: state.createdAt || new Date().toISOString()
    };
  }

  // ---------- Helpers ----------

  function $(selector, root) {
    return (root || document).querySelector(selector);
  }

  function $all(selector, root) {
    return Array.prototype.slice.call((root || document).querySelectorAll(selector));
  }

  function hostFor(cloudId) {
    return cloudId + '.' + DOMAIN;
  }

  var toastTimer = null;

  function toast(message) {
    var element = $('.toast');
    if (!element) {
      element = document.createElement('div');
      element.className = 'toast';
      element.setAttribute('role', 'status');
      document.body.appendChild(element);
    }

    element.textContent = message;
    element.classList.add('is-visible');
    window.clearTimeout(toastTimer);
    toastTimer = window.setTimeout(function() {
      element.classList.remove('is-visible');
    }, 2200);
  }

  function setFieldError(input, message) {
    var field = input.closest('[data-field]');
    var error = $('[data-error-for="' + input.id + '"]');
    var bad = Boolean(message);

    field.classList.toggle('border-gray-300', !bad);
    field.classList.toggle('focus-within:border-indigo-500', !bad);
    field.classList.toggle('focus-within:ring-indigo-500', !bad);
    field.classList.toggle('border-red-500', bad);
    field.classList.toggle('focus-within:border-red-500', bad);
    field.classList.toggle('focus-within:ring-red-500', bad);
    input.setAttribute('aria-invalid', bad ? 'true' : 'false');

    if (error) {
      error.textContent = message || '';
    }
  }

  function validateEmail(value) {
    if (!value) {
      return 'Email is required.';
    }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value)) {
      return 'Enter a valid email address.';
    }
    return '';
  }

  function validateCloudId(value) {
    if (!value) {
      return 'Enter a cloud id.';
    }
    if (!/^[a-z0-9-]+$/.test(value)) {
      return 'Use only lowercase letters, numbers, and hyphens.';
    }
    if (!/^[a-z]/.test(value)) {
      return 'Start with a letter.';
    }
    if (/-$/.test(value)) {
      return 'End with a letter or number.';
    }
    if (value.length < 3) {
      return 'Use at least 3 characters.';
    }
    if (value.length > 30) {
      return 'Use 30 characters or fewer.';
    }
    return '';
  }

  function cleanCloudId(value) {
    return value.toLowerCase().replace(/[\s_.]+/g, '-').replace(/[^a-z0-9-]/g, '').replace(/-{2,}/g, '-').slice(0, 30);
  }

  function suggestCloudId(email) {
    var parts = (email || '').split('@');
    if (parts.length !== 2) {
      return '';
    }

    var company = parts[1].split('.')[0];
    var base = FREE_EMAIL_DOMAINS.indexOf(company) === -1 ? company : parts[0];
    var id = cleanCloudId(base).replace(/^[^a-z]+/, '').replace(/-+$/, '');
    return validateCloudId(id) === '' && TAKEN.indexOf(id) === -1 ? id : '';
  }

  // ---------- Widgets shared by all pages ----------

  function initPasswordToggles() {
    $all('[data-widget="show-password-toggle"]').forEach(function(button) {
      button.addEventListener('click', function() {
        var input = document.getElementById(button.dataset.visibilityTarget);
        input.type = input.type === 'password' ? 'text' : 'password';
        $all('[data-password-icon]', button).forEach(function(icon) {
          icon.classList.toggle('hidden');
        });
      });
    });
  }

  function initStubs() {
    document.addEventListener('click', function(event) {
      var stub = event.target.closest('[data-stub]');
      if (stub) {
        event.preventDefault();
        toast(stub.dataset.stub || 'Not part of this prototype');
      }
    });
  }

  // ---------- Step 1: email and password ----------

  function initRegister() {
    var form = $('#register-form');
    var email = $('#user_email');
    var password = $('#user_password');
    var lengthCheck = $('#password-length-check');
    var min = 12;
    var max = 256;

    email.value = store.read().email || '';

    function passwordOk() {
      return password.value.length >= min && password.value.length <= max;
    }

    function renderPasswordRule() {
      var ok = passwordOk();
      lengthCheck.className = ok
          ? 'fas fa-fw fa-check -mt-1 text-green-600 text-xl'
          : 'far fa-fw fa-circle-small -mt-1 text-gray-700 text-xl';
    }

    password.addEventListener('input', function() {
      renderPasswordRule();
      if (passwordOk()) {
        setFieldError(password, '');
      }
    });

    email.addEventListener('input', function() {
      if (validateEmail(email.value.trim()) === '') {
        setFieldError(email, '');
      }
    });

    form.addEventListener('submit', function(event) {
      event.preventDefault();

      var emailError = validateEmail(email.value.trim());
      var passwordError = passwordOk() ? '' : 'Password must be between ' + min + ' and ' + max + ' characters.';
      setFieldError(email, emailError);
      setFieldError(password, passwordError);

      if (emailError) {
        email.focus();
        return;
      }
      if (passwordError) {
        password.focus();
        return;
      }

      store.write({email: email.value.trim()});
      window.location.href = 'cloud-id.html';
    });

    renderPasswordRule();
  }

  // ---------- Step 2: cloud id ----------

  function initCloudId() {
    var form = $('#cloud-id-form');
    var input = $('#cloud_id');
    var status = $('#cloud-id-status');
    var preview = $('#dns-preview-id');
    var suggestions = $('#cloud-id-suggestions');
    var submit = $('#cloud-id-submit');
    var state = store.read();
    var checkTimer = null;
    var available = false;

    $all('[data-email]').forEach(function(element) {
      element.textContent = state.email || DEFAULTS.email;
    });

    function setStatus(kind, icon, message) {
      status.className = 'cloud-id-status is-' + kind;
      status.innerHTML = '';
      var i = document.createElement('i');
      i.className = icon;
      var span = document.createElement('span');
      span.textContent = message;
      status.appendChild(i);
      status.appendChild(span);
    }

    function renderSuggestions(id) {
      suggestions.innerHTML = '';
      if (!id) {
        return;
      }

      [id + '-dev', id + '-app', id + '-' + (10 + id.length * 7 % 90)].forEach(function(option) {
        if (validateCloudId(option) !== '') {
          return;
        }
        var button = document.createElement('button');
        button.type = 'button';
        button.textContent = option;
        button.addEventListener('click', function() {
          input.value = option;
          check();
          input.focus();
        });
        suggestions.appendChild(button);
      });
    }

    function check() {
      var id = input.value;
      var error = validateCloudId(id);

      window.clearTimeout(checkTimer);
      available = false;
      submit.disabled = true;
      suggestions.innerHTML = '';
      preview.textContent = id || 'your-cloud-id';

      if (!id) {
        setFieldError(input, '');
        setStatus('idle', 'far fa-fw fa-circle-info', 'This becomes the address of your FusionAuth instance.');
        return;
      }

      if (error) {
        setFieldError(input, ' ');
        setStatus('bad', 'far fa-fw fa-circle-exclamation', error);
        return;
      }

      setFieldError(input, '');
      setStatus('checking', 'far fa-fw fa-circle-notch fa-spin', 'Checking availability…');
      checkTimer = window.setTimeout(function() {
        if (TAKEN.indexOf(id) !== -1) {
          setFieldError(input, ' ');
          setStatus('bad', 'far fa-fw fa-circle-xmark', hostFor(id) + ' is already taken. Try one of these:');
          renderSuggestions(id);
          return;
        }

        available = true;
        submit.disabled = false;
        setStatus('ok', 'fas fa-fw fa-circle-check', hostFor(id) + ' is available.');
      }, 600);
    }

    input.addEventListener('input', function() {
      var cleaned = cleanCloudId(input.value);
      if (cleaned !== input.value) {
        input.value = cleaned;
      }
      check();
    });

    form.addEventListener('submit', function(event) {
      event.preventDefault();
      if (!available) {
        check();
        input.focus();
        return;
      }

      provision(input.value);
    });

    // Marks the steps before `active` as done. Pass the step count to finish them all.
    function setStepper(active) {
      $all('#stepper li').forEach(function(step, i) {
        step.className = i < active ? 'is-done' : (i === active ? 'is-active' : '');
        if (i === active) {
          step.setAttribute('aria-current', 'step');
        } else {
          step.removeAttribute('aria-current');
        }
      });
    }

    function provision(id) {
      var steps = $all('#provision-list li');
      var index = 0;

      store.write({cloudId: id, createdAt: new Date().toISOString()});
      $('#cloud-id-step').classList.add('hidden');
      $('#provision-step').classList.remove('hidden');
      $('#step-bar-fill').style.width = '100%';
      setStepper(2);
      $all('[data-host]').forEach(function(element) {
        element.textContent = hostFor(id);
      });

      function next() {
        if (index > 0) {
          steps[index - 1].className = 'is-done';
          $('i', steps[index - 1]).className = 'fas fa-fw fa-circle-check';
        }

        if (index === steps.length) {
          setStepper(3);
          window.setTimeout(function() {
            window.location.href = 'account.html?welcome=1&cloudId=' + encodeURIComponent(id);
          }, 500);
          return;
        }

        steps[index].className = 'is-active';
        $('i', steps[index]).className = 'far fa-fw fa-circle-notch fa-spin';
        index++;
        window.setTimeout(next, 900);
      }

      next();
    }

    input.value = state.cloudId || suggestCloudId(state.email);
    check();
  }

  // ---------- Layout picker (login and registration pages) ----------

  function initLayoutPicker() {
    var picker = document.createElement('div');
    picker.className = 'layout-picker';
    picker.setAttribute('role', 'radiogroup');
    picker.setAttribute('aria-label', 'Page layout');

    var label = document.createElement('span');
    label.className = 'layout-picker-label';
    label.textContent = 'Layout';
    picker.appendChild(label);

    var flip = document.createElement('button');
    flip.type = 'button';
    flip.className = 'layout-picker-flip';
    flip.title = 'Swap the form and branding sides';
    flip.innerHTML = '<i class="fas fa-right-left"></i>&nbsp; Flip';
    flip.addEventListener('click', function() {
      var flipped = document.documentElement.getAttribute('data-login-flip') !== 'true';
      applyFlip(flipped);
      try {
        window.localStorage.setItem(FLIP_KEY, flipped ? '1' : '0');
      } catch (e) {
        // Ignore
      }
      render();
    });

    var accent = document.createElement('button');
    accent.type = 'button';
    accent.className = 'layout-picker-accent';
    accent.addEventListener('click', function() {
      var next = document.documentElement.getAttribute('data-login-accent') === 'purple' ? 'orange' : 'purple';
      applyAccent(next);
      try {
        window.localStorage.setItem(ACCENT_KEY, next);
      } catch (e) {
        // Ignore
      }
      render();
    });

    function render() {
      var color = document.documentElement.getAttribute('data-login-accent');
      accent.textContent = color === 'purple' ? 'Purple' : 'Orange';
      accent.title = 'Button color: ' + color + '. Click to switch to ' + (color === 'purple' ? 'orange' : 'purple') + '.';
      var current = document.documentElement.getAttribute('data-login-layout');
      $all('[data-layout]', picker).forEach(function(button) {
        button.setAttribute('aria-checked', button.dataset.layout === current ? 'true' : 'false');
      });
      flip.setAttribute('aria-pressed', document.documentElement.getAttribute('data-login-flip'));
    }

    LAYOUTS.forEach(function(layout) {
      var button = document.createElement('button');
      button.type = 'button';
      button.setAttribute('role', 'radio');
      button.dataset.layout = layout.id;
      button.title = layout.title;
      button.textContent = layout.label;
      button.addEventListener('click', function() {
        applyLayout(layout.id);
        try {
          window.localStorage.setItem(LAYOUT_KEY, layout.id);
        } catch (e) {
          // Storage can be blocked for file:// pages. The choice then lasts until the page reloads.
        }
        render();
      });
      picker.appendChild(button);
    });

    var divider = document.createElement('span');
    divider.className = 'layout-picker-divider';
    picker.appendChild(divider);
    picker.appendChild(flip);
    picker.appendChild(accent);
    document.body.appendChild(picker);
    render();
  }

  // ---------- Login ----------

  function initLogin() {
    var form = $('#login-form');
    var loginId = $('#loginId');
    var password = $('#password');

    loginId.value = store.read().email || '';

    form.addEventListener('submit', function(event) {
      event.preventDefault();

      var emailError = validateEmail(loginId.value.trim());
      var passwordError = password.value ? '' : 'Password is required.';
      setFieldError(loginId, emailError);
      setFieldError(password, passwordError);
      if (emailError || passwordError) {
        (emailError ? loginId : password).focus();
        return;
      }

      store.write({email: loginId.value.trim()});
      // A returning user without a cloud id still needs to pick one.
      window.location.href = store.read().cloudId ? 'account.html' : 'cloud-id.html';
    });
  }

  // ---------- Account ----------

  function fillAccountData(state) {
    var host = hostFor(state.cloudId);
    var url = 'https://' + host;

    $all('[data-email]').forEach(function(element) {
      element.textContent = state.email;
    });
    $all('[data-initial]').forEach(function(element) {
      element.textContent = state.email.charAt(0);
    });
    $all('[data-cloud-id]').forEach(function(element) {
      element.textContent = state.cloudId;
    });
    $all('[data-host]').forEach(function(element) {
      element.textContent = host;
    });
    $all('[data-url]').forEach(function(element) {
      element.textContent = url;
    });
    $all('[data-created]').forEach(function(element) {
      element.textContent = new Date(state.createdAt).toLocaleDateString(undefined, {year: 'numeric', month: 'long', day: 'numeric'});
    });
    $all('[data-instance-link]').forEach(function(element) {
      // The real button goes to the instance URL. The prototype opens a mock of it instead.
      element.href = 'instance.html?cloudId=' + encodeURIComponent(state.cloudId);
      element.title = url;
    });

    return url;
  }

  function initAccount() {
    var state = currentState();
    var url = fillAccountData(state);
    var params = new URLSearchParams(window.location.search);

    if (params.get('welcome')) {
      $('#welcome-alert').classList.remove('hidden');
    }

    $all('[data-widget="dismiss"]').forEach(function(button) {
      button.addEventListener('click', function() {
        document.getElementById(button.dataset.target).classList.add('hidden');
      });
    });

    $all('[data-widget="copy-url"]').forEach(function(button) {
      button.addEventListener('click', function() {
        var done = function() {
          toast('Copied ' + url);
        };
        if (navigator.clipboard && navigator.clipboard.writeText) {
          navigator.clipboard.writeText(url).then(done, done);
        } else {
          done();
        }
      });
    });

    $all('[data-widget="sub-menu"]').forEach(function(item) {
      $('[data-widget="sub-menu-button"]', item).addEventListener('click', function(event) {
        event.preventDefault();
        $('ul', item).classList.toggle('hidden');
        $('.fa-caret-right', item).classList.toggle('rotate-90');
      });
    });

    // Same behavior as the production MobileNav widget.
    var nav = $('#nav');
    var navButton = $('#mobile-nav-button');
    var openClass = 'h-[calc(100vh-60px)]';
    navButton.addEventListener('click', function(event) {
      event.preventDefault();
      if (nav.classList.contains(openClass)) {
        nav.classList.add('overflow-hidden', 'h-0');
        nav.classList.remove(openClass);
        navButton.classList.remove('bg-gray-500');
        document.body.classList.remove('overflow-hidden');
        window.setTimeout(function() {
          nav.style.top = '0px';
        }, 500);
      } else {
        nav.style.top = (document.documentElement.scrollTop + 60) + 'px';
        navButton.classList.add('bg-gray-500');
        nav.classList.remove('h-0');
        nav.classList.add(openClass);
        document.body.classList.add('overflow-hidden');
        window.setTimeout(function() {
          nav.classList.remove('overflow-hidden');
        }, 500);
      }
    });

    $all('[data-widget="logout"]').forEach(function(link) {
      link.addEventListener('click', function(event) {
        event.preventDefault();
        window.location.href = 'login.html';
      });
    });

    $all('[data-widget="reset"]').forEach(function(link) {
      link.addEventListener('click', function(event) {
        event.preventDefault();
        store.clear();
        window.location.href = 'index.html';
      });
    });
  }

  // ---------- Mock instance ----------

  function initInstance() {
    var state = currentState();
    fillAccountData(state);
    $('#loginId').value = state.email;
  }

  // ---------- Boot ----------

  var pages = {
    register: initRegister,
    'cloud-id': initCloudId,
    login: initLogin,
    account: initAccount,
    instance: initInstance
  };

  document.addEventListener('DOMContentLoaded', function() {
    initPasswordToggles();
    initStubs();

    if ($('.login-layout')) {
      initLayoutPicker();
    }

    var init = pages[document.body.dataset.page];
    if (init) {
      init();
    }
  });
})();

/*
 * Copyright (c) 2019-2026, FusionAuth, All Rights Reserved
 */
'use strict';

var FusionAuth = FusionAuth || {};
FusionAuth.UI = FusionAuth.UI || {};

FusionAuth.UI.AutoComplete = function(element) {
  Prime.Utils.bindAll(this);
  this.element = element;

  this._setInitialOptions();
};

FusionAuth.UI.AutoComplete.constructor = FusionAuth.UI.AutoComplete;
FusionAuth.UI.AutoComplete.prototype = {
  destroy: function() {
    if (this.resetButton) {
      this.resetButton.removeEventListener('click', this._handleClearInput);
    }
    this.div.removeEventListener('click', this._handleItemClick);
    if (this.options.inputAvailableCallback !== null) {
      this.element.removeEventListener('keyup', this._handleKeyUp)
          .removeEventListener('keydown', this._handleKeyDown);
    }

    return this;
  },

  initialize: function() {
    this.element.insertHTMLAfter(Prime.Document.newElement('<div/>', {'class': this.options.className, 'popover': 'manual'})
                                      .getOuterHTML());
    this.div = this.element.getNextSibling();
    this.div.addEventListener('click', this._handleItemClick);

    if (this.options.inputAvailableCallback !== null) {
      this.element.addEventListener('keyup', this._handleKeyUp).addEventListener('keydown', this._handleKeyDown);
    }

    // A form can supply its own reset button, including while the user is still typing.
    this.resetButton = this.element.domElement.form?.querySelector(`[data-clear-input="${CSS.escape(this.element.domElement.name)}"]`);
    if (this.resetButton) {
      this.resetButton.addEventListener('click', this._handleClearInput);
    } else if (this.element.getValue() !== '') {
      this._insertClearIcon();
    }

    return this;
  },

  withInputAvailableCallback: function(callback) {
    this.options.inputAvailableCallback = callback;
    return this;
  },

  withClearValueCallback: function(callback) {
    this.options.clearValueCallback = callback;
    return this;
  },

  withSelectValueCallback: function(callback) {
    this.options.selectvalueCallback = callback;
    return this;
  },

  withAdditionalClasses: function(classes) {
    if (Prime.Utils.isDefined(classes) && classes !== '') {
      this.options.className = this.options.className + ' ' + classes;
    }
    return this;
  },

  /* ===================================================================================================================
  * Private Methods
  * ===================================================================================================================*/

  _debounceEnd: function() {
    this.debounce = null;
  },

  _handleCallbackCallback: function(html) {
    if (this.resetButton && !this.element.getValue()) {
      return;
    }

    if (Prime.Utils.isDefined(html) && html !== '') {
      this.div.setHTML('')
          .appendHTML(html)
          .addClass('open');

      const parent = this.div.getParent().domElement;
      const popover = this.div.domElement;
      const isAnchorSupported = CSS.supports('top: anchor(bottom)');

      if (isAnchorSupported) {
        // Make anchor for the popover, just get random alphanumeric string (base 36 means all 10 digits and all 26 letters) and skip the leading 0.
        const anchorName = Math.random().toString(36).substring(2, 11);
        parent.style.anchorName = `--${anchorName}`;

        // Use the anchor to position, and size, the popover
        popover.style.positionAnchor = `--${anchorName}`;
        popover.style.top = 'calc(anchor(bottom) + 4px)';
        popover.style.left = 'anchor(left)';
        popover.style.width = 'anchor-size(width)';
      } else {
        // Fallback for browsers that do not support CSS Anchors
        const rect = parent.getBoundingClientRect();
        popover.style.top = (rect.bottom + 4) + 'px';
        popover.style.left = (rect.left) + 'px';
        popover.style.width = rect.width + 'px';

        window.addEventListener('resize', this._manuallyPositionPopover);
        window.addEventListener('scroll', this._manuallyPositionPopover, true);
      }

      popover.showPopover();
    } else {
      this.div.setHTML('')
          .removeClass('open');
      this.element.focus();
      this.div.domElement.hidePopover();
      window.removeEventListener('resize', this._manuallyPositionPopover);
      window.removeEventListener('scroll', this._manuallyPositionPopover, true);
    }
  },

  _handleClearInput: function(event) {
    Prime.Utils.stopEvent(event);
    if (this.options.clearValueCallback !== null) {
      this.options.clearValueCallback();
    }

    if (this.resetButton) {
      // Cancel the pending search and close the results as if the field had been emptied by typing.
      this._handleKeyUp();
    } else if (Prime.Utils.isDefined(this.clearInput)) {
      this.clearInput.removeFromDOM();
      this.clearInput = null;
    }
    this.element.focus();
  },

  _handleItemClick: function(event) {
    var target = new Prime.Document.Element(event.target);
    if (target.is('a')) {
      Prime.Utils.stopEvent(event);

      this.div.removeClass('open');
      this.div.domElement.hidePopover();
      if (this.options.selectvalueCallback !== null) {
        this.options.selectvalueCallback(target.getDataAttribute('value'), target.getDataAttribute('display'));
      }

      if (!this.resetButton) {
        this._insertClearIcon();
      }
    }
  },

  _handleKeyDown: function(event) {
    // Keep the form from submitting, but instead pick up the field value and search
    if (event.key === 'Enter') {
      event.preventDefault();

      if (Prime.Utils.isDefined(this.debounce)) {
        // bail no need to hammer on the Enter key
        return;
      }

      this.debounce = setTimeout(this._debounceEnd, this.options.debounceTimeout);
      if (this.element.getValue().length >= this.options.minimumLength) {
        this.options.inputAvailableCallback(this.element.getValue(), this._handleCallbackCallback);
      }

      if (this.handle !== null) {
        clearTimeout(this.handle);
        this.handle = null;
      }
    }
  },

  _handleKeyUp: function() {
    // Not all key events will modify the input field
    if (this.element.getValue() === this.currentValue) {
      return;
    }
    this.currentValue = this.element.getValue();

    if (this.handle !== null) {
      clearTimeout(this.handle);
      this.handle = null;
    }

    if (this.element.getValue().length <= this.options.minimumLength) {
      this.div.setHTML('')
          .removeClass('open');
      this.div.domElement.hidePopover();
      window.removeEventListener('resize', this._manuallyPositionPopover);
      window.removeEventListener('scroll', this._manuallyPositionPopover, true);
      return;
    }

    this.handle = setTimeout(
        function() {
          this.options.inputAvailableCallback(this.element.getValue(), this._handleCallbackCallback)
        }.bind(this),
        this.options.autoCompleteTimeout);
  },

  _insertClearIcon: function() {
    // Ensure only a single icon is added
    if (!Prime.Utils.isDefined(Prime.Document.queryFirst('.clear-input'))) {
      this.element.insertHTMLAfter('<span class="clear-input p-2 bg-slate-100"><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="currentColor" class="size-5 shrink-0 text-slate-400 hover:text-indigo-500"><use xlink:href="/assets/icons/heroicons-mini.svg#x-mark"></use></svg></span>');
      this.clearInput = this.element.getNextSibling().addEventListener('click', this._handleClearInput);
    }
  },

  _manuallyPositionPopover: function() {
    // Called by event handlers to reposition the popover in browsers that do not support CSS Anchors
    const parent = this.div.getParent().domElement;
    const popover = this.div.domElement;

    const rect = parent.getBoundingClientRect();
    popover.style.top = (rect.bottom + 4) + 'px';
    popover.style.left = (rect.left) + 'px';
    popover.style.width = rect.width + 'px';
  },

  _setInitialOptions: function() {
    // Defaults
    this.options = {
      autoCompleteTimeout: 700,
      className: 'autocomplete p-2 border-1 border-slate-200 z-2',
      clearValueCallback: null,
      debounceTimeout: 500,
      inputAvailableCallback: null,
      minimumLength: 1,
      selectValueCallback: null
    };
  }
};

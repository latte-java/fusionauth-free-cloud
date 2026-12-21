/*
 * FusionAuth Free Cloud: makes every Prime.Effects.SlideOpen open and close the same way, at the same speed.
 *
 * Prime measures an element's height once, when the effect is made, then waits a fixed time instead of for a
 * transition, and FusionAuth's stylesheet has no transition on .slide-open. So a section that starts hidden, such as
 * the one under an Enabled toggle, measures 0 and pops open after 310ms, and a closing section is hidden before it
 * moves. This measures the height when the section opens or closes and animates it over the same time and curve as
 * the search drawer (.fa-drawer in src/main/tailwind/admin.css).
 */
(function() {
  'use strict';

  var DURATION = 300;
  var SlideOpen = Prime.Effects.SlideOpen;

  function animate(element, from, to, done) {
    var style = element.style;
    style.overflow = 'hidden';
    style.transition = 'none';
    style.height = from + 'px';
    // Read the layout so that the start height applies before the transition does
    void element.offsetHeight;
    style.transition = 'height ' + DURATION + 'ms ease-in-out';
    style.height = to + 'px';
    setTimeout(function() {
      style.transition = '';
      style.overflow = '';
      done();
    }, DURATION);
  }

  // UserActionForm can set the panel state before the effect runs. Main.js still needs
  // the completion callback to unlock the switch, even when there's nothing to animate.
  SlideOpen.prototype.open = function() {
    if (this.isOpen()) {
      if (!this.isTransitioning && this.options.openCallback !== null) {
        this.options.openCallback();
      }
      return;
    }

    var element = this.element.domElement;
    this.isTransitioning = true;
    // Main.js unhides the primary panel, but not the alternate panel of a two-way switch.
    element.classList.remove('hidden');
    animate(element, 0, element.scrollHeight, function() {
      element.style.height = 'auto';
      this.element.addClass('open');
      this.isTransitioning = false;
      if (this.options.openCallback !== null) {
        this.options.openCallback();
      }
    }.bind(this));
  };

  SlideOpen.prototype.close = function() {
    if (!this.isOpen()) {
      if (!this.isTransitioning && this.options.closeCallback !== null) {
        this.options.closeCallback();
      }
      return;
    }

    var element = this.element.domElement;
    this.isTransitioning = true;
    this.element.removeClass('open');
    animate(element, element.offsetHeight, 0, function() {
      this.isTransitioning = false;
      if (this.options.closeCallback !== null) {
        this.options.closeCallback();
      }
    }.bind(this));
  };
})();

/*
 * Copyright (c) 2020-2025, FusionAuth, All Rights Reserved
 */
'use strict';

var FusionAuth = FusionAuth || {};
FusionAuth.Admin = FusionAuth.Admin || {};

/**
 * NOTE: This class is used by the FirstTimeSetup as well, so changes need to be verified there as well.
 *
 * @constructor
 */
FusionAuth.Admin.SMTPTestDialog = function(form, smtpEditor) {
  Prime.Utils.bindAll(this);

  this.form = form;
  this.smtpEditor = smtpEditor;
  this.smtpErrorEditor = null;
  this.sendTestEmailButton = Prime.Document.queryById('send-test-email').addEventListener('click', this._handleSMTPTestClick);
};

FusionAuth.Admin.SMTPTestDialog.constructor = FusionAuth.Admin.SMTPTestDialog;
FusionAuth.Admin.SMTPTestDialog.prototype = {

  /* ===================================================================================================================
   * Private Methods
   * ===================================================================================================================*/

  _handleSMTPTestClick: function(event) {
    Prime.Utils.stopEvent(event);

    this.smtpTestDialog = new Prime.Widgets.AJAXDialog()
        .withCallback(this._handleSMTPTestDialogOpen)
        .withAdditionalClasses('wide')
        .open(this.sendTestEmailButton.getAttribute('href'));
  },

  _handleSMTPTestDialogOpen: function() {
    // On open wire up the submit button and focus the first field, intentionally not using the default form handler.
    this.smtpTestDialog.element.queryFirst('form').addEventListener('submit', this._handleSMPTTestFormSubmit);
    this.smtpTestDialog.element.queryFirst('input[type="text"]').focus();
  },

  _handleSMPTTestFormSubmit: function(event) {
    Prime.Utils.stopEvent(event);
    Prime.Document.queryById('smtp-sent-ok').addClass('hidden');

    // Sync the Advanced SMTP properties so that they'll get picked up in the form data
    if (this.smtpEditor !== null) {
      this.smtpEditor.sync();
    }

    var email = this.smtpTestDialog.element.queryFirst('input[name="email"]').getValue();
    var submitButton = this.smtpTestDialog.element.queryFirst('button');
    submitButton.addClass('disabled').setAttribute('disabled', 'disabled');

    new Prime.Ajax.Request('/ajax/tenant/smtp/test?email=' + encodeURIComponent(email), 'POST')
        .withDataFromForm(this.form)
        .withSuccessHandler(this._handleSMTPTestSuccess)
        .withErrorHandler(this._handleSMTPTestError)
        .go();
  },

  _handleSMTPTestSuccess: function(xhr) {
    var submitButton = this.smtpTestDialog.element.queryFirst('button');
    var submitIcon = this.smtpTestDialog.element.queryFirst('button i');
    submitButton.removeClass('disabled').removeAttribute('disabled');

    if (xhr.status === 200) {
      var response = JSON.parse(xhr.responseText);
      var errorResponse = Prime.Document.queryById('smtp-error-response');
      if (response.message) {
        errorResponse.removeClass('hidden');
        if (this.smtpErrorEditor !== null) {
          this.smtpErrorEditor.destroy();
        }

        this.smtpErrorEditor = new FusionAuth.UI.TextEditor(Prime.Document.queryById('smtp-error-textarea'))
            .withOptions({
              'readOnly': true,
              'lineNumbers': true
            })
            .render()
            .setHeight(100);

        this.smtpErrorEditor.setValue(response.message);
      } else {
        Prime.Document.queryById('smtp-sent-ok').removeClass('hidden');
      }
    }
  },

  _handleSMTPTestError: function(xhr) {
    this.smtpTestDialog.setHTML(xhr.responseText);
  }
};

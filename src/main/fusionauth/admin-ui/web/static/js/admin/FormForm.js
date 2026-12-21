/*
 * Copyright (c) 2020-2026, FusionAuth, All Rights Reserved
 */
'use strict';

var FusionAuth = FusionAuth || {};
FusionAuth.Admin = FusionAuth.Admin || {};

/**
 * Handles the add and edit form form.
 *
 * @constructor
 */
FusionAuth.Admin.FormForm = function() {
  for (const name of Object.keys(FusionAuth.Admin.FormForm.prototype)) {
    if (typeof this[name] === 'function') {
      this[name] = this[name].bind(this);
    }
  }

  // used to construct Ids for new verification steps
  this.verificationOffset = 100;

  // Top level expandable table
  this.table = document.getElementById('form-step-table');
  // ExpandableTable requires a Prime element
  this.expandableTable = new FusionAuth.UI.ExpandableTable(new Prime.Document.Element(this.table))
      .withAddCallback(this._handleAddStep)
      .withPostDeleteCallback(this._redraw);

  // Initialize type specific objects
  this.tableLabel = document.getElementById('form-step-table-label');
  this.addStepDiv = document.getElementById('registration-add-step-div');
  this.addSectionDiv = document.getElementById('non-registration-add-section-div');
  this.errormessage = this.table.querySelector('.empty-row td');
  // Hidden type field
  this.formType = document.querySelector('input[name="form.type"]');
  // Type select
  this.formTypeSelect = document.querySelector('select[name="form.type"]');
  if (this.formTypeSelect !== null) {
    this.formTypeSelect.addEventListener('change', this._handleTypeChange);
    this._handleTypeChange();
    // Remove the name attribute, we only want the hidden field to come across in the POST request.
    this.formTypeSelect.removeAttribute('name');
  }
  this._toggleTypeSelect();

  // Wire up action menu click handlers
  document.getElementById('form-add-fields-button').addEventListener('click', this._handleAddCollectDataStepClick);
  document.getElementById('form-add-email-verification-step-button').addEventListener('click', (event) => this._handleAddVerificationStepClick('verifyEmail', event));
  document.getElementById('form-add-phone-verification-step-button').addEventListener('click', (event) => this._handleAddVerificationStepClick('verifyPhoneNumber', event));
  document.getElementById('form-section-add-button').addEventListener('click', this._handleAddCollectDataStepClick);

  // Hook up row re-order
  this.reorderSteps = new Prime.Widgets.Reorder(this.table)
      .withItemSelector('tr.step-row')
      .withReorderCallback(this._redraw)
      .initialize();

  // Handle all field buttons at the table level
  this.table.addEventListener('click', (event) => {
    const target = event.target instanceof Element ? event.target.closest('a[data-add-button]') : null;
    if (target !== null && this.table.contains(target)) {
      this._handleAddFieldClick(event, target);
    }
  });

  // Initialize each row
  this.table.querySelectorAll('tr.step-row').forEach((row) => this._initStepRow(row));
};

FusionAuth.Admin.FormForm.constructor = FusionAuth.Admin.FormForm;
FusionAuth.Admin.FormForm.prototype = {

  _extractDataFromAddFieldDialogForm: function(form) {
    var data = {};
    data.fieldId = form.querySelector('select[name="fieldId"]').value;
    var fieldInput = form.querySelector('input[data-id="' + data.fieldId + '"]');
    data.fieldName = fieldInput.getAttribute('data-name');
    data.fieldKey = fieldInput.getAttribute('data-key');
    data.fieldControl = fieldInput.getAttribute('data-control');
    data.fieldType = fieldInput.getAttribute('data-type');
    data.required = fieldInput.getAttribute('data-required');
    data.step = form.querySelector('input[data-step]').getAttribute('data-step');
    return data;
  },

  _handleAddFieldDialogOpen: function(dialog) {
    // Remove fields that are already in-use
    var dialogElement = dialog.element.domElement;
    var select = dialogElement.querySelector('select[name="fieldId"]');
    var options = select.querySelectorAll('option');
    var enabled = options.length;

    this.table.querySelectorAll('tr.field-row input[type="hidden"]').forEach(function(input) {
      select.querySelectorAll('option[value="' + input.value + '"]').forEach(function(option) {
        option.disabled = true;
      });
      enabled--;
    });

    for (var i = 0; i < options.length; i++) {
      var option = options[i];
      if (!option.disabled) {
        select.value = option.value;
        break;
      }
    }

    if (enabled === 0) {
      select.disabled = true;
      dialogElement.querySelectorAll('button').forEach(function(button) {
        button.disabled = true;
      });
    }
  },

  _handleAddFieldDialogSubmitSuccess: function(dialog) {
    // Extract the form data and shove it in the DOM
    var form = dialog.element.domElement.querySelector('form');
    var data = this._extractDataFromAddFieldDialogForm(form);
    var step = this.table.querySelectorAll('tr.step-row')[parseInt(data.step)];

    // Add the row
    step.expandableTableObject.addRow(data);

    // Redraw the step so we can re-order the fields
    this._redraw();

    // Finally close the dialog
    this.addFieldDialog.close();
  },

  _handleAddFieldClick: function(event, target) {
    event.preventDefault();
    event.stopPropagation();
    var step = target.parentElement.closest('tr[data-index]').getAttribute('data-index');
    var type = this.formType.value;
    this.addFieldDialog = new Prime.Widgets.AJAXDialog()
        .withFormHandling(true)
        .withCallback(this._handleAddFieldDialogOpen)
        .withFormSuccessCallback(this._handleAddFieldDialogSubmitSuccess)
        .open(target.getAttribute('href') + '?step=' + step + '&type=' + type);
  },

  _handleAddStep: function(row, data) {
    // ExpandableTable passes a Prime element
    this._initStepRow(row.domElement, data.index);
    this._redraw();

    if (this.deleteStepButtonLabel) {
      this._updateDeleteLabel(this.deleteStepButtonLabel);
    }
  },

  _handleAddCollectDataStepClick: function(event) {
    event.preventDefault();
    event.stopPropagation();
    this.verificationOffset++;
    const stepIndex = this.table.rows.length - 1;

    var data = {
      isVerificationStep: false,
      offset: this.verificationOffset,
      stepIndex: stepIndex
    };
    this.expandableTable.addRow(data);
  },

  _handleAddVerificationStepClick: function(stepType, event) {
    event.preventDefault();
    event.stopPropagation();
    this.verificationOffset++;
    const stepIndex = this.table.rows.length - 1;

    var data = {
      isVerificationStep: true,
      isEmailVerificationStep: stepType === 'verifyEmail',
      offset: this.verificationOffset,
      stepIndex: stepIndex
    };
    this.expandableTable.addRow(data);
  },

  _handleTypeChange: function() {
    var type = this.formTypeSelect.value;
    this.tableLabel.innerHTML = this.tableLabel.dataset[type + 'Label'];
    if (type === 'registration') {
      this._hide(this.addSectionDiv);
      this._show(this.addStepDiv);
    } else {
      this._show(this.addSectionDiv);
      this._hide(this.addStepDiv);
    }

    this.errormessage.textContent = this.tableLabel.dataset[type + 'Error'];

    var rowStepLabel = this.tableLabel.dataset[type + 'StepLabel'];
    document.querySelectorAll('.form-row-step-label').forEach(function(element) {
      element.innerHTML = rowStepLabel;
    });

    this.deleteStepButtonLabel = 'Delete ' + rowStepLabel;
    this._updateDeleteLabel(this.deleteStepButtonLabel);

    this.formType.value = type;
  },

  _hide: function(element) {
    element.style.display = 'none';
  },

  _initStepRow: function(row) {
    var table = row.querySelector('table');
    // verification steps do not have a table
    if (table === null) {
      return;
    }

    row.expandableTableObject = new FusionAuth.UI.ExpandableTable(new Prime.Document.Element(table))
        .withPostDeleteCallback(this._redraw);

    row.reOrderObject = new Prime.Widgets.Reorder(table)
        .withItemSelector('tr.field-row')
        .withReorderCallback(this._redraw)
        .initialize();
  },

  _redraw: function() {
    // Radio inputs track the step types.
    // Hidden inputs track the fields.
    // Walk through each step and all fields in each step and re-write their names according
    // to their DOM position.
    // - While we're at it, clear the id values, since they will no longer be in sync.
    // - This is brute force, but it is simpler, on each change to order, or delete we will just fix everything.

    var type = this.formTypeSelect.value;
    var rowStepLabel = this.tableLabel.dataset[type + 'StepLabel'];

    const stepTypes = [];
    this.table.querySelectorAll('tr.step-row').forEach(function(step, i) {
      step.querySelector('tr > td > div > div > span.form-row-step-index').innerHTML = String(i + 1);
      step.querySelector('tr > td > div > div > span.form-row-step-label').innerHTML = rowStepLabel;
      step.querySelectorAll('input[type="hidden"]').forEach(function(stepInput) {
        const fieldName = stepInput.getAttribute('name');
        if (!fieldName.startsWith('form.steps') || !fieldName.endsWith('.type')) {
          return;
        }

        // step type input has a name like, form.steps[1].value
        stepInput.setAttribute('name', fieldName.replace(/\[\d+]/, '[' + i + ']'));
        // keep track of what types we have
        stepTypes.push(stepInput.getAttribute('value'));
      });

      step.querySelectorAll('tr.field-row').forEach(function(field, j) {
        var fieldInput = field.querySelector('input[type="hidden"]');
        // Remove the Id
        fieldInput.removeAttribute('id');
        // hidden input has a name like, form.steps[1].fields[2]
        // Set the step
        fieldInput.setAttribute('name', fieldInput.getAttribute('name').replace(/\[\d+]/, '[' + i + ']'));
        // Set the Field order
        fieldInput.setAttribute('name', fieldInput.getAttribute('name').replace(/\[\d+](?!.*\[\d+])/, '[' + j + ']'));
      });

      // After we re-write the field names, redraw the re-order widget
      if (step.reOrderObject !== undefined && step.reOrderObject !== null) {
        step.reOrderObject.redraw();
      }
    });

    // if we already have verification steps, disable them (or enable them if we don't)
    const elementStepTypeMapping = {
      'verifyEmail': document.getElementById('form-add-email-verification-step-button'),
      'verifyPhoneNumber': document.getElementById('form-add-phone-verification-step-button')
    };
    const disabledClasses = ['disabled', 'opacity-50', 'cursor-not-allowed', 'pointer-events-none'];
    for (const [stepType, element] of Object.entries(elementStepTypeMapping)) {
      if (stepTypes.includes(stepType)) {
        element.classList.add(...disabledClasses);
      } else {
        element.classList.remove(...disabledClasses);
      }
    }

    // Disable Type if any steps have been created
    this._toggleTypeSelect();

    // Redraw the re-order widget for the steps
    this.reorderSteps.redraw();
  },

  _show: function(element) {
    element.style.display = '';
    if (getComputedStyle(element).display === 'none') {
      element.style.display = 'block';
    }
  },

  _toggleTypeSelect: function() {
    if (this.formTypeSelect !== null) {
      this.formTypeSelect.disabled = this.table.querySelectorAll('tr.step-row').length > 0;
    }
  },

  _updateDeleteLabel: function(text) {
    document.querySelectorAll('.step-delete').forEach(function(element) {
      element.querySelector('div > div').innerHTML = text;
    });
  }
};

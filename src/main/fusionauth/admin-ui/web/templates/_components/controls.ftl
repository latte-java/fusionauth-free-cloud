[#ftl/]

[#import "functions.ftl" as functions /]
[#import "../_utils/message.ftl" as message /]
[#import "../_utils/wrappers.ftl" as wrappers /]
[#import "../_utils/helpers.ftl" as helpers /]
[#import "controls.ftl" as controls /]

[#macro toggle args...]
  [@control.checkbox?with_args(args)/]
[/#macro]

[#macro autocomplete id="" name="" label="" tooltip="" placeholder="" value="" displayValue="" href="" queryParam=""]
[#-- An autocomplete control that is a text input with a hidden input for the value. --]
[#-- @ftlvariable name="id" type="java.lang.String" --]
  [#-- @ftlvariable name="name" type="java.lang.String" --]
  [#-- @ftlvariable name="label" type="java.lang.String" This is the aria label so yes it is required. --]
  [#-- @ftlvariable name="separateDisplayAndValue" type="boolean" --]
  [#-- @ftlvariable name="value" type="java.lang.String" --]
  [#-- @ftlvariable name="displayValue" type="java.lang.String" --]
  [#-- @ftlvariable name="keySearch" type="boolean" --]
    [#if label?has_content]
        [@wrappers.controlLabel id=id forId=id?has_content?then(id + "-input", "") tooltip=tooltip]${label}[/@wrappers.controlLabel]
    [/#if]
  <div class="fa-autocomplete relative block"
    [#if href?has_content]data-href="${href}"[/#if]
    [#if queryParam?has_content]data-query-param="${queryParam}"[/#if]
    [#if id?has_content]id="${id}"[/#if]
       data-empty-message="${message.inline('no-results')}"
  >
    <input type="text"
           [#if id?has_content]id="${id}-input"[/#if]
           autocomplete="off"
           aria-autocomplete="list"
           aria-expanded="false"
           [#if label?has_content]aria-label="${label}"[/#if]
           [#if placeholder?has_content] placeholder="${placeholder}"[/#if]
            [#if displayValue?has_content] value="${displayValue}"[/#if]
           class="block w-full rounded-md bg-white py-1.5 pr-12 pl-3 text-base text-slate-900 outline-1 -outline-offset-1 outline-slate-300 placeholder:text-slate-400 focus:outline-2 focus:-outline-offset-2 focus:outline-indigo-500 sm:text-sm/6"
    />
    <input type="hidden" [#if name?has_content]name="${name}"[/#if] data-autocomplete-value [#if value?has_content]value="${value}"[/#if]/>
    <button type="button" tabindex="-1"
            class="absolute inset-y-0 right-0 flex items-center rounded-r-md px-2"
            aria-label="[@message.print key='toggle-dropdown'/]"
            data-autocomplete-toggle="true"
    >
      <svg viewBox="0 0 20 20" fill="currentColor" aria-hidden="true" class="size-5 text-slate-400">
        <path d="M5.22 8.22a.75.75 0 0 1 1.06 0L10 11.94l3.72-3.72a.75.75 0 1 1 1.06 1.06l-4.25 4.25a.75.75 0 0 1-1.06 0L5.22 9.28a.75.75 0 0 1 0-1.06Z"
              clip-rule="evenodd" fill-rule="evenodd"/>
      </svg>
    </button>
    <ul class="fa-autocomplete-dropdown hidden max-h-60 w-(--input-width) overflow-auto rounded-md bg-white py-1 text-base shadow-lg outline outline-black/5 transition-discrete [--anchor-gap:--spacing(1)] data-leave:transition data-leave:duration-100 data-leave:ease-in data-closed:data-leave:opacity-0 sm:text-sm"
        data-autocomplete-dropdown="true"
        role="listbox"
        aria-label="${message.inline('options')}"
    >
      [#nested/]
    </ul>
  </div>
[/#macro]

[#macro autocompleteOption value text]
[#-- @ftlvariable name="value" type="java.lang.String" --]
[#-- @ftlvariable name="text" type="java.lang.String" --]
  <li data-value="${value}"
      class="relative cursor-default select-none py-2 pl-3 pr-9 text-slate-900 hover:bg-indigo-600 hover:text-white"
      role="option"
  >${text}</li>
[/#macro]

[#macro badge style=""]
  [#-- @ftlvariable name="style" type="java.lang.String" --]

  [#if style == "primary"]
    [#assign class = "inline-flex items-center gap-x-0.5 rounded-md bg-indigo-50 px-2 py-1 text-xs font-semibold text-indigo-700 ring-1 ring-indigo-700/10 ring-inset" /]
  [#else]
    [#assign class = "inline-flex items-center gap-x-0.5 rounded-md bg-slate-50 px-2 py-1 text-xs font-semibold text-slate-600 ring-1 ring-slate-500/10 ring-inset" /]
  [/#if]

  <span class="badge ${class}">
    [#nested /]
    <button class="group relative -mr-1 size-3.5 rounded-xs [#if style == "primary"] hover:bg-indigo-700/20 [#else] hover:bg-slate-500/20 [/#if]" type="button">
      <span class="sr-only">Remove</span>
      <svg class="size-3.5 [#if style == "primary"] stroke-indigo-600/50 group-hover:stroke-indigo-600/75 [#else] stroke-slate-600/50 group-hover:stroke-slate-600/75 [/#if]" viewBox="0 0 14 14">
        <path d="M4 4l6 6m0-6l-6 6"/>
      </svg>
      <span class="absolute -inset-1"></span>
    </button>
  </span>
[/#macro]

[#macro booleanCheckboxList id name values=[] tooltip=""]
  [#-- @ftlvariable name="id" type="java.lang.String" --]
  [#-- @ftlvariable name="name" type="java.lang.String" --]
  [#-- @ftlvariable name="values" type="java.util.List<java.lang.String>" --]
  [#-- @ftlvariable name="tooltip" type="java.lang.String" --]
  [@checkboxGroup id=id labelKey=name tooltip=tooltip]
    [#list values as value]
      [#local fqName = name + "." + value/]
      [#local checkboxValue=("((" + fqName + ")!'')")?eval/]

      [@checkbox id="${fqName}" name="${fqName}" checked=checkboxValue value="true" uncheckedValue="false" labelKey=fqName/]
    [/#list]
  [/@checkboxGroup]
[/#macro]

[#macro checkbox id name="" label="" labelKey="" id="" checked=false value="" uncheckedValue="" class="" disabled=false tooltip="" tooltipKey="" dataAttributes={}]
  [#-- @ftlvariable name="id" type="java.lang.String" --]
  [#-- @ftlvariable name="name" type="java.lang.String" --]
  [#-- @ftlvariable name="label" type="java.lang.String" --]
  [#-- @ftlvariable name="labelKey" type="java.lang.String" --]
  [#-- @ftlvariable name="checked" type="boolean" --]
  [#-- @ftlvariable name="value" type="java.lang.String" --]
  [#-- @ftlvariable name="uncheckedValue" type="java.lang.String" --]
  [#-- @ftlvariable name="class" type="java.lang.String" --]
  [#-- @ftlvariable name="disabled" type="boolean" --]
  [#-- @ftlvariable name="tooltip" type="java.lang.String" --]
  [#-- @ftlvariable name="tooltipKey" type="java.lang.String" --]
  [#-- @ftlvariable name="dataAttributes" type="java.util.Map<java.lang.String, java.lang.String>" --]
  <div class="checkbox flex">
    <div class="group flex items-center gap-x-3 justify-center">
      <div class="group/div grid size-4 grid-cols-1">
        [#if uncheckedValue?has_content]
          <input type="hidden" name="__cb_${name}" value="${uncheckedValue}" class="max-h-0"/>
        [/#if]
        <input
          id="${id}"
          type="checkbox"
          value="${value}"
          name="${name}"
          [#if checked]checked="checked"[/#if]
          [#if disabled]disabled[/#if]
          ${functions.dataAttributes(dataAttributes)}
          class="col-start-1 row-start-1 appearance-none rounded-sm border border-slate-300 bg-white cursor-pointer checked:border-indigo-500 checked:bg-indigo-600 indeterminate:border-indigo-500 indeterminate:bg-indigo-600 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-500 disabled:text-slate-400 disabled:border-slate-300 disabled:bg-slate-200 disabled:checked:bg-slate-300 disabled:cursor-not-allowed forced-colors:appearance-auto ${class}"
        >
        <svg class="pointer-events-none col-start-1 row-start-1 size-3.5 self-center justify-self-center stroke-white group-has-disabled/div:stroke-slate-950/25" fill="none" viewBox="0 0 14 14">
          <path class="opacity-0 group-has-checked/div:opacity-100" d="M3 8L6 11L11 3.5" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" />
          <path class="opacity-0 group-has-indeterminate/div:opacity-100" d="M3 7H11" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" />
        </svg>
      </div>
    <label class="text-sm/6 ${disabled?then('cursor-not-allowed text-slate-400', 'cursor-pointer text-slate-700')}" for="${id}">
      [#if label?has_content]
        ${label}
      [#elseif labelKey?has_content]
        [@message.print key=labelKey/]
      [/#if]
    </label>
    [#if tooltip?has_content || tooltipKey?has_content]
      [@wrappers.tooltipIcon id=id tooltip=tooltip tooltipKey=tooltipKey/]
    [/#if]
    </div>
  </div>
[/#macro]

[#macro checkboxGroup id="" label="" labelKey="" includeFor=true disabled=false textSize='sm' tooltip='' tooltipKey='' required=false class=""]
  [#-- @ftlvariable name="id" type="java.lang.String" --]
  [#-- @ftlvariable name="label" type="java.lang.String" --]
  [#-- @ftlvariable name="labelKey" type="java.lang.String" --]
  [#-- @ftlvariable name="includeFor" type="boolean" --]
  [#-- @ftlvariable name="disabled" type="boolean" --]
  [#-- @ftlvariable name="textSize" type="java.lang.String" --]
  [#-- @ftlvariable name="tooltip" type="java.lang.String" --]
  [#-- @ftlvariable name="tooltipKey" type="java.lang.String" --]
  [#-- @ftlvariable name="required" type="boolean" --]
  [#-- @ftlvariable name="class" type="java.lang.String" --]
  <div class="checkbox-group">
    [@wrappers.controlLabel id=id includeFor=includeFor disabled=disabled textSize=textSize tooltip=tooltip tooltipKey=tooltipKey required=required]
      [#if label?has_content]
        ${label}
      [#elseif labelKey?has_content]
        [@message.print key=labelKey/]
      [/#if]
    [/@wrappers.controlLabel]
    <div [#if id?has_content]id="${id}"[/#if] class="checkbox-list flex flex-col space-y-1 bg-slate-100 p-4 rounded border border-slate-300 ${class}">
      [#nested /]
    </div>
  </div>
[/#macro]

[#macro customField field confirm=false autofocus=false readOnly=false action=""]
  [@customFieldDetail field field.key autofocus readOnly action/]
  [#if field.confirm]
    [@customFieldDetail field "confirm.${field.key}" false readOnly action/]
  [/#if]
[/#macro]

[#macro customFieldDetail field key autofocus=false readOnly=false action="" placeholder=""]
  [#local fieldId = field.key?replace(".", "_") /]
  [#local placeholderKey = "{placeholder}${key}" /]
  [#local placeholder = theme.optionalMessage(placeholderKey) /]
  [#if placeholderKey == placeholder]
    [#local placeholder = "" /]
  [/#if]
  [#local tooltipKey = "{tooltip}${key}" /]
  [#local tooltip = theme.optionalMessage(tooltipKey) /]
  [#if tooltipKey == tooltip]
    [#local tooltip = "" /]
  [/#if]
  [#if readOnly]
    [#local tooltip = theme.optionalMessage("{tooltip}readOnly")/]
  [/#if]

  [#local leftAddon = field.data.leftAddon!'info' /]
  [#if field.control == "checkbox"]
    [#if key == "registration.roles"]
      [@roles field key tooltip/]
    [#-- checkbox type must have options as enforced by the API   --]
    [#elseif field.options?has_content && field.options?size > 1]
      [#if field.type == "bool"]
        [#-- When bool, we will have at most, two value [true & false]. 'true' will always be checked and 'false' will always be unchecked.  --]
        [@control.checkbox id="${fieldId}" name="${key}" value="true" uncheckedValue="false" required=field.required autofocus=autofocus labelValue="${theme.optionalMessage(key)}" tooltip="${tooltip}"/]
      [#else]
        [@control.checkbox_list id="${fieldId}" name="${key}" required=field.required autofocus=autofocus items=fusionAuth.convert_themed_field_options(field, theme) labelValue="${theme.optionalMessage(key)}" tooltip="${tooltip}"/]
      [/#if]
    [#else]
      [#-- Checkbox with only 1 option--]
      [@control.checkbox id="${fieldId}" name="${key}" value=field.options.get(0) required=field.required autofocus=autofocus labelValue="${theme.optionalMessage(key)}" tooltip="${tooltip}"/]
    [/#if]
  [#elseif field.control == "number"]
    [@control.number id="${fieldId}" name="${key}" required=field.required autofocus=autofocus placeholder=placeholder labelValue="${theme.optionalMessage(key)}" tooltip="${tooltip}"/]
  [#elseif field.control == "password"]
    [@control.password id="${fieldId}" type="password" name="${key}" autocomplete="new-password" autofocus=autofocus labelValue="${theme.optionalMessage(key)}" placeholder=placeholder tooltip="${tooltip}"/]
  [#elseif field.control == "radio"]
    [@control.radio_list id="${fieldId}" name="${key}" required=field.required autofocus=autofocus items=fusionAuth.convert_themed_field_options(field, theme) labelValue="${theme.optionalMessage(key)}" tooltip="${tooltip}"/]
  [#elseif field.control == "select"]
    [#if key == "user.preferredLanguages" || key == "registration.preferredLanguages"]
      [@control.locale_select multiple=true name="${key}" labelValue="${theme.optionalMessage(key)}" tooltip="${tooltip}"/]
    [#elseif key == "user.timezone" || key == "registration.timezone"]
      [@control.select items=timezones name="${key}" headerValue="" headerL10n="no-timezone-selected" labelValue="${theme.optionalMessage(key)}" tooltip="${tooltip}"/]
    [#else]
      [@control.select id="${fieldId}" name="${key}" required=field.required autofocus=autofocus items=fusionAuth.convert_themed_field_options(field, theme) labelValue="${theme.optionalMessage(key)}" tooltip="${tooltip}"/]
    [/#if]
  [#elseif field.control == "textarea"]
    [@control.textarea id="${fieldId}" name="${key}" required=field.required autofocus=autofocus labelValue="${theme.optionalMessage(key)}" placeholder=placeholder tooltip="${tooltip}" class="textarea resize vertical"/]
  [#elseif field.control == "text"]
    [#if field.type == "date"]
      [#if placeholder?? && placeholder != ""]
        [#local type = "text"/]
        [#local class = "date-picker" /]
      [#else]
        [#local type = "date"/]
        [#local class = "" /]
      [/#if]
      [@control.text id="${fieldId}" type="${type}" name="${key}" required=field.required autofocus=autofocus class="${class}" data_date_only=true labelValue="${theme.optionalMessage(key)}" placeholder=placeholder tooltip="${tooltip}"/]
    [#else]
       [#-- Add autocomplete="username|email" to username or email controls. --]
       [#if key == "user.username" || key == "user.email" || key == "registration.username"]
         [#local autCompleteValue = key?substring((key?index_of(".") + 1)) /]
         [@control.text id="${fieldId}" type="text" name="${key}" required=field.required autofocus=autofocus labelValue="${theme.optionalMessage(key)}" placeholder=placeholder tooltip="${tooltip}" disabled=readOnly autocomplete="${autCompleteValue}"/]
       [#else]
         [@control.text id="${fieldId}" type="text" name="${key}" required=field.required autofocus=autofocus labelValue="${theme.optionalMessage(key)}" placeholder=placeholder tooltip="${tooltip}" disabled=readOnly /]
       [/#if]
    [/#if]
  [/#if]
[/#macro]

[#macro disclosureButton detailId labelKey="toggle-details"]
[#-- The expand/collapse control for a listing's detail row, paired with disclosureRow. initRowDisclosure
     (src/main/typescript/tools/row-disclosure.ts) delegates from the document and keys off data-widget,
     aria-controls, aria-expanded and data-icon, so those four attributes are the contract. --]
[#-- @ftlvariable name="detailId" type="java.lang.String" --]
[#-- @ftlvariable name="labelKey" type="java.lang.String" --]
  <button type="button" class="cursor-pointer text-slate-500 hover:text-indigo-500" data-widget="row-disclosure"
          aria-controls="${detailId}" aria-expanded="false" aria-label="${message.inline(labelKey)}">
    <i class="fa fa-angle-down text-lg transition-transform duration-200" data-icon></i>
  </button>
[/#macro]

[#macro disclosureRow detailId colspan]
[#-- The detail row that a disclosureButton expands. It renders hidden, and its id is what the button points at with
     aria-controls, so the two ids have to match or the button silently does nothing. --]
[#-- @ftlvariable name="detailId" type="java.lang.String" --]
[#-- @ftlvariable name="colspan" type="int" --]
  <tr id="${detailId}" class="bg-slate-50" hidden>
    <td colspan="${colspan}" class="px-4 py-6">
      [#nested/]
    </td>
  </tr>
[/#macro]

[#macro formattedText id="" labelData={}]
  [#-- @ftlvariable name="id" type="java.lang.String" --]
  [#-- @ftlvariable name="labelData" type="java.util.Map<java.lang.String, java.lang.String>" --]
  <pre class="formatted-text block w-full rounded-md bg-slate-50 px-3 py-1.5 text-base text-slate-600 outline-1 -outline-offset-1 outline-slate-300 placeholder:text-slate-400 focus:outline-2 focus:-outline-offset-2 focus:outline-indigo-500 sm:text-sm/6 overflow-x-scroll">[#nested/]</pre>
[/#macro]

[#macro linkButton text variant="normal" disabled=false name="" value="" id="" type="button" class=""]
[#-- Buttons that look like links --]
[#-- @ftlvariable name="text" type="java.lang.String" --]
[#-- @ftlvariable name="variant" type="java.lang.String" --]
[#-- @ftlvariable name="disabled" type="boolean" --]
[#-- @ftlvariable name="name" type="java.lang.String" --]
[#-- @ftlvariable name="value" type="java.lang.String" --]
[#-- @ftlvariable name="id" type="java.lang.String" --]
[#-- @ftlvariable name="type" type="java.lang.String" --]
[#-- @ftlvariable name="class" type="java.lang.String" --]
  <button
      class="link-button cursor-pointer ${(variant == "delete")?then("text-delete-button hover:text-delete-button-hover", "text-link hover:text-link-hover")} hover:underline ${class}"
      [#if id?has_content]id="${id}"[/#if]
          [#if name?has_content]name="${name}"[/#if]
          [#if value?has_content]value="${value}"[/#if]
          [#if disabled]disabled[/#if]
      type="${type}"
  >
      ${text}
  </button>
[/#macro]

[#macro option value selected=false disabled=false dataAttributes={}]
  [#-- @ftlvariable name="value" type="java.lang.String" --]
  [#-- @ftlvariable name="selected" type="boolean" --]
  [#-- @ftlvariable name="dataAttributes" type="java.util.Map<java.lang.String, java.lang.String>" --]
  <option
    [#if selected]selected="selected"
    [/#if]value="${value}"
    [#if disabled]disabled[/#if]
  >
    [#nested /]
  </option>
[/#macro]

[#function outline hasError=false]
  [#-- @ftlvariable name="hasError" type="boolean" --]
  [#--outline-slate-300 focus-within:outline-2 focus-within:-outline-offset-2 focus-within:outline-indigo-500--]

  [#if hasError]
    [#return " outline-1 -outline-offset-1 outline-rose-300 focus-within:outline-2 focus-within:-outline-offset-2 focus-within:outline-rose-600"/]
  [#else]
    [#return " outline-1 -outline-offset-1 outline-slate-300 focus-within:outline-2 focus-within:-outline-offset-2 focus-within:outline-indigo-500"/]
  [/#if]

[/#function]

[#macro radioButton id="" name="" checked=false class="" ariaLabel=""]
[#-- A radio button control. --]
[#-- @ftlvariable name="id" type="java.lang.String" --]
[#-- @ftlvariable name="name" type="java.lang.String" --]
[#-- @ftlvariable name="checked" type="boolean" --]
[#-- @ftlvariable name="class" type="java.lang.String" --]
[#-- @ftlvariable name="ariaLabel" type="java.lang.String" --]
  <input type="radio"
         [#if id?has_content]id="${id}"[/#if]
          [#if name?has_content]name="${name}"[/#if]
          [#if checked]checked[/#if]
          [#if ariaLabel?has_content]aria-label="${ariaLabel}"[/#if]
         class="relative size-4 appearance-none rounded-full border border-slate-300 bg-white before:absolute before:inset-1 before:rounded-full before:bg-white not-checked:before:hidden checked:border-indigo-500 checked:bg-indigo-600 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-500 disabled:border-slate-300 disabled:bg-slate-100 disabled:before:bg-slate-400 forced-colors:appearance-auto forced-colors:before:hidden ${class}"
  />
[/#macro]

[#macro roles field key tooltip]
  [#-- @ftlvariable name="field" type="java.lang.Object" --]
  [#-- @ftlvariable name="key" type="java.lang.String" --]
  [#-- @ftlvariable name="tooltip" type="java.lang.String" --]
  <div id="application-roles" class="form-row" data-disabled="${(!canEditRoles)?c}">
  [#if field.options?has_content]
    [@checkboxGroup id="registration_roles" label="${theme.optionalMessage(key)}" tooltip=tooltip]
      [#list application.roles as role]
        [#assign optionId = "registration.roles-" + role_index/]
        [@controls.checkbox
          id="${optionId}"
          name="registration.roles"
          value="${role.name}"
          dataAttributes={"super-role": role.isSuperRole?string}
          label="${role.display}"
        /]
      [/#list]
    [/@checkboxGroup]
  [#else]
    <label>[@control.message key="registration.roles"/]</label>
    <span>[@control.message key="no-roles"/]</span>
  [/#if]
  </div>
[/#macro]

[#macro select name="" id="" label="" labelKey="" disabled=false noLabel=false required=false tooltip="" multiple=false tooltipKey="" wideTooltip="" wideTooltipKey="" errorMessages=[] dataAttributes={} class=""]
  [#-- @ftlvariable name="name" type="java.lang.String" --]
  [#-- @ftlvariable name="id" type="java.lang.String" --]
  [#-- @ftlvariable name="label" type="java.lang.String" --]
  [#-- @ftlvariable name="disabled" type="boolean" --]
  [#-- @ftlvariable name="noLabel" type="boolean" --]
  [#-- @ftlvariable name="required" type="boolean" --]
  [#-- @ftlvariable name="tooltip" type="java.lang.String" --]
  [#-- @ftlvariable name="multiple" type="boolean" --]
  [#-- @ftlvariable name="tooltipKey" type="java.lang.String" --]
  [#-- @ftlvariable name="errorMessages" type="java.util.List<java.lang.String>" --]
  [#-- @ftlvariable name="dataAttributes" type="java.util.Map<java.lang.String, java.lang.String>" --]
  [#-- @ftlvariable name="class" type="java.lang.String" --]
  <div class="select flex flex-col grow">
    [#if !noLabel]
      [@wrappers.controlLabel disabled=disabled required=required tooltip=tooltip tooltipKey=tooltipKey wideTooltip=wideTooltip wideTooltipKey=wideTooltipKey]
        [#if label?has_content]
          ${label}
        [#elseif labelKey?has_content]
          [@message.print key=labelKey /]
        [/#if]
      [/@wrappers.controlLabel]
    [/#if]
    [#if !multiple]
      <label class="select">
    [/#if]
    <div class="grid grid-cols-1 rounded-md ${outline(errorMessages?size > 0)} ${class}">
      <select
        [#if id?has_content]id="${id}"[/#if]
        [#if name?has_content]name="${name}"[/#if]
        [#if disabled]disabled[/#if]
        [#if multiple]multiple="multiple"[/#if]
        ${functions.dataAttributes(dataAttributes)}
        class="col-start-1 row-start-1 w-full appearance-none rounded-md bg-white py-1.5 pr-8 pl-3 text-base text-slate-900 outline-1 -outline-offset-1 outline-slate-300 focus:outline-2 focus:-outline-offset-2 focus:outline-indigo-500 sm:text-sm/6 disabled:text-slate-400 disabled:bg-slate-50 disabled:outline-slate-200 placeholder:text-slate-400 ${class}">
        [#nested /]
      </select>
        [#if !multiple]
          <svg aria-hidden="true"
               class="pointer-events-none col-start-1 row-start-1 mr-2 size-5 self-center justify-self-end text-slate-500 sm:size-4"
               data-slot="icon" fill="currentColor" viewBox="0 0 16 16">
              <path clip-rule="evenodd"
                    d="M4.22 6.22a.75.75 0 0 1 1.06 0L8 8.94l2.72-2.72a.75.75 0 1 1 1.06 1.06l-3.25 3.25a.75.75 0 0 1-1.06 0L4.22 7.28a.75.75 0 0 1 0-1.06Z"
                    fill-rule="evenodd"/>
          </svg>
        [/#if]
    </div>
    [#if !multiple]
      </label>
    [/#if]
    [#list errorMessages as msg]
      [@wrappers.errorMessage msg=msg /]
    [/#list]
  </div>
[/#macro]

[#macro tabButton label no_translate=false]
  [#-- @ftlvariable name="label" type="java.lang.String" --]
  [#-- @ftlvariable name="no_translate" type="boolean" --]
  <button type="button" class="tab-button aria-selected:text-slate-900 aria-selected:border-b-highlight tab-button border-b-2 border-transparent text-slate-500 hover:border-slate-300 hover:text-slate-700 px-4 py-3 text-sm font-medium whitespace-nowrap">
    [#if no_translate]
      ${label}
    [#else]
      [@message.print key=label /]
    [/#if]
  </button>
[/#macro]

[#macro tabsPanel id="" keys=[] no_translate=false]
  [#-- @ftlvariable name="id" type="java.lang.String" --]
  [#-- @ftlvariable name="keys" type="java.util.List<java.lang.String>" --]
  [#-- @ftlvariable name="no_translate" type="boolean" --]
  <div class="tabs-panel-container w-full mt-6">
    <el-tab-group [#if id??]id="${id}"[/#if]>
      <el-tab-list>
        <div class="tab-list-container border-b border-slate-300 overflow-x-scroll flex no-wrap mb-6">
          [#list keys as key]
            [@tabButton key no_translate/]
          [/#list]
        </div>
      </el-tab-list>
      <el-tab-panels>
        [#list keys as key]
          <div id="${key}">[#nested key key?index /]</div>
        [/#list]
      </el-tab-panels>
    </el-tab-group>
  </div>
[/#macro]

[#macro text name="" label="" id="" value="" type="text" disabled=false rightAddon="" rightAddonText="" rightAddonButton="" rightAddonRaw="" leftAddon="" leftAddonText="" leftAddonRaw="" placeholder="" tooltip="" tooltipKey="" wideTooltip="" wideTooltipKey="" autocapitalize="none" autocomplete="off" autocorrect="off" spellcheck="off" errorMessages=[] class="" borderClass="" required=false]
  [#-- @ftlvariable name="name" type="java.lang.String" --]
  [#-- @ftlvariable name="label" type="java.lang.String" --]
  [#-- @ftlvariable name="id" type="java.lang.String" --]
  [#-- @ftlvariable name="value" type="java.lang.String" --]
  [#-- @ftlvariable name="type" type="java.lang.String" --]
  [#-- @ftlvariable name="disabled" type="boolean" --]
  [#-- @ftlvariable name="rightAddon" type="java.lang.String" --]
  [#-- @ftlvariable name="rightAddonText" type="java.lang.String" --]
  [#-- @ftlvariable name="rightAddonButton" type="java.lang.String" --]
  [#-- @ftlvariable name="rightAddonRaw" type="java.lang.String" --]
  [#-- @ftlvariable name="leftAddon" type="java.lang.String" --]
  [#-- @ftlvariable name="leftAddonText" type="java.lang.String" --]
  [#-- @ftlvariable name="leftAddonRaw" type="java.lang.String" --]
  [#-- @ftlvariable name="placeholder" type="java.lang.String" --]
  [#-- @ftlvariable name="tooltip" type="java.lang.String" --]
  [#-- @ftlvariable name="tooltipKey" type="java.lang.String" --]
  [#-- @ftlvariable name="wideTooltip" type="java.lang.String" --]
  [#-- @ftlvariable name="wideTooltipKey" type="java.lang.String" --]
  [#-- @ftlvariable name="autocapitalize" type="java.lang.String" --]
  [#-- @ftlvariable name="autocomplete" type="java.lang.String" --]
  [#-- @ftlvariable name="autocorrect" type="java.lang.String" --]
  [#-- @ftlvariable name="spellcheck" type="java.lang.String" --]
  [#-- @ftlvariable name="errorMessages" type="java.util.List<java.lang.String>" --]
  [#-- @ftlvariable name="class" type="java.lang.String" --]
  [#-- @ftlvariable name="borderClass" type="java.lang.String" --]
  [#-- @ftlvariable name="required" type="boolean" --]
  <div class="text flex flex-col grow">
    [#-- ensure that we send the appropriate dateTimeFormat if none is specified --]
    [#if tooltip?has_content || tooltipKey?has_content || wideTooltip?has_content || wideTooltipKey?has_content || label?has_content]
      [#assign tid = (id?has_content)?then(id, name?replace('.', '_'))/]
      [@wrappers.controlLabel id=tid disabled=disabled tooltip=tooltip tooltipKey=tooltipKey required=required]
        ${label}
      [/@wrappers.controlLabel]
    [/#if]

    [#assign leftAddonClasses = ''/]
    [#assign rightAddonClasses = ''/]
    [#if rightAddon?has_content || rightAddonText?has_content || rightAddonButton?has_content || rightAddonRaw?has_content ]
      [#assign rightAddonClasses = 'rounded-r-none'/]
    [/#if]
    [#if leftAddon?has_content || rightAddon?has_content || leftAddonText?has_content || rightAddonText?has_content || rightAddonButton?has_content || rightAddonRaw?has_content ]
    <div class="input-addon-group flex">
      [#if leftAddon?has_content]
        <span class="icon"><i class="fa fa-${leftAddon}"></i></span>
      [/#if]
      [#if leftAddonText?has_content]
        <span class="text">${leftAddonText}</span>
      [/#if]
    [/#if]
    <div class="flex rounded-md ${outline(errorMessages?size > 0)} ${rightAddonClasses} flex-grow ${borderClass}">
      [#if leftAddon?has_content || leftAddonText?has_content || leftAddonRaw?has_content]
        <div class="flex self-stretch items-center rounded-l-md bg-slate-100 pl-3 pr-1 text-base text-slate-500 sm:text-sm/6">
          [#if leftAddon?has_content]
            <div class="flex text-slate-400 self-stretch items-center">
              [@helpers.heroicon sprite=leftAddon type='mini' /]
            </div>
            [#assign leftAddonClasses = 'rounded-l-none grow ml-[-2px]'/]
          [/#if]
          [#if leftAddonText?has_content]
            ${leftAddonText}
            [#assign leftAddonClasses = 'rounded-l-none grow ml-[-2px]'/]
          [/#if]
          [#if leftAddonRaw?has_content]
            [#noautoesc]
              ${leftAddonRaw}
            [/#noautoesc]
            [#assign leftAddonClasses = 'rounded-l-none grow ml-[-2px]'/]
          [/#if]
        </div>
      [/#if]

      <input
        [#if id?has_content]id="${id}"[/#if]
        [#if name?has_content]name="${name}"[/#if]
        type="${type}"
        [#if value?has_content]value="${value}"[/#if]
        autocapitalize="${autocapitalize}"
        autocomplete="${autocomplete}"
        autocorrect="${autocorrect}"
        spellcheck="${spellcheck}"
        [#if placeholder?has_content]placeholder="${placeholder}"[/#if]
        [#if disabled]disabled[/#if]
        class="focus:border-0 focus:outline-none block w-full bg-white px-1 py-1.5 pl-3 text-base placeholder:text-sm sm:text-sm/6 disabled:bg-slate-100 disabled:text-slate-400 disabled:outline-slate-200 [#if errorMessages?size > 0] text-rose-900 placeholder:text-rose-300 [#else] text-slate-900 placeholder:text-slate-400 [/#if] [#if leftAddonClasses??] ${leftAddonClasses}[/#if] [#if rightAddonClasses??] ${rightAddonClasses}[/#if] ${class}"/>[#t/]
    </div>
    [#list errorMessages as msg]
      [@wrappers.errorMessage msg=msg /]
    [/#list]
    [#if leftAddon?has_content || rightAddon?has_content || leftAddonText?has_content || rightAddonText?has_content || rightAddonButton?has_content || rightAddonRaw?has_content ]
      [#if rightAddon?has_content]
        <span class="icon"><i class="fa fa-${rightAddon}"></i></span>
      [/#if]
      [#if rightAddonText?has_content]
        <span class="text-slate-500 px-3 flex items-center text-sm bg-slate-100 rounded-r-md outline-1 -outlinw-offset-1 outline-slate-300 sm:text-sm/6">${rightAddonText}</span>[#t/]
      [/#if]
      [#if rightAddonButton?has_content]
        <a class="bg-indigo-600 text-white px-4 flex items-center text-sm rounded-r-md outline outline-indigo-500 hover:bg-indigo-700 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-500 cursor-pointer right-addon-button">${rightAddonButton}</a>[#t/]
      [/#if]
      [#if rightAddonRaw?has_content]
        ${rightAddonRaw}
      [/#if]
  </div>
  [/#if]
  </div>
[/#macro]

[#macro titleLabel]
  <div class="border-b-1 border-slate-300 w-full pb-3">
    <h3 class="text-slate-900 text-lg font-semibold w-full">
      [#nested /]
    </h3>
  </div>
[/#macro]

[#macro toggle id="" name="" value="" uncheckedValue="" tooltip="" tooltipKey="" widetooltip="" wideTooltipKey="" errorMessages=[]]
  [#-- @ftlvariable name="id" type="java.lang.String" --]
  [#-- @ftlvariable name="name" type="java.lang.String" --]
  [#-- @ftlvariable name="value" type="java.lang.String" --]
  [#-- @ftlvariable name="uncheckedValue" type="java.lang.String" --]
  [#-- @ftlvariable name="tooltip" type="java.lang.String" --]
  [#-- @ftlvariable name="tooltipKey" type="java.lang.String" --]
  [#-- @ftlvariable name="widetooltip" type="java.lang.String" --]
  [#-- @ftlvariable name="wideTooltipKey" type="java.lang.String" --]
  [#-- @ftlvariable name="errorMessages" type="java.util.List<java.lang.String>" --]
  [#-- @ftlvariable name="attributes" type="java.util.Map<java.lang.String, java.lang.String>" --]
  [@wrappers.controlLabel id=id includeFor=true tooltip=tooltip tooltipKey=tooltipKey wideTooltip=widetooltip wideTooltipKey=wideTooltipKey/]
  <input type="hidden" name="__cb_${name}" value="${uncheckedValue}"/>
  <div class="toggle group relative inline-flex w-11 shrink-0 rounded-full bg-slate-200 p-0.5 inset-ring inset-ring-slate-900/5 outline-offset-2 outline-indigo-500 transition-colors duration-200 ease-in-out has-checked:bg-indigo-600 has-focus-visible:outline-2">
    <span class="size-5 rounded-full bg-white shadow-xs ring-1 ring-slate-900/5 transition-transform duration-200 ease-in-out group-has-checked:translate-x-5"></span>
    <input type="checkbox" class="absolute inset-0 appearance-none focus:outline-hidden"/>
  </div>
  [#list errorMessages as msg]
    [@wrappers.errorMessage msg=msg /]
  [/#list]
[/#macro]

[#macro viewSectionLabel]
  <div class="border-b-1 border-slate-200 w-full pb-3">
    <h3 class="text-slate-900 text-base font-semibold w-full">
      [#nested /]
    </h3>
  </div>
[/#macro]

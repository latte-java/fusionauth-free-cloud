[#ftl/]
[#-- @ftlvariable name="canEditRoles" type="boolean" --]
[#import "message.ftl" as message/]
[#import "wrappers.ftl" as wrappers /]

[#-- Functions --]
[#function hashToAttributes hash]
  [#assign result = ""/]
  [#list hash?keys as key]
    [#assign result = result + " ${key?string?replace('_', '-')}=${hash[key]?string}"/]
  [/#list]
   [#-- Return an extra space to ensure it can but up against anything else --]
  [#return result  + " "]
[/#function]

[#-- used to help admin-button support links from keys in properties files --]
[#function getContextPathPrefix href]
  [#-- Safely handle both plain strings and markup_output objects --]
  [#if href?is_markup_output]
    [#return href?markup_string?starts_with('/')?then(request.contextPath, '') /]
  [#else]
    [#return href?starts_with('/')?then(request.contextPath, '') /]
  [/#if]
[/#function]

[#-- Truncate the string at the max length and add a title tag if the length is exceeded. --]
[#macro truncate string maxLength default="\x2013"]
  [#if string?has_content]
    [#if string?length lte maxLength]
      ${string}
    [#else]
      <span title="${string}">${string?substring(0, maxLength - 1)}&hellip;</span>
    [/#if]
  [#else]
    ${default}
  [/#if]
[/#macro]

[#macro avatar user]
[#if user.imageUrl??]
  <img src="${user.imageUrl}" class="size-9 rounded-full object-cover" alt="profile image"/>
[#elseif user.lookupEmail()??]
  <img src="${function.gravatar(user.lookupEmail(), 200)}" class="size-9 rounded-full object-cover" alt="profile image"/>
[#else]
  <img src="${request.contextPath}/images/missing-user-image.svg" class="size-9 rounded-full object-cover" alt="profile image"/>
[/#if]
[/#macro]

[#-- Sized and coloured for a badge, so it cannot go through the heroicon function, which fixes size-5 and a hover colour. --]
[#macro badgeIcon sprite sheet]
  <svg xmlns="http://www.w3.org/2000/svg" viewBox="${(sheet == 'micro')?then('0 0 16 16', '0 0 20 20')}" fill="currentColor" class="mr-1 size-3.5 shrink-0"
       aria-hidden="true">
    <use xlink:href="/assets/icons/heroicons-${sheet}.svg#${sprite}"></use>
  </svg>
[/#macro]

[#-- icon=true adds a shape to the states that need attention, so colour is not the only thing carrying the meaning. --]
[#macro badge label type id="" tooltipKey="" icon=false]
  [#if type == "badge"]
    [#assign class = "inline-flex items-center rounded-md bg-slate-50 px-2 py-1 text-xs font-medium text-slate-600 ring-1 ring-slate-500/10 ring-inset"/]
  [#elseif type == "failed"]
    [#assign class = "inline-flex items-center rounded-md bg-rose-50 px-2 py-1 text-xs font-medium text-rose-700 ring-1 ring-rose-600/10 ring-inset"/]
  [#elseif type == "warning"]
    [#assign class = "inline-flex items-center rounded-md bg-amber-50 px-2 py-1 text-xs font-medium text-amber-800 ring-1 ring-amber-600/20 ring-inset"/]
  [#elseif type == "active"]
    [#assign class = "inline-flex items-center rounded-md bg-teal-50 px-2 py-1 text-xs font-medium text-teal-700 ring-1 ring-teal-600/20 ring-inset"/]
  [#elseif type == "default"]
    [#assign class = "inline-flex items-center rounded-md bg-blue-50 px-2 py-1 text-xs font-medium text-blue-700 ring-1 ring-blue-700/10 ring-inset"/]
  [#else]
    [#assign class = "inline-flex items-center rounded-md bg-slate-50 px-2 py-1 text-xs font-medium text-slate-600 ring-1 ring-slate-500/10 ring-inset"/]
  [/#if]
  [#-- Success gets no icon on purpose. It is the common state, and marking it too makes the problem rows harder to find. --]
  [#if icon && type == "failed"]
    [#local iconSprite = "x-circle"/]
    [#local iconSheet = "mini"/]
  [#elseif icon && type == "warning"]
    [#local iconSprite = "exclamation-triangle"/]
    [#local iconSheet = "micro"/]
  [/#if]
  <span class="${class}" popovertarget="${id}-tooltip">[#t]
    [#if iconSprite??][@badgeIcon sprite=iconSprite sheet=iconSheet/][/#if][#t]
    ${label}[#t]
  </span>
  [#if tooltipKey?has_content]
    [@wrappers.tooltip id="${id}-tooltip" key=tooltipKey /]
  [/#if]
[/#macro]

[#macro avatarDropdown user]
[#if user.imageUrl??]
  [#local imgSrc="${user.imageUrl}"/]
[#elseif user.lookupEmail()??]
  [#local imgSrc="${function.gravatar(user.lookupEmail(), 44)}"/]
[#else]
  [#local imgSrc="${request.contextPath}/images/missing-user-image.svg"/]
[/#if]
<el-dropdown class="relative group block">
  <button class="flex items-center gap-x-3 w-full max-w-full cursor-pointer rounded px-3 py-1.5 hover:bg-slate-100" id="menu-button-22" type="button" aria-haspopup="menu" aria-controls="menu-21" aria-expanded="false" popovertarget="menu-21">
    <img alt=""
         class="inline-block size-11 min-w-11 rounded-full object-cover border border-slate-200 bg-slate-700"
         src="${imgSrc}"/>
    <div class="min-w-0 grow text-left">
        <p class="text-[0.9375rem] font-medium text-slate-900 truncate">${ftlCurrentUser.name!ftlCurrentUser.login}</p>
        <p class="text-xs text-slate-500 truncate">${ftlCurrentUser.login!''}</p>
    </div>
    <svg class="group size-5 shrink-0 text-slate-400" fill="none" stroke="currentColor" stroke-width="1.5"
         viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
        <path d="M8.25 15 12 18.75 15.75 15m-7.5-6L12 5.25 15.75 9" stroke-linecap="round"
              stroke-linejoin="round"/>
    </svg>



  </button>

  <el-menu anchor="bottom end" class="w-56 origin-top-right divide-y font-medium text-left divide-slate-100 rounded-md bg-white shadow-lg outline-1 outline-black/5 transition transition-discrete [--anchor-gap:--spacing(2)] data-closed:scale-95 data-closed:transform data-closed:opacity-0 data-enter:duration-100 data-enter:ease-out data-leave:duration-75 data-leave:ease-in" popover="manual" id="menu-21" aria-labelledby="menu-button-22" role="menu">
      <div class="py-1">
          <a class="block px-4 py-2 text-sm text-slate-900 hover:bg-slate-100 focus:text-slate-900 focus:outline-hidden" href="${request.contextPath}/admin/user/manage/${ftlCurrentUser.id}?tenantId=${ftlCurrentUser.tenantId}" id="item-23" role="menuitem" tabindex="-1">Manage Profile</a>
      </div>

      <div class="py-1 font-semibold text-slate-900 text-xs">
          <p class="block px-4 mt-2 ">Location: <span class="text-slate-500">${((fusionAuth.currentLocation()!{}).displayString)!''}</span></p>
          <p class="block px-4 py-2">IP: <span class="text-slate-500">${(currentIPAddress)!''}</span></p>
      </div>
  </el-menu>
</el-dropdown>
[/#macro]

[#macro icon fileName path="/assets/icons/" sprite="" size=6 id="" tooltipKey="" tooltipText="" h=24 w=24]
  <svg xmlns="http://www.w3.org/2000/svg"
       viewBox="0 0 ${w} ${h}" fill="currentColor" data-slot="icon" aria-hidden="true"
       class="size-${size} shrink-0 group-hover:text-indigo-500"
        [#if id?has_content]id="${id}"[/#if]
        [#if tooltipKey?has_content]popovertarget="${id}-tooltip"[/#if]
       >
    <use xlink:href="${path}${fileName}.svg[#if sprite?has_content]#${sprite}[/#if]"></use>
  </svg>
  [#if tooltipKey?has_content]
    [@wrappers.tooltip id="${id}-tooltip" key=tooltipKey text=tooltipText /]
  [/#if]
[/#macro]

[#macro heroicon sprite type="outline"]
  ${heroicon_function(sprite, type)}
[/#macro]

[#function heroicon_function sprite type="outline"]
  [#if type=="outline"]
    [#return '<svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-6 shrink-0 group-hover:text-indigo-500">
      <use xlink:href="/assets/icons/heroicons-outline.svg#${sprite}"></use>
    </svg>'?no_esc/]
  [#elseif type=="solid"]
    [#return '<svg xmlns="http://www.w3.org/2000/svg"  viewBox="0 0 24 24" fill="currentColor" class="size-6 shrink-0 group-hover:text-indigo-500">
      <use xlink:href="/assets/icons/heroicons-solid.svg#${sprite}"></use>
    </svg>'?no_esc/]
  [#elseif type=="mini"]
    [#return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="currentColor" class="size-5 shrink-0 group-hover:text-indigo-500">
      <use xlink:href="/assets/icons/heroicons-mini.svg#${sprite}"></use>
    </svg>'?no_esc/]
  [#elseif type=="micro"]
    [#return '<svg xmlns="http://www.w3.org/2000/svg"  viewBox="0 0 16 16" fill="currentColor" class="size-4 shrink-0 group-hover:text-indigo-500">
      <use xlink:href="/assets/icons/heroicons-micro.svg#${sprite}"></use>
    </svg>'?no_esc/]
  [#elseif type=="cards"]
    [#return '<svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor" class="w-5 h-5 text-indigo-600">
      <use xlink:href="/assets/icons/card-icons.svg?v=2#${sprite}"></use>
    </svg>'?no_esc/]
  [/#if]
[/#function]

[#-- Prefer [@control.select/] - use this if you don't need the backing portion of prime --]
[#macro select options=[] labelKey="" id="" attributes...]
[#if labelKey?has_content && labelKey != ""]
<label for="${id}">[@message.print key="${labelKey}"/]</label>
[/#if]
<label class="select">
  [#if attributes['leftAddon']?? || attributes['rightAddon']??]
  <div class="input-addon-group">
    [#if attributes['leftAddon']??]
      <span class="icon"><i class="fa fa-${attributes['leftAddon']}"></i></span>
    [/#if]
  [/#if]
  <select class="select" id="${id}">
    [#list options as option]
      <option value="${option}">${option}</option>
    [/#list]
  </select>
  [#if attributes['leftAddon']?? || attributes['rightAddon']??]
    [#if attributes['rightAddon']??]
      <span class="icon"><i class="fa fa-${attributes['rightAddon']}"></i></span>
    [/#if]
  </div>
  [/#if]
</label>
[/#macro]

[#macro fauxCheckbox name="" labelKey="" uncheckedValue="" includeFormRow=true id="" tooltip="" attributes...]
  [#local id=id?has_content?then(id, name)/]
  [#if includeFormRow]
<div [#if id?has_content]id="${id}-form-row"[/#if] class="form-row">
  [/#if]
  [#if labelKey!="empty" && (labelKey?has_content || name?has_content)]
    <label [#if id?has_content]for="${id}"[/#if]>[@message.print key=labelKey?has_content?then(labelKey, name)/]</label>
  [/#if]
  [#if name != ""]
  <input type="hidden" name="__cb_${name}" value="${uncheckedValue}"/>
  [/#if]
  <label class="toggle" [#if tooltip?has_content]data-tooltip="${tooltip}"[/#if]><input type="checkbox"[#if id?has_content] id="${id}"[/#if] ${hashToAttributes(attributes)}/><span class="rail"></span><span class="pin"></span></label>
  [#if includeFormRow]
</div>
  [/#if]
[/#macro]

[#macro customFormRow id="" labelKey="" required=false tooltip="" classes=""]
<div class="form-row ${classes}">
  [#if labelKey?has_content][#t/]
    <label for="${id}"[#if fieldMessages?size > 0 && fieldMessages?keys?seq_contains(labelKey)] class="error"[/#if]>[@message.print key=labelKey/][#if required]<span class="required text-rose-700">*</span>[/#if][#t/]
    [#if tooltip?has_content][#t/]
    <i class="fa fa-info-circle" data-tooltip="${tooltip}"></i>[#t/]
    [/#if][#t/]
    </label>[#t/]
  [#elseif labelKey == "empty"]
  <label></label>
  [/#if]
  <div class="inline-block">
    [#nested/]
  </div>
</div>
[/#macro]

[#function approximateFromMinutes minutes]
  [#if minutes <= 90] [#-- less than or equal to 90 minutes --]
    [#return  minutes + " " + function.message((minutes > 1)?then("MINUTES", "MINUTE"))/]
  [#elseif minutes < 2880] [#-- less than to 48 hours --]
    [#local hours = (minutes / (60))?string("##0")/]
    [#return ((minutes % 60) != 0)?then("~", "") + hours + " " + function.message(((minutes / 60) > 1)?then("HOURS", "HOUR"))/]
  [#else]
    [#local days = (minutes / (24 * 60))?string("##0")/]
    [#return ((minutes % (24 * 60)) != 0)?then("~", "") + days + " " + function.message(((minutes / (24 * 60)) > 1)?then("DAYS", "DAY"))/]
  [/#if]
[/#function]

[#function approximateFromSeconds seconds=0]
  [#if !seconds?has_content]
   [#return ""/]
  [/#if]
  [#if seconds < 120]
    [#return seconds + " " + function.message((seconds > 1)?then("SECONDS", "SECOND"))/]/]
  [#elseif seconds <= 5400] [#-- less than or equal to 90 minutes --]
    [#local minutes = (seconds / (60))?string("##0")/]
    [#return (seconds % (60) != 0)?then("~", "") + minutes + " " + function.message(((seconds / 60) > 1)?then("MINUTES", "MINUTE"))/]
  [#elseif seconds < 172800] [#-- less than to 48 hours --]
    [#local hours = (seconds / (60 * 60))?string("##0")/]
    [#return (seconds % (60 * 60) != 0)?then("~", "") + hours + " " + function.message(((seconds / (60 * 60)) > 1)?then("HOURS", "HOUR"))/]
  [#else]
    [#local days = (seconds / (24 * 60 * 60))?string("##0")/]
    [#return (seconds % (24 * 60 * 60) != 0)?then("~", "") + days + " " + function.message(((seconds / (24 * 60 * 60)) > 1)?then("DAYS", "DAY"))/]
  [/#if]
[/#function]

[#function approximateFromMilliSeconds milliseconds]
  [#if milliseconds < 1000]
    [#return milliseconds + " " + function.message((milliseconds > 1)?then("MILLISECONDS", "MILLISECOND"))/]/]
  [#else]
    [#local seconds = (milliseconds / (1000))?string("##0")/]
    [#return (milliseconds % (1000) != 0)?then("~", "") + seconds + " " + function.message(((milliseconds / 1000) > 1)?then("SECONDS", "SECOND"))/]
  [/#if]
[/#function]

[#function applicationName applications applicationId]
  [#list applications as application]
    [#if application.id == applicationId]
      [#return application.name/]
    [/#if]
  [/#list]
  [#return ""]
[/#function]

[#function tenantName tenantId=""]
  [#-- @ftlvariable name="tenantId" type="java.util.UUID" --]
  [#-- Not every table with a tenantId has a foreign key to it, so an unresolvable Id is normal. Show the Id rather than
       failing to render the page. --]
  [#return tenantId?has_content?then((tenants(tenantId).name)!tenantId?string, function.message("NONE"))/]
[/#function]

[#function tenantById tenantId]
  [#return tenantId?has_content?then(tenants(tenantId), "")/]
[/#function]

[#macro errors field]
[#if fieldMessages[field]?has_content]
  <span class="error ml-1 mt-1 text-[12px] text-rose-700 inline-flex items-center gap-1"><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="size-4 shrink-0" aria-hidden="true" focusable="false"><path fill-rule="evenodd" d="M12 2.25c-5.385 0-9.75 4.365-9.75 9.75s4.365 9.75 9.75 9.75 9.75-4.365 9.75-9.75S17.385 2.25 12 2.25Zm-1.72 6.97a.75.75 0 1 0-1.06 1.06L10.94 12l-1.72 1.72a.75.75 0 1 0 1.06 1.06L12 13.06l1.72 1.72a.75.75 0 1 0 1.06-1.06L13.06 12l1.72-1.72a.75.75 0 1 0-1.06-1.06L12 10.94l-1.72-1.72Z" clip-rule="evenodd"/></svg>[#list fieldMessages[field] as message]${message?no_esc}[#if message_has_next], [/#if][/#list]</span>
[/#if]
[/#macro]

[#--
  Renders field errors for a list field whose entries validate individually. Validation errors on such fields are
  keyed by the indexed path (e.g. "...verificationKeyIds[0]"), and the required/empty error is keyed by the base
  path ("...verificationKeyIds"). This surfaces both: the base-field error plus every indexed-entry error. Used by
  the verification-key tables, which are built from an autocomplete + hand-rolled table and so do not flow errors
  through a control macro. Distinct message texts are de-duplicated so the same message does not repeat per row.
--]
[#macro indexedErrors field]
    [#local seen = []/]
    [#list fieldMessages?keys as key]
        [#if key == field || key?starts_with(field + "[")]
            [#list fieldMessages[key] as message]
                [#if !seen?seq_contains(message)]
                    [#local seen = seen + [message]/]
                  <span class="error ml-1 mt-1 text-[12px] text-rose-700 inline-flex items-center gap-1"><svg xmlns="http://www.w3.org/2000/svg"
                                                                                                              viewBox="0 0 24 24" fill="currentColor"
                                                                                                              class="size-4 shrink-0"
                                                                                                              aria-hidden="true" focusable="false"><path
                          fill-rule="evenodd"
                          d="M12 2.25c-5.385 0-9.75 4.365-9.75 9.75s4.365 9.75 9.75 9.75 9.75-4.365 9.75-9.75S17.385 2.25 12 2.25Zm-1.72 6.97a.75.75 0 1 0-1.06 1.06L10.94 12l-1.72 1.72a.75.75 0 1 0 1.06 1.06L12 13.06l1.72 1.72a.75.75 0 1 0 1.06-1.06L13.06 12l1.72-1.72a.75.75 0 1 0-1.06-1.06L12 10.94l-1.72-1.72Z"
                          clip-rule="evenodd"/></svg>${message?no_esc}</span>
                [/#if]
            [/#list]
        [/#if]
    [/#list]
[/#macro]

[#function isFieldReadOnly field action editingYourself]
  [#local key = field.key/]
  [#local readOnly = false/]
  [#--
      Unless you have 'admin' or 'user_manager' - there are restrictions for email, username, password registration roles.
       - User edit: Cannot modify username, email or password, unless editing yourself.
       - Registration Add : Cannot add roles, you only get "default" roles assigned to the application.
       - Registration Edit : Cannot modify roles.
   --]
  [#if ((key == "user.username" || key == "user.email" || key == "user.password") && action == "edit") || key == "registration.roles"]
    [#local readOnly = !(fusionAuth.has_one_role("admin", "user_manager")) /]
  [/#if]

  [#-- You can always edit your own email or username --]
  [#if (key == "user.username" || key == "user.email") && action == "edit" && editingYourself]
    [#local readOnly = false/]
  [/#if]

  [#return readOnly/]
[/#function]

[#macro tableHeader property class="" sortType="string"]
[#if (s.orderBy!"")?contains(property)]
[#local direction = (s.orderBy!"")?contains(" desc")?then('sort-down', 'sort-up') /]
[/#if]
<th class="sortable ${direction!''} ${class!''}">[#rt/]
  <a href="?s.orderBy=${property}[#if (s.orderBy!"")?contains(property + " desc")]+asc[#else]+desc[/#if]" data-sort-type="${sortType}">[@message.print key=property/]</a>[#t/]
</th>[#rt/]
[/#macro]

[#function fieldHasError field]
  [#if fieldMessages[field]?has_content]
    [#return true /]
  [/#if]
  [#return false /]
[/#function]

[#function anyFieldHasErrors fieldList]
  [#list fieldList as field]
    [#if fieldHasError(field)]
      [#return true /]
    [/#if]
  [/#list]
  [#return false /]
[/#function]

[#-- Formatted log output component --]
[#macro formattedLog content]
  <div class="rounded-md border border-slate-200 bg-white p-4 my-4 shadow-xs">
    <pre class="code not-pushed log-content overflow-scroll max-h-72 text-xs leading-relaxed">${content}</pre>
  </div>
[/#macro]

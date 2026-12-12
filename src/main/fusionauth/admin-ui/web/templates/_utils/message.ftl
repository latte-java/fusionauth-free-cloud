[#ftl/]

[#-- Macros --]

[#macro alert type icon="" message="" heading="" includeDismissButton=true class=""]
[#if type=="info"]
  [#assign color="indigo"/]
  [#assign svg="<svg aria-hidden=\"true\" class=\"size-5 text-indigo-500\" data-slot=\"icon\" fill=\"currentColor\" viewBox=\"0 0 20 20\">
                    <path clip-rule=\"evenodd\" d=\"M18 10a8 8 0 1 1-16 0 8 8 0 0 1 16 0Zm-7-4a1 1 0 1 1-2 0 1 1 0 0 1 2 0ZM9 9a.75.75 0 0 0 0 1.5h.253a.25.25 0 0 1 .244.304l-.459 2.066A1.75 1.75 0 0 0 10.747 15H11a.75.75 0 0 0 0-1.5h-.253a.25.25 0 0 1-.244-.304l.459-2.066A1.75 1.75 0 0 0 9.253 9H9Z\" fill-rule=\"evenodd\"></path>
                </svg>"/]
[#elseif type=="warning"]
  [#assign color="amber"/]
  [#assign svg="<svg aria-hidden=\"true\" class=\"size-5 text-amber-500\" data-slot=\"icon\" fill=\"currentColor\" viewBox=\"0 0 20 20\">
                    <path clip-rule=\"evenodd\" d=\"M8.485 2.495c.673-1.167 2.357-1.167 3.03 0l6.28 10.875c.673 1.167-.17 2.625-1.516 2.625H3.72c-1.347 0-2.189-1.458-1.515-2.625L8.485 2.495ZM10 5a.75.75 0 0 1 .75.75v3.5a.75.75 0 0 1-1.5 0v-3.5A.75.75 0 0 1 10 5Zm0 9a1 1 0 1 0 0-2 1 1 0 0 0 0 2Z\" fill-rule=\"evenodd\"></path>
                </svg>"/]
[#elseif type=="error"]
  [#assign color="rose"/]
  [#assign svg="<svg aria-hidden=\"true\" class=\"size-5 text-rose-700\" data-slot=\"icon\" fill=\"currentColor\" viewBox=\"0 0 20 20\">
                    <path clip-rule=\"evenodd\" d=\"M10 18a8 8 0 1 0 0-16 8 8 0 0 0 0 16ZM8.28 7.22a.75.75 0 0 0-1.06 1.06L8.94 10l-1.72 1.72a.75.75 0 1 0 1.06 1.06L10 11.06l1.72 1.72a.75.75 0 1 0 1.06-1.06L11.06 10l1.72-1.72a.75.75 0 0 0-1.06-1.06L10 8.94 8.28 7.22Z\" fill-rule=\"evenodd\"></path>
                </svg>"/]
[#elseif type=="success"]
  [#assign color="teal"/]
  [#assign svg="<svg aria-hidden=\"true\" class=\"size-5 text-teal-600\" data-slot=\"icon\" fill=\"currentColor\" viewBox=\"0 0 20 20\">
                    <path clip-rule=\"evenodd\" d=\"M10 18a8 8 0 1 0 0-16 8 8 0 0 0 0 16Zm3.857-9.809a.75.75 0 0 0-1.214-.882l-3.483 4.79-1.88-1.88a.75.75 0 1 0-1.06 1.061l2.5 2.5a.75.75 0 0 0 1.137-.089l4-5.5Z\" fill-rule=\"evenodd\"></path>
                </svg>"/]
[/#if]

[#-- Since these classnames are generated they need to be here so they are included in the generated Tailwind CSS --]
[#-- text-indigo-500 text-indigo-400 border-indigo-200 border-l-indigo-500 text-indigo-400 bg-indigo-50 bg-indigo-100 ring-indigo-500 --]
[#-- text-rose-800 text-rose-700 text-rose-500 border-rose-500 border-rose-200 border-l-rose-500 text-rose-400 bg-rose-50 bg-rose-100 ring-rose-500 --]
[#-- text-amber-800 text-amber-500 border-amber-200 border-l-amber-500 text-amber-400 bg-amber-50 bg-amber-100 ring-amber-500 --]
[#-- text-teal-800 text-teal-500 border-teal-200 bg-teal-50 bg-teal-100 hover:bg-teal-100 hover:bg-indigo-100 hover:bg-rose-100 hover:bg-amber-100 text-indigo-800 --]
[#if type=="info"]
[/#if]
<div class="alert border border-${color}-200 bg-${color}-50 rounded px-4 py-3 w-full ${class}">
    <div class="flex items-center">
        <div class="flex items-center shrink-0">
          [#noautoesc]${svg}[/#noautoesc]
        </div>
        <div class="ml-3 flex w-full justify-between items-center">
          <div class="flex flex-col">
            [#if heading?has_content]
              <div class="text-sm font-medium text-${color}-800 mb-2">
                [#noautoesc]${heading}[/#noautoesc]
              </div>
            [/#if]
            <div class="flex items-center text-sm text-${color}-800 my-0">
                [#noautoesc]<span class="">${message}</span>[/#noautoesc]
                [#noautoesc][#nested/][/#noautoesc]
            </div>
          </div>
          [#if includeDismissButton]
            <a href="#" class="dismiss-button rounded-md bg-${color}-50 text-${color}-500 hover:bg-${color}-100 focus:ring-2 focus:ring-indigo-500 focus:ring-offset-2 focus:outline-hidden p-1"
                    type="button" data-dialog-role="close-button">
              <span class="sr-only">Close</span>
              <svg aria-hidden="true" class="size-5" data-slot="icon" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24">
                <path d="M6 18 18 6M6 6l12 12" stroke-linecap="round" stroke-linejoin="round"></path>
              </svg>
            </a>
          [/#if]
        </div>
    </div>
</div>
[/#macro]

[#macro alertColumn type icon message="" includeDismissButton=true columnClass=""]
  [#-- columnClass may be in scope from another macro --]
  [@alert message=message type=type icon=icon includeDismissButton=includeDismissButton class="${columnClass?has_content?then(columnClass, '')}"/]
[/#macro]

[#macro alertTopBanner type icon message="" includeDismissButton=true]
  [@alert message=message type=type icon=icon includeDismissButton=includeDismissButton class=" -mt-3 mb-5 "/]
[/#macro]

[#macro print key values=[]]
  [#local escapedValues = [] /]
  [#list values as value]
    [#local escapedValues += [value?is_string?then(value?esc?markup_string, value)] /]
  [/#list]
  [#noautoesc][@control.message key=key values=escapedValues/][/#noautoesc][#t]
[/#macro]

[#macro printErrorAlerts includeDismissButton=false top=true]
  [#if errorMessages?size > 0]
    [#list errorMessages as m]
      [#if top]
        [@alertTopBanner message=m type="error" icon="exclamation-circle" includeDismissButton=includeDismissButton/]
      [#else]
        [@alert message=m type="error" icon="exclamation-circle" includeDismissButton=includeDismissButton/]
      [/#if]
    [/#list]
  [/#if]
[/#macro]

[#macro printInfoAlerts includeDismissButton=false top=true]
  [#if infoMessages?size > 0]
    [#list infoMessages as m]
      [#if top]
        [@alertTopBanner message=m type="info" icon="info-circle" includeDismissButton=includeDismissButton/]
      [#else]
        [@alert message=m type="info" icon="info-circle" includeDismissButton=includeDismissButton/]
      [/#if]
    [/#list]
  [/#if]
[/#macro]

[#macro printSuccessAlerts includeDismissButton=false top=true]
  [#if successMessages?? && successMessages?size > 0]
    [#list successMessages as m]
      [#if top]
        [@alertTopBanner message=m type="success" icon="check-circle" includeDismissButton=includeDismissButton/]
      [#else]
        [@alert message=m type="success" icon="check-circle" includeDismissButton=includeDismissButton/]
      [/#if]
    [/#list]
  [/#if]
[/#macro]

[#macro printWarningAlerts includeDismissButton=false]
  [#if warningMessages?size > 0]
    [#list warningMessages as m]
      [@alertTopBanner message=m type="warning" icon="exclamation-triangle" includeDismissButton=includeDismissButton/]
    [/#list]
  [/#if]
[/#macro]


[#-- Functions --]

[#function inline key values=[] no_esc=true]
  [#if no_esc]
    [#return function.message(key, values)?no_esc/]
  [#else]
    [#return function.message(key, values)/]
  [/#if]
[/#function]

[#-- If the key cannot be resolved, return the defaultValue --]
[#function inlineOptional key defaultValue]
  [#local message = fusionAuth.optionalMessage(key)?no_esc/]
  [#return message?has_content?then(message, defaultValue)/]
[/#function]

[#-- By default, multiple errors WITHIN a field will be comma delimited. If commaDelimited is set to false, each error for the field will be
     a separate row --]
[#macro showFieldErrors fieldName commaDelimited=true]
[#if fieldMessages[fieldName]?has_content]
 [#if commaDelimited]
   <div class="form-row">
     <span class="error text-sm font-medium text-rose-700 inline-flex items-center gap-1 mt-1">
       <svg class="shrink-0 size-4" fill="currentColor" viewBox="0 0 20 20"><path fill-rule="evenodd" d="M10 18a8 8 0 1 0 0-16 8 8 0 0 0 0 16ZM8.28 7.22a.75.75 0 0 0-1.06 1.06L8.94 10l-1.72 1.72a.75.75 0 1 0 1.06 1.06L10 11.06l1.72 1.72a.75.75 0 1 0 1.06-1.06L11.06 10l1.72-1.72a.75.75 0 0 0-1.06-1.06L10 8.94 8.28 7.22Z" clip-rule="evenodd"/></svg>
       [#list fieldMessages[fieldName] as e]
         ${e.message}[#if e_has_next], [/#if]
       [/#list]
     </span>
   </div>
 [#else]
   [#list fieldMessages[fieldName] as e]
    <div class="form-row">
      <span class="error text-sm font-medium text-rose-700 inline-flex items-center gap-1 mt-1">
        <svg class="shrink-0 size-4" fill="currentColor" viewBox="0 0 20 20"><path fill-rule="evenodd" d="M10 18a8 8 0 1 0 0-16 8 8 0 0 0 0 16ZM8.28 7.22a.75.75 0 0 0-1.06 1.06L8.94 10l-1.72 1.72a.75.75 0 1 0 1.06 1.06L10 11.06l1.72 1.72a.75.75 0 1 0 1.06-1.06L11.06 10l1.72-1.72a.75.75 0 0 0-1.06-1.06L10 8.94 8.28 7.22Z" clip-rule="evenodd"/></svg>
        ${e.message}
      </span>
    </div>
   [/#list]
 [/#if]
[/#if]
[/#macro]

[#macro showAPIErrorRespones storageKey=""]
[#if request.getAttribute("apiErrorResponse")??]
  <div id="api-error-response" class="slide-open w-full overflow-hidden h-0 transition-[height] duration-300 ease-out">
    <pre class="code scrollable horizontal text-sm font-medium text-slate-700 overflow-scroll bg-slate-50 rounded-md p-2">${fusionAuth.stringify(request.getAttribute("apiErrorResponse"))}</pre>
  </div>

  <div class="relative mt-2 mb-6 h-5 w-full">
      <div aria-hidden="true" class="absolute inset-0 flex items-center">
          <div class="w-full border-t border-slate-300"></div>
      </div>
      <div class="relative flex justify-center">
        <a href="#" class="-mt-0.5 flex bg-white pr-1 slide-open-toggle" data-spoiler="api-error-response"
           data-spoiler-opened="/assets/icons/heroicons-mini.svg#chevron-up"
           data-spoiler-closed="/assets/icons/heroicons-mini.svg#chevron-down">
          <span class="text-indigo-500 bg-white px-1 text-sm ">[@print key="{tell-me-more}api-error-response"/]</span>
          <div class="text-indigo-500 transition-all ease-in-out duration-300">
          [#-- cannot use helpers.heroicon type="mini" sprite="chevron-down" because of class customizations --]
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="currentColor" class="size-5 shrink-0 group-hover:text-indigo-500 transition-transform ease-in-out duration-300 transform group-data-[expanded=true]:rotate-180 ml-1">
            <use xlink:href="/assets/icons/heroicons-mini.svg#chevron-down"></use>
          </svg>
          </div>
        </a>
      </div>
  </div>
[/#if]
[/#macro]

[#macro freeLicenseFeatureAlert alertMessageKey fieldName errorCode]
  [#if fieldMessages[fieldName]?has_content]
    <div class="mb-4">
    [#list fieldMessages[fieldName] as e]
      [#if e.code.equals(errorCode)]
        [@alert message=inline(alertMessageKey) type="warning" icon="exclamation-triangle" includeDismissButton=false/]
      [/#if]
    [/#list]
    </div>
  [/#if]
[/#macro]

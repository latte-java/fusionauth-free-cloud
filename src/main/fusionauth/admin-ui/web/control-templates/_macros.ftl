[#ftl/]
[#import "_macros.ftl" as macros/]
[#-- @ftlvariable name="attributes" type="java.util.Map<String, Object>" --]

[#setting number_format='0.######'/]

[#function class type]
  [#assign classList = ''/]
  [#if attributes['class']??]
    [#assign classList = attributes['class']/]
  [#else]
    [#assign classList = type/]
  [/#if]
  [#if fieldMessages?size > 0]
    [#assign classList = 'error ' + classList/]
  [/#if]
  [#return classList/]
[/#function]

[#function toString value]
  [#if value?is_number || value?is_boolean]
    [#return value?c]
  [#elseif value?is_markup_output]
    [#return value]
  [#else]
    [#return value?string]
  [/#if]
[/#function]

[#macro append_attributes excludes=["includeFormRow"]]
  [#compress]
    [#list attributes?keys as key]
      [#if !excludes?seq_contains(key)]
        [#-- Allow 'autofocus', 'true', or true as the value for the 'autofocus' attribute --]
        [#if key == 'autofocus' && (attributes[key]?string == "true" || attributes[key]?string == "autofocus" || (attributes[key]?is_boolean && attributes[key]))]
          autofocus="autofocus" [#t/]
        [#elseif key == 'disabled' && attributes[key]]
          disabled="disabled" [#t/]
        [#elseif key == 'multiple' && attributes[key]]
          multiple="multiple" [#t/]
        [#elseif key != 'autofocus' && key != 'disabled' && key != 'multiple']
           ${key?string?replace("_", "-")}="${toString(attributes[key])}" [#t/]
        [/#if]
      [/#if]
    [/#list]
  [/#compress]
[/#macro]

[#macro append_data_properties obj='']
  [#compress]
    [#if attributes['dataProperties']?? && obj != '']
      [#list attributes['dataProperties'] as property]
        [#assign value = ('((obj.' + property + ')!"")')?eval/]
 data-${property}="${toString(value)}" [#rt/]
      [/#list]
    [/#if]
  [/#compress]
[/#macro]

[#macro dynamic_attributes]
  [#list dynamicAttributes?keys as key]
    <input type="hidden" name="${attributes['name']}@${key}" value="${dynamicAttributes[key]}"/>
  [/#list]
[/#macro]

[#macro errors]
  [#if fieldMessages?size > 0]
[#-- Intentional empty line to make errors show up on a new line  --]

    <span class="error ml-1 mt-1 text-[12px] text-rose-700 inline-flex items-center gap-1"><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="size-4 shrink-0" aria-hidden="true" focusable="false"><path fill-rule="evenodd" d="M12 2.25c-5.385 0-9.75 4.365-9.75 9.75s4.365 9.75 9.75 9.75 9.75-4.365 9.75-9.75S17.385 2.25 12 2.25Zm-1.72 6.97a.75.75 0 1 0-1.06 1.06L10.94 12l-1.72 1.72a.75.75 0 1 0 1.06 1.06L12 13.06l1.72 1.72a.75.75 0 1 0 1.06-1.06L13.06 12l1.72-1.72a.75.75 0 1 0-1.06-1.06L12 10.94l-1.72-1.72Z" clip-rule="evenodd"/></svg>[#list fieldMessages as message]${message?string}[#if message_has_next], [/#if][/#list]</span>

  [/#if]
[/#macro]

[#macro text type]
  [#assign ifr=true /]
  [#if ifr]
  <div id="${attributes['id']}-form-row" class="form-row[#if attributes['additionalFormRowClasses']??] ${attributes['additionalFormRowClasses']}[/#if]">
  [/#if]
  <div class="flex flex-col grow">
    [@macros.dynamic_attributes/]
    [#-- ensure that we send the appropriate dateTimeFormat if none is specified --]
    [#assign dateTypes = ["date", "datetime-local"] /]
    [#if attributes['type']?? && dateTypes?seq_contains(attributes['type'])]
      [#if attributes['dateTimeFormat']??]
        [#assign dateTimeFormat = attributes['dateTimeFormat'] /]
      [#elseif attributes['_dateTimeFormate']??]
        [#assign dateTimeFormat = attributes['_dateTimeFormat']]
      [#elseif attributes['type'] == "datetime-local"]
        [#assign dateTimeFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSX"]
      [#else]
        [#assign dateTimeFormat = "yyyy-MM-dd"]
      [/#if]
      <input type="hidden" name="${attributes['name']}@dateTimeFormat" value="${dateTimeFormat}"/>
    [/#if]
    [#if !(attributes['noLabel'])?? || !(attributes['noLabel'])]
      [@control_label disabled=(attributes['disabled']?? && attributes['disabled']==true) /]
    [/#if]

    [#assign leftAddonClasses = ''/]
    [#assign rightAddonClasses = ''/]
    [#if attributes['rightAddon']?has_content || attributes['rightAddonText']?has_content || attributes['rightAddonButton']?has_content ||  attributes['rightAddonRaw']?has_content ]
      [#assign rightAddonClasses = 'rounded-r-none'/]
    [/#if]
    [#if attributes['leftAddon']?has_content || attributes['rightAddon']?has_content || attributes['leftAddonText']?has_content || attributes['rightAddonText']?has_content || attributes['rightAddonButton']?has_content ||  attributes['rightAddonRaw']?has_content ]
    <div class="input-addon-group flex">
    [/#if]
    <div class="flex items-center rounded-md content-stretch ${outline(fieldMessages)} ${rightAddonClasses} flex-grow ${attributes['class']?has_content?then(attributes['class'], '')}">
      [#if attributes['leftAddon']?has_content || attributes['leftAddonText']?has_content || attributes['leftAddonRaw']?has_content]
        <div class="flex self-stretch items-center rounded-l-md [#if attributes['search']??] bg-white [#else] bg-slate-100 [/#if] pl-3 pr-1 text-base text-slate-500 sm:text-sm/6 ">
            [#if attributes['leftAddon']?has_content]
              <div class="flex text-slate-400 self-stretch items-center">
                [@icon iconName=attributes['leftAddon'] size='mini' /]
              </div>
              [#assign leftAddonClasses = 'rounded-l-none grow ml-[-2px]'/]
            [/#if]
            [#if attributes['leftAddonText']?has_content]
              ${attributes['leftAddonText']}
              [#assign leftAddonClasses = 'rounded-l-none grow ml-[-2px]'/]
            [/#if]
            [#if attributes['leftAddonRaw']?has_content]
              [#noautoesc]
                ${attributes['leftAddonRaw']}
              [/#noautoesc]
              [#assign leftAddonClasses = 'rounded-l-none grow ml-[-2px]'/]
            [/#if]
        </div>
      [/#if]

      <input [#if !(attributes['type']??)]type="text"[/#if] class="focus:border-0 focus:outline-none block w-full min-h-10 bg-white px-1 py-1.5 [#if !(attributes['leftAddon']??) || !attributes['leftAddon']?has_content]pl-3[/#if] text-base placeholder:text-sm sm:text-sm/6 disabled:bg-slate-100 disabled:text-slate-400 disabled:outline-slate-200 [#if fieldMessages?size > 0] text-rose-900 placeholder:text-rose-300 [#else] text-slate-900 placeholder:text-slate-400 [/#if] [#if leftAddonClasses??] ${leftAddonClasses}[/#if] [#if rightAddonClasses??] ${rightAddonClasses}[/#if] ${macros.class('text')} ${attributes['class']?has_content?then(attributes['class'], '')}" [@macros.append_attributes ["leftAddon", "leftAddonText", "rightAddon", "rightAddonText", "rightAddonButton", "rightAddonRaw"]/]"/>[#t/]
      [#if attributes['rightAddon']?has_content || attributes['rightAddonText']?has_content || attributes['rightAddonButton']?has_content ||  attributes['rightAddonRaw']?has_content ]
        <div class="flex shrink-0 items-end rounded-r-md rounded-l-none ml-[-2px] bg-white text-base text-slate-400 sm:text-sm/6">
          [#if attributes['rightAddonRaw']?has_content]
            [#noautoesc]
              ${attributes['rightAddonRaw']}
            [/#noautoesc]
          [/#if]
        </div>
      [/#if]
    </div>
    [#if attributes['leftAddon']?has_content || attributes['rightAddon']?has_content || attributes['leftAddonText']?has_content || attributes['rightAddonText']?has_content || attributes['rightAddonButton']?has_content || attributes['rightAddonRaw']?has_content ]
      [#if attributes['rightAddon']?has_content]
        <div class="flex justify-center items-center bg-slate-100 rounded-r-md outline-1 -outline-offset-1 outline-slate-300 w-12 text-slate-500 font-medium -ml-[1px]">
        [@icon iconName=attributes['rightAddon'] size='mini' /]
        </div>
      [/#if]
      [#if attributes['rightAddonText']?has_content]
        <span class="text-slate-500 px-3 flex items-center text-sm bg-slate-100 rounded-r-md outline-1 -outline-offset-1 outline-slate-300 sm:text-sm/6 -ml-[1px]">${attributes['rightAddonText']}</span>[#t/]
      [/#if]
      [#if attributes['rightAddonButton']?has_content]
        <a class="bg-indigo-600 text-white px-4 flex items-center text-sm rounded-r-md outline outline-indigo-500 hover:bg-indigo-700 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-500 cursor-pointer right-addon-button">${attributes['rightAddonButton']}</a>[#t/]
      [/#if]
  </div>
  [/#if]
  [@macros.errors/]
  </div>

  [#if ifr]
  </div>
  [/#if]
[/#macro]

[#macro simpleText]
  <input [#if !(attributes['type']??)]type="text"[/#if] class="focus:border-0 focus:outline-none block w-full min-h-10 bg-white px-1 py-1.5 pl-3 text-base placeholder:text-sm sm:text-sm/6 disabled:bg-slate-50 disabled:text-slate-400 disabled:outline-slate-200 [#if fieldMessages?size > 0] text-rose-900 placeholder:text-rose-300 [#else] text-slate-900 placeholder:text-slate-400 [/#if] [#if leftAddonClasses??] ${leftAddonClasses}[/#if] [#if rightAddonClasses??] ${rightAddonClasses}[/#if] ${macros.class('text')}" [@macros.append_attributes ["leftAddon", "leftAddonText", "rightAddon", "rightAddonText", "rightAddonButton", "rightAddonRaw"]/]"/>[#t/]
[/#macro]

[#function outline fieldErrors]
[#--outline-slate-300 focus-within:outline-2 focus-within:-outline-offset-2 focus-within:outline-indigo-500--]

  [#if fieldErrors?size > 0]
      [#assign outlineValue=" outline-1 -outline-offset-1 outline-rose-500 focus-within:outline-2 focus-within:-outline-offset-2 focus-within:outline-rose-600"/]
  [#else]
    [#assign outlineValue=" outline-1 -outline-offset-1 outline-slate-300 focus-within:outline-2 focus-within:-outline-offset-2 focus-within:outline-indigo-500"/]
  [/#if]

  [#return outlineValue/]
[/#function]

[#macro control_label includeFor=true disabled=false textSize='sm']
  [#compress]
    [#if label?has_content || attributes['labelRaw']??]
      <div class="flex items-center space-x-2 mb-1.5">
        <label [#if includeFor]for="${attributes['id']}"[/#if] class="text-${textSize} font-medium text-slate-900 ">${attributes['labelRaw']?has_content?then(attributes['labelRaw'], label?no_esc)}[#if required!false]<span class="required text-rose-700">*</span>[/#if][#t/]</label>
        [#if attributes['wideTooltip']?? || attributes['tooltip']?? && attributes['tooltip']?has_content][#t/]
          <svg aria-hidden="true" class="h-4 w-4 text-indigo-600 tooltip-icon" data-slot="icon" popovertarget="${attributes['id']}-tooltip"
               fill="currentColor" viewBox="0 0 16 16">
              <path d="M0 7.5c0 3.515 2.91 6.364 6.5 6.364S13 11.014 13 7.5c0-3.515-2.91-6.364-6.5-6.364S0 3.986 0 7.5Zm4.875-.199c0-.33.272-.596.61-.596h1.218c.338 0 .61.266.61.596V9.49h.203c.337 0 .609.266.609.596 0 .33-.272.597-.61.597h-2.03a.602.602 0 0 1-.61-.597c0-.33.272-.596.61-.596h.609V7.898h-.61a.602.602 0 0 1-.609-.597Zm2.438-2.187c0 .439-.364.795-.813.795a.804.804 0 0 1-.813-.795c0-.44.364-.796.813-.796.449 0 .813.356.813.796Z"
                    fill="#C7D2FE"
                    opacity=".8"/>
              <path d="M6.5 4.318c.449 0 .813.356.813.796 0 .439-.364.795-.813.795a.804.804 0 0 1-.813-.795c0-.44.364-.796.813-.796ZM4.875 7.301c0-.33.272-.596.61-.596h1.218c.338 0 .61.266.61.596V9.49h.203c.337 0 .609.266.609.596 0 .33-.272.597-.61.597h-2.03a.602.602 0 0 1-.61-.597c0-.33.272-.596.61-.596h.609V7.898h-.61a.602.602 0 0 1-.609-.597Z"
                    fill="#615FFF"
                    fill-rule="nonzero"/>
          </svg>

          <fa-tooltip popover id="${attributes['id']}-tooltip" anchor="top">
            <div class="tooltip-arrow-top hidden w-0 h-0 border-l-[10px] border-r-[10px] border-b-[9px] border-l-transparent border-r-transparent border-b-slate-800 mx-auto -mb-px" ></div>
            [#if attributes['wideTooltip']??]
            <div class="bg-slate-800 py-2 px-3 rounded max-w-md">
            [#else]
            <div class="bg-slate-800 py-2 px-3 rounded max-w-48">
            [/#if]
              [#-- TO DO LATER: We have html in the messages for tooltips (thanks, Obama), no we need the no_esc, which is not particularly safe. --]
              [#noautoesc]
              <p class="text-white text-xs font-normal text-center tooltip-text">[#if attributes['wideTooltip']??]${attributes['wideTooltip']!''}[#elseif attributes['tooltip']??]${attributes['tooltip']!''}[/#if]</p>
              [/#noautoesc]
            </div>
            <div class="tooltip-arrow-bottom w-0 h-0 border-l-[10px] border-r-[10px] border-t-[9px] border-l-transparent border-r-transparent border-t-slate-800 mx-auto -mt-px" ></div>
            <div class="tooltip-arrow-left hidden w-0 h-0 border-t-[10px] border-b-[10px] border-r-[9px] border-t-transparent border-b-transparent border-r-slate-800" ></div>
            <div class="tooltip-arrow-right hidden w-0 h-0 border-t-[10px] border-b-[10px] border-l-[9px] border-t-transparent border-b-transparent border-l-slate-800" ></div>
          </fa-tooltip>
        [/#if]
      </div>
    [/#if]
  [/#compress]
[/#macro]

[#macro icon iconName size='standard']
  [#if size=='standard']
    <svg class="size-6" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" aria-hidden="true">
      <use href="/assets/icons/heroicons-outline.svg#${iconName}"></use>
    </svg>
  [#elseif size=='mini']
    <svg stroke-width="none" class="size-5" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
      <use href="/assets/icons/heroicons-mini.svg#${iconName}"></use>
    </svg>
  [/#if]
[/#macro]

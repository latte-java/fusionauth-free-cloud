[#ftl /]

[#import "wrappers.ftl" as macros /]
[#import "message.ftl" as message /]
[#import "../_components/functions.ftl" as functions /]

[#--
 * These are wrappers around the control-templates so that we can ignore the yellow squigglies.
 * the macro signatures should match the annotations on the classes in org.primeframework.mvc.control.form
 * Note there is no "attributes" map here as that is a prime thing
--]

[#-- forId lets the label target a different element than the tooltip anchor, which is needed when `id` belongs to a
     wrapper element (e.g. the autocomplete container queried by JS) rather than the focusable control itself. --]
[#macro controlLabel id="" forId="" includeFor=true disabled=false textSize='xs' tooltip='' tooltipKey='' wideTooltip='' wideTooltipKey='' required=false]
    [#local labelFor = forId?has_content?then(forId, id)/]
  [#compress]
    <div class="flex items-center space-x-2 mb-1">
      <label [#if includeFor && labelFor?has_content]for="${labelFor}"[/#if] class="text-${textSize} font-medium text-slate-900 ">
        [#nested /]
        [#if required]<span class="required text-rose-700">*</span>[/#if]
      </label>
      [#if tooltip?has_content][#t/]
        [@tooltipIcon id=id tooltip=tooltip/]
      [#elseif tooltipKey?has_content][#t/]
        [@tooltipIcon id=id tooltipKey=tooltipKey/]
      [#elseif wideTooltip?has_content][#t/]
        [@tooltipIcon id=id tooltip=wideTooltip wide=true/]
      [#elseif wideTooltipKey?has_content][#t/]
        [@tooltipIcon id=id tooltipKey=wideTooltipKey wide=true/]
      [/#if]
    </div>
  [/#compress]
[/#macro]

[#macro hidden name value="" id="" class=""]
  [#if value?has_content]
    [@control.hidden name=name value=value id=id class=class/]
  [#else]
    [@control.hidden name=name id=id class=class/]
  [/#if]
[/#macro]

[#macro tooltipIcon id tooltipKey='' tooltip='' wide=false anchor='top']
  [#-- @ftlvariable name="id" type="java.lang.String" --]
  [#-- @ftlvariable name="tooltipKey" type="java.lang.String" --]
  <svg aria-hidden="true" class="size-4 text-indigo-600 tooltip-icon text-xs" data-slot="icon" popovertarget="${id}-tooltip"
       fill="currentColor" >
      <path d="M0 7.5c0 3.515 2.91 6.364 6.5 6.364S13 11.014 13 7.5c0-3.515-2.91-6.364-6.5-6.364S0 3.986 0 7.5Zm4.875-.199c0-.33.272-.596.61-.596h1.218c.338 0 .61.266.61.596V9.49h.203c.337 0 .609.266.609.596 0 .33-.272.597-.61.597h-2.03a.602.602 0 0 1-.61-.597c0-.33.272-.596.61-.596h.609V7.898h-.61a.602.602 0 0 1-.609-.597Zm2.438-2.187c0 .439-.364.795-.813.795a.804.804 0 0 1-.813-.795c0-.44.364-.796.813-.796.449 0 .813.356.813.796Z"
            fill="#C7D2FE"
            opacity=".8"/>
      <path d="M6.5 4.318c.449 0 .813.356.813.796 0 .439-.364.795-.813.795a.804.804 0 0 1-.813-.795c0-.44.364-.796.813-.796ZM4.875 7.301c0-.33.272-.596.61-.596h1.218c.338 0 .61.266.61.596V9.49h.203c.337 0 .609.266.609.596 0 .33-.272.597-.61.597h-2.03a.602.602 0 0 1-.61-.597c0-.33.272-.596.61-.596h.609V7.898h-.61a.602.602 0 0 1-.609-.597Z"
            fill="#615FFF"
            fill-rule="nonzero"/>
  </svg>
  [@macros.tooltip id="${id}-tooltip" key=tooltipKey text=tooltip wide=wide anchor=anchor/]
[/#macro]

[#macro tooltip id text="" key="" wide=false anchor="top"]
  [#-- @ftlvariable name="id" type="java.lang.String" --]
  [#-- @ftlvariable name="text" type="java.lang.String" --]
  [#-- @ftlvariable name="key" type="java.lang.String" --]

  <fa-tooltip popover id="${id}" anchor="${anchor}">
    <div class="tooltip-arrow-top hidden w-0 h-0 border-l-[10px] border-r-[10px] border-b-[9px] border-l-transparent border-r-transparent border-b-slate-800 mx-auto -mb-px" ></div>
    [#if wide]
    <div class="bg-slate-800 py-2 px-3 rounded max-w-md">
    [#else]
    <div class="bg-slate-800 py-2 px-3 rounded max-w-48">
    [/#if]
      <p class="text-white text-xs font-medium text-center">
        [#if text?has_content]
          ${text}
        [#elseif key?has_content]
          [@message.print key=key /]
        [/#if]
      </p>
    </div>
    <div class="tooltip-arrow-bottom w-0 h-0 border-l-[10px] border-r-[10px] border-t-[9px] border-l-transparent border-r-transparent border-t-slate-800 mx-auto -mt-px" ></div>
    <div class="tooltip-arrow-left hidden w-0 h-0 border-t-[10px] border-b-[10px] border-r-[9px] border-t-transparent border-b-transparent border-r-slate-800" ></div>
    <div class="tooltip-arrow-right hidden w-0 h-0 border-t-[10px] border-b-[10px] border-l-[9px] border-t-transparent border-b-transparent border-l-slate-800" ></div>
  </fa-tooltip>
[/#macro]

[#macro errors]
  [#if fieldMessages?size > 0]
[#-- Intentional empty line to make errors show up on a new line  --]

    <span class="error ml-1 mt-1 text-[12px] text-rose-700 inline-flex items-center gap-1"><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="size-4 shrink-0" aria-hidden="true" focusable="false"><path fill-rule="evenodd" d="M12 2.25c-5.385 0-9.75 4.365-9.75 9.75s4.365 9.75 9.75 9.75 9.75-4.365 9.75-9.75S17.385 2.25 12 2.25Zm-1.72 6.97a.75.75 0 1 0-1.06 1.06L10.94 12l-1.72 1.72a.75.75 0 1 0 1.06 1.06L12 13.06l1.72 1.72a.75.75 0 1 0 1.06-1.06L13.06 12l1.72-1.72a.75.75 0 1 0-1.06-1.06L12 10.94l-1.72-1.72Z" clip-rule="evenodd"/></svg>[#list fieldMessages as message]${message?string}[#if message_has_next], [/#if][/#list]</span>
  [/#if]
[/#macro]

[#macro errorMessage msg]
  <span class="error ml-1 mt-1 text-[12px] text-rose-700 inline-flex items-center gap-1"><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="size-4 shrink-0" aria-hidden="true" focusable="false"><path fill-rule="evenodd" d="M12 2.25c-5.385 0-9.75 4.365-9.75 9.75s4.365 9.75 9.75 9.75 9.75-4.365 9.75-9.75S17.385 2.25 12 2.25Zm-1.72 6.97a.75.75 0 1 0-1.06 1.06L10.94 12l-1.72 1.72a.75.75 0 1 0 1.06 1.06L12 13.06l1.72 1.72a.75.75 0 1 0 1.06-1.06L13.06 12l1.72-1.72a.75.75 0 1 0-1.06-1.06L12 10.94l-1.72-1.72Z" clip-rule="evenodd"/></svg>${msg?string}</span>
[/#macro]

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

[#macro number name value="" disabled=false noLabel=false rightAddon="" rightAddonText="" rightAddonButton="" rightAddonRaw="" leftAddon="" leftAddonText="" leftAddonRaw="" placeholder="" raw=false]
  <div class="flex flex-col grow">
    [#if !noLabel]
      [@controlLabel disabled=disabled /]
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
    <div class="flex rounded-md ${outline(fieldMessages)} ${rightAddonClasses} flex-grow">
      [#if leftAddon?has_content || leftAddonText?has_content || leftAddonRaw?has_content]
        <div class="flex shrink-0 items-center rounded-l-md bg-white px-1 text-base text-slate-400 sm:text-sm/6">
          [#if leftAddon?has_content]
            [@icon iconName=leftAddon size='mini' /]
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

      [#if raw]
        <input name="${name}" type="number" [#if value?has_content]value="${value}"[/#if] class="focus:border-0 focus:outline-none block w-full bg-white px-1 py-1.5 pl-3 text-base placeholder:text-sm sm:text-sm/6 disabled:bg-slate-100 disabled:text-slate-400 disabled:outline-slate-200 [#if fieldMessages?size > 0] text-rose-900 placeholder:text-rose-300 [#else] text-slate-900 placeholder:text-slate-400 [/#if] [#if leftAddonClasses??] ${leftAddonClasses}[/#if] [#if rightAddonClasses??] ${rightAddonClasses}[/#if] tight"/>[#t/]
      [#else]
        [#--noinspection FtlReferencesInspection--]
        [@control.number name=name value=value/]
      [/#if]



       [#if rightAddon?has_content || rightAddonText?has_content || rightAddonButton?has_content || rightAddonRaw?has_content ]
        <div class="flex shrink-0 items-center rounded-r-md rounded-l-none ml-[-2px] bg-white px-1 text-base text-slate-400 sm:text-sm/6">
          [#if rightAddonRaw?has_content]
            [#noautoesc]
              ${rightAddonRaw}
            [/#noautoesc]
          [/#if]
        </div>
      [/#if]
    </div>
    [@macros.errors/]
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

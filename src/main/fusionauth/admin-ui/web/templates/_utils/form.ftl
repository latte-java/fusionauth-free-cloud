[#ftl/]

[#import "./wrappers.ftl" as ctrl /]
[#import "./helpers.ftl" as helpers /]
[#import "../_layouts/admin.ftl" as layout/]
[#import "../_utils/message.ftl" as message/]
[#import "../_utils/search.ftl" as search/]
[#import "../_utils/wrappers.ftl" as wrappers/]
[#import "../_components/functions.ftl" as functions/]
[#import "./admin-button.ftl" as button/]
[#import "form.ftl" as form/]

[#-- Checkbox --]
[#macro checkbox args...]
  [#--noinspection FtlReferencesInspection--]
  [@control.checkbox?with_args(args)/]
[/#macro]

[#-- Checkbox List --]
[#macro checkbox_list args...]
  [#--noinspection FtlReferencesInspection--]
  [@control.checkbox_list?with_args(args)/]
[/#macro]

[#-- Textfield --]
[#macro text args...]
  [#--noinspection FtlReferencesInspection--]
  [@control.text?with_args(args)/]
[/#macro]

[#-- Textarea --]
[#macro textarea args...]
  [#--noinspection FtlReferencesInspection--]
  [@control.textarea?with_args(args)/]
[/#macro]

[#-- Select --]
[#macro select args...]
  [#--noinspection FtlReferencesInspection--]
  [@control.select?with_args(args)/]
[/#macro]

[#-- Hidden --]
[#macro hidden args...]
  [#--noinspection FtlReferencesInspection--]
  [@control.hidden?with_args(args)/]
[/#macro]

[#-- Radio List --]
[#macro radio_list args...]
  [#--noinspection FtlReferencesInspection--]
  [@control.radio_list?with_args(args)/]
[/#macro]

[#macro legend description="" descKey="" tooltipKey=""]
  [#-- NOTE: per spec a <legend> must be the first child of a <fieldset> --]
  [#-- @ftlvariable name="textKey" type="java.lang.String" --]
  [#-- @ftlvariable name="tooltipKey" type="java.lang.String" --]
  <legend class="text-lg font-semibold leading-7 tracking-[-0.01em] text-slate-900 border-b border-slate-200 w-full pb-3 mt-4 mb-5"><span class="inline-flex items-center gap-2">[#nested /][#if tooltipKey?has_content][@wrappers.tooltipIcon id="${tooltipKey?replace('[^a-zA-Z0-9-]', '-', 'r')}-section-tooltip" tooltipKey=tooltipKey wide=true/][/#if]</span></legend>
  [#if description?has_content]
    ${description}
  [#elseif descKey?has_content]
    [#-- spacing below is 24px, get 12 here and 12 from the gap in the fieldset --]
    [@paragraph class="mb-3"][@message.print key=descKey/][/@paragraph]
  [/#if]
[/#macro]

[#macro link href target="" dataAttributes={}]
  [#-- @ftlvariable name="href" type="java.lang.String" --]
  [#-- @ftlvariable name="dataAttributes" type="java.util.Map<java.lang.String, java.lang.String>" --]
  <a href="${href}" class="text-indigo-500 hover:text-indigo-700 font-medium focus:outline-none focus:underline text-sm"
      [#if target?has_content]target="${target}"[/#if]
     ${functions.dataAttributes(dataAttributes)}
   >
    [#nested /]
  </a>
[/#macro]

[#macro searchInput args...]
  [#-- Autocompletes, tied to search, position much better with relative positioning --]
  <div class="relative">
    [@control.text?with_args(args) leftAddon="magnifying-glass" search=true /]
  </div>
[/#macro]

[#macro searchForm id searchName searchPlaceHolderKey actionPath method searchLabelKey="" searchResults="" clearHref="" advancedControls=false]
  [#-- @ftlvariable name="id" type="java.lang.String" --]
  [#-- @ftlvariable name="searchName" type="java.lang.String" --]
  [#-- @ftlvariable name="searchPlaceHolderKey" type="java.lang.String" --]
  [#-- @ftlvariable name="actionPath" type="java.lang.String" --]
  [#-- @ftlvariable name="method" type="java.lang.String" --]
  [#-- @ftlvariable name="searchResults" type="java.lang.String" --]
  [#-- @ftlvariable name="clearHref" type="java.lang.String" --]
  [#-- @ftlvariable name="advancedControls" type="boolean" --]

  [#-- The field and its buttons share a row. The advanced controls open under it. --]
  <div>
    [@control.form id=id action=actionPath method=method searchResults=searchResults]
      <div class="flex flex-col gap-3 sm:flex-row sm:items-end">
        <div class="min-w-0 grow">
          [@searchInput
            name="${searchName}"
            labelKey="${searchLabelKey?has_content?then(searchLabelKey, 'empty')}"
            autocapitalize="none" autocomplete="on" autocorrect="off" spellcheck="false" autofocus="off"
            placeholder="${message.inline(searchPlaceHolderKey)}" /]
        </div>
        <div class="flex shrink-0 gap-2 [&>*]:min-h-10">
          [@button.buttonWithText textKey="search" type="submit"/]
          [#if clearHref?has_content]
            [@button.linkWithText href=clearHref textKey="reset" style="secondary"/]
          [#else]
            [@button.linkWithText name="reset" href="#" type="button" id="clear-search" style="secondary" textKey="reset"/]
          [/#if]
        </div>
      </div>

      [#if advancedControls]

        [@layout.slideDrawer key="advanced" sliderTarget="advanced-search-controls" toggle=(searchEngineType == 'elasticsearch')]
          <div class="flex flex-col gap-y-4 gap-x-3 mt-4">
            [#nested "advancedControls" /]
          </div>
        [/@layout.slideDrawer]

      [/#if]

      <div>
        [#nested "controls" /]
      </div>
    [/@control.form]
  </div>
[/#macro]

[#-- Generic split button with nested menu items --]
[#macro splitButton name label variant='primary' href='#' icon='' ajaxDialog=false]
  [#-- @ftlvariable name="name" type="java.lang.String" --]
  [#-- @ftlvariable name="label" type="java.lang.String" --]
  [#-- @ftlvariable name="variant" type="java.lang.String" --]
  [#-- @ftlvariable name="href" type="java.lang.String" --]
  [#-- @ftlvariable name="icon" type="java.lang.String" --]

  [#assign _v = (variant!'primary')?lower_case]
  [#if !(['primary','secondary']?seq_contains(_v))]
    [#assign _v = 'primary']
  [/#if]

  [#if _v == 'primary']
    [#assign leftBtnClass = "inline-flex items-center justify-center gap-x-1.5 rounded-l-md bg-indigo-600 px-3 py-2 text-sm font-semibold text-white ring-1 ring-indigo-600 ring-inset hover:bg-indigo-700 focus-visible:outline-2 focus-visible:outline-indigo-500 focus:z-10"]
    [#assign rightBtnClass = "inline-flex items-center rounded-r-md bg-indigo-600 px-2 py-2 text-slate-200 border-y-1 border-r-1 border-indigo-600 ring-inset hover:bg-indigo-700 focus:z-10"]
    [#assign caretColor = "text-white"]
  [#else]
    [#assign leftBtnClass = "inline-flex items-center justify-center gap-x-1.5 rounded-l-md bg-white px-3 py-2 text-sm font-medium text-slate-700 inset-ring-1 inset-ring-slate-300 hover:bg-slate-100 focus:z-10 border-r-0"]
    [#assign rightBtnClass = "inline-flex items-center border-slate-300 border-y-1 border-r-1 rounded-r-md bg-white px-2 py-2 text-slate-400 hover:bg-slate-100 focus:z-10"]
    [#assign caretColor = "text-slate-400"]
  [/#if]

  <div class="inline-flex rounded-md" data-split-button="${name}">

    <a href="${href}" class="${leftBtnClass}" id="${name}-primary" [#if ajaxDialog]data-ajax-form[/#if]>
      [#if icon?has_content]
        [@helpers.icon fileName="heroicons-outline" sprite="${icon}" size=5 /]
      [/#if]
      ${label}
    </a>
    <el-dropdown class="relative">
      <button type="button" class="${rightBtnClass}" aria-haspopup="true" aria-expanded="false" aria-label="[@message.print key='toggle-dropdown'/]">
        <svg aria-hidden="true" class="size-5 ${caretColor}" fill="currentColor" viewBox="0 0 20 20">
          <path fill-rule="evenodd" clip-rule="evenodd" d="M5.22 7.22a.75.75 0 0 1 1.06 0L10 10.94l3.72-3.72a.75.75 0 1 1 1.06 1.06l-4.25 4.25a.75.75 0 0 1-1.06 0L5.22 8.28a.75.75 0 0 1 0-1.06Z" />
        </svg>
      </button>
      <el-menu anchor="bottom end" class="split-button-menu w-56 max-h-[80vh] overflow-y-auto overscroll-contain origin-top-right divide-y font-medium text-left divide-slate-100 rounded-md bg-white shadow-lg outline-1 outline-black/5 transition transition-discrete [--anchor-gap:--spacing(2)] data-closed:scale-95 data-closed:transform data-closed:opacity-0 data-enter:duration-100 data-enter:ease-out data-leave:duration-75 data-leave:ease-in" popover>
        [#nested/]
      </el-menu>
    </el-dropdown>
  </div>
[/#macro]

[#macro splitButtonLink id href labelKey dataAttributes={} grouped=false imgHref="" imgAltText=""]
  <div [#if !grouped]class="py-1"[/#if]>
    <a id="${id}" href="${href}" class="block px-4 py-2 text-sm text-slate-600 focus:bg-slate-100 focus:text-slate-900 focus:outline-hidden" ${functions.dataAttributes(dataAttributes)}>
      [#if imgHref?has_content]
        <img src="${imgHref}" alt="${imgAltText}" class="w-5 h-5 mr-2 align-middle inline-block" />
      [/#if]
      [@message.print key=labelKey/]
    </a>
  </div>
[/#macro]

[#-- todo name this and the one below something better --]
[#macro sortableTableHeader columnName sortKey messageKey cssClasses="" hideOnMobile=false dataSortable=true]
  [#-- @ftlvariable name="columnName" type="java.lang.String" --]
  [#-- @ftlvariable name="sortKey" type="java.lang.String" --]
  [#-- @ftlvariable name="messageKey" type="java.lang.String" --]
  [#-- @ftlvariable name="cssClasses" type="java.lang.String" --]
  [#-- @ftlvariable name="sortColumn" type="java.lang.String" --]
  [#-- @ftlvariable name="hideOnMobile" type="boolean" --]
  <th class="group/th px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase sortable icon ${cssClasses} [#if hideOnMobile]hidden sm:table-cell[/#if] ${sortColumn(columnName)!''}" data-key="${messageKey}" data-sort="${sortKey}" data-sortable="${dataSortable?string}">
    [#if dataSortable==true]
    <a href="#" class="flex gap-x-1 items-center cursor-pointer">
      [@message.print key=messageKey/]
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" data-slot="icon" aria-hidden="true" class="size-6 text-slate-300 shrink-0 hidden group-[.sort-down]/th:block group-[.sort-up]/th:block group-[.sort-down]/th:rotate-180">
        <use xlink:href="/assets/icons/heroicons-outline.svg#chevron-up-down-up-highlighted"></use>
      </svg>
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" data-slot="icon" aria-hidden="true" class="size-6 text-slate-300 shrink-0 group-[.sort-down]/th:hidden group-[.sort-up]/th:hidden">
        <use xlink:href="/assets/icons/heroicons-outline.svg#chevron-up-down"></use>
      </svg>
    </a>
    [/#if]
  </th>
[/#macro]

[#-- Generic sortable header for data tables --]
[#macro sortableHeader property messageKey cssClasses="" hideOnMobile=false sortType="string"]
  [#-- @ftlvariable name="columnName" type="java.lang.String" --]
  [#-- @ftlvariable name="messageKey" type="java.lang.String" --]
  [#-- @ftlvariable name="cssClasses" type="java.lang.String" --]
  [#-- @ftlvariable name="s" type="io.fusionauth.domain.search.BaseSearchCriteria" --]
  [#-- @ftlvariable name="sortColumn" type="java.lang.String" --]
  [#-- @ftlvariable name="hideOnMobile" type="boolean" --]
  [#if (s.orderBy!"")?contains(property)]
  [#local direction = (s.orderBy!"")?contains(" desc")?then('sort-down', 'sort-up') /]
  [/#if]
  <th class="sortable ${direction!''} group/th px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase sortable icon not-only:last-of-type:w-0 ${cssClasses} [#if hideOnMobile]hidden sm:table-cell[/#if] ${sortColumn(property)!''}" data-key="${messageKey}">
    <a href="?s.orderBy=${property}[#if (s.orderBy!"")?contains(property + " desc")]+asc[#else]+desc[/#if]" class="flex gap-x-1 items-center cursor-pointer" data-sort-type="string">
      [@message.print key=messageKey/]
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" data-slot="icon" aria-hidden="true" class="size-6 text-slate-300 shrink-0 hidden group-[.sort-down]/th:block group-[.sort-up]/th:block group-[.sort-down]/th:rotate-180">
        <use xlink:href="/assets/icons/heroicons-outline.svg#chevron-up-down-up-highlighted"></use>
      </svg>
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" data-slot="icon" aria-hidden="true" class="size-6 text-slate-300 shrink-0 group-[.sort-down]/th:hidden group-[.sort-up]/th:hidden">
        <use xlink:href="/assets/icons/heroicons-outline.svg#chevron-up-down"></use>
      </svg>
    </a>
  </th>

[#--  [#if (s.orderBy!"")?contains(property)]--]
[#--  [#local direction = (s.orderBy!"")?contains(" desc")?then('sort-down', 'sort-up') /]--]
[#--  [/#if]--]
[#--  <th class="sortable ${direction!''} ${class!''}">[#rt/]--]
[#--    <a href="?s.orderBy=${property}[#if (s.orderBy!"")?contains(property + " desc")]+asc[#else]+desc[/#if]" data-sort-type="${sortType}">[@message.print key=property/]</a>[#t/]--]
[#--  </th>[#rt/]--]


[/#macro]

[#-- Generic action header for data tables --]
[#macro actionHeader cssClasses='']
  <th class="px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase action not-only:last-of-type:w-0 ${cssClasses}" data-sortable="false">
    [#local nestedContent][#nested][/#local]
    [#if nestedContent?has_content]
      ${nestedContent}
    [#else]
      [@message.print key="action"/]
    [/#if]
  </th>
[/#macro]

[#macro plainHeader key hideOnMobile=false]
  <th class="px-2 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase lg:text-nowrap action not-only:last-of-type:w-0 [#if hideOnMobile]hidden sm:table-cell[/#if]" data-sortable="false" data-key="${key}">[@message.print key=key/]</th>
[/#macro]

[#macro dataCell content='' cssClasses='' hideOnMobile=false colspan=1 rowspan=1]
  [#-- @ftlvariable name="content" type="java.lang.Object" --]
  [#-- @ftlvariable name="cssClasses" type="java.lang.String" --]
  [#-- @ftlvariable name="hideOnMobile" type="boolean" --]
  [#-- @ftlvariable name="colspan" type="int" --]
  <td colspan="${colspan}" rowspan="${rowspan}" class="px-2 py-4 text-sm whitespace-normal text-slate-700 font-normal min-w-max ${cssClasses} [#if hideOnMobile]hidden sm:table-cell[/#if]">
    [#if content?has_content]
      ${content}
    [#else]
      [#nested]
    [/#if]
  </td>
[/#macro]

[#macro actionCell]
  <td class="px-2 py-4 text-sm whitespace-normal text-slate-700 action">
    [#nested/]
  </td>
[/#macro]

[#macro dataTable id="" dataType="data" sortable=false tableClasses="" addButton="" includeListingClass=true dataAttributes={} roundedBorders=false flush=false]
  [#-- @ftlvariable name="dataType" type="java.lang.String" --]
  [#-- @ftlvariable name="sortable" type="boolean" --]
  [#-- @ftlvariable name="includePagination" type="boolean" --]
  <div class="block w-full overflow-x-auto [#if roundedBorders] rounded-md [/#if] [#if flush] fa-table-flush [/#if]">
    [#-- group/table - used by children to apply classes based in the table state --]
    <table [#if id?has_content]id="${id}"[/#if] class="[#if includeListingClass]listing [/#if] group/table table-auto w-full ${tableClasses}" data-${dataType}-table data-sortable="${sortable?c}" ${functions.dataAttributes(dataAttributes)}>
      [#nested/]
    </table>
  </div>
[/#macro]

[#macro paginatedTable id="" dataType="data" sortable=false includePagination=true tableClasses=""]
  [#-- @ftlvariable name="dataType" type="java.lang.String" --]
  [#-- @ftlvariable name="sortable" type="boolean" --]
  [#-- @ftlvariable name="includePagination" type="boolean" --]
  [#-- @ftlvariable name="containerClasses" type="java.lang.String" --]
  [#-- @ftlvariable name="tableClasses" type="java.lang.String" --]

  [#if includePagination]
    [@search.paginationRow/]
  [/#if]
  [@dataTable id=id dataType=dataType sortable=sortable tableClasses=tableClasses ]
    [#nested/]
  [/@dataTable]
  [#if includePagination && numberOfPages > 1]
    [@search.paginationRow/]
  [/#if]
[/#macro]

[#macro staticHeader key="" cssClasses="" dataAttributes={} hideOnMobile=false]
  <th class="px-2 py-3.5 bg-slate-50 text-left text-sm font-semibold text-slate-900 not-only:last-of-type:w-0 ${cssClasses} [#if hideOnMobile]hidden sm:table-cell[/#if]" ${functions.dataAttributes(dataAttributes)}>
    <div class="flex items-center gap-2 min-w-max">
      [#if key?has_content][@message.print key=key/][/#if]
      [#nested/]
    </div>
  </th>
[/#macro]

[#macro inputFieldSet cols=1 id="" gap="3" legend="" legendKey="" description="" descKey="" tooltipKey="" class=""]
  [#-- @ftlvariable name="cols" type="int" --]
  [#-- @ftlvariable name="id" type="java.lang.String" --]
  [#-- @ftlvariable name="gap" type="java.lang.String" --]
  [#-- @ftlvariable name="legend" type="java.lang.String" --]
  [#-- @ftlvariable name="legendKey" type="java.lang.String" --]
  [#-- @ftlvariable name="description" type="java.lang.String" --]
  [#-- @ftlvariable name="descKey" type="java.lang.String" --]

  [#assign gridCols = "grid-cols-" + cols] [#-- class="grid-cols-1 grid-cols-2 gris-cols-3 grid-cols-4 grid-cols-5 lg:grid-cols-1 lg:grid-cols-2 lg:grid-cols-3 lg:grid-cols-4 lg:grid-cols-5" --]
  <fieldset class="grid grid-cols-1 lg:${gridCols} gap-${gap} ${class} ${legend?has_content?then('mt-6', '')} ${legendKey?has_content?then('mt-6', '')}" [#if id?has_content]id="${id}"[/#if]>
    [#if legend?has_content || legendKey?has_content || description?has_content || descKey?has_content]
      [@form.legend description=description descKey=descKey tooltipKey=tooltipKey]
        [#if legend?has_content]
          ${legend}
        [#elseif legendKey?has_content]
          [@message.print key=legendKey/]
        [/#if]
      [/@form.legend]
    [/#if]
    [#nested /]
  </fieldset>
[/#macro]

[#macro tableBody]
  <tbody class="divide-y divide-slate-200">
    [#nested /]
  </tbody>
[/#macro]

[#macro tableRow id="" class="" dataAttributes={} disableHover=false]
  [#-- @ftlvariable name="class" type="java.lang.String" --]
  [#-- @ftlvariable name="dataAttributes" type="java.util.Map<java.lang.String, java.lang.String>" --]
  <tr [#if id?has_content]id="${id}"[/#if] class="border-b border-slate-200 first:border-t-0 last:border-b-0 [#if !disableHover] hover:bg-slate-50 [/#if] ${class}"
      ${functions.dataAttributes(dataAttributes)}>
    [#nested /]
  </tr>
[/#macro]

[#macro modalHeader style="general" class=""]
  [#if style == "general"]
    [#assign cls = "text-lg font-semibold text-slate-900 ${class}" /]
  [#elseif style == "destructive"]
    [#assign cls = "text-lg font-semibold text-slate-900 ${class}" /]
  [#elseif style == "big"]
    [#assign cls = "text-3xl font-semibold text-slate-900 ${class}" /]
  [/#if]
  <h1 class="${cls}">[#nested /]</h1>
[/#macro]

[#macro h2]
  <h2 class="text-lg font-semibold leading-7 tracking-[-0.01em] text-slate-900" >[#nested /]</h2>
[/#macro]

[#macro modalCopy]
  [@paragraph color="slate-500" ][#nested /][/@paragraph]
[/#macro]

[#macro paragraph size="sm" color="slate-700" weight="normal" class="" id=""]
  [#-- @ftlvariable name="size" type="java.lang.String" --]
  [#-- @ftlvariable name="color" type="java.lang.String" --]
  [#-- @ftlvariable name="weight" type="java.lang.String" --]
  [#-- @ftlvariable name="class" type="java.lang.String" --]
  <p [#if id?has_content]id="${id}"[/#if]class="text-${size} text-${color} font-${weight} ${class}">
    [#nested /]
  </p>
[/#macro]

[#function sortColumn name]
  [#if s?has_content && s.sortFields?has_content && s.sortFields[0].name == name && s.sortFields[0].order == "asc"]
    [#return "sort-up"/]
  [#elseif s?has_content && s.sortFields?has_content && s.sortFields[0].name == name && s.sortFields[0].order == "desc"]
    [#return "sort-down"/]
  [/#if]
  [#return ""/]
[/#function]

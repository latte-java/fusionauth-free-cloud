[#ftl/]
[#-- @ftlvariable name="firstResult" type="int" --]
[#-- @ftlvariable name="lastResult" type="int" --]
[#-- @ftlvariable name="totalCount" type="int" --]
[#-- @ftlvariable name="numberOfPages" type="int" --]
[#-- @ftlvariable name="results" type="java.util.List<io.fusionauth.domain.EventLog>" --]
[#-- @ftlvariable name="s" type="io.fusionauth.domain.search.EventLogSearchCriteria" --]
[#import "../../../_layouts/admin.ftl" as layout/]
[#import "../../../_utils/admin-button.ftl" as button/]
[#import "../../../_utils/helpers.ftl" as helpers/]
[#import "../../../_utils/message.ftl" as message/]
[#import "../../../_utils/panel.ftl" as panel/]
[#import "../../../_utils/properties.ftl" as properties/]
[#import "../../../_utils/form.ftl" as form/]
[#import "../../../_utils/wrappers.ftl" as wrappers/]
[#import "../../../_utils/search.ftl" as search/]

[#-- Map totalCount (provided by backend) to total expected by pagination macro --]
[#assign total = totalCount!0]
[#-- Derive currentPage for pagination macro: startRow is zero-based, page number is one-based --]
[#assign currentPage = (s.startRow!0 / (s.numberOfResults!25)) + 1]

[#macro typeIcon type]
[#if type=="Information"]
[#-- text-indigo-700 --]
  [#assign color="indigo-700"/]
  [#assign svg="${helpers.heroicon_function('information-circle', 'micro')}"/]

[#elseif type=="Error"]
[#-- text-rose-500 --]
  [#assign color="rose-500"/]
  [#assign svg="${helpers.heroicon_function('exclamation-triangle', 'micro')}"/]
[#elseif type=="Debug"]
[#-- text-orange-400 --]
  [#assign color="amber-500"/]
  [#assign svg="${helpers.heroicon_function('bug-ant', 'micro')}"/]
[#else]
[#-- text-slate-500 --]
  [#assign color="slate-500"/]
  [#assign svg="${helpers.heroicon_function('information-circle', 'micro')}"/]
[/#if]
<span class="text-${color}">${svg?no_esc}</span>
[/#macro]


[@layout.html]
  [@layout.head]
  <script type="module" src="${request.contextPath}/js/entrypoints/admin/system/event-log/index.js?version=${version}"></script>
  <script src="${request.contextPath}/js/DateTimePicker.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageHeader descKey="{description}page-event-log" titleKey="page-title" breadcrumbs={"": "system", "/admin/system/event-log/": "event-log"} tooltipKey="{tooltip}page-event-log"/]
    [@layout.main]
      [@panel.contentContainer]

        [@form.searchForm id="event-log-form" actionPath="${request.contextPath}/admin/system/event-log/" method="GET" searchName="s.message"
                       searchPlaceHolderKey="search-placeholder" searchResults="event-log-content"
                       clearHref="${request.contextPath}/admin/system/event-log/?clear=true" advancedControls=true; section]

          [#if section == "controls"]
            [@wrappers.hidden name="s.numberOfResults"/]
            [@wrappers.hidden name="s.startRow" value="0"/]
          [#elseif section == "advancedControls"]
            [@form.inputFieldSet cols=3]
              [@form.select name="s.type" items=eventLogTypes headerValue="" headerL10n="any"/]
              [@form.text is="date-time-picker" type="datetime-local" name="s.start"/]
              [@form.text is="date-time-picker" type="datetime-local" name="s.end"/]
            [/@form.inputFieldSet]
          [/#if]
        [/@form.searchForm]

        <div id="event-log-content">
          [@form.paginatedTable dataType="event-log" includePagination=true tableClasses=""]
            <thead>
              <tr>
                [@form.sortableHeader property="message" messageKey="message" cssClasses=""/]
                [@form.sortableHeader property="insertInstant" messageKey="insertInstant" cssClasses="hidden sm:table-cell w-[200px]"/]
                [@form.actionHeader cssClasses="w-[100px]"/]
              </tr>
            </thead>
            [@form.tableBody]
              [#list results![] as log]
                [@form.tableRow]
                  [@form.dataCell cssClasses="pr-4 overflow-hidden"]
                    [#-- I am sure that there is a better way, but... --]
                    <div class="flex items-center gap-1 w-[calc(100dvw-200px)] md:w-[calc(100dvw-400px)] lg:w-[calc(100dvw-730px)]">
                      <div popovertarget="log-${log?index}-tooltip">
                        [@typeIcon log.type/]
                      </div>
                      <span class="mr-1 overflow-hidden whitespace-nowrap text-ellipsis">
                        ${log.message}
                      </span>
                      [@wrappers.tooltip id="log-${log?index}-tooltip" key="${log.type}"/]
                    </div>
                  [/@form.dataCell]
                  [@form.dataCell cssClasses="text-ellipsis-on-mobile tight pr-4 text-ellipsis whitespace-nowrap overflow-hidden hidden sm:table-cell"]${function.format_zoned_date_time(log.insertInstant, function.message('date-time-seconds-format'), zoneId)}[/@form.dataCell]
                  [@form.actionCell]
                    [@button.linkWithText href="/ajax/system/event-log/view/${log.id}" icon="search" textKey="view" ajaxView=true ajaxWideDialog=true resizeDialog=true style="secondary"/]
                  [/@form.actionCell]
                [/@form.tableRow]
              [#else]
                [@form.tableRow]
                  [@form.dataCell cssClasses="" ]<div class="py-4">[@message.print key="no-results"/]</div>[/@form.dataCell]
                [/@form.tableRow]
              [/#list]
            [/@form.tableBody]
          [/@form.paginatedTable]
        </div>
      [/@panel.contentContainer]
    [/@layout.main]
  [/@layout.body]
[/@layout.html]

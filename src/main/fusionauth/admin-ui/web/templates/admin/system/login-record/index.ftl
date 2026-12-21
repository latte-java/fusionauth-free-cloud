[#ftl/]
[#-- @ftlvariable name="firstResult" type="int" --]
[#-- @ftlvariable name="lastResult" type="int" --]
[#-- @ftlvariable name="totalCount" type="int" --]
[#-- @ftlvariable name="numberOfPages" type="int" --]
[#-- @ftlvariable name="results" type="java.util.List<io.fusionauth.domain.DisplayableRawLogin>" --]
[#-- @ftlvariable name="s" type="io.fusionauth.domain.search.LoginRecordSearchCriteria" --]
[#import "../../../_layouts/admin.ftl" as layout/]
[#import "../../../_utils/admin-button.ftl" as button/]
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

[@layout.html]
  [@layout.head]
  <script type="module" src="${request.contextPath}/js/entrypoints/admin/system/login-record/index.js?version=${version}"></script>
  <script src="${request.contextPath}/js/DateTimePicker.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageHeader descKey="{description}page-login-records" titleKey="page-title" breadcrumbs={"": "system", "/admin/system/login-record/": "login-records"} tooltipKey="{tooltip}page-login-records"]
        [@button.linkWithText href="/admin/system/login-record/download" textKey="download" /]
    [/@layout.pageHeader]
    [@layout.main]
      [@panel.contentContainer]

        [@form.searchForm id="login-record-form" actionPath="${request.contextPath}/admin/system/login-record/" method="GET" searchName="q"
                       searchPlaceHolderKey="{placeholder}q" searchResults="login-record-content"
                       clearHref="${request.contextPath}/admin/system/login-record/?clear=true" advancedControls=true; section]

          [#if section == "controls"]
            [@wrappers.hidden name="s.numberOfResults"/]
            [@wrappers.hidden name="s.startRow" value="0"/]
          [#elseif section == "advancedControls"]
            [@form.inputFieldSet cols=3]
              [@form.select name="s.applicationId" items=applications textExpr="name" valueExpr="id" headerL10n="any" headerValue=""/]
              [@form.text is="date-time-picker" type="datetime-local" name="s.start"/]
              [@form.text is="date-time-picker" type="datetime-local" name="s.end"/]
              [@wrappers.hidden name="s.userId"/]
            [/@form.inputFieldSet]
          [/#if]
        [/@form.searchForm]

        <div id="login-record-content">
          [@form.paginatedTable dataType="login-record" sortable=false includePagination=true tableClasses="no-actions"]
            <thead>
              [@form.tableRow]
                [@form.plainHeader key="loginId"/]
                [@form.plainHeader key="userId" cssClasses="hidden @5xl/listing:table-cell"/]
                [@form.plainHeader key="application" cssClasses="hidden @lg/listing:table-cell"/]
                [@form.plainHeader key="applicationId" cssClasses="hidden @5xl/listing:table-cell"/]
                [@form.plainHeader key="time"/]
                [#if reactorStatus.threatDetection == "ACTIVE"]
                  [@form.plainHeader key="location" cssClasses="hidden @3xl/listing:table-cell"/]
                [/#if]
                [@form.plainHeader key="ip-address" cssClasses="hidden @xl/listing:table-cell"/]
              [/@form.tableRow]
            </thead>
            [#assign columnCount = (reactorStatus.threatDetection == "ACTIVE")?then(7, 6)/]
            [@form.tableBody]
              [#list results![] as record]
                [#assign detailId = "login-record-detail-${record?index}"/]
                [@form.tableRow]
                  [@form.dataCell cssClasses="@max-lg/listing:w-[54%] wrap-anywhere"]
                    <span class="hidden @5xl/listing:inline">${properties.display(record, 'loginId')}</span>
                    <button type="button" class="flex items-center gap-2 cursor-pointer text-left @5xl/listing:hidden"
                            data-widget="row-disclosure" aria-controls="${detailId}" aria-expanded="false">
                      <i class="fa fa-angle-right text-slate-500" data-icon aria-hidden="true"></i>
                      ${properties.display(record, 'loginId')}
                    </button>
                  [/@form.dataCell]
                  [@form.dataCell cssClasses="hidden @5xl/listing:table-cell"]${properties.display(record, 'userId')}[/@form.dataCell]
                  [@form.dataCell cssClasses="hidden @lg/listing:table-cell"]${properties.display(record, 'applicationName')}[/@form.dataCell]
                  [@form.dataCell cssClasses="hidden @5xl/listing:table-cell"]${properties.display(record, 'applicationId')}[/@form.dataCell]
                  [@form.dataCell]${properties.display(record, 'instant')}[/@form.dataCell]
                  [#if reactorStatus.threatDetection == "ACTIVE"]
                    [@form.dataCell cssClasses="hidden @3xl/listing:table-cell"]${properties.display(record, 'location.displayString')}[/@form.dataCell]
                  [/#if]
                  [@form.dataCell cssClasses="hidden @xl/listing:table-cell"]${properties.display(record, 'ipAddress')}[/@form.dataCell]
                [/@form.tableRow]
                <tr id="${detailId}" class="bg-slate-50 @5xl/listing:hidden" hidden>
                  [#-- Align IDs under the two names when both columns are visible. --]
                  <td class="hidden @lg/listing:table-cell max-w-0 align-top wrap-anywhere px-2 text-sm font-normal text-slate-700">
                    <dl class="pl-[1.375rem]">
                      [@recordDetail "userId" properties.display(record, 'userId')/]
                    </dl>
                  </td>
                  <td colspan="${columnCount - 1}" class="px-2 align-top text-sm font-normal text-slate-700">
                    <dl class="grid gap-x-6 gap-y-3 wrap-anywhere text-left">
                      [@recordDetail "userId" properties.display(record, 'userId') "@lg/listing:hidden"/]
                      [@recordDetail "application" properties.display(record, 'applicationName') "@lg/listing:hidden"/]
                      [@recordDetail "applicationId" properties.display(record, 'applicationId')/]
                      [#if reactorStatus.threatDetection == "ACTIVE"]
                        [@recordDetail "location" properties.display(record, 'location.displayString') "@3xl/listing:hidden"/]
                      [/#if]
                      [@recordDetail "ip-address" properties.display(record, 'ipAddress') "@xl/listing:hidden"/]
                    </dl>
                  </td>
                </tr>
              [#else]
                [@form.tableRow]
                  [@form.dataCell cssClasses="" colspan=columnCount][@message.print key="no-results"/][/@form.dataCell]
                [/@form.tableRow]
              [/#list]
            [/@form.tableBody]
          [/@form.paginatedTable]
        </div>
      [/@panel.contentContainer]
    [/@layout.main]
  [/@layout.body]
[/@layout.html]

[#macro recordDetail key value cssClasses=""]
  <div class="${cssClasses}">
    <dt class="text-slate-500">[@message.print key=key/]</dt>
    <dd>${value}</dd>
  </div>
[/#macro]

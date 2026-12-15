[#ftl/]
[#-- @ftlvariable name="logins" type="java.util.List<io.fusionauth.domain.DisplayableRawLogin>" --]
[#-- @ftlvariable name="offset" type="int" --]
[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/search.ftl" as search/]

[#-- The pager is quiet, like the pagination of the index pages: the logins shown on the left, Previous and Next on the
     right. FusionAuth doesn't count a user's logins, so there are no page numbers. LastLogins.js loads 10 logins at a
     time and binds the links by their previous and next classes. As on the index pages, the links show only when
     there's more than one page, and one that leads nowhere is a dimmed span, so it can't be clicked. With no logins
     there's no pager. The Manage User page includes this file before the script loads the logins, so there's no
     offset then. The band is as tall as the index pages' and as far above the table, but only as wide as the table,
     so the count lines up with the first column. It hangs from the rule under the tab's description, so the two rules
     are one. --]
[#assign loginOffset = offset!0/]
[#assign hasNext = (logins![])?size gte 10/]
[#if loginOffset gt 0 || logins?has_content]
<div class="group/pagination -mt-[calc(var(--spacing)*3+1px)] mb-6 flex items-center justify-between gap-x-6 border-y border-slate-200 bg-slate-50 px-3.5 py-3">
  <p class="text-sm text-slate-500 text-nowrap">
    [#if logins?has_content][@message.print key="displaying-results-unknown" values=[(loginOffset + 1)?c, (loginOffset + logins?size)?c]/][/#if]
  </p>
  [#if loginOffset gt 0 || hasNext]
  <div class="flex items-center gap-1.5">
    [#if loginOffset gt 0]
      <a href="#" title="${function.message('previous')}" class="previous ${search.linkClass}">
        <span class="sr-only">${function.message('previous')}</span>
        [@search.pageIcon "previous"/]
      </a>
    [#else]
      <span aria-hidden="true" class="${search.linkClass} ${search.disabledClass}">[@search.pageIcon "previous"/]</span>
    [/#if]
    <span aria-hidden="true" class="inline-flex h-8 min-w-8 items-center justify-center text-sm text-slate-500">&hellip;</span>
    [#if hasNext]
      <a href="#" title="${function.message('next')}" class="next ${search.linkClass}">
        <span class="sr-only">${function.message('next')}</span>
        [@search.pageIcon "next"/]
      </a>
    [#else]
      <span aria-hidden="true" class="${search.linkClass} ${search.disabledClass}">[@search.pageIcon "next"/]</span>
    [/#if]
  </div>
  [/#if]
</div>
[/#if]

[@form.dataTable dataType="login" sortable=false tableClasses="min-w-full divide-y divide-slate-300" roundedBorders=true]
  <thead>
    <tr>
      [@form.staticHeader key="application"/]
      [@form.staticHeader key="time"/]
      [#if reactorStatus.threatDetection == "ACTIVE"]
        [@form.staticHeader key="location"/]
      [/#if]
      [@form.staticHeader key="ip-address"/]
  </thead>
  [@form.tableBody]
    [#if logins?? && logins?size > 0]
      [#list logins as login]
        [@form.tableRow]
          [@form.dataCell content=properties.display(login, "applicationName")/]
          [@form.dataCell content=properties.displayZonedDateTime(login, "instant", "date-time-seconds-format")/]
          [#if reactorStatus.threatDetection == "ACTIVE"]
            [@form.dataCell content=properties.display(login, "location.displayString")/]
          [/#if]
          [@form.dataCell content=properties.display(login, "ipAddress")/]
        [/@form.tableRow]
      [/#list]
    [#else]
      [@form.tableRow]
        <td colspan="3" class="px-2 py-4 text-sm text-slate-500">[@message.print key="no-logins"/]</td>
      [/@form.tableRow]
    [/#if]
  [/@form.tableBody]
[/@form.dataTable]

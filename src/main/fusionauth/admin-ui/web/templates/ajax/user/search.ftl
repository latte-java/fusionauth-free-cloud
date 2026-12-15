[#ftl/]
[#-- @ftlvariable name="fullQuery" type="java.lang.String" --]
[#-- @ftlvariable name="nextResults" type="java.lang.String" --]
[#-- @ftlvariable name="numberOfPages" type="int" --]
[#-- @ftlvariable name="results" type="java.util.List<io.fusionauth.domain.User>" --]

[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/dialog.ftl" as dialog/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/search.ftl" as search/]

[#assign readOnly = !(fusionAuth.has_one_role("admin", "user_manager", "user_support_manager"))/]

[#-- AI broke this one up. I think I am good with it... --]
[#macro nameHeader]
  <th class="group/th py-3 pr-3 pl-4 text-left text-sm font-semibold text-slate-900 sm:pl-0 sortable icon ${form.sortColumn('fullName')}" data-sort="fullName,email">
    <div class="flex gap-x-1 items-center">
      [#--
        group-[.checkboxes]/table - applying classes when the table has the checkboxes class which is applied by PrimeJS when a row checkbox is checked
       --]
      <label class="checkbox invisible w-0 transition-[width] duration-[100ms] ease-in-out group-[.checkboxes]/table:visible group-[.checkboxes]/table:w-[22px] group-[.checkboxes]/table:ml-2.5 group-[.checkboxes]/table:mr-4.5">
        <div class="group/div grid size-4 grid-cols-1">
            <input aria-describedby="comments-description"
                   class="col-start-1 row-start-1 appearance-none rounded-sm border border-slate-300 bg-white checked:border-indigo-500 checked:bg-indigo-600 indeterminate:border-indigo-500 indeterminate:bg-indigo-600 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-500 disabled:border-slate-300 disabled:bg-slate-100 disabled:checked:bg-slate-100 forced-colors:appearance-auto"
                   id="checkbox" name="checkbox"
                   type="checkbox">
            <svg class="pointer-events-none col-start-1 row-start-1 size-3.5 self-center justify-self-center stroke-white group-has-disabled/div:stroke-slate-950/25"
                 fill="none" viewBox="0 0 14 14">
                <path class="opacity-0 group-has-checked/div:opacity-100" d="M3 8L6 11L11 3.5"
                      stroke-linecap="round" stroke-linejoin="round" stroke-width="2"/>
                <path class="opacity-0 group-has-indeterminate/div:opacity-100" d="M3 7H11"
                      stroke-linecap="round" stroke-linejoin="round" stroke-width="2"/>
            </svg>
        </div>
        <span class="box"></span>
      </label>
      <a href="#" class="flex gap-x-1 w-full">[@message.print key="name"/]
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" data-slot="icon" aria-hidden="true" class="size-6 text-slate-300 shrink-0 hidden group-[.sort-down]/th:block group-[.sort-up]/th:block group-[.sort-down]/th:rotate-180">
        <use xlink:href="/assets/icons/heroicons-outline.svg#chevron-up-down-up-highlighted"></use>
      </svg>
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" data-slot="icon" aria-hidden="true" class="size-6 text-slate-300 shrink-0 group-[.sort-down]/th:hidden group-[.sort-up]/th:hidden">
        <use xlink:href="/assets/icons/heroicons-outline.svg#chevron-up-down"></use>
      </svg>
      </a>
    </div>
  </th>
[/#macro]

[#macro nameCell user]
  <td class="group/td py-3 pr-3 pl-4 text-left text-sm whitespace-normal sm:pl-0 icon">
    <div class="flex items-center">
        [#--
          group-hover/td - hide avatar when td is hovered over
          group-[.checkboxes]/table - hide avatar if checkboxes class is applied to the table (PrimeJS applies this class when a row checkbox is checked)
        --]
        <div class="avatar size-9 shrink-0 group-hover/td:hidden group-[.checkboxes]/table:hidden">
          [@helpers.avatar user/]
        </div>
        [#--
          group-hover/td - display checkbox when td is hovered over
          group-[.checkboxes]/table - display checkbox if checkboxes class is applied to the table (PrimeJS applies this class when a row checkbox is checked)
        --]
        <div class="hidden checkbox size-9 shrink-0 items-center justify-center group-hover/td:inline-flex group-[.checkboxes]/table:inline-flex">
          <div>
            <div class="group/div grid size-4 grid-cols-1">
                <input aria-describedby="comments-description"
                       class="col-start-1 row-start-1 appearance-none rounded-sm border border-slate-300 bg-white checked:border-indigo-500 checked:bg-indigo-600 indeterminate:border-indigo-500 indeterminate:bg-indigo-600 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-500 disabled:border-slate-300 disabled:bg-slate-100 disabled:checked:bg-slate-100 forced-colors:appearance-auto"
                       id="checkbox" name="checkbox" value="${user.id}"
                       type="checkbox">
                <svg class="pointer-events-none col-start-1 row-start-1 size-3.5 self-center justify-self-center stroke-white group-has-disabled/div:stroke-slate-950/25"
                     fill="none" viewBox="0 0 14 14">
                    <path class="opacity-0 group-has-checked/div:opacity-100" d="M3 8L6 11L11 3.5"
                          stroke-linecap="round" stroke-linejoin="round" stroke-width="2"/>
                    <path class="opacity-0 group-has-indeterminate/div:opacity-100" d="M3 7H11"
                          stroke-linecap="round" stroke-linejoin="round" stroke-width="2"/>
                </svg>
            </div>
            <label for="checkbox">
            </label>
          </div>
        </div>
        <div class="ml-4">
            <div class=" text-slate-900">${properties.display(user, 'name')}</div>
        </div>
        [#if !user.active]<div class="ml-2">[@helpers.badge label="${message.inline('locked')}" type="failed"/]</div>[/#if]
    </div>
  </td>
[/#macro]

[#-- Used by JavaScript to populate the query string <pre> --]
<input type="hidden" name="fullQuery" value='${(fullQuery!'')}'/>
[#-- If needed to populate the search after criteria for the backrooms --]
[@control.hidden name="nextResults"/]

[@form.paginatedTable dataType="user" sortable=false includePagination=true]
  [#-- fixme search macro --]
  <thead>
  <tr>
    [#-- group/th - used by children to apply classes based in the th state --]
    [@nameHeader/]
    [@form.sortableTableHeader columnName="email" sortKey="email,fullName" messageKey="email" cssClasses="hidden sm:table-cell" /]
    [@form.sortableTableHeader columnName="phoneNumber" sortKey="phoneNumber,fullName" messageKey="phoneNumber" cssClasses="hidden sm:table-cell" /]
    [@form.sortableTableHeader columnName="username" sortKey="username,email" messageKey="username" cssClasses="hidden xl:table-cell break-words whitespace-normal" /]
    [#if tenants?size > 1]
      [@form.sortableTableHeader columnName="tenantId" sortKey="tenantId,email" messageKey="tenant" cssClasses="hidden 2xl:table-cell" /]
    [/#if]
    [@form.sortableTableHeader columnName="insertInstant" sortKey="insertInstant,email" messageKey="insertInstant" cssClasses="hidden 2xl:table-cell" /]
    [@form.actionHeader/]
  </tr>
  </thead>
  [@form.tableBody]
      [#list results![] as result]
      [@form.tableRow]
        [@nameCell user=result/]
        [@form.dataCell content=properties.display(result, "email") cssClasses="hidden sm:table-cell"/]
        [@form.dataCell content=(result.phoneNumber?has_content?then(fusionAuth.phone_format(result.phoneNumber), "\x2013")) cssClasses="hidden sm:table-cell"/]
        [@form.dataCell content=properties.display(result, 'uniqueUsername') cssClasses="hidden xl:table-cell"/]
        [#if tenants?size > 1]
          [@form.dataCell content=helpers.tenantName(result.tenantId) cssClasses="hidden 2xl:table-cell"/]
        [/#if]
        [@form.dataCell content=properties.display(result, 'insertInstant') cssClasses="hidden 2xl:table-cell"/]
        [@form.actionCell]
          [@button.actionMenu]
            [@button.actionMenuSection]
            [@button.actionMenuItem href="manage/${result.id}?tenantId=${result.tenantId}" icon="address-card-o" textKey="manage"/]
            [#if !readOnly]
              [#if result.active]
                [#if result.id != ftlCurrentUser.id]
                  [@button.actionMenuItem href="/ajax/user/deactivate/${result.id}?tenantId=${result.tenantId}" textKey="lock" ajaxForm=true/]
                [/#if]
              [#else]
                [@button.actionMenuItem href="/ajax/user/reactivate/${result.id}?tenantId=${result.tenantId}" textKey="unlock" ajaxForm=true/]
              [/#if]
            [/#if]
            [/@button.actionMenuSection]
          [/@button.actionMenu]
        [/@form.actionCell]
      [/@form.tableRow]
    [#else]
    [@form.tableRow]
      [@form.dataCell colspan=6][@message.print key="no-users-found"/][/@form.dataCell]
    [/@form.tableRow]
    [/#list]
  [/@form.tableBody]
[/@form.paginatedTable]

[#if fieldMessages['queryString']?has_content]
  <div class="prime-dialog" id="search-errors">
    [@dialog.basic titleKey="bad-search" includeFooter=true]
      ${fieldMessages['queryString'][0]}
    [/@dialog.basic]
  </div>
[/#if]

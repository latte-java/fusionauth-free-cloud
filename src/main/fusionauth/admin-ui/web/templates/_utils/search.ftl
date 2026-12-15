[#ftl/]
[#-- @ftlvariable name="currentPage" type="int" --]
[#-- @ftlvariable name="defaultMaxHitCount" type="int" --]
[#-- @ftlvariable name="firstResult" type="int" --]
[#-- @ftlvariable name="lastResult" type="int" --]
[#-- @ftlvariable name="maxWindow" type="int" --]
[#-- @ftlvariable name="nextResults" type="java.lang.String" --]
[#-- @ftlvariable name="numberOfPages" type="int" --]
[#-- @ftlvariable name="s" type="io.fusionauth.domain.search.BaseSearchCriteria" --]
[#-- @ftlvariable name="total" type="int" --]
[#import "../_utils/admin-button.ftl" as button/]
[#import "../_utils/helpers.ftl" as helpers/]
[#import "../_utils/message.ftl" as message/]

[#--
  Common Pagination Controls

  All text and rows per page may be overriden by user.
    @see messages/package.properties
--]
[#-- The quiet links: First, Previous, Next, Last and the rows per page have no shape at rest, and become white buttons
     while the pointer or the keyboard focus is in the row, the element with the group/pagination class. The outlines
     are rings, so nothing moves. The scripts show some links by taking away their hidden class, so a link sets its
     display only when it is not hidden. The pager of the Manage User page's recent logins uses them too. --]
[#assign quietClass = "group-hover/pagination:bg-white group-hover/pagination:text-slate-700 group-hover/pagination:ring-1 group-hover/pagination:ring-slate-300 group-focus-within/pagination:bg-white group-focus-within/pagination:text-slate-700 group-focus-within/pagination:ring-1 group-focus-within/pagination:ring-slate-300"/]
[#assign linkClass = "not-[.hidden]:inline-flex size-8 items-center justify-center rounded-md text-slate-500 transition ${quietClass} hover:bg-slate-100 hover:text-slate-900 focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-indigo-600"/]
[#assign disabledClass = "pointer-events-none opacity-40"/]

[#-- A band across the card, as stock has, with a rule above and below. The row under the table ends at the bottom
     edge of the card. --]
[#macro paginationRow]
  <div class="-mx-8 my-6 border-y border-slate-200 bg-slate-50 px-8 py-3 first-of-type:mt-2 last:-mb-8">
    [@paginationControls /]
  </div>
[/#macro]

[#-- The arrows of the page links. --]
[#macro pageIcon name]
  [#local left = "M11.78 5.22a.75.75 0 0 1 0 1.06L8.06 10l3.72 3.72a.75.75 0 1 1-1.06 1.06l-4.25-4.25a.75.75 0 0 1 0-1.06l4.25-4.25a.75.75 0 0 1 1.06 0Z"/]
  [#local right = "M8.22 5.22a.75.75 0 0 1 1.06 0l4.25 4.25a.75.75 0 0 1 0 1.06l-4.25 4.25a.75.75 0 0 1-1.06-1.06L11.94 10 8.22 6.28a.75.75 0 0 1 0-1.06Z"/]
  <svg aria-hidden="true" class="size-5" fill="currentColor" viewBox="0 0 20 20">
    [#if name == "first"]
      <g transform="translate(-2 0)"><path clip-rule="evenodd" d="${left}" fill-rule="evenodd"/><path clip-rule="evenodd" d="${left}" fill-rule="evenodd" transform="translate(6 0)"/></g>
    [#elseif name == "previous"]
      <path clip-rule="evenodd" d="${left}" fill-rule="evenodd"/>
    [#elseif name == "next"]
      <path clip-rule="evenodd" d="${right}" fill-rule="evenodd"/>
    [#else]
      <g transform="translate(-3 0)"><path clip-rule="evenodd" d="${right}" fill-rule="evenodd"/><path clip-rule="evenodd" d="${right}" fill-rule="evenodd" transform="translate(6 0)"/></g>
    [/#if]
  </svg>
[/#macro]

[#macro paginationControls]
  [#-- The controls are quiet: at rest only the current page has a shape. The other links use the classes at the top. --]
  [#local pageClass = "not-[.hidden]:inline-flex h-8 min-w-8 items-center justify-center rounded-md px-2 text-sm font-medium text-slate-500 transition group-hover/pagination:text-slate-700 group-focus-within/pagination:text-slate-700 hover:bg-slate-200 hover:text-slate-900 focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-indigo-600"/]
  [#local currentClass = "inline-flex h-8 min-w-8 items-center justify-center rounded-md px-2 text-sm font-semibold bg-indigo-50 text-indigo-700 ring-1 ring-indigo-600/20 ring-inset cursor-default focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-indigo-600"/]
  [#-- The count is on the left and the page links on the right, followed by the number of rows per page. First,
       Previous, Next and Last are always there, dimmed when they lead nowhere, so the links keep their places from page
       to page. --]
  <div class="pagination group/pagination flex flex-wrap items-center justify-between gap-x-6 gap-y-3">
    <p class="text-sm text-slate-500 text-nowrap">
      [#--
         Not sure why, but the default grouping separator should be a comma - but it is showing up as a space unless I explictly extend the decimal formatter and specify the groupingSeparator.
         See the same usage in totals.ftl and it works fine without having to specify the groupingSeparator. WTF?
       --]
      [#if total gt 0]
        [@message.print key="displaying-results" values=[firstResult?string[",##0;; groupingSeparator=','"], lastResult?string[",##0;; groupingSeparator=','"], total?string[",##0;; groupingSeparator=','"]] /]
      [#elseif total == -1]
        [@message.print key="displaying-results-unknown" values=[firstResult?string[",##0;; groupingSeparator=','"], lastResult?string[",##0;; groupingSeparator=','"]]/]
      [/#if]
    </p>

    <div class="ms-auto flex flex-wrap items-center justify-end gap-x-4 gap-y-2">
      [#if numberOfPages gt 1 || total == -1]
      <div class="page-controls flex items-center gap-1.5">
        [#--
            We are past the maxWindow of what elastic will return, but we can still navigate forward if we have a valid nextResults token that we can use
            to continue paging. In the javascript we will also be storing the tokens of any pages that we have visited so that we can navigate back to them.
            At this stage in rendering we don't know what the browser has saved in local storage, so for any of the backwards-facing page buttons that are
            outside the bounds of the normal pagination we should render the elements that will take you there but make them hidden. The javascript on the
            client side can then find and unhide these tags once it checks local storage.
        --]
        [#local pastMaxWindow = maxWindow?? && (currentPage * s.numberOfResults gt maxWindow)]
        [#if maxWindow?? && total gt maxWindow]
          [#local pageMax = maxWindow]
        [#else]
          [#local pageMax = s.numberOfResults * numberOfPages]
        [/#if]

        [#if numberOfPages gt 1]
          [#if currentPage gt 1]
            <a href="?s.startRow=0" title="${function.message('first')}" class="${linkClass}">
              <span class="sr-only">${function.message('first')}</span>
              [@pageIcon "first"/]
            </a>
          [#else]
            <span aria-hidden="true" class="${linkClass} ${disabledClass}">[@pageIcon "first"/]</span>
          [/#if]
          [#if pastMaxWindow]
            [#-- This is the back-one tag using a previously-reached nextResults token in local storage --]
            <a data-prev-result-page="${currentPage - 1}" href="?currentPage=${currentPage - 1}" title="${function.message('previous')}" class="${linkClass} hidden">
              <span class="sr-only">${function.message('previous')}</span>
              [@pageIcon "previous"/]
            </a>
          [/#if]
          [#if currentPage gt 1 && firstResult lt total + s.numberOfResults && !pastMaxWindow]
            <a href="?s.startRow=${((currentPage - 2) * s.numberOfResults)?c}" title="${function.message('previous')}" class="${linkClass}">
              <span class="sr-only">${function.message('previous')}</span>
              [@pageIcon "previous"/]
            </a>
          [#elseif currentPage == 1]
            <span aria-hidden="true" class="${linkClass} ${disabledClass}">[@pageIcon "previous"/]</span>
          [/#if]
          [#if pastMaxWindow]
            [#list currentPage-3..currentPage-1 as page]
              [#if page * s.numberOfResults lte pageMax]
                [#-- these are pages that can still be reached with normal pagination calls via startRow  --]
                <a href="?s.startRow=${((page - 1) * s.numberOfResults)?c}" class="${pageClass}">${page}</a>
              [#else]
                [#-- render the tags but hide them unless we have their token in local storage --]
                <a href="?currentPage=${page}" data-prev-result-page="${page}" class="${pageClass} hidden">${page}</a>
              [/#if]
            [/#list]
            <a aria-current="page" class="${currentClass}" href="#">${currentPage}</a>
          [#else]
            [#-- Seven page links when there are that many pages, wherever the current page is in them. --]
            [#local firstPage = [[currentPage - 3, (pageMax / s.numberOfResults)?int - 6]?min, 1]?max/]
            [#list firstPage..firstPage+6 as page]
              [#if numberOfPages gt 1 && page gt 0 && (page * s.numberOfResults) lte pageMax]
                [#if page == currentPage]
                  <a aria-current="page" class="${currentClass}" href="#">${page}</a>
                [#else]
                  <a href="?s.startRow=${((page - 1) * s.numberOfResults)?c}" class="${pageClass}">${page}</a>
                [/#if]
              [/#if]
            [/#list]
          [/#if]
          [#-- render the forward tags but hide them unless we have their nextResults token in local storage--]
          [#list currentPage+1..currentPage+3 as page]
            [#if maxWindow?? && page * s.numberOfResults gt maxWindow]
              <a href="?currentPage=${page}" data-prev-result-page="${page}" class="${pageClass} hidden">${page}</a>
            [/#if]
          [/#list]
          [#-- forward pages that can be reached with startRow --]
          [#if currentPage * s.numberOfResults lt pageMax && !pastMaxWindow]
            <a href="?s.startRow=${(currentPage * s.numberOfResults)?c}" title="${function.message('next')}" class="${linkClass}">
              <span class="sr-only">${function.message('next')}</span>
              [@pageIcon "next"/]
            </a>
          [#elseif currentPage gte numberOfPages && !pastMaxWindow]
            <span aria-hidden="true" class="${linkClass} ${disabledClass}">[@pageIcon "next"/]</span>
          [/#if]

          [#-- The "next" page tag that can proceed past the maxWindow --]
          [#if maxWindow?? && currentPage * s.numberOfResults gte maxWindow && currentPage * s.numberOfResults lt total]
            <a data-next-result-page="${currentPage + 1}" href="?currentPage=${currentPage + 1}" title="${function.message('next')}" class="${linkClass}">
              <span class="sr-only">${function.message('next')}</span>
              [@pageIcon "next"/]
            </a>
          [/#if]

          [#-- This is the furthest page you can reach using startRow. After this we need to start collecting nextResults tokens. --]
          [#if currentPage * s.numberOfResults lt pageMax && !pastMaxWindow]
            <a data-furthest-page-ref href="?s.startRow=${(pageMax - s.numberOfResults)?c}" title="${function.message('last')}" class="${linkClass}">
              <span class="sr-only">${function.message('last')}</span>
              [@pageIcon "last"/]
            </a>
          [#elseif currentPage gte numberOfPages && !pastMaxWindow]
            <span aria-hidden="true" class="${linkClass} ${disabledClass}">[@pageIcon "last"/]</span>
          [/#if]

          [#-- This is the furthest nextResults token we have in local storage, will be unhidden by javascript --]
          [#if maxWindow?? && total gt maxWindow]
            <a data-furthest-results-ref title="${function.message('last')}" class="${linkClass} hidden">
              <span class="sr-only">${function.message('last')}</span>
              [@pageIcon "last"/]
            </a>
          [/#if]
        [#elseif total == -1]
          <a href="?s.startRow=0" title="${function.message('first')}" class="${linkClass} [#if s.startRow <= 0]${disabledClass}[/#if]">
            <span class="sr-only">${function.message('first')}</span>
            [@pageIcon "first"/]
          </a>
          <a href="?s.startRow=${((currentPage - 2) * s.numberOfResults)?c}" title="${function.message('previous')}" class="${linkClass} [#if s.startRow <= 0]${disabledClass}[/#if]">
            <span class="sr-only">${function.message('previous')}</span>
            [@pageIcon "previous"/]
          </a>
          <span aria-hidden="true" class="inline-flex h-8 min-w-8 items-center justify-center text-sm text-slate-500">&hellip;</span>
          <a href="?s.startRow=${(currentPage * s.numberOfResults)?c}" title="${function.message('next')}" class="${linkClass} [#if firstResult <= 0]${disabledClass}[/#if]">
            <span class="sr-only">${function.message('next')}</span>
            [@pageIcon "next"/]
          </a>
        [/#if]
      </div>
      [/#if]

      [#-- The rows per page, quiet like First and Last. The label wraps the select, so a page with a row above
           and below its table has no two elements of one id. --]
      <label class="number-controls hidden md:grid grid-cols-1">
        <span class="sr-only">[@message.print key="results-per-page"/]</span>
        <select class="col-start-1 row-start-1 h-8 min-h-8 appearance-none rounded-md bg-transparent pl-2.5 pr-7 text-sm font-medium text-slate-500 transition ${quietClass} hover:bg-slate-100 hover:text-slate-900 focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-indigo-600" name="location">
          [#list [25, 50, 100, 250, 500] as value]
            <option [#if s.numberOfResults == value]selected[/#if] value="${value}">[@message.print key="results-per-page-option" values=[value]/]</option>
          [/#list]
        </select>
        <svg aria-hidden="true" class="pointer-events-none col-start-1 row-start-1 mr-2 size-4 self-center justify-self-end text-slate-500" fill="currentColor" viewBox="0 0 16 16">
          <path clip-rule="evenodd" d="M4.22 6.22a.75.75 0 0 1 1.06 0L8 8.94l2.72-2.72a.75.75 0 1 1 1.06 1.06l-3.25 3.25a.75.75 0 0 1-1.06 0L4.22 7.28a.75.75 0 0 1 0-1.06Z" fill-rule="evenodd"/>
        </svg>
      </label>
    </div>
  </div>
[/#macro]

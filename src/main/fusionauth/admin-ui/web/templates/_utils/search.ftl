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
[#macro paginationRow]
  <div class="flex items-center justify-between mt-6 mb-3 last:mb-0 last:mt-4">
    [@paginationControls /]
  </div>
[/#macro]

[#macro paginationControls]
  <div class="pagination flex flex-wrap flex-col md:flex-row flex-1 md:items-center md:justify-between gap-y-3">
      <div class="hidden md:block xl:min-w-60 flex-1 ">
        <div class="number-controls flex grid-cols-2 gap-x-2 items-center">
          <label for="location" class="text-sm text-slate-500 text-nowrap">[@message.print key="results-per-page"/]</label>
          <div class="grid grid-cols-1 min-w-[70px]">
              <select class="col-start-1 row-start-1 w-full appearance-none rounded-md bg-white py-1.5 pr-8 pl-3 text-base text-slate-500 outline-1 -outline-offset-1 outline-slate-300 focus:outline-2 focus:-outline-offset-2 focus:outline-indigo-500 sm:text-sm/6"
                      id="location"
                      name="location">
                [#list [25, 50, 100, 250, 500] as value]
                  [#if s.numberOfResults == value]
                    <option selected value="${value}">${value}</option>
                  [#else]
                    <option value="${value}">${value}</option>
                  [/#if]
                [/#list]
              </select>
              <svg aria-hidden="true"
                   class="pointer-events-none col-start-1 row-start-1 mr-2 size-5 self-center justify-self-end text-slate-500 sm:size-4"
                   data-slot="icon" fill="#615fff" viewBox="0 0 16 16">
                  <path clip-rule="evenodd"
                        d="M4.22 6.22a.75.75 0 0 1 1.06 0L8 8.94l2.72-2.72a.75.75 0 1 1 1.06 1.06l-3.25 3.25a.75.75 0 0 1-1.06 0L4.22 7.28a.75.75 0 0 1 0-1.06Z"
                        fill-rule="evenodd"/>
              </svg>
          </div>
        </div>
      </div>

      [#if numberOfPages == 1 && total != -1]
      <div class="min-w-60 flex-1 ">
      </div>
      [/#if]

      <div class="xl:min-w-60 flex flex-1 mb-3 md:mb-0 w-full md:w-auto justify-center md:justify-end text-nowrap">
        <p class="text-sm text-slate-500">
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
      </div>

      [#if numberOfPages gt 1 || total == -1]
  [#--    <div class="page-controls min-w-60 isolate inline-flex -space-x-px rounded-md shadow-xs [&>a]:relative [&>a]:inline-flex [&>a]:items-center [&>a]:px-4 [&>a]:py-2 [&>a]:text-sm [&>a]:font-medium [&>a]:text-slate-500 [&>a]:ring-1 [&>a]:ring-slate-300 [&>a]:ring-inset [&>a]:hover:bg-slate-100 [&>a]:focus:z-20 [&>a]:focus:outline-offset-0">--]
      <div class="page-controls xl:min-w-60 isolate inline-flex justify-center lg:justify-end flex-1">
        <div class="inline-flex shadow-xs rounded-md ring-1 ring-slate-300 ring-inset -space-x-px p-0 overflow-clip">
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
            [#if currentPage gt 2]
  [#--            <a href="?s.startRow=0" data-tooltip="${function.message('first')}" title="${function.message('first')}" class="relative inline-flex items-center px-2.5 py-2 bg-white text-sm font-medium text-slate-400 rounded-l-md ring-1 ring-slate-300 ring-inset hover:bg-slate-100 focus:z-20 focus:outline-offset-0">[@helpers.heroicon type="mini" sprite="chevron-double-left"/]</a>--]
              <a href="?s.startRow=0" data-tooltip="${function.message('first')}" title="${function.message('first')}" class="relative inline-flex items-center px-2.5 py-2 bg-white text-sm font-medium text-slate-400 rounded-l-md ring-1 ring-slate-300 ring-inset hover:bg-slate-100 focus:z-20 focus:outline-offset-0">
                <span class="sr-only">Previous</span>
                <svg aria-hidden="true" class="size-5" data-slot="icon"
                     fill="currentColor" viewBox="0 0 20 20">

                    <g transform="translate(-2 0)">
                    <path clip-rule="evenodd"
                          d="M11.78 5.22a.75.75 0 0 1 0 1.06L8.06 10l3.72 3.72a.75.75 0 1 1-1.06 1.06l-4.25-4.25a.75.75 0 0 1 0-1.06l4.25-4.25a.75.75 0 0 1 1.06 0Z"
                          fill-rule="evenodd">
                    </path>

                    <path clip-rule="evenodd"
                          d="M11.78 5.22a.75.75 0 0 1 0 1.06L8.06 10l3.72 3.72a.75.75 0 1 1-1.06 1.06l-4.25-4.25a.75.75 0 0 1 0-1.06l4.25-4.25a.75.75 0 0 1 1.06 0Z"
                          fill-rule="evenodd"
                          transform="translate(6 0)">
                    </path>
                    </g>
                </svg>
              </a>
            [/#if]
            [#if pastMaxWindow]
                [#-- This is the back-one tag using a previously-reached nextResults token in local storage --]
                <a data-prev-result-page="${currentPage - 1}"
                   href="?currentPage=${currentPage - 1}"
                   data-tooltip="${function.message('previous')}"
                   class="hidden"
                   title="${function.message('previous')}">
  <svg aria-hidden="true" class="size-5" data-slot="icon" fill="currentColor" viewBox="0 0 20 20">
                      <path clip-rule="evenodd"
                            d="M11.78 5.22a.75.75 0 0 1 0 1.06L8.06 10l3.72 3.72a.75.75 0 1 1-1.06 1.06l-4.25-4.25a.75.75 0 0 1 0-1.06l4.25-4.25a.75.75 0 0 1 1.06 0Z"
                            fill-rule="evenodd"></path>
                  </svg>
                </a>
            [/#if]
            [#if currentPage gt 1 && firstResult lt total + s.numberOfResults && !pastMaxWindow]
  [#--            <a href="?s.startRow=${((currentPage - 2) * s.numberOfResults)?c}" data-tooltip="${function.message('previous')}" title="${function.message('previous')}" class="relative inline-flex items-center px-2.5 py-2 bg-white text-sm font-medium text-slate-400 [#if currentPage == 2]rounded-l-md[/#if] ring-1 ring-slate-300 ring-inset hover:bg-slate-100 focus:z-20 focus:outline-offset-0">[@helpers.heroicon type="mini" sprite="chevron-left"/]</a>--]
              <a href="?s.startRow=${((currentPage - 2) * s.numberOfResults)?c}" data-tooltip="${function.message('previous')}" title="${function.message('previous')}" class="relative inline-flex items-center px-2.5 py-2 bg-white text-sm font-medium text-slate-400 [#if currentPage == 2]rounded-l-md[/#if] ring-1 ring-slate-300 ring-inset hover:bg-slate-100 focus:z-20 focus:outline-offset-0">
                <span class="sr-only">Previous</span>
                <svg aria-hidden="true" class="size-5" data-slot="icon"
                     fill="currentColor" viewBox="0 0 20 20">
                    <path clip-rule="evenodd"
                          d="M11.78 5.22a.75.75 0 0 1 0 1.06L8.06 10l3.72 3.72a.75.75 0 1 1-1.06 1.06l-4.25-4.25a.75.75 0 0 1 0-1.06l4.25-4.25a.75.75 0 0 1 1.06 0Z"
                          fill-rule="evenodd"></path>
                </svg>
              </a>
            [/#if]
            [#if pastMaxWindow ]
              [#list currentPage-3..currentPage-1 as page]
                [#if page * s.numberOfResults lte pageMax]
                  [#-- these are pages that can still be reached with normal pagination calls via startRow  --]
                  <a href="?s.startRow=${((page - 1) * s.numberOfResults)?c}" class="relative inline-flex items-center px-4 py-2 bg-white text-sm font-medium text-slate-500 ring-1 ring-slate-300 ring-inset hover:bg-slate-100 focus:z-20 focus:outline-offset-0">${page}</a>
                [#else]
                  [#-- render the tags but hide them unless we have their token in local storage --]
                  <a href="?currentPage=${page}" data-prev-result-page="${page}" class="hidden">${page}</a>
                [/#if]
              [/#list]
              <a class="relative z-10 inline-flex items-center bg-indigo-600 px-4 py-2 text-sm font-semibold text-white focus:z-20 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600 cursor-default" href="#">${currentPage}</a>
            [#else]
              [#list currentPage-3..currentPage+3 as page]
                [#if numberOfPages gt 1 && page gt 0 && (page * s.numberOfResults) lte pageMax]
                  [#if page == currentPage]
                    <a class="relative z-10 inline-flex items-center bg-indigo-600 px-4 py-2 text-sm font-semibold text-white focus:z-20 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600 cursor-default" href="#">${page}</a>
                  [#else]
                    <a href="?s.startRow=${((page - 1) * s.numberOfResults)?c}" class="relative inline-flex items-center px-4 py-2 bg-white text-sm font-medium text-slate-500 ring-1 ring-slate-300 ring-inset hover:bg-slate-100 focus:z-20 focus:outline-offset-0">${page}</a>
                  [/#if]
                [/#if]
              [/#list]
            [/#if]
            [#-- render the forward tags but hide them unless we have their nextResults token in local storage--]
            [#list currentPage+1..currentPage+3 as page]
              [#if maxWindow?? && page * s.numberOfResults gt maxWindow]
                <a href="?currentPage=${page}" data-prev-result-page="${page}" class="hidden">${page}</a>
              [/#if]
            [/#list]
            [#-- forward pages that can be reached with startRow --]
            [#if currentPage * s.numberOfResults lt pageMax && !pastMaxWindow]
  [#--            <a href="?s.startRow=${(currentPage * s.numberOfResults)?c}" data-tooltip="${function.message('next')}" title="${function.message('next')}" class="relative inline-flex items-center px-2.5 py-2 bg-white text-sm font-medium text-slate-400 ring-1 ring-slate-300 ring-inset hover:bg-slate-100 focus:z-20 focus:outline-offset-0">[@helpers.heroicon type="mini" sprite="chevron-right"/]</a>--]
              <a href="?s.startRow=${(currentPage * s.numberOfResults)?c}" data-tooltip="${function.message('next')}" title="${function.message('next')}" class="relative inline-flex items-center px-2.5 py-2 bg-white text-sm font-medium text-slate-400 ring-1 ring-slate-300 ring-inset hover:bg-slate-100 focus:z-20 focus:outline-offset-0">
                <span class="sr-only">Next</span>
                <svg aria-hidden="true" class="size-5" data-slot="icon"
                     fill="currentColor" viewBox="0 0 20 20">
                    <path clip-rule="evenodd"
                          d="M8.22 5.22a.75.75 0 0 1 1.06 0l4.25 4.25a.75.75 0 0 1 0 1.06l-4.25 4.25a.75.75 0 0 1-1.06-1.06L11.94 10 8.22 6.28a.75.75 0 0 1 0-1.06Z"
                          fill-rule="evenodd"></path>
                </svg>
              </a>
            [/#if]

            [#-- The "next" page tag that can proceed past the maxWindow --]
            [#if maxWindow?? && currentPage * s.numberOfResults gte maxWindow && currentPage * s.numberOfResults lt total]
              <a data-next-result-page="${currentPage + 1}"
                 href="?currentPage=${currentPage + 1}"
                 data-tooltip="${function.message('next')}"
                 title="${function.message('next')}"
                  class="relative inline-flex items-center px-4 py-2 bg-white text-sm font-medium text-slate-500 ring-1 ring-slate-300 ring-inset hover:bg-slate-100 focus:z-20 focus:outline-offset-0">
  <svg aria-hidden="true" class="size-5" data-slot="icon" fill="currentColor" viewBox="0 0 20 20">
                      <path clip-rule="evenodd"
                            d="M8.22 5.22a.75.75 0 0 1 1.06 0l4.25 4.25a.75.75 0 0 1 0 1.06l-4.25 4.25a.75.75 0 0 1-1.06-1.06L11.94 10 8.22 6.28a.75.75 0 0 1 0-1.06Z"
                            fill-rule="evenodd"></path>
                  </svg>
              </a>
            [/#if]

            [#-- This is the furthest page you can reach using startRow. After this we need to start collecting nextResults tokens. --]
            [#if currentPage * s.numberOfResults lt pageMax && !pastMaxWindow]
  [#--            <a data-furthest-page-ref href="?s.startRow=${(pageMax - s.numberOfResults)?c}" data-tooltip="${function.message('last')}" title="${function.message('last')}" class="relative inline-flex items-center px-2.5 py-2 bg-white text-sm font-medium text-slate-400 rounded-r-md ring-1 ring-slate-300 ring-inset hover:bg-slate-100 focus:z-20 focus:outline-offset-0">[@helpers.heroicon type="mini" sprite="chevron-double-right"/]</a>--]
              <a data-furthest-page-ref href="?s.startRow=${(pageMax - s.numberOfResults)?c}" data-tooltip="${function.message('last')}" title="${function.message('last')}" class="relative inline-flex items-center px-2.5 py-2 bg-white text-sm font-medium text-slate-400 rounded-r-md ring-1 ring-slate-300 ring-inset hover:bg-slate-100 focus:z-20 focus:outline-offset-0">
                <span class="sr-only">Next</span>
                <svg aria-hidden="true" class="size-5" data-slot="icon"
                     fill="currentColor" viewBox="0 0 20 20">
                    <g transform="translate(-3 0)">
                        <path clip-rule="evenodd"
                              d="M8.22 5.22a.75.75 0 0 1 1.06 0l4.25 4.25a.75.75 0 0 1 0 1.06l-4.25 4.25a.75.75 0 0 1-1.06-1.06L11.94 10 8.22 6.28a.75.75 0 0 1 0-1.06Z"
                              fill-rule="evenodd">
                        </path>

                        <path clip-rule="evenodd"
                              d="M8.22 5.22a.75.75 0 0 1 1.06 0l4.25 4.25a.75.75 0 0 1 0 1.06l-4.25 4.25a.75.75 0 0 1-1.06-1.06L11.94 10 8.22 6.28a.75.75 0 0 1 0-1.06Z"
                              fill-rule="evenodd"
                              transform="translate(6 0)">
                        </path>
                    </g>
                </svg>
              </a>
            [/#if]

            [#-- This is the furthest nextResults token we have in local storage, will be unhidden by javascript --]
            [#if maxWindow?? && total gt maxWindow]
              <a class="hidden" data-furthest-results-ref data-tooltip="${function.message('last')}" title="${function.message('last')}"><i class="fa fa-angle-double-right"></i></a>
            [/#if]
          [#elseif total == -1]
            <a href="?s.startRow=0" data-tooltip="${function.message('first')}" title="${function.message('first')}" class="relative inline-flex items-center px-2.5 py-2 bg-white text-sm font-medium text-slate-400 rounded-l-md ring-1 ring-slate-300 ring-inset [#if s.startRow <= 0]opacity-50 cursor-default disabled [#else] hover:bg-slate-100 focus:z-20 focus:outline-offset-0  [/#if]">
              <span class="sr-only">First</span>
              <svg aria-hidden="true" class="size-5" data-slot="icon" fill="currentColor" viewBox="0 0 20 20">
                      <g transform="translate(-2 0)">
                      <path clip-rule="evenodd"
                            d="M11.78 5.22a.75.75 0 0 1 0 1.06L8.06 10l3.72 3.72a.75.75 0 1 1-1.06 1.06l-4.25-4.25a.75.75 0 0 1 0-1.06l4.25-4.25a.75.75 0 0 1 1.06 0Z"
                            fill-rule="evenodd">
                      </path>

                      <path clip-rule="evenodd"
                            d="M11.78 5.22a.75.75 0 0 1 0 1.06L8.06 10l3.72 3.72a.75.75 0 1 1-1.06 1.06l-4.25-4.25a.75.75 0 0 1 0-1.06l4.25-4.25a.75.75 0 0 1 1.06 0Z"
                            fill-rule="evenodd"
                            transform="translate(6 0)">
                      </path>
                      </g>
                  </svg>
            </a>
            <a href="?s.startRow=${((currentPage - 2) * s.numberOfResults)?c}" data-tooltip="${function.message('previous')}" title="${function.message('previous')}" class="relative inline-flex items-center px-2.5 py-2 bg-white text-sm font-medium text-slate-400 ring-1 ring-slate-300 ring-inset [#if s.startRow <= 0]opacity-50 cursor-default disabled [#else] hover:bg-slate-100 focus:z-20 focus:outline-offset-0  [/#if]">
              <span class="sr-only">Previous</span>
              <svg aria-hidden="true" class="size-5" data-slot="icon" fill="currentColor" viewBox="0 0 20 20">
                      <path clip-rule="evenodd"
                            d="M11.78 5.22a.75.75 0 0 1 0 1.06L8.06 10l3.72 3.72a.75.75 0 1 1-1.06 1.06l-4.25-4.25a.75.75 0 0 1 0-1.06l4.25-4.25a.75.75 0 0 1 1.06 0Z"
                            fill-rule="evenodd"></path>
                  </svg>
            </a>
            <a href="#" class="relative inline-flex items-center px-4 py-2 bg-white text-sm font-medium text-slate-400 ring-1 ring-slate-300 ring-inset cursor-default">
              <span class="sr-only">Ellipsis</span>
              &hellip;
            </a>
            <a href="?s.startRow=${(currentPage * s.numberOfResults)?c}" data-tooltip="${function.message('next')}" title="${function.message('next')}" class="relative inline-flex items-center px-2.5 py-2 bg-white text-sm font-medium text-slate-400 rounded-r-md ring-1 ring-slate-300 ring-inset hover:bg-slate-100 focus:z-20 focus:outline-offset-0 [#if firstResult > 0] [#else]opacity-50 cursor-default[/#if]">
              <span class="sr-only">Next</span>
              <svg aria-hidden="true" class="size-5" data-slot="icon" fill="currentColor" viewBox="0 0 20 20">
                      <path clip-rule="evenodd"
                            d="M8.22 5.22a.75.75 0 0 1 1.06 0l4.25 4.25a.75.75 0 0 1 0 1.06l-4.25 4.25a.75.75 0 0 1-1.06-1.06L11.94 10 8.22 6.28a.75.75 0 0 1 0-1.06Z"
                            fill-rule="evenodd"></path>
                  </svg>
            </a>
          [/#if]
        </div>
      </div>
      [/#if]
    </div>
[/#macro]

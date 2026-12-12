[#ftl/]
[#-- @ftlvariable name="entities" type="java.util.List<io.fusionauth.domain.Entity>"--]
[#-- @ftlvariable name="entityTypes" type="java.util.List<io.fusionauth.domain.EntityType>"--]
[#-- @ftlvariable name="numberOfPages" type="int" --]
[#-- @ftlvariable name="results" type="java.util.List<io.fusionauth.domain.Entity>" --]
[#-- @ftlvariable name="fullQuery" type="java.lang.String" --]
[#-- @ftlvariable name="s" type="io.fusionauth.app.service.search.SearchFrontendService.FrontendEntitySearchCriteria" --]

[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/dialog.ftl" as dialog/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/search.ftl" as search/]

[@layout.html]
  [@layout.head]
  <script src="${request.contextPath}/js/admin/AbstractAdvancedSearch.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/entity/AdvancedEntitySearch.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/entity/EntitySearch.js?version=${version}"></script>
  <script type="module" src="${request.contextPath}/js/entrypoints/admin/entity/index.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    <div id="entity-search-container">
    [@layout.pageHeader includeAdd=true titleKey="page-title" breadcrumbs={"": "entity-management", "/admin/entity/": "entities"} tooltipKey="{tooltip}page-entities"/]
      [@layout.main]
        [@panel.contentContainer]
        <div class="mb-6"><p class="max-w-4xl text-[0.9375rem] leading-[1.6] text-slate-600 font-normal">
          [@message.print key="{description}page-entity-index"/]
          [@button.inlineLink href="https://fusionauth.io/docs/concepts/types/entity-management" target="_blank"][@message.print key="learn-more"/][/@button.inlineLink]
        </p></div>
          [@form.searchForm id="entity-search-form" actionPath="${request.contextPath}/ajax/entity/search" method="GET"
              searchResults="advanced-search-results" searchName="s.queryString" searchPlaceHolderKey="{placeholder}queryString"
              advancedControls=(searchEngineType == "elasticsearch"); section]
            [#if section == "advancedControls"]
              <div class="flex gap-3">
                [#if tenants?size > 1]
                  [@control.select name="s.typeId" labelKey="type" items=entityTypes textExpr="name" valueExpr="id" headerL10n="any" headerValue="" /]
                  [@control.select name="s.tenantId" labelKey="tenant" items=tenants textExpr="name" valueExpr="id" headerL10n="any" headerValue="" /]
                [#else]
                  [@control.select name="s.typeId" labelKey="type" items=entityTypes textExpr="name" valueExpr="id" headerL10n="any" headerValue="" /]
                [/#if]
              </div>

              <div class="flex flex-col gap-y-5">
                <div class="flex items-center gap-x-3">
                  <div class="group relative inline-flex w-11 shrink-0 rounded-full bg-slate-200 p-0.5 inset-ring inset-ring-slate-900/5 outline-offset-2 outline-indigo-500 transition-colors duration-200 ease-in-out has-checked:bg-indigo-600 has-focus-visible:outline-2">
                    <span class="size-5 rounded-full bg-white shadow-xs ring-1 ring-slate-900/5 transition-transform duration-200 ease-in-out group-has-checked:translate-x-5"></span>
                    <input aria-label="Use setting" id="show-raw-query" data-slide-open="raw-query"
                       class="absolute inset-0 appearance-none focus:outline-hidden cursor-pointer"
                       name="setting"
                       type="checkbox"/>
                  </div>
                  <span class="rail"></span>
                  <span class="pin"></span>
                  <label for="show-raw-query" class="text-sm">[@message.print key="show-elastic-query"/]</label>
                </div>

                <div id="raw-query" class="flex flex-col gap-y-3 slide-open hidden overflow-hidden">
                  <div>
                    <label data-label-json="${message.inline('raw-query-label')}" data-label-string="${message.inline('raw-queryString-label')}" class="text-xs text-slate-900 font-medium"></label>
                  </div>
                  <pre class="block w-full rounded-md bg-slate-50 px-3 py-1.5 text-base text-slate-900 outline-1 -outline-offset-1 outline-slate-300 placeholder:text-slate-400 focus:outline-2 focus:-outline-offset-2 focus:outline-indigo-500 sm:text-sm/6">

                  </pre>
                </div>
              </div>
            [/#if]
          [/@form.searchForm]

          <div id="advanced-search-results"></div>

          <div id="error-dialog" class="prime-dialog hidden">
            [@dialog.basic titleKey="error" includeFooter=true]
              <p>
                [@message.print key="[AJAXError]"/]
              </p>
            [/@dialog.basic]
          </div>
        [/@panel.contentContainer]
      [/@layout.main]
    </div>
  [/@layout.body]
[/@layout.html]

[#ftl/]

[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/search.ftl" as search/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/wrappers.ftl" as wrappers/]
[#import "_macros.ftl" as applicationMacros/]

[@layout.html]
  [@layout.head]
    <script type="module" src="${request.contextPath}/js/entrypoints/admin/application/index.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]

    [@layout.pageHeader descKey="{description}page-application-index" titleKey="page-title" includeSave=false includeCancel=false includeAdd=true tooltipKey="{tooltip}page-application-index" breadcrumbs={"/admin/application/": "applications"}]
      [@button.linkWithText href="inactive/" textKey="view-deactivated" style="secondary"/]
    [/@layout.pageHeader]

    [@layout.main]
      [@panel.contentContainer]

        [@form.searchForm id="application-form" actionPath="${request.contextPath}/admin/application/" method="GET" searchName="s.name"
               searchPlaceHolderKey="{placeholder}s.name" searchResults="application-content"
               clearHref="${request.contextPath}/admin/application/?clear=true" advancedControls=(tenants?size > 1); section]

          [#if section =="controls"]

            [@wrappers.hidden name="s.numberOfResults"/]
            [@wrappers.hidden name="s.startRow" value="0"/]

          [#elseif section == "advancedControls"]

            <div class="flex-1">
              [@form.select name="s.tenantId" labelKey="tenant" items=tenants textExpr="name" valueExpr="id" headerL10n="any" headerValue=""/]
            </div>

          [/#if]
        [/@form.searchForm]

        <div id="application-content">
          [@applicationMacros.applicationsTable false/]
        </div>

      [/@panel.contentContainer]
    [/@layout.main]
  [/@layout.body]
[/@layout.html]

[#ftl/]

[#import "../../../_utils/form.ftl" as form/]
[#import "../../../_layouts/admin.ftl" as layout/]
[#import "../../../_utils/message.ftl" as message/]
[#import "../../../_utils/panel.ftl" as panel/]
[#import "../../../_utils/search.ftl" as search/]
[#import "../../../_utils/wrappers.ftl" as wrappers/]
[#import "../_macros.ftl" as applicationMacros/]

[@layout.html]
  [@layout.head]
  <script type="module" src="${request.contextPath}/js/entrypoints/admin/application/inactive/index.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageHeader titleKey="page-title" includeSave=false includeBack=true backURI="/admin/application/" includeAdd=false breadcrumbs={"": "settings", "/admin/application/": "applications", "/admin/application/inactive/": "inactive"}/]
    [@layout.main]
    [@panel.contentContainer]
      [@panel.full]

        [@form.searchForm id="application-form"
               actionPath="${request.contextPath}/admin/application/inactive/" method="GET" searchResults="application-content" searchName="s.name"
               searchPlaceHolderKey="{placeholder}s.name" advancedControls=(tenants?size > 1) clearHref="${request.contextPath}/admin/application/inactive/?clear=true"; section]

          [#if section == "controls"]
            [@wrappers.hidden name="s.numberOfResults"/]
            [@wrappers.hidden name="s.startRow" value="0"/]
          [#elseif section == "advancedControls"]
            <div class="flex-1">
              [@control.select name="s.tenantId" labelKey="tenant" items=tenants textExpr="name" valueExpr="id" headerL10n="any" headerValue="" /]
            </div>
          [/#if]

        [/@form.searchForm]

        <div id="application-content">
          [@applicationMacros.applicationsTable true/]
        </div>
      [/@panel.full]
      [/@panel.contentContainer]
    [/@layout.main]
  [/@layout.body]
[/@layout.html]

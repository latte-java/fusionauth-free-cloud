[#ftl/]
[#-- @ftlvariable name="s" type="io.fusionauth.domain.search.CimdDomainSearchCriteria" --]

[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/wrappers.ftl" as wrappers/]
[#import "_macros.ftl" as cimdDomainMacros/]

[@layout.html]
  [@layout.head]
    <script type="module" src="${request.contextPath}/js/entrypoints/admin/cimd-domain/index.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]

    [@layout.pageHeader descKey="{description}page-cimd-domain-index" titleKey="page-title" includeSave=false includeCancel=false includeAdd=true breadcrumbs={"/admin/cimd-domain/": "page-title"} tooltipKey="{tooltip}page-cimd-domain-index"/]

    [@layout.main]
      [@panel.contentContainer]

        [@form.searchForm id="cimd-domain-form" actionPath="${request.contextPath}/admin/cimd-domain/" method="GET" searchName="s.name"
               searchPlaceHolderKey="{placeholder}s.name" searchResults="cimd-domain-content"
               clearHref="${request.contextPath}/admin/cimd-domain/?clear=true" advancedControls=(tenants?size > 1); section]

          [#if section == "advancedControls"]
            [@form.select name="s.tenantId" labelKey="tenant" items=tenants textExpr="name" valueExpr="id" headerL10n="any" headerValue=""/]
          [#elseif section == "controls"]
            [@wrappers.hidden name="s.numberOfResults"/]
            [@wrappers.hidden name="s.startRow" value="0"/]
          [/#if]

        [/@form.searchForm]

        <div id="cimd-domain-content" class="mt-4">
          [@cimdDomainMacros.cimdDomainsTable/]
        </div>

      [/@panel.contentContainer]
    [/@layout.main]
  [/@layout.body]
[/@layout.html]

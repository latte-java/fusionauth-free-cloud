[#ftl/]

[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/wrappers.ftl" as wrappers /]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/search.ftl" as search/]
[#import "_macros.ftl" as groupMacros/]

[@layout.html]
  [@layout.head]
    <script type="module" src="${request.contextPath}/js/entrypoints/admin/group/index.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]

    [@layout.pageHeader descKey="{description}page-group-index" titleKey="page-title" includeSave=false includeCancel=false includeAdd=true breadcrumbs={"/admin/group/": "groups"} tooltipKey="{tooltip}page-groups"/]

    [@layout.main]
      [@panel.contentContainer]

        [@form.searchForm id="group-form"
               actionPath="${request.contextPath}/admin/group/" method="GET" searchResults="group-content" searchName="s.name"
               clearHref="${request.contextPath}/admin/group/?clear=true" searchPlaceHolderKey="{placeholder}queryString"
               advancedControls=(tenants?size > 1); section]

          [#if section == "advancedControls"]
            [@form.select name="s.tenantId" labelKey="tenant" items=tenants textExpr="name" valueExpr="id" headerL10n="any" headerValue="" /]
          [#elseif section == "controls"]
            [@wrappers.hidden name="s.numberOfResults" /]
            [@wrappers.hidden name="s.startRow" value="0" /]
          [/#if]

        [/@form.searchForm]

        <div id="group-content">
          [@groupMacros.groupsTable/]
        </div>

      [/@panel.contentContainer]
    [/@layout.main]
  [/@layout.body]
[/@layout.html]

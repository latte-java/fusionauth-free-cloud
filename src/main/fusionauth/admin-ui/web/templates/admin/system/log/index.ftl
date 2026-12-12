[#ftl/]
[#-- @ftlvariable name="nodeIds" type="java.util.List<java.util.UUID>" --]
[#-- @ftlvariable name="logs" type="java.util.Map<java.lang.String, java.lang.String>" --]
[#-- @ftlvariable name="logDirectory" type="java.lang.String" --]

[#import "../../../_layouts/admin.ftl" as layout/]
[#import "../../../_utils/admin-button.ftl" as button/]
[#import "../../../_utils/panel.ftl" as panel/]
[#import "../../../_utils/form.ftl" as form/]
[#import "../../../_components/controls.ftl" as controls/]
[#import "../../../_utils/properties.ftl" as properties/]
[#import "../../../_utils/message.ftl" as message/]

[@layout.html]
  [@layout.head]
  <script type="module" src="${request.contextPath}/js/entrypoints/admin/system/log/index.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageHeader descKey="{description}page-logs" breadcrumbs={"": "system", "/admin/system/log": "logs"} tooltipKey="{tooltip}page-logs"]
    [#if nodeIds?has_content]
      [@button.linkWithText href="/admin/system/log/download?includeArchived=true" style="primary" textKey="download"/]
    [/#if]
    [/@layout.pageHeader]
    [@layout.main]
      [@panel.contentContainer]

        [#if nodeIds?size > 1]
          [@form.paragraph][@message.print key="{description}multiNode" values=[nodeIds?size]/][/@form.paragraph]
        [/#if]

        [#assign keys=[] /]
        [#list nodeIds as nodeId]
          [#assign keys=keys + ["${message.inline('node', nodeId?index + 1)}"] /]
        [/#list]

        [@controls.tabsPanel keys=keys no_translate=true; key, idx]
          <div id="${request.contextPath}/ajax/system/log/?nodeId=${nodeIds[idx]}"></div>
        [/@controls.tabsPanel]

      [/@panel.contentContainer]
    [/@layout.main]
  [/@layout.body]
[/@layout.html]

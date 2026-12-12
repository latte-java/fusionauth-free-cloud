[#ftl/]

[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/wrappers.ftl" as wrappers/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "_macros.ftl" as themeMacros/]

[@layout.html]
    [@layout.head]
      <script type="module" src="${request.contextPath}/js/entrypoints/admin/theme/index.js?version=${version}"></script>
    [/@layout.head]
    [@layout.body]
  [@layout.pageHeader descKey="{description}page-theme-index" titleKey="page-title" includeSave=false includeCancel=false includeAdd=false  breadcrumbs={"": "customizations", "/admin/theme/": "themes"} tooltipKey="{tooltip}page-themes"]
    [@form.splitButton href="customize" name="add-theme" label=message.inline("simple-theme") variant="secondary"]
      [@form.splitButtonLink id="advanced-theme" href="add" labelKey="advanced-theme"/]
    [/@form.splitButton]
  [/@layout.pageHeader]

      [@layout.main]
        [@panel.contentContainer]

          [@form.searchForm id="theme-form" actionPath="${request.contextPath}/admin/theme/" method="GET" searchName="s.name"
                 searchPlaceHolderKey="{placeholder}s.name" searchResults="theme-content"
                 clearHref="${request.contextPath}/admin/theme/?clear=true"; section]

            [#if section == "controls"]

              [@wrappers.hidden name="s.numberOfResults"/]
              [@wrappers.hidden name="s.startRow" value="0"/]

            [/#if]
          [/@form.searchForm]

          <div id="theme-content">
            [@themeMacros.themesTable/]
          </div>

        [/@panel.contentContainer]
      [/@layout.main]
    [/@layout.body]
[/@layout.html]

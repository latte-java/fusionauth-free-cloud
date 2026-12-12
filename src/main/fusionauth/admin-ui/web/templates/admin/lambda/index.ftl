[#ftl/]
[#-- @ftlvariable name="results" type="java.util.List<io.fusionauth.domain.Lambda>" --]
[#-- @ftlvariable name="types" type="io.fusionauth.domain.LambdaType[]" --]

[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/search.ftl" as search/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/wrappers.ftl" as wrappers/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "_macros.ftl" as lambdaMacros/]

[@layout.html]
  [@layout.head]
  <script type="module" src="${request.contextPath}/js/entrypoints/admin/lambda/index.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageHeader descKey="{description}page-lambda-index" titleKey="page-title" includeSave=false includeCancel=false includeAdd=true tooltipKey="{tooltip}page-lambdas" breadcrumbs={"": "customizations", "/admin/lambda/": "lambdas"}/]

    [@layout.main]
      [@panel.contentContainer]

        [@form.searchForm id="lambda-form" actionPath="${request.contextPath}/admin/lambda/" method="GET" searchName="s.name"
               searchPlaceHolderKey="{placeholder}s.name" searchResults="lambda-content"
               clearHref="${request.contextPath}/admin/lambda/?clear=true" advancedControls=true; section]

          [#if section == "controls"]

            [@wrappers.hidden name="s.numberOfResults"/]
            [@wrappers.hidden name="s.startRow" value="0"/]

          [#elseif section == "advancedControls"]

            <div class="flex-1">
              [@form.select name="s.type" labelKey="type" items=types headerL10n="any" headerValue=""/]
            </div>
            <div class="flex-1">
              [@form.textarea name="s.body" labelKey="body"/]
            </div>

          [/#if]
        [/@form.searchForm]

        <div id="lambda-content">
          [@lambdaMacros.lambdasTable/]
        </div>

      [/@panel.contentContainer]
    [/@layout.main]
  [/@layout.body]
[/@layout.html]

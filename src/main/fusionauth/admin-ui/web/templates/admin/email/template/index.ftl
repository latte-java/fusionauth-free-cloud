[#ftl/]

[#import "../../../_utils/admin-button.ftl" as button/]
[#import "../../../_layouts/admin.ftl" as layout/]
[#import "../../../_utils/message.ftl" as message/]
[#import "../../../_utils/panel.ftl" as panel/]

[#import "../../../_utils/search.ftl" as search/]
[#import "../../../_utils/form.ftl" as form/]
[#import "_macros.ftl" as emailTemplateMacros/]

[@layout.html]
  [@layout.head]
    <script type="module" src="${request.contextPath}/js/entrypoints/admin/email/template/index.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageHeader descKey="{description}page-email-template-index" includeAdd=true  breadcrumbs={"": "customizations", "/admin/email/template/": "email-templates"} tooltipKey="{tooltip}page-email-templates"/]
    [@layout.main]
      [@panel.contentContainer]
        [@form.searchForm id="email-template-form" actionPath="${request.contextPath}/admin/email/template/" method="GET" searchName="s.name"
               searchPlaceHolderKey="{placeholder}s.name" searchResults="email-template-content"
               clearHref="${request.contextPath}/admin/email/template/?clear=true"; section]
          [#if section == "controls"]
            [@control.hidden name="s.numberOfResults"/]
            [@control.hidden name="s.startRow" value="0"/]
          [/#if]
        [/@form.searchForm]

        <div id="email-template-content">
          [@search.paginationRow/]
          <div>
            [@emailTemplateMacros.emailTemplatesTable/]
          </div>
          [#if numberOfPages gt 1]
            [@search.paginationRow/]
          [/#if]
        </div>
      [/@panel.contentContainer]
    [/@layout.main]
  [/@layout.body]
[/@layout.html]

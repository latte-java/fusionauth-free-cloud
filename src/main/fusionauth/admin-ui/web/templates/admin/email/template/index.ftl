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
        [@control.form id="email-template-form" action="${request.contextPath}/admin/email/template/" method="GET" class="flex flex-col" searchResults="email-template-content"]
          [@control.hidden name="s.numberOfResults"/]
          [@control.hidden name="s.startRow" value="0"/]

          <div class="mb-4">
            [@form.searchInput name="s.name" autocapitalize="none" autocomplete="on" autocorrect="off" spellcheck="false" autofocus="autofocus"  placeholder="${function.message('{placeholder}s.name')}" /]
          </div>

          <div class="flex flex-row gap-x-2">
            <div>
              [@button.buttonWithText textKey="search" type="submit"/]
            </div>
            <div class="self-center text-indigo-500">
              [@button.linkWithText href="${request.contextPath}/admin/email/template/?clear=true" name="reset" textKey="reset" style="secondary"/]
            </div>
          </div>
        [/@control.form]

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

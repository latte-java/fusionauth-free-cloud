[#ftl/]
[#-- @ftlvariable name="application" type="io.fusionauth.domain.Application" --]
[#-- @ftlvariable name="systemConfiguration" type="io.fusionauth.domain.SystemConfiguration" --]
[#-- @ftlvariable name="themes" type="java.util.List<io.fusionauth.domain.Theme>" --]
[#-- @ftlvariable name="tenants" type="java.util.Map<java.util.UUID, io.fusionauth.domain.Tenant>" --]

[#import "../../_components/layout.ftl" as componentLayout/]
[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "_macros.ftl" as applicationMacros/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/form.ftl" as form /]

[@layout.html]
  [@layout.head]
    [#-- These scripts require the 'defer' attribute because they expect DOM parsing to be complete when they are executed --]
    <script defer src="${request.contextPath}/js/admin/application/AJAXAddTenantComponent.js?version=${version}"></script>
    <script defer src="${request.contextPath}/js/admin/application/ApplicationForm.js?version=${version}"></script>
    <script type="module" src="${request.contextPath}/js/entrypoints/admin/application/add.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageForm action="add" method="POST" id="application-form" includeSave=true includeCancel=true cancelURI="/admin/application/" pageDescKey="{description}page-application-edit" breadcrumbs={"/admin/application/": "applications", "/admin/application/add": "add"}]
      [@form.inputFieldSet ]
        [@control.text name="applicationId" autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=function.message('{tooltip}applicationId')/]
        [@control.text name="application.name" autocapitalize="on" autocomplete="on" autocorrect="off" autofocus="autofocus" required=true tooltip=function.message('{tooltip}applicationName')/]
        [@componentLayout.switchPanel]
          [@control.checkbox name="application.universalConfiguration.universal" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}application.universalConfiguration.universal') data_slide_open="tenant-id-container" data_slide_open_value="false" /]
          <div id="tenant-id-container" class="slide-open open overflow-hidden">
        [#if tenants?size == 1]
          [@control.hidden name="tenantId" value=tenants?keys?first/]
          [@control.text name="tenantId" labelKey="tenant" value=helpers.tenantName(tenants?keys?first) autocapitalize="none" autocomplete="off" autocorrect="off" disabled=true tooltip=function.message('{tooltip}tenant')/]
        [#else]
          [@control.select name="tenantId" labelKey="tenant" items=tenants textExpr="name" valueExpr="id" required=true headerL10n="selection-required" headerValue="" tooltip=function.message('{tooltip}tenant')/]
        [/#if]
          </div>
        [/@componentLayout.switchPanel]
        [@control.select items=themes name="application.themeId" textExpr="name" valueExpr="id" required=false headerL10n="none-selected-use-tenant-theme" headerValue="" tooltip=function.message('{tooltip}application.themeId')/]
      [/@form.inputFieldSet]
      <fieldset class="mt-2 min-w-0">
        [@applicationMacros.configurations "add"/]
      </fieldset>
    [/@layout.pageForm]
  [/@layout.body]
[/@layout.html]

[#ftl/]
[#-- @ftlvariable name="applications" type="java.util.List<io.fusionauth.domain.Application>" --]
[#-- @ftlvariable name="requiredCORSConfiguration" type="java.util.Map<String, io.fusionauth.domain.CORSConfiguration>" --]
[#-- @ftlvariable name="types" type="io.fusionauth.domain.provider.IdentityProviderType[]" --]

[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/wrappers.ftl" as wrappers/]
[#import "_macros.ftl" as identityProviderMacros/]

[@layout.html]
  [@layout.head]
    <script src="${request.contextPath}/js/admin/AdvancedIdentityProviderSearch.js?version=${version}"></script>
    <script type="module" src="${request.contextPath}/js/entrypoints/admin/identityProvider/index.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageHeader descKey="{description}page-identity-provider-index" titleKey="page-title" includeSave=false includeCancel=false includeAdd=false breadcrumbs={"": "settings", "/admin/identity-provider/": "identity-providers"} tooltipKey="{tooltip}page-identity-providers"]
      [#if types?has_content]
        [#assign firstType = types[0]/]
        [@form.splitButton href="${request.contextPath}/admin/identity-provider/add/${firstType}" name="add-identity-provider" label='${message.inline("add") + " " + message.inline(firstType?string)}' variant="primary" icon="plus-circle"]
            [#list types as type]
              [@form.splitButtonLink id="add-${type}" href="add/${type}" labelKey="${type?string}" imgHref="${request.contextPath}/images/identityProviders/${type?lower_case}.svg" imgAltText="${message.inline(type?string)}"/]
            [/#list]
        [/@form.splitButton]
      [/#if]
    [/@layout.pageHeader]
    [@layout.main]

      [#if requiredCORSConfiguration?has_content]
        [@panel.contentContainer]
          <div class="flex flex-col gap-3">
            <h2 class="text-2xl">[@message.print "cors-configuration-warning" /]</h2>
              [@form.paragraph][@message.print key="{description}cors-configuration-warning"/][/@form.paragraph]

              [#assign link = "<a href=\"/admin/system-configuration/edit#cors-settings\">CORS filter</a>" /]
              [#-- Use control.message so we can control the escaping of the link --]
              [@form.paragraph][@control.message key="cors-link" values=[link]/][/@form.paragraph]
              [#list requiredCORSConfiguration as name, cors]
                [@form.inputFieldSet legend="${name}" ]
                  [@properties.table]
                    [#if cors.allowedHeaders?has_content]
                       [@properties.row "corsConfiguration.allowedHeaders" cors.allowedHeaders?join(", ")/]
                    [/#if]
                    [#if cors.allowedMethods?has_content]
                      [@properties.row "corsConfiguration.allowedMethods" cors.allowedMethods?join(", ")/]
                    [/#if]
                    [#if cors.allowedOrigins?has_content]
                      [@properties.row "corsConfiguration.allowedOrigins" cors.allowedOrigins?join(", ")/]
                    [/#if]
                  [/@properties.table]
                [/@form.inputFieldSet]
              [/#list]
          </div>

        [/@panel.contentContainer]
      [/#if]

      [@panel.contentContainer]

        [@form.searchForm id="identity-providers-form" actionPath="${request.contextPath}/admin/identity-provider/" method="GET" searchName="s.name"
               searchPlaceHolderKey="{placeholder}s.name" searchResults="identity-providers-content"
               clearHref="${request.contextPath}/admin/identity-provider/?clear=true" advancedControls=(applications?size > 1); section]

          [#if section =="controls"]

            [@wrappers.hidden name="s.numberOfResults"/]
            [@wrappers.hidden name="s.startRow" value="0"/]

          [#elseif section == "advancedControls"]
            <div class="grid grid-cols-1 lg:grid-cols-2 gap-3">
              <div class="flex-1">
                [@control.select name="s.tenantId" labelKey="tenant" items=tenants textExpr="name" valueExpr="id" headerL10n="any" headerValue="" /]
              </div>
              <div class="flex-1">
                [@form.select name="s.applicationId" labelKey="application" items=applications textExpr="name" valueExpr="id" headerL10n="any" headerValue=""/]
              </div>
              <div class="flex-1">
                [@form.select name="s.type" labelKey="type" items=types headerL10n="any" headerValue=""/]
              </div>
              <div class="flex-1">
                [@control.text name="s.source" labelKey="source" /]
              </div>
            </div>
          [/#if]
        [/@form.searchForm]

        <div id="identity-providers-content">
          [@identityProviderMacros.identityProvidersTable/]
        </div>

      [/@panel.contentContainer]
    [/@layout.main]
  [/@layout.body]
[/@layout.html]

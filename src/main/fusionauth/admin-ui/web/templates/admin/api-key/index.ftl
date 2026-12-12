[#ftl/]
[#-- @ftlvariable name="s" type="io.fusionauth.api.domain.api.APIKeySearchCriteria" --]

[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/wrappers.ftl" as wrappers/]
[#import "_macros.ftl" as apiMacros/]

[@layout.html]
  [@layout.head]
  <script src="${request.contextPath}/js/DateTimePicker.js?version=${version}"></script>
  <script type="module" src="${request.contextPath}/js/entrypoints/admin/api-key/index.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageHeader descKey="{description}page-api-key-index" titleKey="page-title" includeSave=false includeCancel=false includeAdd=true breadcrumbs={"": "settings", "/admin/api-key/": "api-authentication-keys"} tooltipKey="{tooltip}page-api-keys"/]
    [@layout.main]
      [@panel.contentContainer]

        [@form.searchForm id="api-key-form" actionPath="${request.contextPath}/admin/api-key/" method="GET" searchName="s.nameOrDescription"
               searchPlaceHolderKey="{placeholder}s.nameOrDescription" searchResults="api-key-content"
               clearHref="${request.contextPath}/admin/api-key/?clear=true" advancedControls=true; section]

          [#if section == "controls"]

            [@wrappers.hidden name="s.numberOfResults"/]
            [@wrappers.hidden name="s.startRow" value="0"/]

          [#elseif section == "advancedControls"]
            <div class="grid grid-cols-1 lg:grid-cols-2 gap-3">
              <div class="flex-1">
                [@form.text name="s.key" labelKey="s.key" autocapitalize="none" autocomplete="on" autocorrect="off" autofocus="true" spellcheck="false"/]
              </div>
              <div class="flex-1">
                [#assign keyManagerOptions = {"true": "${message.inline('yes')}", "false": "${message.inline('no')}"}]
                [@form.select name="s.keyManager" labelKey="keyManager" items=keyManagerOptions headerL10n="dash" headerValue=""/]
              </div>
              <div class="flex-1">
                [@form.text is="date-time-picker" type="datetime-local" name="s.expirationStart"/]
              </div>
              <div class="flex-1">
                [@form.text is="date-time-picker" type="datetime-local" name="s.expirationEnd"/]
              </div>
              [#if tenants?size > 1]
                <div class="flex-1 col-span-2">
                  [@form.select name="s.tenantId" labelKey="tenant" items=tenants textExpr="name" valueExpr="id" headerL10n="any" headerValue=""/]
                </div>
              [/#if]
            </div>
          [/#if]
        [/@form.searchForm]

        <div id="api-key-content">
          [@apiMacros.apiKeysTable/]
        </div>

      [/@panel.contentContainer]
    [/@layout.main]
    [@control.form id="api-key-reveal-form" action="${request.contextPath}/ajax/api-key/reveal" method="POST" class="inline-block"]
      [@control.hidden name="apiKeyId"/]
    [/@control.form]
  [/@layout.body]
[/@layout.html]

[#ftl/]
[#-- @ftlvariable name="timezones" type="java.util.SortedSet<java.lang.String>" --]
[#-- @ftlvariable name="usageDataManaged" type="boolean" --]

[#import "../../_components/layout.ftl" as componentLayout/]
[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_components/controls.ftl" as controls/]
[#import "../theme/_macros.ftl" as themeMacros/]

[@layout.html]
  [@layout.head]
  <script type="module" src="${request.contextPath}/js/entrypoints/admin/system-configuration/edit.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageForm action="edit" method="POST" id="applications-form" includeSave=true cancelURI="/admin/" pageTooltipKey="{tooltip}page-system-config" pageDescKey="{description}page-system-config" breadcrumbs={"": "settings", "/admin/system-configuration/edit": "system"}]
      <div class="-mt-6"></div>
      [@controls.tabsPanel id="tabs" keys=["cors", "reports", "ui", "networking", "analytics-improvements", "advanced"] ; key]
        [#if key == "reports"]
          [@form.inputFieldSet legendKey="report-settings" tooltipKey="{tooltip}report-settings"]
            [@control.select items=timezones name="systemConfiguration.reportTimezone" selected="${systemConfiguration.reportTimezone!'America/Denver'}" tooltip=function.message('{tooltip}systemConfiguration.reportTimezone')/]
          [/@form.inputFieldSet]
        [#elseif key == "cors"]
          [@form.inputFieldSet legendKey="cors-filter" descKey="{description}cors-filter" tooltipKey="{tooltip}cors-filter"]
            [@componentLayout.switchGroup name="systemConfiguration.corsConfiguration.enabled" dataSlideOpen="cors-configuration"
                open=((systemConfiguration.corsConfiguration.enabled)!false) tooltip=function.message('{tooltip}systemConfiguration.corsConfiguration.enabled') class="mt-3"]
          [@form.inputFieldSet]
            [@control.checkbox name="systemConfiguration.corsConfiguration.allowCredentials" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}systemConfiguration.corsConfiguration.allowCredentials')/]
            [@control.select id="cors-allowed-headers" items=systemConfiguration.corsConfiguration.allowedHeaders multiple=true name="corsConfiguration.allowedHeaders" class="select no-wrap" required=false data_cors_allowed_headers_add_label=message.inline("{addlabel}systemConfiguration.corsConfiguration.allowedHeaders") tooltip=function.message('{tooltip}systemConfiguration.corsConfiguration.allowedHeaders')/]
            [@control.checkbox_list items=allowedMethods name="corsConfiguration.allowedMethods" includeFormRow=false tooltip=function.message('{tooltip}systemConfiguration.corsConfiguration.allowedMethods')/]
            [@control.select id="cors-allowed-origins" items=systemConfiguration.corsConfiguration.allowedOrigins multiple=true name="corsConfiguration.allowedOrigins" class="select no-wrap" required=false data_cors_allowed_origins_add_label=message.inline("{addlabel}systemConfiguration.corsConfiguration.allowedOrigins") tooltip=function.message('{tooltip}systemConfiguration.corsConfiguration.allowedOrigins')/]
            [@control.select id="cors-exposed-headers" items=systemConfiguration.corsConfiguration.exposedHeaders multiple=true name="corsConfiguration.exposedHeaders" class="select no-wrap" required=false data_cors_exposed_headers_add_label=message.inline("{addlabel}systemConfiguration.corsConfiguration.exposedHeaders") tooltip=function.message('{tooltip}systemConfiguration.corsConfiguration.exposedHeaders')/]
            [@control.text name="systemConfiguration.corsConfiguration.preflightMaxAgeInSeconds" title="${helpers.approximateFromSeconds(systemConfiguration.corsConfiguration.preflightMaxAgeInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=false tooltip=function.message('{tooltip}systemConfiguration.corsConfiguration.preflightMaxAgeInSeconds')/]
            [@control.checkbox name="systemConfiguration.corsConfiguration.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}systemConfiguration.corsConfiguration.debug')/]
          [/@form.inputFieldSet]

            [/@componentLayout.switchGroup]
          [/@form.inputFieldSet]
        [#elseif key == "ui"]
          [@form.inputFieldSet legendKey="ui-settings" descKey="ui-settings-description" tooltipKey="{tooltip}ui-settings"]
            [@control.text name="systemConfiguration.uiConfiguration.logoURL"/]
            [@themeMacros.colorPicker
              key="header-color"
              name="systemConfiguration.uiConfiguration.headerColor"
              value="${systemConfiguration.uiConfiguration.headerColor!''}"
              label="${function.message('systemConfiguration.uiConfiguration.headerColor')}"
              tooltip="${function.message('{tooltip}systemConfiguration.uiConfiguration.headerColor')}"
              includeFormRow=true
            /]
            [@themeMacros.colorPicker
              key="menu-font-color"
              name="systemConfiguration.uiConfiguration.menuFontColor"
              value="${systemConfiguration.uiConfiguration.menuFontColor!''}"
              label="${function.message('systemConfiguration.uiConfiguration.menuFontColor')}"
              tooltip="${function.message('{tooltip}systemConfiguration.uiConfiguration.menuFontColor')}"
              includeFormRow=true
            /]
          [/@form.inputFieldSet]
        [#elseif key == "networking"]
          [@form.inputFieldSet legendKey="ip-address-resolution-settings" descKey="ip-address-resolution-settings-description" tooltipKey="{tooltip}ip-address-resolution-settings"]
            [@control.select items=trustPolicies name="systemConfiguration.trustedProxyConfiguration.trustPolicy" tooltip=function.message('{tooltip}systemConfiguration.trustedProxyConfiguration.trustPolicy')/]
            [@control.textarea name="trustedProxies" labelKey="systemConfiguration.trustedProxyConfiguration.trusted" wideTooltip=function.message('{tooltip}systemConfiguration.trustedProxyConfiguration.trusted')/]
          [/@form.inputFieldSet]
        [#elseif key == "analytics-improvements"]
          [@form.inputFieldSet legendKey="usage-data-settings" descKey="usage-data-settings-description"]
            [#if usageDataManaged]
              [@form.paragraph][@message.print key="usage-data-settings-managed"/][/@form.paragraph]
            [#else]
              [@form.paragraph][@message.print key="usage-data-settings-non-managed"/][/@form.paragraph]
              [@control.checkbox name="systemConfiguration.usageDataConfiguration.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}systemConfiguration.usageDataConfiguration.enabled')/]
            [/#if]
          [/@form.inputFieldSet]
        [#elseif key == "advanced"]
          [@form.inputFieldSet legendKey="audit-log-settings" tooltipKey="{tooltip}audit-log-settings"]
              [@componentLayout.switchGroup name="systemConfiguration.auditLogConfiguration.delete.enabled" dataSlideOpen="audit-log-delete-settings"
                  open=((systemConfiguration.auditLogConfiguration.delete.enabled)!false) tooltip=function.message('{tooltip}systemConfiguration.auditLogConfiguration.delete.enabled')]
              [@control.text name="systemConfiguration.auditLogConfiguration.delete.numberOfDaysToRetain" rightAddonText="${function.message('DAYS')}" required=true tooltip=function.message('{tooltip}systemConfiguration.auditLogConfiguration.delete.numberOfDaysToRetain')/]
              [/@componentLayout.switchGroup]
          [/@form.inputFieldSet]

          [@form.inputFieldSet legendKey="login-record-settings" tooltipKey="{tooltip}login-record-settings"]
              [@componentLayout.switchGroup name="systemConfiguration.loginRecordConfiguration.delete.enabled" dataSlideOpen="login-record-delete-settings"
                  open=((systemConfiguration.loginRecordConfiguration.delete.enabled)!false) tooltip=function.message('{tooltip}systemConfiguration.loginRecordConfiguration.delete.enabled')]
              [@control.text name="systemConfiguration.loginRecordConfiguration.delete.numberOfDaysToRetain" rightAddonText="${function.message('DAYS')}" required=true tooltip=function.message('{tooltip}systemConfiguration.loginRecordConfiguration.delete.numberOfDaysToRetain')/]
              [/@componentLayout.switchGroup]
          [/@form.inputFieldSet]

          [@form.inputFieldSet legendKey="event-log-settings" tooltipKey="{tooltip}event-log-settings"]
            [@control.text name="systemConfiguration.eventLogConfiguration.numberToRetain" rightAddonText="${function.message('records')}" required=true tooltip=function.message('{tooltip}systemConfiguration.eventLogConfiguration.numberToRetain')/]
          [/@form.inputFieldSet]

          [@form.inputFieldSet legendKey="webhook-event-log-settings" tooltipKey="{tooltip}webhook-event-log-settings"]
            [@componentLayout.switchGroup name="systemConfiguration.webhookEventLogConfiguration.enabled" dataSlideOpen="webhook-event-log-settings"
                open=((systemConfiguration.webhookEventLogConfiguration.enabled)!false) tooltip=function.message('{tooltip}systemConfiguration.webhookEventLogConfiguration.enabled') class="mt-3"]
              [@componentLayout.switchGroup name="systemConfiguration.webhookEventLogConfiguration.delete.enabled" dataSlideOpen="webhook-event-log-delete-settings"
                  open=((systemConfiguration.webhookEventLogConfiguration.delete.enabled)!false) tooltip=function.message('{tooltip}systemConfiguration.webhookEventLogConfiguration.delete.enabled') class="mt-3"]
                [@control.text name="systemConfiguration.webhookEventLogConfiguration.delete.numberOfDaysToRetain" rightAddonText="${function.message('DAYS')}" required=true tooltip=function.message('{tooltip}systemConfiguration.webhookEventLogConfiguration.delete.numberOfDaysToRetain')/]
              [/@componentLayout.switchGroup]
            [/@componentLayout.switchGroup]
          [/@form.inputFieldSet]

          [@form.inputFieldSet legendKey="token-exchange-log-settings" tooltipKey="{tooltip}token-exchange-log-settings"]
            [@control.text name="systemConfiguration.tokenExchangeAuditLogConfiguration.numberOfDaysToRetain" rightAddonText="${function.message('DAYS')}" required=true tooltip=function.message('{tooltip}systemConfiguration.tokenExchangeAuditLogConfiguration.numberOfDaysToRetain')/]
          [/@form.inputFieldSet]
        [/#if]
      [/@controls.tabsPanel]
    [/@layout.pageForm]
  [/@layout.body]
[/@layout.html]

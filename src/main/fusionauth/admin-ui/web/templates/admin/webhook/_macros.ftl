[#ftl/]
[#-- @ftlvariable name="eventTypes" type="java.util.List<io.fusionauth.domain.event.EventType>" --]
[#-- @ftlvariable name="signingKeys" type="java.util.List<io.fusionauth.domain.Key>" --]
[#-- @ftlvariable name="webhook" type="io.fusionauth.domain.Webhook" --]

[#import "../../_components/layout.ftl" as componentLayout/]
[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_components/controls.ftl" as controls/]
[#import "../../_utils/wrappers.ftl" as wrappers/]

[#macro configurations action]
  [#assign tabKeys = ['events', 'tenants', 'security', 'headers']/]

  [@controls.tabsPanel id="webhook-configurations" keys=tabKeys ; key]
    [#if key == 'events']
      [@eventsConfiguration/]
    [#elseif key == 'tenants']
      [@tenantsConfiguration/]
    [#elseif key == 'security']
      [@securityConfiguration/]
    [#elseif key == 'headers']
      [@headersConfiguration/]
    [/#if]
  [/@controls.tabsPanel]
[/#macro]

[#macro eventsConfiguration]
[#--  [#import "../../_utils/form.ftl" as form/]--]
  <fieldset>
    <div class="mb-6">
      [@form.paragraph][@message.print key="{description}instanceEvent"/][/@form.paragraph]
    </div>
    [@form.dataTable id="events-table" dataType="event" sortable=false]
      <thead>
        <tr>
          [@form.plainHeader key="event"/]
          [@form.plainHeader key="description"/]
          [@form.plainHeader key="system"/]
          [@form.actionHeader cssClasses="hover:text-indigo-500"]
            <a data-toggle-column href="#">[@message.print key="enabled"/]</a>
          [/@form.actionHeader]
        </tr>
      </thead>
      [@form.tableBody]
        [#list eventTypes as type]
          [@form.tableRow]
            [@form.dataCell content=type.eventName()/]
            [@form.dataCell][@message.print key="{description}${type}"/][/@form.dataCell]
            [@form.dataCell content=properties.displayBoolean(type, "instanceEvent")/]
            [@form.dataCell]
              [@control.checkbox name="webhook.eventsEnabled['${type}']" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/]
            [/@form.dataCell]
          [/@form.tableRow]
        [/#list]
      [/@form.tableBody]
    [/@form.dataTable]
  </fieldset>
[/#macro]

[#macro tenantsConfiguration]
[#--  [#import "../../_utils/form.ftl" as form/]--]
  [@form.inputFieldSet]
    [@componentLayout.switchGroup name="webhook.global" dataSlideOpen="tenants-list"
        open=((!webhook.global)!true) tooltip=function.message('{tooltip}webhook.global')]
      [@control.checkbox_list name="webhook.tenantIds" items=tenants valueExpr="id" textExpr="name"/]
    [/@componentLayout.switchGroup]
  [/@form.inputFieldSet]
[/#macro]

[#macro securityConfiguration]
[#--  [#import "../../_utils/form.ftl" as form/]--]
  [@form.inputFieldSet]
    [@control.text name="webhook.httpAuthenticationUsername" autocapitalize="none" autocomplete="off" autocorrect="off"/]
    [@control.text name="webhook.httpAuthenticationPassword" autocapitalize="none" autocomplete="off" autocorrect="off"/]
    [@control.select name="webhook.sslCertificateKeyId" items=sslKeys![] required=false valueExpr="id" textExpr="name" data_slide_open="manual-certificate-entry" data_slide_open_value="" headerValue="" headerL10n="none-selected-client-certificate-key" tooltip=function.message('{tooltip}webhook.sslCertificateKeyId')/]
    <div class="form-row">
      <label></label>
      <div id="manual-certificate-entry" class="slide-open[#if !(webhook.sslCertificateKeyId?has_content)] open[#else] hidden[/#if]">
        [@control.textarea name="webhook.sslCertificate" autocapitalize="none" autocomplete="off" autocorrect="off" labelKey="empty" includeFormRow=false/]
      </div>
    </div>

    [@componentLayout.switchGroup name="webhook.signatureConfiguration.enabled" dataSlideOpen="signing-keys-list"
        open=(webhook.signatureConfiguration.enabled) tooltip=function.message('{tooltip}webhook.signatureConfiguration')]
     [@control.select name="webhook.signatureConfiguration.signingKeyId" items=signingKeys![] required=true valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-webhook-signing-key-required"/]
    [/@componentLayout.switchGroup]
  [/@form.inputFieldSet]
[/#macro]

[#macro headersConfiguration]
  [@form.inputFieldSet]
    [@form.dataTable id="header-table" dataAttributes={"template":"header-row-template","add-button":"header-add-button"}]
      <thead>
      <tr>
        [@form.staticHeader key="name"/]
        [@form.staticHeader key="value"/]
        [@form.staticHeader key="action"/]
      </tr>
      </thead>
      [@form.tableBody]
        [@form.tableRow class="empty-row"]
          [@form.dataCell colspan=3][@message.print key="no-headers"/][/@form.dataCell]
        [/@form.tableRow]
        [#list webhook.headers?keys as name]
          [@form.tableRow]
            [@form.dataCell]
              [@controls.text placeholder="${message.inline('name')}" name="headerNames[${name_index}]" value="${name}"/]
            [/@form.dataCell]
            [@form.dataCell]
              [@controls.text placeholder="${message.inline('value')}" name="headerValues[${name_index}]" value="${webhook.headers[name]}"/]
            [/@form.dataCell]
            [@form.dataCell cssClasses="action"]
              [@button.linkWithText href="#" style="warning" icon="" textKey="delete" class="delete-button"/]
            [/@form.dataCell]
          [/@form.tableRow]
        [/#list]
      [/@form.tableBody]
    [/@form.dataTable]
    <script type="text/x-template" id="header-row-template">
      [@form.tableRow]
        [@form.dataCell][@controls.text placeholder="${function.message('name')}" name="headerNames[{{index}}]" /][/@form.dataCell]
        [@form.dataCell][@controls.text placeholder="${function.message('value')}" name="headerValues[{{index}}]" /][/@form.dataCell]
        [@form.dataCell][@button.linkWithText href="#" textKey="delete" style="warning" class="delete-button" /][/@form.dataCell]
      [/@form.tableRow]
    </script>
    <div class="mt-6">
      [@button.iconLinkWithText href="#" color="blue" icon="plus-circle" textKey="add-header" id="header-add-button"/]
    </div>
  [/@form.inputFieldSet]
[/#macro]

[#macro formFields action]
  [@form.inputFieldSet]
    [#if action=="add"]
      [@control.text name="webhookId" autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=function.message('{tooltip}id')/]
    [#else]
      [@control.text name="webhookId" disabled=true autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=function.message('{tooltip}readOnly')/]
    [/#if]
    [@control.text name="webhook.url" autocapitalize="none" autocomplete="on" autocorrect="off" autofocus="autofocus" placeholder="e.g. http://www.example.com/webhook" required=true/]
    [@control.text name="webhook.connectTimeout" defaultValue="1000" rightAddonText="${function.message('MILLISECONDS')}" autocapitalize="none" autocomplete="off" autocorrect="off" required=true tooltip=function.message('{tooltip}webhook.connectTimeout')/]
    [@control.text name="webhook.readTimeout" defaultValue="2000" rightAddonText="${function.message('MILLISECONDS')}" autocapitalize="none" autocomplete="off" autocorrect="off" required=true tooltip=function.message('{tooltip}webhook.readTimeout')/]
    [@control.textarea name="webhook.description" autocapitalize="on" autocomplete="on" autocorrect="on" tooltip=function.message('{tooltip}displayOnly') class="textarea resize vertical"/]
  [/@form.inputFieldSet]
  <fieldset class="mt-4">
    [@configurations action/]
  </fieldset>
[/#macro]

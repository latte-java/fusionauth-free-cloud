[#ftl/]

[#-- @ftlvariable name="editAuthTokenOption" type="io.fusionauth.app.action.admin.messenger.BaseFormAction.EditAuthTokenOption" --]
[#-- @ftlvariable name="messengers" type="java.util.List<io.fusionauth.domain.messenger.BaseMessengerConfiguration>" --]
[#-- @ftlvariable name="type" type="io.fusionauth.domain.messenger.MessengerType" --]

[#import "../../_components/layout.ftl" as componentLayout/]
[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/wrappers.ftl" as wrappers/]
[#import "../../_components/controls.ftl" as controls/]

[#macro messengersTable]
  [@form.dataTable sortable=false]
    <thead>
      <tr>
        [@form.plainHeader key="name"/]
        [@form.plainHeader key="id" cssClasses="hidden @4xl/listing:table-cell"/]
        [@form.plainHeader key="type"/]
        [@form.plainHeader key="message-types" cssClasses="hidden @2xl/listing:table-cell"/]
        [@form.plainHeader key="debug" cssClasses="hidden @lg/listing:table-cell"/]
        [@form.actionHeader/]
      </tr>
    </thead>
    [@form.tableBody]
      [#list messengers![] as messenger]
        [@form.tableRow]
          [@form.dataCell]${properties.display(messenger, "name")}[/@form.dataCell]
          [@form.dataCell cssClasses="hidden @4xl/listing:table-cell"]${properties.display(messenger, "id")}[/@form.dataCell]
          [@form.dataCell][@message.print "${messenger.getType()}"/][/@form.dataCell]
          [@form.dataCell cssClasses="hidden @2xl/listing:table-cell"]
            [#list messenger.messageTypes![] as messageType]
              [@message.print "${messageType?string?lower_case}"/][#if messageType_has_next], [/#if]
            [/#list]
          [/@form.dataCell]
          [@form.dataCell cssClasses="hidden @lg/listing:table-cell"]${properties.display(messenger, "debug")}[/@form.dataCell]
          [@form.actionCell]
            [#-- TODO : Should we add a send test button like we do for email templates? We would just need to select an available messenger that can send this type of template. --]
            [@button.actionMenu]
              [@button.actionMenuSection]
                [@button.actionMenuItem href="edit/${messenger.type}/${messenger.id}" icon="edit" textKey="edit"/]
                [@button.actionMenuItem href="add/${messenger.type}?messengerId=${messenger.id}" icon="copy" textKey="duplicate"/]
                [@button.actionMenuItem href="/ajax/messenger/view/${messenger.id}" icon="search" textKey="view" ajaxView=true ajaxWideDialog=true resizeDialog=true/]
              [/@button.actionMenuSection]
              [@button.actionMenuSection]
                [@button.actionMenuItem href="delete/${messenger.id}" icon="trash" textKey="delete"/]
              [/@button.actionMenuSection]
            [/@button.actionMenu]
          [/@form.actionCell]
        [/@form.tableRow]
      [#else]
        [@form.tableRow]
          [@form.dataCell colspan=6][@message.print "no-messengers"/][/@form.dataCell]
        [/@form.tableRow]
      [/#list]
    [/@form.tableBody]
  [/@form.dataTable]
[/#macro]

[#macro messengerFields action]
  [@control.hidden name="type"/]

  [#switch type!""]
    [#case "Twilio"]
      [@twilioFields action=action/]
      [#break]
    [#case "Generic"]
      [@genericFields action=action/]
      [#break]
    [#case "Kafka"]
      [@kafkaFields action=action/]
      [#break]
    [#default]
      [@control.hidden name="messengerId"/]
      [@control.text name="messengerId" disabled=true autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=function.message('{tooltip}readOnly')/]
      [@control.text name="messenger.name" autocapitalize="none" autofocus="autofocus" required=true tooltip=function.message('{tooltip}displayOnly')/]
  [/#switch]
[/#macro]

[#macro twilioFields action]
  [#assign smsSelected = false/]
  [#assign voiceSelected = false/]
  [#list messenger.messageTypes![] as messageType]
    [#if messageType?string == "SMS"]
      [#assign smsSelected = true/]
    [#elseif messageType?string == "Voice"]
      [#assign voiceSelected = true/]
    [/#if]
  [/#list]
  <div id="twilio-settings" class="mb-6">
    [@form.inputFieldSet class="mb-3"]
      [#if action=="add"]
        [@control.text name="messengerId" autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=message.inline('{tooltip}id')/]
      [#else]
        [@control.hidden name="messengerId"/]
        [@control.text name="messengerId" id="messenger_id_disabled" disabled=true autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=message.inline('{tooltip}readOnly')/]
      [/#if]
      [@control.text name="messenger.name" autocapitalize="none" autofocus="autofocus" required=true tooltip=message.inline('{tooltip}displayOnly')/]
    [/@form.inputFieldSet]
    [@form.inputFieldSet]
      [@control.text name="messenger.url" defaultValue="https://api.twilio.com" autocapitalize="none" autocomplete="on" autocorrect="off" required=true tooltip=message.inline('{tooltip}messenger.url') /]
      [@control.text name="messenger.accountSID" autocapitalize="none" autocomplete="off" autocorrect="off" required=true spellcheck="false" tooltip=message.inline('{tooltip}messenger.accountSID')/]

      [#-- Don't display the auth token on edit, only allow an update --]
      [#if action == "edit"]
        [@componentLayout.switchPanel]
          [@control.checkbox name="editAuthTokenOption" value="update" uncheckedValue="useExisting" data_slide_open="password-fields" tooltip=message.inline("{tooltip}editAuthTokenOption")/]
          <div id="password-fields" class="slide-open [#if editAuthTokenOption == "update"]open[#else]hidden[/#if]">
          [@control.text name="messenger.authToken" autocapitalize="none" autocomplete="off" autocorrect="off" spellcheck="false" required=true tooltip=message.inline('{tooltip}messenger.authToken')/]
          </div>
        [/@componentLayout.switchPanel]
      [#else]
        [@control.text name="messenger.authToken" autocapitalize="none" autocomplete="off" autocorrect="off" spellcheck="false" required=true tooltip=message.inline('{tooltip}messenger.authToken')/]
      [/#if]

      [@control.text name="messenger.fromPhoneNumber" autocapitalize="none" autocomplete="on" autocorrect="off" tooltip=message.inline('{tooltip}messenger.fromPhoneNumber')/]
      [@control.text name="messenger.messagingServiceSid" autocapitalize="none" autocomplete="on" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}messenger.messagingServiceSid')/]
      [@control.checkbox name="messenger.debug" value="true" uncheckedValue="false" tooltip=message.inline('{tooltip}messenger.debug')/]
    [/@form.inputFieldSet]
    [@form.inputFieldSet]
      [@controls.checkboxGroup id="messenger-message-types" labelKey="messenger.messageTypes" required=true]
        [@controls.checkbox id="messenger-message-type-sms" name="messenger.messageTypes" value="SMS" labelKey="sms" checked=smsSelected/]
        [@controls.checkbox id="messenger-message-type-voice" name="messenger.messageTypes" value="Voice" labelKey="voice" checked=voiceSelected/]
      [/@controls.checkboxGroup]
      [@message.showFieldErrors fieldName="messenger.messageTypes" commaDelimited=false /]
    [/@form.inputFieldSet]
  </div>
  [@form.inputFieldSet legendKey="verify-configuration" descKey="verify-configuration-description-twilio"]
    <div class="flex flex-col">
      <div class="flex gap-x-2 items-end">
        [@controls.text id="test-phone-number" autocomplete="off" autocorrect="off" autocapitalize="none" label="${message.inline('test-phone-number')}"  value="${ftlCurrentUser.mobilePhone!''}"/]
        [@button.linkWithText href="#" id="send-test-message" style="primary" textKey="send-test-message" class="max-h-[36px]"/]
      </div>
    </div>
  [/@form.inputFieldSet]

  <fieldset class="padded mt-4">
    <div id="twilio-ok" class="hidden mb-4">
      [@message.alert message=message.inline('test-success') type="info" icon="info-circle" includeDismissButton=false/]
    </div>
    <div id="twilio-error" class="hidden mb-4">
      [@message.alert message=message.inline('test-failure') type="error" icon="exclamation-circle" includeDismissButton=false/]
    </div>
    <textarea id="twilio-error-response" class="hidden"></textarea>
  </fieldset>
[/#macro]

[#macro genericFields action]
  [#assign smsSelected = false/]
  [#assign voiceSelected = false/]
  [#list messenger.messageTypes![] as messageType]
    [#if messageType?string == "SMS"]
      [#assign smsSelected = true/]
    [#elseif messageType?string == "Voice"]
      [#assign voiceSelected = true/]
    [/#if]
  [/#list]
  <div id="generic-settings">
    [@form.inputFieldSet]
      [#if action=="add"]
        [@control.text name="messengerId" autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=message.inline('{tooltip}id')/]
      [#else]
        [@control.hidden name="messengerId"/]
        [@control.text name="messengerId" id="messenger_id_disabled" disabled=true autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=message.inline('{tooltip}readOnly')/]
      [/#if]

      [@control.text name="messenger.name" autocapitalize="none" autofocus="autofocus" required=true tooltip=message.inline('{tooltip}displayOnly')/]
      [@control.text name="messenger.url" autocapitalize="none" autocomplete="on" autocorrect="off" required=true tooltip=message.inline('{tooltip}messenger.url')/]
      [@control.text name="messenger.connectTimeout" defaultValue="1000" rightAddonText="${function.message('MILLISECONDS')}" autocapitalize="none" autocomplete="off" autocorrect="off" required=true tooltip=message.inline('{tooltip}messenger.connectTimeout')/]
      [@control.text name="messenger.readTimeout" defaultValue="2000" rightAddonText="${function.message('MILLISECONDS')}" autocapitalize="none" autocomplete="off" autocorrect="off" required=true tooltip=message.inline('{tooltip}messenger.readTimeout')/]
      [@control.checkbox name="messenger.debug" value="true" uncheckedValue="false" tooltip=message.inline('{tooltip}messenger.debug')/]
    [/@form.inputFieldSet]

    [@form.inputFieldSet]
      [@controls.checkboxGroup id="messenger-message-types" labelKey="messenger.messageTypes" required=true]
        [@controls.checkbox id="messenger-message-type-sms" name="messenger.messageTypes" value="SMS" labelKey="sms" checked=smsSelected/]
        [@controls.checkbox id="messenger-message-type-voice" name="messenger.messageTypes" value="Voice" labelKey="voice" checked=voiceSelected/]
      [/@controls.checkboxGroup]
      [@message.showFieldErrors fieldName="messenger.messageTypes" commaDelimited=false /]
    [/@form.inputFieldSet]

    [@controls.tabsPanel id="generic-tabs" keys=['security', 'headers'] ; key]
      [#if key == 'security']
        [@securityTab/]
      [#elseif key == 'headers']
        [@headersTab/]
      [/#if]
    [/@controls.tabsPanel]
  </div>

  [@form.inputFieldSet legendKey="verify-configuration" descKey="verify-configuration-description-generic"]
    <div class="mt-6">
      [@button.linkWithText id="send-test-generic" href="#" textKey="send-test-generic"/]
    </div>
  [/@form.inputFieldSet]

  <fieldset class="padded mt-4 flex flex-col gap-3">
    <div id="generic-ok" class="hidden">
      [@message.alert message=message.inline('messenger.generic.test-success') type="info" icon="info-circle" includeDismissButton=false/]
    </div>
    <div id="generic-error" class="hidden">
      [@message.alert message=message.inline('messenger.generic.test-failure') type="error" icon="exclamation-circle" includeDismissButton=false/]
    </div>
    <textarea id="generic-error-response" class="hidden"></textarea>
  </fieldset>
[/#macro]

[#macro securityTab]
  [@form.inputFieldSet]
    [@control.text name="messenger.httpAuthenticationUsername" autocapitalize="none" autocomplete="off" autocorrect="off"/]
    [@control.text name="messenger.httpAuthenticationPassword" autocapitalize="none" autocomplete="off" autocorrect="off"/]
    [@control.textarea name="messenger.sslCertificate" autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=function.message("{tooltip}messenger.sslCertificate")/]
  [/@form.inputFieldSet]
[/#macro]

[#macro headersTab]
  [@form.inputFieldSet]
    [@form.dataTable id="header-table" sortable=false dataAttributes={"template": "header-row-template", "add-button": "header-add-button"}]
      <thead>
        <tr>
          [@form.plainHeader key="name"/]
          [@form.plainHeader key="value"/]
          [@form.actionHeader/]
        </tr>
      </thead>
      [@form.tableBody]
        [@form.tableRow class="empty-row"]
          [@form.dataCell colspan=3][@message.print key="no-headers"/][/@form.dataCell]
        [/@form.tableRow]
        [#list messenger.headers?keys as name]
          [@form.tableRow]
            [@form.dataCell]
              [@controls.text type="text" autocapitalize="none" autocomplete="off" autocorrect="off" placeholder="${function.message('name')}" name="headerNames[${name_index}]" value="${name}" /]
            [/@form.dataCell]
            [@form.dataCell]
              [@controls.text type="text" autocapitalize="none" autocomplete="off" autocorrect="off" placeholder="${function.message('value')}" name="headerValues[${name_index}]" value="${messenger.headers[name]}" /]
            [/@form.dataCell]
            [@form.dataCell cssClasses="action"]
              [@button.linkWithText href="#" style="warning" textKey="delete" class="delete-button"/]
            [/@form.dataCell]
          [/@form.tableRow]
        [/#list]
      [/@form.tableBody]
    [/@form.dataTable]
    <script type="text/x-template" id="header-row-template">
      [@form.tableRow]
        [@form.dataCell][@controls.text name="headerNames[{{index}}]" placeholder="${message.inline('name')}" /][/@form.dataCell]
        [@form.dataCell][@controls.text name="headerValues[{{index}}]" placeholder="${message.inline('value')}" /][/@form.dataCell]
        [@form.dataCell cssClasses="action"][@button.linkWithText href="#" style="warning" textKey="delete" class="delete-button"/][/@form.dataCell]
      [/@form.tableRow]
    </script>
    <div class="mt-6">
      [@button.iconLinkWithText href="#" color="blue" icon="plus-circle" textKey="add-header" id="header-add-button"/]
    </div>
  [/@form.inputFieldSet]
[/#macro]

[#macro kafkaFields action]
  [@form.inputFieldSet class="mb-3"]
    [#if action=="add"]
      [@control.text name="messengerId" autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=message.inline('{tooltip}id')/]
    [#else]
      [@control.hidden name="messengerId"/]
      [@control.text name="messengerId" id="messenger_id_disabled" disabled=true autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=message.inline('{tooltip}readOnly')/]
    [/#if]
    [@control.text name="messenger.name" autocapitalize="none" autofocus="autofocus" required=true tooltip=message.inline('{tooltip}displayOnly')/]
  [/@form.inputFieldSet]
  [@form.inputFieldSet]
    [@control.text name="messenger.defaultTopic" autocapitalize="none" autocomplete="off" autocorrect="off" required=true tooltip=message.inline('{tooltip}messenger.kafka.defaultTopic')/]
    [@control.textarea name="producerConfiguration"/]
    [@control.checkbox name="messenger.debug" value="true" uncheckedValue="false" tooltip=message.inline('{tooltip}messenger.debug')/]
  [/@form.inputFieldSet]

  [@form.inputFieldSet legendKey="messenger.kafka.verify-configuration" descKey="messenger.kafka.verify-configuration-description"]
    <div class="form-row">
      [@button.linkWithText href="#" id="send-test-message" textKey="send-test-message" class="push-left"/]
    </div>
  [/@form.inputFieldSet]

  <fieldset class="padded mt-4">
    <div id="kafka-ok" class="hidden mb-4">
      [@message.alert message=message.inline('messenger.kafka.test-success') type="info" icon="info-circle" includeDismissButton=false/]
    </div>
    <div id="kafka-error" class="hidden mb-4">
      [@message.alert message=message.inline('messenger.kafka.test-failure') type="error" icon="exclamation-circle" includeDismissButton=false/]
    </div>
    [#--noinspection HtmlFormInputWithoutLabel--]
    <textarea id="kafka-error-response" class="hidden"></textarea>
  </fieldset>
[/#macro]

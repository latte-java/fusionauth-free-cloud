[#-- @ftlvariable name="email" type="java.lang.String" --]
[#-- @ftlvariable name="mobilePhone" type="java.lang.String" --]
[#-- @ftlvariable name="secretBase32Encoded" type="java.lang.String" --]

[#import "../../../_utils/admin-button.ftl" as button/]
[#import "../../../_utils/message.ftl" as message/]
[#import "../../../_utils/form.ftl" as form/]
[#import "../../../_utils/properties.ftl" as properties/]


[#macro twoFactorFields action]
  [#assign selectedMethod = method!""/]
  [#assign smsEnabled = ftlCurrentTenant.multiFactorConfiguration.sms.enabled/]
  [#assign voiceEnabled = ftlCurrentTenant.multiFactorConfiguration.voice.enabled/]
  [#assign showMessageTypeSelector = smsEnabled && voiceEnabled/]
  [#assign defaultMessageType = (voiceEnabled && !smsEnabled)?then("Voice", "SMS")/]
  [#assign selectedMessageType = ((messageType!"")?has_content)?then(messageType?string, defaultMessageType)/]
  <div class="flex flex-col gap-4 my-4">

    [#assign messageTypeOptions = {"SMS": message.inline("smsMessage"), "Voice": message.inline("voiceMessage")}/]

    [#if action == "enable"]
      [@form.inputFieldSet id="authenticator-instructions" legendKey="instructions"  class="mb-6 -my-6[#if selectedMethod != 'authenticator'] hidden[/#if]"]

        <div class="grid grid-cols-2">
          <div class="flex flex-col gap-3">
            [@form.paragraph]
              [@message.print key="{description}two-factor.authenticator.step1" values=[secretBase32Encoded] /]
            [/@form.paragraph]
            [@form.paragraph]
              [@message.print key="{description}two-factor.authenticator.step2" /]
            [/@form.paragraph]
          </div>
          [#-- The script draws the code at 256px. It is scaled to fit this box, so it does not spill over the fields below. --]
          <div class="hidden w-48 h-48 p-4 justify-self-center self-center [&>*]:size-full" id="qrcode" data-account="${ftlCurrentUser.getLogin()}" data-issuer="${ftlCurrentTenant.issuer}" data-base32-secret="${secretBase32Encoded}"></div>
        </div>

      [/@form.inputFieldSet]
    [#else]
      <fieldset id="authenticator-instructions" class="[#if selectedMethod != 'authenticator']hidden[/#if]">
        [@form.paragraph]
          [@message.print key="{description}two-factor.authenticator.step1" /]
        [/@form.paragraph]
      </fieldset>
    [/#if]

    <fieldset id="email-instructions" class="flex flex-col gap-3[#if selectedMethod != 'email'] hidden[/#if]">
      [#if action == "enable"]
        [@form.inputFieldSet legendKey="instructions" descKey="{description}two-factor.email.step1" class="mb-6"]
          [@control.text name="email" autocapitalize="none" autocomplete="off" autocorrect="off" required=true value="${email?has_content?then(email, ftlCurrentUser.email!'')}"/]
        [/@form.inputFieldSet]
      [#else]
        [@form.paragraph]
          [@message.print key="{description}two-factor.email.step1"/]
        [/@form.paragraph]
      [/#if]
      <div>
        [@button.linkWithText id="send-email-code" textKey="send" href="#" /]
      </div>
      <div class="mt-3">
        [@form.paragraph][@message.print key="{description}two-factor.email.step2" /][/@form.paragraph]
      </div>
    </fieldset>

    <fieldset id="sms-instructions" class="flex flex-col gap-3[#if selectedMethod != 'sms'] hidden[/#if]">
      [#if action == "enable"]
        [@form.inputFieldSet legendKey="instructions" descKey="{description}two-factor.sms.step1" class="mb-6"]
          [@control.text name="mobilePhone" autocapitalize="none" autocomplete="off" autocorrect="off" required=true value="${mobilePhone?has_content?then(mobilePhone, ftlCurrentUser.mobilePhone!'')}"/]
          [#if showMessageTypeSelector]
            [@control.select name="messageType" items=messageTypeOptions value=selectedMessageType tooltip=message.inline('{tooltip}messageType')/]
          [#else]
            [@control.hidden name="messageType" value=selectedMessageType/]
          [/#if]
        [/@form.inputFieldSet]
      [#else]
        [@form.paragraph]
          [@message.print key="{description}two-factor.sms.step1"/]
        [/@form.paragraph]
        [#if showMessageTypeSelector]
          [@control.select name="messageType" items=messageTypeOptions value=selectedMessageType tooltip=message.inline('{tooltip}messageType')/]
        [#else]
          [@control.hidden name="messageType" value=selectedMessageType/]
        [/#if]
      [/#if]
      <div>
        [@button.linkWithText id="send-sms-code" textKey="send" href="#" /]
      </div>
      <div class="mt-3">
        [@form.paragraph][@message.print key="{description}two-factor.sms.step2" /][/@form.paragraph]
      </div>
    </fieldset>

    [#if action == "enable"]
      <fieldset id="two-factor-name-set" class="[#if !selectedMethod?has_content]hidden[/#if]">
        [@control.text name="twoFactorName" labelKey="two-factor-name" autocapitalize="none" autocomplete="off" autocorrect="off" placeholder=message.inline("{placeholder}two-factor-name") /]
      </fieldset>
    [/#if]

  [#if action == "disable"]
    <fieldset>
      [@form.paragraph][@message.print key="{description}two-factor.recovery-option"/][/@form.paragraph]
    </fieldset>
  [/#if]

  </div>
  [@control.text name="code" autofocus="autofocus" autocapitalize="none" autocomplete="one-time-code" autocorrect="off" required=true/]
[/#macro]

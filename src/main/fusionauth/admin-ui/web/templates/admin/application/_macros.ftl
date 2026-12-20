[#ftl/]
[#-- @ftlvariable name="accessTokenKey" type="io.fusionauth.domain.Key" --]
[#-- @ftlvariable name="accessTokenVerificationKeys" type="java.util.List<io.fusionauth.domain.Key>" --]
[#-- @ftlvariable name="adminRegistrationEditForms" type="java.util.List<io.fusionauth.domain.form.Form>" --]
[#-- @ftlvariable name="applications" type="java.util.List<io.fusionauth.domain.Application>" --]
[#-- @ftlvariable name="application" type="io.fusionauth.domain.Application" --]
[#-- @ftlvariable name="applicationId" type="java.util.UUID" --]
[#-- @ftlvariable name="authorizedURLValidationPolicies" type="java.util.List<io.fusionauth.domain.oauth2.Oauth2AuthorizedURLValidationPolicy>" --]
[#-- @ftlvariable name="availableGrants" type="java.util.List<io.fusionauth.domain.oauth2.GrantType>" --]
[#-- @ftlvariable name="c14nMethods" type="io.fusionauth.domain.CanonicalizationMethod[]" --]
[#-- @ftlvariable name="cleanSpeakApplications" type="java.util.List<io.fusionauth.api.service.moderation.cleanspeak.Application>" --]
[#-- @ftlvariable name="clientAuthenticationPolicies" type="io.fusionauth.domain.oauth2.ClientAuthenticationPolicy[]" --]
[#-- @ftlvariable name="consentModes" type="io.fusionauth.domain.oauth2.OAuthScopeConsentMode[]" --]
[#-- @ftlvariable name="emailTemplates" type="java.util.List<io.fusionauth.domain.email.EmailTemplate>" --]
[#-- @ftlvariable name="fusionAuthId" type="java.util.UUID" --]
[#-- @ftlvariable name="idTokenKey" type="io.fusionauth.domain.Key" --]
[#-- @ftlvariable name="idTokenAlgorithms" type="java.util.List<io.fusionauth.domain.Key.KeyAlgorithm>" --]
[#-- @ftlvariable name="idTokenVerificationKeys" type="java.util.List<io.fusionauth.domain.Key>" --]
[#-- @ftlvariable name="integrations" type="io.fusionauth.domain.Integrations" --]
[#-- @ftlvariable name="jwtLambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]
[#-- @ftlvariable name="registrationLambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]
[#-- @ftlvariable name="keys" type="java.util.List<io.fusionauth.domain.Key>" --]
[#-- @ftlvariable name="logoutBehaviors" type="io.fusionauth.domain.oauth2.LogoutBehavior[]" --]
[#-- @ftlvariable name="tenantManagerId" type="java.util.UUID" --]
[#-- @ftlvariable name="smsMessageTemplates" type="java.util.List<io.fusionauth.domain.message.MessageTemplate>" --]
[#-- @ftlvariable name="voiceMessageTemplates" type="java.util.List<io.fusionauth.domain.message.MessageTemplate>" --]
[#-- @ftlvariable name="multiFactorLoginPolicies" type="io.fusionauth.domain.MultiFactorLoginPolicy[]" --]
[#-- @ftlvariable name="multiFactorRequirementLambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]
[#-- @ftlvariable name="multiFactorTrustPolicies" type="io.fusionauth.domain.ApplicationMultiFactorTrustPolicy[]" --]
[#-- @ftlvariable name="oauthApplicationRelationships" type="io.fusionauth.domain.oauth2.OAuthApplicationRelationship[]" --]
[#-- @ftlvariable name="proofKeyForCodeExchangePolicies" type="io.fusionauth.domain.oauth2.ProofKeyForCodeExchangePolicy[]" --]
[#-- @ftlvariable name="refreshTokenExpirationPolicies" type="io.fusionauth.domain.RefreshTokenExpirationPolicy[]" --]
[#-- @ftlvariable name="refreshTokenUsagePolicies" type="io.fusionauth.domain.RefreshTokenUsagePolicy[]" --]
[#-- @ftlvariable name="registrationTypes" type="io.fusionauth.domain.Application.RegistrationConfiguration.RegistrationType[]" --]
[#-- @ftlvariable name="registrationForms" type="java.util.List<io.fusionauth.domain.form.Form>" --]
[#-- @ftlvariable name="results" type="java.util.List<io.fusionauth.domain.Application>" --]
[#-- @ftlvariable name="samlv2EncryptionKeys" type="java.util.List<io.fusionauth.domain.Key>" --]
[#-- @ftlvariable name="samlv2Keys" type="java.util.List<io.fusionauth.domain.Key>" --]
[#-- @ftlvariable name="samlv2AuthnVerificationKeys" type="java.util.List<io.fusionauth.domain.Key>" --]
[#-- @ftlvariable name="samlv2Lambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]
[#-- @ftlvariable name="selfRegistrationType" type="io.fusionauth.app.service.user.RegistrationFrontendService.SelfRegistrationType" --]
[#-- @ftlvariable name="selfRegistrationTypes" type="io.fusionauth.app.service.user.RegistrationFrontendService.SelfRegistrationType[]" --]
[#-- @ftlvariable name="signatureLocations" type="io.fusionauth.domain.Application.SAMLv2Configuration.XMLSignatureLocation[]" --]
[#-- @ftlvariable name="samlAssertionEncryptionAlgorithms" type="io.fusionauth.samlv2.domain.EncryptionAlgorithm[]" --]
[#-- @ftlvariable name="samlAssertionEncryptionDigestAlgorithms" type="io.fusionauth.samlv2.domain.DigestAlgorithm[]" --]
[#-- @ftlvariable name="samlAssertionEncryptionKeyLocations" type="io.fusionauth.samlv2.domain.KeyLocation[]" --]
[#-- @ftlvariable name="samlAssertionEncryptionKeyTransportAlgorithms" type="io.fusionauth.samlv2.domain.KeyTransportAlgorithm[]" --]
[#-- @ftlvariable name="samlAssertionEncryptionMaskGenerationFunctions" type="io.fusionauth.samlv2.domain.MaskGenerationFunction[]" --]
[#-- @ftlvariable name="scopeHandlingPolicies" type="io.fusionauth.domain.oauth2.OAuthScopeHandlingPolicy" --]
[#-- @ftlvariable name="unknownScopePolicies" type="io.fusionauth.domain.oauth2.UnknownScopePolicy[]" --]
[#-- @ftlvariable name="userinfoLambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]

[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_components/controls.ftl" as controls/]
[#import "../../_components/controls.ftl" as components/]
[#import "../../_components/functions.ftl" as functions/]
[#import "../_macros.ftl" as adminMacros /]
[#import "../../_utils/wrappers.ftl" as wrappers /]
[#import "../../_components/component-templates.ftl" as componentTemplates/]
[#import "../../_components/layout.ftl" as layout/]


[#macro configurations action]
  [#if applicationId?has_content]
    [#local hideTab = applicationId == fusionAuthId || applicationId == tenantManagerId/]
  [#else]
    [#local hideTab = false/]
  [/#if]

  [#-- Build tab keys similar to edit.ftl --]
  [#assign tabKeys = []]
  [#if action == 'add']
    [#assign tabKeys = tabKeys + ['roles'] /]
  [/#if]
  [#if action == 'add' || !hideTab]
    [#assign tabKeys = tabKeys + ['oauth', 'scopes', 'clean-speak-integration'] /]
  [/#if]
  [#assign tabKeys = tabKeys + ['identities', 'jwt', 'multi-factor', 'webauthn'] /]
  [#if !applicationId?has_content || (applicationId?has_content && applicationId != fusionAuthId)]
    [#assign tabKeys = tabKeys + ['registration'] /]
  [/#if]
  [#if action == 'add' || !hideTab]
    [#assign tabKeys = tabKeys + ['saml'] /]
  [/#if]
  [#assign tabKeys = tabKeys + ['security', 'advanced'] /]

  [@controls.tabsPanel id="application-configurations" keys=tabKeys ; key]
    [#if key == 'roles']
      [@roleConfiguration/]
    [#elseif key == 'oauth']
      [@oauthConfiguration/]
    [#elseif key == 'scopes']
      [@scopesConfiguration action/]
    [#elseif key == 'clean-speak-integration']
      [@cleanSpeakConfiguration/]
    [#elseif key == 'identities']
      [@identityConfiguration/]
    [#elseif key == 'jwt']
      [#local isFusionAuth = action == 'edit' && applicationId == fusionAuthId/]
      [#local isTenantManager = action == 'edit' && applicationId == tenantManagerId/]
      [@jwtConfiguration action isFusionAuth isTenantManager/]
    [#elseif key == 'multi-factor']
      [@multiFactorConfiguration/]
    [#elseif key == 'webauthn']
      [@webauthnConfiguration/]
    [#elseif key == 'registration']
      [@registrationConfiguration/]
    [#elseif key == 'saml']
      [@samlv2Configuration/]
    [#elseif key == 'security']
      [@securityConfiguration action/]
    [#elseif key == 'advanced']
      [@advancedConfiguration/]
    [/#if]
  [/@controls.tabsPanel]
[/#macro]

[#macro advancedConfiguration]
[@form.inputFieldSet legendKey="external-identifiers-duration" descKey="{description}external-identifiers" tooltipKey="{tooltip}app-external-identifiers-duration"]
  [@control.text name="application.externalIdentifierConfiguration.twoFactorTrustIdTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(application.externalIdentifierConfiguration.twoFactorTrustIdTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" tooltip=function.message('{tooltip}application.externalIdentifierConfiguration.twoFactorTrustIdTimeToLiveInSeconds') placeholder="Tenant configuration is ${ftlCurrentTenant.externalIdentifierConfiguration.twoFactorTrustIdTimeToLiveInSeconds?string('#,###')} seconds, or ${helpers.approximateFromSeconds(ftlCurrentTenant.externalIdentifierConfiguration.twoFactorTrustIdTimeToLiveInSeconds)?lower_case}"/]
[/@form.inputFieldSet]
[/#macro]

[#macro identityConfiguration]
  [@form.inputFieldSet legendKey="template-settings" descKey="{description}template-settings" tooltipKey="{tooltip}app-template-settings"]
    [@form.inputFieldSet]
      [@control.text name="application.baseURL" autocapitalize="none" autocomplete="on" autocorrect="off" placeholder=message.inline("{placeholder}application.baseURL") tooltip=function.message('{tooltip}application.baseURL')/]
    [/@form.inputFieldSet]

    [#assign templateNames = fusionAuth.statics['io.fusionauth.api.service.application.ApplicationService'].PhoneTemplateIdFieldNames/]
    [@form.inputFieldSet cols=3 gap="2" class="items-center lg:auto-rows-[minmax(2.5rem,auto)] lg:gap-x-4 lg:gap-y-3"]
      <span class="config-label w-1/3 text-xs font-medium mb-1 hidden lg:block">&nbsp;</span>
      <div class="hidden lg:block ">
        [@form.paragraph weight="semibold"][@message.print key="email"/][/@form.paragraph]
      </div>
      <div class="hidden lg:block ">
        [@form.paragraph weight="semibold"][@message.print key="phone"/][/@form.paragraph]
      </div>
      [#list templateNames as templateName]
        [#if templateName == "identityUpdateTemplateId"]
          [#assign emailTemplateName = "emailUpdateEmailTemplateId"/]
        [#elseif templateName == "verificationTemplateId"]
          [#assign emailTemplateName = "emailVerificationEmailTemplateId"/]
        [#elseif templateName == "verificationCompleteTemplateId"]
          [#assign emailTemplateName = "emailVerifiedEmailTemplateId"/]
        [#else]
          [#assign emailTemplateName = templateName?replace("TemplateId", "EmailTemplateId")/]
        [/#if]
          <div class="mt-3 lg:mt-0 [&>div]:mb-0">
            [@wrappers.controlLabel id="application-identityConfiguration-${templateName}" tooltipKey="{tooltip}application.identityConfiguration.${templateName}"]
              [@message.print key="application.identityConfiguration.${templateName}"/]
            [/@wrappers.controlLabel]
          </div>
          [#if emailTemplates?? && emailTemplates?size gt 0]
            <div class="config-field w-full">
              <div class="config-control">
                <div class="block lg:hidden">[@wrappers.controlLabel id="email"][@message.print key="email"/][/@wrappers.controlLabel]</div>
                [@control.select name="application.emailConfiguration.${emailTemplateName}" items=emailTemplates valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-use-tenant" labelKey="empty" includeFormRow=false/]
              </div>
            </div>
          [#else]
            <div class="config-field w-full">
              [@control.hidden name="application.emailConfiguration.${emailTemplateName}"/]
              <span class="config-control text-sm text-slate-600">[@message.print key="no-email-templates"/]</span>
            </div>
          [/#if]

          [#if smsMessageTemplates?? && smsMessageTemplates?size gt 0]
            <div class="config-field w-full">
              <div class="config-control">
                 <div class="block lg:hidden">[@wrappers.controlLabel id="phone"][@message.print key="phone"/][/@wrappers.controlLabel]</div>
                [@control.select name="application.phoneConfiguration.${templateName}" items=smsMessageTemplates valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-use-tenant" labelKey="empty" includeFormRow=false includeFor=false/]
              </div>
            </div>
          [#else]
            <div class="config-field w-full">
              [@control.hidden name="application.phoneConfiguration.${templateName}"/]
              <span class="config-control text-sm text-slate-600">[@message.print key="no-message-templates"/]</span>
            </div>
          [/#if]
      [/#list]
    [/@form.inputFieldSet]
  [/@form.inputFieldSet]

[/#macro]

[#macro webauthnConfiguration]
  [#-- Free license feature alert. Show alert when attempting to configure WebAuthn. --]
  [@message.freeLicenseFeatureAlert alertMessageKey="{free-license-feature}webauthn" fieldName="application.webAuthnConfiguration.enabled" errorCode="[notLicensed]application.webAuthnConfiguration.enabled"/]

  [@form.inputFieldSet legendKey="webauthn-settings" tooltipKey="{tooltip}app-webauthn-settings"]
    [@layout.switchGroup
      name="application.webAuthnConfiguration.enabled"
      dataSlideOpen="application-webauthn-config"
      open=application.webAuthnConfiguration.enabled
      tooltip=message.inline('{tooltip}application.webAuthnConfiguration.enabled')]
        [@form.inputFieldSet]
          [@control.checkbox name="application.webAuthnConfiguration.bootstrapWorkflow.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}application.webAuthnConfiguration.bootstrapWorkflow.enabled')/]
          [@control.checkbox name="application.webAuthnConfiguration.reauthenticationWorkflow.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}application.webAuthnConfiguration.reauthenticationWorkflow.enabled')/]
        [/@form.inputFieldSet]
    [/@layout.switchGroup]
  [/@form.inputFieldSet]

[/#macro]

[#macro securityConfiguration action]
  [#if applicationId?has_content]
    [#local hideContent = applicationId == fusionAuthId || applicationId == tenantManagerId/]
  [#else]
    [#local hideContent = false/]
  [/#if]

  [#if action == 'add' || !hideContent]
    [@form.inputFieldSet legendKey="login-settings" descKey="{description}login-settings" tooltipKey="{tooltip}app-login-settings"]
      [@control.checkbox name="application.loginConfiguration.requireAuthentication" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}application.loginConfiguration.requireAuthentication")/]
      [@control.checkbox name="application.loginConfiguration.generateRefreshTokens" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}application.loginConfiguration.generateRefreshTokens")/]
      [@control.checkbox name="application.loginConfiguration.allowTokenRefresh" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}application.loginConfiguration.allowTokenRefresh")/]
    [/@form.inputFieldSet]
  [/#if]

  [@form.inputFieldSet legendKey="access-control-lists-settings"]
    [@control.select name="application.accessControlConfiguration.uiIPAccessControlListId" items=ipAccessControlLists tooltip=function.message('{tooltip}application.accessControlConfiguration.uiIPAccessControlListId') valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-access-control-list-use-tenant" /]
  [/@form.inputFieldSet]

  [@form.inputFieldSet legendKey="passwordless-settings" tooltipKey="{tooltip}app-passwordless-settings"]
    [@control.checkbox name="application.passwordlessConfiguration.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}application.passwordlessConfiguration.enabled')/]
    [@control.select name="application.passwordlessConfiguration.emailLoginStrategy" items=passwordlessStrategies /]
    [@control.select name="application.passwordlessConfiguration.phoneLoginStrategy" items=passwordlessStrategies /]
  [/@form.inputFieldSet]

  [#if action == 'add' || !hideContent]
    [@form.inputFieldSet legendKey="authentication-token-settings" descKey="{description}authentication-token-settings" tooltipKey="{tooltip}app-authentication-token-settings"]
      [@control.checkbox name="application.authenticationTokenConfiguration.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}application.authenticationTokenConfiguration.enabled')/]
    [/@form.inputFieldSet]
  [/#if]
[/#macro]

[#macro registrationConfiguration]
  [#if applicationId?has_content && applicationId == tenantManagerId]
    [#local showContent = false/]
  [#else]
    [#local showContent = true/]
  [/#if]
  [@form.inputFieldSet legendKey="registration-verification-settings" tooltipKey="{tooltip}app-registration-verification-settings"]
    [#if emailTemplates?has_content]
      [@layout.switchGroup
        dataSlideOpen="verify-registration-configuration"
        name="application.verifyRegistration"
        open=application.verifyRegistration
        class="space-y-4"
        tooltip=message.inline('{tooltip}application.verifyRegistration')]
          [@form.inputFieldSet]
            [@control.select name="application.verificationEmailTemplateId" items=emailTemplates selected=application.verificationEmailTemplateId valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-email-template-required" required=true tooltip=function.message('{tooltip}application.verificationEmailTemplateId')/]
            [@control.select name="application.verificationStrategy" items=registrationVerificationStrategies wideTooltip=function.message("{tooltip}application.verificationStrategy")/]
            [@control.select name="application.unverified.behavior" items=unverifiedRegistrationBehaviors tooltip=function.message("{tooltip}application.unverified.behavior")/]
          [/@form.inputFieldSet]

          [@form.inputFieldSet]
            [@control.checkbox name="application.registrationDeletePolicy.unverified.enabled" value="true" uncheckedValue="false" data_slide_open="delete-unverified-settings" tooltip=function.message("{tooltip}application.registrationDeletePolicy.unverified.enabled")/]
            <div id="delete-unverified-settings"
                 class="slide-open [#if application.registrationDeletePolicy.unverified.enabled]open[#else]hidden[/#if]">
                [@control.text name="application.registrationDeletePolicy.unverified.numberOfDaysToRetain" rightAddonText="${function.message('DAYS')}" autocapitalize="none" autocorrect="off" required=true tooltip=function.message("{tooltip}application.registrationDeletePolicy.unverified.numberOfDaysToRetain")/]
            </div>
            [/@form.inputFieldSet]
        [/@layout.switchGroup]
    [#else]
      [@control.hidden name="application.verifyRegistration"/]
      [@message.print key="no-email-templates-available-registration-validation"/]
    [/#if]
  [/@form.inputFieldSet]

  [@form.inputFieldSet legendKey="registration-settings" tooltipKey="{tooltip}app-registration-settings"]
      [@control.hidden name="application.registrationConfiguration.enabled"/]
      [@control.hidden name="application.registrationConfiguration.completeRegistration"/]
      [@control.select name="selfRegistrationType" items=selfRegistrationTypes data_slide_open="registration-configuration" data_slide_closed_value="Disabled"/]
  [/@form.inputFieldSet]

  <div id="registration-configuration" class="slide-open [#if (selfRegistrationType != 'Disabled')!false]open[#else]hidden[/#if]">
    [@form.inputFieldSet]
      [@control.radio_list name="application.registrationConfiguration.type" items=registrationTypes tooltip=function.message("{tooltip}application.registrationConfiguration.type") data_slide_open="advanced-registration-configuration" data_slide_closed="basic-registration-configuration" /]

    <div id="advanced-registration-configuration" class="slide-open[#if (application.registrationConfiguration.type == "advanced")!false] open[#else] hidden[/#if] flex flex-col gap-3 mb-3">
      [@control.select name="application.registrationConfiguration.formId" items=registrationForms valueExpr="id" textExpr="name" headerValue="" required=true headerL10n="select-form" tooltip=function.message("{tooltip}application.registrationConfiguration.formId")/]
      [@control.select name="application.lambdaConfiguration.selfServiceRegistrationValidationId" items=registrationLambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled"/]
    </div>

    <div id="basic-registration-configuration" class="slide-open[#if (application.registrationConfiguration.type == "basic")!false] open[#else] hidden[/#if] flex flex-col gap-3">
      [@control.radio_list name="application.registrationConfiguration.loginIdType" items=loginIdTypes tooltip=function.message("{tooltip}application.registrationConfiguration.loginIdType")/]
      [@control.checkbox name="application.registrationConfiguration.confirmPassword" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}application.registrationConfiguration.confirmPassword")/]
      <div class="form-row">

        [#-- Capture field labels --]
        [#assign fieldBirthDate][@message.print key="application.registrationConfiguration.birthDate"/][/#assign]
        [#assign fieldFirstName][@message.print key="application.registrationConfiguration.firstName"/][/#assign]
        [#assign fieldFullName][@message.print key="application.registrationConfiguration.fullName"/][/#assign]
        [#assign fieldLastName][@message.print key="application.registrationConfiguration.lastName"/][/#assign]
        [#assign fieldMiddleName][@message.print key="application.registrationConfiguration.middleName"/][/#assign]
        [#assign fieldMobilePhone][@message.print key="application.registrationConfiguration.mobilePhone"/][/#assign]
        [#assign fieldPreferredLanguages][@message.print key="application.registrationConfiguration.preferredLanguages"/][/#assign]

        [#-- Capture checkbox controls --]
        [#assign birthDateEnabled][@control.checkbox name="application.registrationConfiguration.birthDate.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
        [#assign birthDateRequired][@control.checkbox name="application.registrationConfiguration.birthDate.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]

        [#assign firstNameEnabled][@control.checkbox name="application.registrationConfiguration.firstName.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
        [#assign firstNameRequired][@control.checkbox name="application.registrationConfiguration.firstName.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]

        [#assign fullNameEnabled][@control.checkbox name="application.registrationConfiguration.fullName.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
        [#assign fullNameRequired][@control.checkbox name="application.registrationConfiguration.fullName.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]

        [#assign lastNameEnabled][@control.checkbox name="application.registrationConfiguration.lastName.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
        [#assign lastNameRequired][@control.checkbox name="application.registrationConfiguration.lastName.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]

        [#assign middleNameEnabled][@control.checkbox name="application.registrationConfiguration.middleName.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
        [#assign middleNameRequired][@control.checkbox name="application.registrationConfiguration.middleName.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]

        [#assign mobilePhoneEnabled][@control.checkbox name="application.registrationConfiguration.mobilePhone.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
        [#assign mobilePhoneRequired][@control.checkbox name="application.registrationConfiguration.mobilePhone.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]

        [#assign preferredLanguagesEnabled][@control.checkbox name="application.registrationConfiguration.preferredLanguages.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
        [#assign preferredLanguagesRequired][@control.checkbox name="application.registrationConfiguration.preferredLanguages.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]

        [@form.dataTable dataType="registration-field" sortable=false tableClasses=""]
          [@form.tableBody]
            [@form.tableRow class="font-semibold border-b border-slate-300"]
              [@form.staticHeader key="field" cssClasses="px-2 py-4 text-sm whitespace-normal text-slate-700 lg:w/full"/]
              [@form.staticHeader cssClasses="px-2"]<p class="text-xs font-medium text-slate-900">[@message.print key="enabled"/]</p>[/@form.staticHeader]
              [@form.staticHeader cssClasses="px-2"]<p class="text-xs font-medium text-slate-900">[@message.print key="required"/]</p>[/@form.staticHeader]
            [/@form.tableRow]
            [@form.tableRow]
              [@form.dataCell content=fieldBirthDate cssClasses="w-full"/]
              [@form.dataCell content=birthDateEnabled cssClasses="tight"/]
              [@form.dataCell content=birthDateRequired cssClasses="tight"/]
            [/@form.tableRow]
            [@form.tableRow]
              [@form.dataCell content=fieldFirstName/]
              [@form.dataCell content=firstNameEnabled cssClasses="tight"/]
              [@form.dataCell content=firstNameRequired cssClasses="tight"/]
            [/@form.tableRow]
            [@form.tableRow]
              [@form.dataCell content=fieldFullName/]
              [@form.dataCell content=fullNameEnabled cssClasses="tight"/]
              [@form.dataCell content=fullNameRequired cssClasses="tight"/]
            [/@form.tableRow]
            [@form.tableRow]
              [@form.dataCell content=fieldLastName/]
              [@form.dataCell content=lastNameEnabled cssClasses="tight"/]
              [@form.dataCell content=lastNameRequired cssClasses="tight"/]
            [/@form.tableRow]
            [@form.tableRow]
              [@form.dataCell content=fieldMiddleName/]
              [@form.dataCell content=middleNameEnabled cssClasses="tight"/]
              [@form.dataCell content=middleNameRequired cssClasses="tight"/]
            [/@form.tableRow]
            [@form.tableRow]
              [@form.dataCell content=fieldMobilePhone/]
              [@form.dataCell content=mobilePhoneEnabled cssClasses="tight"/]
              [@form.dataCell content=mobilePhoneRequired cssClasses="tight"/]
            [/@form.tableRow]
            [@form.tableRow]
              [@form.dataCell content=fieldPreferredLanguages/]
              [@form.dataCell content=preferredLanguagesEnabled cssClasses="tight"/]
              [@form.dataCell content=preferredLanguagesRequired cssClasses="tight"/]
            [/@form.tableRow]
          [/@form.tableBody]
        [/@form.dataTable]
      </div>
    </div>
    [/@form.inputFieldSet]
  </div>

  [@form.inputFieldSet legendKey="form-settings" tooltipKey="{tooltip}app-form-settings"]
    [@control.select name="application.formConfiguration.adminRegistrationFormId" items=adminRegistrationForms valueExpr="id" textExpr="name" tooltip=function.message("{tooltip}application.formConfiguration.adminRegistrationFormId")/]
    [@control.select name="application.formConfiguration.selfServiceFormId" items=selfServiceUserForms valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-self-service-user-empty" data_slide_open="selfServiceConfig" data_slide_closed_value="" tooltip=function.message("{tooltip}application.formConfiguration.selfServiceFormId")/]
    <div id="selfServiceConfig" class="slide-open ${application.formConfiguration.selfServiceFormId?has_content?then('open', 'hidden')}">
      [@control.checkbox name="application.formConfiguration.selfServiceFormConfiguration.requireCurrentPasswordOnPasswordChange" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}application.formConfiguration.selfServiceFormConfiguration.requireCurrentPasswordOnPasswordChange")/]
    </div>
  [/@form.inputFieldSet]
[/#macro]

[#macro jwtConfiguration action isFusionAuth isTenantManager]
    [@form.inputFieldSet legendKey="jwt-settings" tooltipKey="{tooltip}app-jwt-settings"]
      [@layout.switchGroup
        dataSlideOpen="jwt-settings-body"
        name="application.jwtConfiguration.enabled"
        open=application.jwtConfiguration.enabled
        disabled=(isFusionAuth || isTenantManager)
        tooltip=message.inline('{tooltip}application.jwtConfiguration.enabled')
        class="mt-4 space-y-4"]

          [@form.inputFieldSet]
            [#if action == "edit"]
              [@control.text name="application.jwtConfiguration.issuer" labelKey="application.jwtConfiguration.issuer" value="${tenantId?has_content?then(helpers.tenantById(tenantId).issuer!'', '')}" autocapitalize="none" autocorrect="off" disabled=true tooltip=function.message('{tooltip}jwtConfiguration.issuer')/]
            [/#if]
            [@control.text name="application.jwtConfiguration.timeToLiveInSeconds" title="${helpers.approximateFromSeconds(application.jwtConfiguration.timeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message("{tooltip}jwtConfiguration.timeToLiveInSeconds")/]
            <div class="mt-4 space-y-4">
            [@form.inputFieldSet]
              [#assign accessTokenSigningKeyDisplay = (accessTokenKey?? && accessTokenKey.displayName?has_content)?then(accessTokenKey.displayName, '')/]
              [@controls.autocomplete
                id="accessTokenKeyId"
                name="application.jwtConfiguration.accessTokenKeyId"
                label=message.inline("application.jwtConfiguration.accessTokenKeyId")
                placeholder=message.inline("select-signing-key")
                href="/ajax/application/key/search?type=AccessTokenSigning"
                queryParam="name"
                tooltip=message.inline('{tooltip}application.jwtConfiguration.accessTokenKeyId')
                value="${application.jwtConfiguration.accessTokenKeyId!''}"
                displayValue="${accessTokenSigningKeyDisplay}"
              /]
            [/@form.inputFieldSet]

            <div>
              [@wrappers.controlLabel id="application-jwtConfiguration-accessTokenVerificationKeyIds" tooltipKey="{tooltip}application.jwtConfiguration.accessTokenVerificationKeyIds"]
                [@message.print key="application.jwtConfiguration.accessTokenVerificationKeyIds"/]
              [/@wrappers.controlLabel]
              [@helpers.indexedErrors field="application.jwtConfiguration.accessTokenVerificationKeyIds"/]
              [@form.dataTable id="jwt-access-token-verification-key-table" sortable=false roundedBorders=true tableClasses="mt-3"]
                <thead>
                <tr>
                    [@componentTemplates.verificationKeyTableHeader headerCssClasses="bg-slate-100" /]
                </tr>
                </thead>
                <tbody id="jwt-access-token-verification-key-table-body" data-jwt-signing-key-table-body="access-token">
                  [#list accessTokenVerificationKeys![] as key]
                      [@componentTemplates.verificationKeyStaticRow key=key/]
                  [/#list]
                  [@form.tableRow class="add-row"]
                    [@form.dataCell]
                      [@controls.autocomplete
                        id="accessTokenVerificationKeyIds"
                        placeholder=message.inline("select-verification-key")
                        href="/ajax/application/key/search?type=AccessTokenVerification"
                        queryParam="name"
                        value="" displayValue=""/]
                    [/@form.dataCell]
                    [@form.dataCell]
                      [@controls.linkButton text=message.inline("add") id="access-token-key-add-button"/]
                    [/@form.dataCell]
                  [/@form.tableRow]
                </tbody>
              [/@form.dataTable]
                [@componentTemplates.verificationKeyRowTemplate templateId="jwt-verification-key-row-template"/]
            </div>

          [@form.inputFieldSet]
            [#assign idTokenSigningKeyDisplay = (idTokenKey?? && idTokenKey.displayName?has_content)?then(idTokenKey.displayName, '')/]
            [@controls.autocomplete
              id="idTokenKeyId"
              name="application.jwtConfiguration.idTokenKeyId"
              label=message.inline("application.jwtConfiguration.idTokenKeyId")
              placeholder=message.inline("select-signing-key")
              href="/ajax/application/key/search?type=IdTokenSigning"
              tooltip=message.inline('{tooltip}application.jwtConfiguration.idTokenKeyId')
              queryParam="name"
              value="${application.jwtConfiguration.idTokenKeyId!''}"
              displayValue="${idTokenSigningKeyDisplay}"/]
          [/@form.inputFieldSet]

            <div>
              [@wrappers.controlLabel id="application-jwtConfiguration-idTokenVerificationKeyIds" tooltipKey="{tooltip}application.jwtConfiguration.idTokenVerificationKeyIds"]
                [@message.print key="application.jwtConfiguration.idTokenVerificationKeyIds"/]
              [/@wrappers.controlLabel]
              [@helpers.indexedErrors field="application.jwtConfiguration.idTokenVerificationKeyIds"/]
              [@form.dataTable id="jwt-id-token-verification-key-table" sortable=false roundedBorders=true tableClasses="mt-3"]
                <thead>
                <tr>
                    [@componentTemplates.verificationKeyTableHeader headerCssClasses="bg-slate-100"/]
                </tr>
                </thead>
                <tbody id="jwt-id-token-verification-key-table-body" data-jwt-signing-key-table-body="id-token">
                  [#list idTokenVerificationKeys![] as key]
                      [@componentTemplates.verificationKeyStaticRow key=key/]
                  [/#list]
                    [@form.tableRow class="add-row"]
                    [@form.dataCell]
                      [@controls.autocomplete
                        id="idTokenVerificationKeyIds"
                        placeholder=message.inline("select-verification-key")
                        href="/ajax/application/key/search?type=IdTokenVerification"
                        queryParam="name"
                        value="" displayValue=""/]
                    [/@form.dataCell]
                    [@form.dataCell]
                      [@controls.linkButton text=message.inline("add") id="id-token-key-add-button"/]
                    [/@form.dataCell]
                    [/@form.tableRow]
                  </tbody>
                [/@form.dataTable]
              </div>
            </div>
          [/@form.inputFieldSet]

          [@form.inputFieldSet legendKey="refresh-token-settings" descKey="{description}refresh-token-settings"]
            [@control.select name="application.jwtConfiguration.refreshTokenExpirationPolicy" items=refreshTokenExpirationPolicies disabled=(isFusionAuth || isTenantManager) wideTooltip=function.message('{tooltip}jwtConfiguration.refreshTokenExpirationPolicy') data_slide_open="sliding-window-max-ttl" data_slide_open_value="SlidingWindowWithMaximumLifetime" /]
            [@control.text name="application.jwtConfiguration.refreshTokenTimeToLiveInMinutes" title="${helpers.approximateFromMinutes(application.jwtConfiguration.refreshTokenTimeToLiveInMinutes)}" rightAddonText="${function.message('MINUTES')}" autocapitalize="none" autocorrect="off" required=true tooltip=function.message('{tooltip}jwtConfiguration.refreshTokenTimeToLiveInMinutes')/]
            <div id="sliding-window-max-ttl"
                 class="slide-open ${(application.jwtConfiguration.refreshTokenExpirationPolicy == "SlidingWindowWithMaximumLifetime")?then('open', 'hidden')}">
              [@control.text name="application.jwtConfiguration.refreshTokenSlidingWindowConfiguration.maximumTimeToLiveInMinutes" required=true title="${helpers.approximateFromMinutes(application.jwtConfiguration.refreshTokenSlidingWindowConfiguration.maximumTimeToLiveInMinutes!0)}" rightAddonText="${function.message('MINUTES')}" required=true tooltip=function.message('{tooltip}jwtConfiguration.refreshTokenSlidingWindowConfiguration.maximumTimeToLiveInMinutes')/]
            </div>
            [@control.select name="application.jwtConfiguration.refreshTokenUsagePolicy" items=refreshTokenUsagePolicies required=false disabled=(isFusionAuth || isTenantManager) tooltip=function.message('{tooltip}jwtConfiguration.refreshTokenUsagePolicy') data_slide_open="reuse-grace-period" data_slide_open_value="OneTimeUse"/]
            <div id="reuse-grace-period"
                 class="slide-open ${(application.jwtConfiguration.refreshTokenUsagePolicy == "OneTimeUse")?then('open', 'hidden')}">
              [@control.text name="application.jwtConfiguration.refreshTokenOneTimeUseConfiguration.gracePeriodInSeconds" title="${helpers.approximateFromSeconds(application.jwtConfiguration.refreshTokenOneTimeUseConfiguration.gracePeriodInSeconds)}" rightAddonText="${function.message('SECONDS')}" autocapitalize="none" autocorrect="off" wideTooltip=function.message('{tooltip}jwtConfiguration.refreshTokenOneTimeUseConfiguration.gracePeriodInSeconds')/]
            </div>
          [/@form.inputFieldSet]

        [/@layout.switchGroup]
    [/@form.inputFieldSet]

    [@form.inputFieldSet legendKey="custom-claim-configuration" descKey="{description}custom-claim-configuration" tooltipKey="{tooltip}app-custom-claim-configuration"]
        [@control.select name="application.lambdaConfiguration.accessTokenPopulateId" items=jwtLambdas![] disabled=isTenantManager valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" tooltip=function.message('{tooltip}application.lambdaConfiguration.accessTokenPopulateId')/]
        [@control.select name="application.lambdaConfiguration.idTokenPopulateId" items=jwtLambdas![] disabled=isTenantManager valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" tooltip=function.message('{tooltip}application.lambdaConfiguration.idTokenPopulateId')/]
  [/@form.inputFieldSet]
[/#macro]


[#macro multiFactorConfiguration]
    [@form.inputFieldSet legendKey="mfa-settings" descKey="{description}multi-factor-settings"]

      [@control.select name="application.multiFactorConfiguration.loginPolicy" items=multiFactorLoginPolicies![]  headerValue="" headerL10n="none-selected-use-tenant-policy" wideTooltip=function.message('{tooltip}application.multiFactorConfiguration.loginPolicy') data_slide_open="mfa-trust-policy" data_slide_open_values="Enabled,Required"/]
    <div id="mfa-trust-policy" class="slide-open ${(application.multiFactorConfiguration.loginPolicy?? && application.multiFactorConfiguration.loginPolicy != "Disabled")?then('open', 'hidden')}">
      [@control.select name="application.multiFactorConfiguration.trustPolicy" items=multiFactorTrustPolicies![]  /]
    </div>
    [@control.select name="application.multiFactorConfiguration.email.templateId" items=emailTemplates![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-use-tenant" tooltip=function.message("{tooltip}application.multiFactorConfiguration.email.templateId")/]
    [@control.select name="application.multiFactorConfiguration.sms.templateId" items=smsMessageTemplates![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-use-tenant" tooltip=function.message("{tooltip}application.multiFactorConfiguration.sms.templateId")/]
    [@control.select name="application.multiFactorConfiguration.voice.templateId" items=voiceMessageTemplates![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-use-tenant" tooltip=function.message("{tooltip}application.multiFactorConfiguration.voice.templateId")/]
    [@control.select name="application.lambdaConfiguration.multiFactorRequirementId" items=multiFactorRequirementLambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-mfa-lambda-use-tenant" tooltip=function.message('{tooltip}application.lambdaConfiguration.multiFactorRequirementId') /]
  [/@form.inputFieldSet]
[/#macro]

[#macro samlv2Configuration]
<p class="mt-0 mb-4 text-sm">[@message.print key="{description}samlv2-settings"/]</p>
[@control.checkbox name="application.samlv2Configuration.enabled" value="true" uncheckedValue="false" data_slide_open="samlv2-settings-body" tooltip=function.message("{tooltip}application.samlv2Configuration.enabled")/]

[#-- If SAMLv2 is enabled, or we have an error to show. --]
[#local showSAMLv2 = application.samlv2Configuration.enabled /]
[#list fieldMessages?keys as fieldMessage]
  [#if fieldMessage?starts_with("application.samlv2Configuration.")]
    [#local showSAMLv2 = true/]
    [#break]
  [/#if]
[/#list]
<div id="samlv2-settings-body" class="slide-open ${showSAMLv2?then('open', 'hidden')} mt-4 space-y-4">
  [@form.inputFieldSet]
    [@control.text name="application.samlv2Configuration.issuer" autocapitalize="none" autocomplete="off" autocorrect="off" placeholder="e.g. google.com" required=true tooltip=function.message('{tooltip}application.samlv2Configuration.issuer')/]
    [@control.text name="application.samlv2Configuration.audience" autocapitalize="none" autocomplete="off" autocorrect="off" placeholder=function.message('{placeholder}application.samlv2Configuration.audience') tooltip=function.message('{tooltip}application.samlv2Configuration.audience')/]
    [@control.select items=application.samlv2Configuration.authorizedRedirectURLs multiple=true name="application.samlv2Configuration.authorizedRedirectURLs" class="select no-wrap" required=true tooltip=function.message('{tooltip}application.samlv2Configuration.authorizedRedirectURLs')/]
    [@control.text name="application.samlv2Configuration.logoutURL" autocapitalize="none" autocomplete="off" autocorrect="off" placeholder="e.g. https://www.example.com/logout" tooltip=function.message('{tooltip}application.samlv2Configuration.logoutURL')/]
    [@control.checkbox name="application.samlv2Configuration.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}application.samlv2Configuration.debug')/]
  [/@form.inputFieldSet]
  [@form.inputFieldSet legendKey="saml-authn-request" descKey="{description}saml-authn-request" tooltipKey="{tooltip}app-saml-authn-request"]
      [@layout.switchGroup
      name="application.samlv2Configuration.requireSignedRequests"
      dataSlideOpen="samlv2-require-signed-requests"
      open=application.samlv2Configuration.requireSignedRequests
      tooltip=message.inline('{tooltip}application.samlv2Configuration.requireSignedRequests')
      ]
          [@wrappers.controlLabel id="application-samlv2Configuration-verificationKeyIds" includeFor=false tooltipKey="{tooltip}application.samlv2Configuration.verificationKeyIds"]
              [@message.print key="application.samlv2Configuration.verificationKeyIds"/]
          [/@wrappers.controlLabel]
            [@helpers.indexedErrors field="application.samlv2Configuration.verificationKeyIds"/]
            [#-- The default verification key is the first entry in the list (verificationKeyIds is ordered default-first);
                 there is no separate defaultVerificationKeyId field submitted from the UI. --]
          [@form.dataTable id="saml-authn-request-verification-key-table" sortable=false roundedBorders=true]
            <thead>
              <tr>
                  [@componentTemplates.verificationKeyWithDefaultsTableHeader keyColumnHeaderKey="verification-key" headerCssClasses="bg-slate-100"/]
              </tr>
            </thead>
            <tbody id="saml-authn-request-verification-key-table-body" data-jwt-signing-key-table-body="saml-authn-request">
              [#list samlv2AuthnVerificationKeys![] as key]
                  [@componentTemplates.verificationKeyStaticRow
                  hasDefaults=true
                  isDefault=(key?index == 0)
                  key=key
                  /]
              [/#list]
              [@form.tableRow class="add-row"]
                [@form.dataCell]
                  [@controls.autocomplete
                    id="samlv2VerificationKeyIds"
                    placeholder=message.inline("select-verification-key")
                    href="/ajax/application/key/search?type=Samlv2Verification"
                    queryParam="name"
                    value="" displayValue=""]
                  [/@controls.autocomplete]
                [/@form.dataCell]
                  [@form.dataCell cssClasses="text-center"]
                      [@controls.radioButton id="saml-authn-request-jwt-signing-key-set-default"/]
                [/@form.dataCell]
                [@form.dataCell]
                    [@controls.linkButton text=message.inline("add") id="saml-authn-request-key-add-button"/]
                [/@form.dataCell]
              [/@form.tableRow]
            </tbody>
          [/@form.dataTable]
          [@componentTemplates.verificationKeyRowTemplate
            templateId="saml-verification-key-row-template"
            hasDefaults=true
            /]
      [/@layout.switchGroup]

      [@layout.switchGroup
      name="application.samlv2Configuration.loginHintConfiguration.enabled"
      tooltip=message.inline('{tooltip}application.samlv2Configuration.loginHintConfiguration.enabled')
      dataSlideOpen="saml-login-hint-config"
      open=application.samlv2Configuration.loginHintConfiguration.enabled
      ]
          [@control.text name="application.samlv2Configuration.loginHintConfiguration.parameterName" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" placeholder=function.message('{placeholder}application.samlv2Configuration.loginHintConfiguration.parameterName') tooltip=message.inline('{tooltip}application.samlv2Configuration.loginHintConfiguration.parameterName')/]
      [/@layout.switchGroup]
  [/@form.inputFieldSet]

  [@form.inputFieldSet legendKey="saml-authn-response" descKey="{description}saml-authn-response" tooltipKey="{tooltip}app-saml-authn-response"]
    [@control.select name="application.samlv2Configuration.keyId" items=samlv2Keys![] required=false valueExpr="id" textExpr="name" headerValue="" headerL10n="generate-signing-key"  tooltip=function.message('{tooltip}application.samlv2Configuration.keyId')/]
    [@control.select name="application.samlv2Configuration.xmlSignatureC14nMethod" items=c14nMethods![] required=false tooltip=function.message('{tooltip}application.samlv2Configuration.xmlSignatureC14nMethod')/]
    [@control.select name="application.samlv2Configuration.xmlSignatureLocation" items=signatureLocations![] required=false tooltip=function.message('{tooltip}application.samlv2Configuration.xmlSignatureLocation')/]
    [@control.select name="application.lambdaConfiguration.samlv2PopulateId" items=samlv2Lambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled"/]
  [/@form.inputFieldSet]
  [@form.inputFieldSet]
      [@layout.switchGroup
        name="application.samlv2Configuration.initiatedLogin.enabled"
        dataSlideOpen="samlv2-initiate-login"
        open=application.samlv2Configuration.initiatedLogin.enabled
        tooltip=message.inline('{tooltip}application.samlv2Configuration.initiatedLogin.enabled')
      ]
          [@control.select name="application.samlv2Configuration.initiatedLogin.nameIdFormat" items={'urn:oasis:names:tc:SAML:2.0:nameid-format:persistent':'Persistent [urn:oasis:names:tc:SAML:2.0:nameid-format:persistent]', 'urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress':'Email [urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress]'} /]
      [/@layout.switchGroup]
  [/@form.inputFieldSet]

  [@form.inputFieldSet legendKey="saml-logout-request" descKey="{description}saml-logout-request" tooltipKey="{tooltip}app-saml-logout-request"]
      [@layout.switchGroup
        name="application.samlv2Configuration.logout.requireSignedRequests"
        dataSlideOpen="samlv2-logout-require-signed-requests"
        open=application.samlv2Configuration.logout.requireSignedRequests
        tooltip=message.inline('{tooltip}application.samlv2Configuration.logout.requireSignedRequests')
      ]
          [@wrappers.controlLabel id="application-samlv2Configuration-logout-verificationKeyIds" includeFor=false tooltipKey="{tooltip}application.samlv2Configuration.logout.verificationKeyIds"]
              [@message.print key="application.samlv2Configuration.logout.verificationKeyIds"/]
          [/@wrappers.controlLabel]
        [@helpers.indexedErrors field="application.samlv2Configuration.logout.verificationKeyIds"/]
          [#-- The default verification key is the first entry in the list (verificationKeyIds is ordered default-first);
               there is no separate defaultVerificationKeyId field submitted from the UI. --]
          [@form.dataTable id="saml-logout-request-verification-key-table" sortable=false roundedBorders=true]
            <thead>
              <tr>
                  [@componentTemplates.verificationKeyWithDefaultsTableHeader keyColumnHeaderKey="verification-key" headerCssClasses="bg-slate-100"/]
              </tr>
            </thead>
            <tbody id="saml-logout-request-verification-key-table-body" data-jwt-signing-key-table-body="saml-logout-request">
              [#list samlv2LogoutVerificationKeys![] as key]
                  [@componentTemplates.verificationKeyStaticRow
                  hasDefaults=true
                  isDefault=(key?index == 0)
                  key=key
                  /]
              [/#list]
              [@form.tableRow class="add-row"]
                [@form.dataCell]
                  [@controls.autocomplete
                    id="samlv2LogoutVerificationKeyIds"
                    placeholder=message.inline("select-verification-key")
                    href="/ajax/application/key/search?type=Samlv2LogoutVerification"
                    queryParam="name"
                    value="" displayValue=""]
                  [/@controls.autocomplete]
                [/@form.dataCell]
                  [@form.dataCell cssClasses="text-center"]
                      [@controls.radioButton id="saml-logout-request-jwt-signing-key-set-default"/]
                [/@form.dataCell]
                [@form.dataCell]
                    [@controls.linkButton text=message.inline("add") id="saml-logout-request-key-add-button"/]
                [/@form.dataCell]
              [/@form.tableRow]
            </tbody>
          [/@form.dataTable]
      [/@layout.switchGroup]
    [@control.select name="application.samlv2Configuration.logout.behavior" items=samlv2LogoutBehaviors![] tooltip=function.message('{tooltip}application.samlv2Configuration.logout.behavior')/]
  [/@form.inputFieldSet]
    [@layout.switchGroup
    name="application.samlv2Configuration.logout.singleLogout.enabled"
    dataSlideOpen="samlv2-single-logout"
    open=application.samlv2Configuration.logout.singleLogout.enabled
    tooltip=message.inline('{tooltip}application.samlv2Configuration.logout.singleLogout.enabled')
    ]
    [@form.inputFieldSet ]
      [@control.text name="application.samlv2Configuration.logout.singleLogout.url" required=true autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=function.message('{tooltip}application.samlv2Configuration.singleLogout.url')/]
      [@control.select name="application.samlv2Configuration.logout.singleLogout.keyId" items=samlv2Keys![] required=false valueExpr="id" textExpr="name" headerValue="" headerL10n="use-primary-signing-key"  tooltip=function.message('{tooltip}application.samlv2Configuration.keyId')/]
      [@control.select name="application.samlv2Configuration.logout.singleLogout.xmlSignatureC14nMethod" items=c14nMethods![]  tooltip=function.message('{tooltip}application.samlv2Configuration.xmlSignatureC14nMethod')/]
    [/@form.inputFieldSet]
    [/@layout.switchGroup]

  [@form.inputFieldSet legendKey="saml-logout-response" descKey="{description}saml-logout-response" tooltipKey="{tooltip}app-saml-logout-response"]
    [@control.select name="application.samlv2Configuration.logout.keyId" items=samlv2Keys![]  valueExpr="id" textExpr="name" headerValue="" headerL10n="use-primary-signing-key"  tooltip=function.message('{tooltip}application.samlv2Configuration.keyId')/]
    [@control.select name="application.samlv2Configuration.logout.xmlSignatureC14nMethod" items=c14nMethods![]  tooltip=function.message('{tooltip}application.samlv2Configuration.xmlSignatureC14nMethod')/]
  [/@form.inputFieldSet]

  [@form.inputFieldSet legendKey="saml-assertion-encryption" descKey="{description}saml-assertion-encryption" tooltipKey="{tooltip}app-saml-assertion-encryption"]
      [@layout.switchGroup
      name="application.samlv2Configuration.assertionEncryptionConfiguration.enabled"
      dataSlideOpen="samlv2-assertion-encryption-body"
      open=application.samlv2Configuration.assertionEncryptionConfiguration.enabled
      tooltip=message.inline('{tooltip}application.samlv2Configuration.assertionEncryptionConfiguration.enabled')
      ]
          [@form.inputFieldSet]
              [@control.select name="application.samlv2Configuration.assertionEncryptionConfiguration.encryptionAlgorithm" items=samlAssertionEncryptionAlgorithms![] tooltip=function.message('{tooltip}application.samlv2Configuration.assertionEncryptionConfiguration.encryptionAlgorithm')/]
              [@control.select name="application.samlv2Configuration.assertionEncryptionConfiguration.keyLocation" items=samlAssertionEncryptionKeyLocations![] wideTooltip=function.message('{tooltip}application.samlv2Configuration.assertionEncryptionConfiguration.keyLocation')/]
              [@control.select name="application.samlv2Configuration.assertionEncryptionConfiguration.keyTransportAlgorithm" items=samlAssertionEncryptionKeyTransportAlgorithms![] tooltip=function.message('{tooltip}application.samlv2Configuration.assertionEncryptionConfiguration.keyTransportAlgorithm') data_slide_open="samlv2-assertion-encryption-mgf" data_slide_open_value="RSA_OAEP" /]
              [@control.select name="application.samlv2Configuration.assertionEncryptionConfiguration.digestAlgorithm" items=samlAssertionEncryptionDigestAlgorithms![] tooltip=function.message('{tooltip}application.samlv2Configuration.assertionEncryptionConfiguration.digestAlgorithm')/]
            <div id="samlv2-assertion-encryption-mgf"
                 class="slide-open ${(application.samlv2Configuration.assertionEncryptionConfiguration.keyTransportAlgorithm == "RSA_OAEP")?then('open', 'hidden')}">
                [@control.select name="application.samlv2Configuration.assertionEncryptionConfiguration.maskGenerationFunction" items=samlAssertionEncryptionMaskGenerationFunctions![] tooltip=function.message('{tooltip}application.samlv2Configuration.assertionEncryptionConfiguration.maskGenerationFunction')/]
            </div>
              [@control.select name="application.samlv2Configuration.assertionEncryptionConfiguration.keyTransportEncryptionKeyId" items=samlv2EncryptionKeys![] required=true  valueExpr="id" textExpr="name" headerValue="" headerL10n="select-assertion-encryption-key"  tooltip=function.message('{tooltip}application.samlv2Configuration.assertionEncryptionConfiguration.keyTransportEncryptionKeyId')/]
          [/@form.inputFieldSet]
      [/@layout.switchGroup]
  [/@form.inputFieldSet]

</div>
[/#macro]

[#macro cleanSpeakConfiguration]
[@form.inputFieldSet]
  [#if integrations.cleanspeak.enabled]
    [#if cleanSpeakApplications?has_content]
      <p class="mt-0 mb-4 text-sm">[@message.print key="clean-speak-settings.description"/]</p>
      [@control.checkbox_list items=cleanSpeakApplications textExpr="name" valueExpr="id" name="application.cleanSpeakConfiguration.applicationIds" tooltip=function.message("clean-speak-mapping-info")/]
      [@control.checkbox name="application.cleanSpeakConfiguration.usernameModeration.enabled" value="true" uncheckedValue="false"/]
      <div id="clean-speak-settings">
        [@control.select name="application.cleanSpeakConfiguration.usernameModeration.applicationId" textExpr="name" valueExpr="id" items=cleanSpeakApplications headerValue="" headerL10n="selection-required"/]
      </div>
    [#else]
      <p class="mt-0 mb-4 text-sm">[@message.print key="clean-speak-down-or-has-no-applications"/]</p>
    [/#if]
  [#else]
    <p class="mt-0 mb-4 text-sm">[@message.print key="clean-speak-not-enabled"/]</p>
  [/#if]
[/@form.inputFieldSet]
[/#macro]

[#macro oauthConfiguration]
[#--    fixme--]
  <p class="mt-0 mb-6 font-normal text-sm">
    [@message.print key="oauth-settings-description"/]
  </p>
  [@form.inputFieldSet]
    [@control.text name="application.oauthConfiguration.clientId" value="${application.oauthConfiguration.clientId?has_content?then(application.oauthConfiguration.clientId, function.message('{placeholder}application.oauth.clientId'))}" disabled=true/]
    [@control.hidden name="application.oauthConfiguration.clientId"/]
    [@control.text id="client-secret-input" name="application.oauthConfiguration.clientSecret" disabled=true rightAddonButton="<svg xmlns=\"http://www.w3.org/2000/svg\" xmlns:xlink=\"http://www.w3.org/1999/xlink\" class=\"mr-2 h-4 w-4\">
    	<path fill=\"none\" stroke=\"white\" stroke-width=\"1.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\" transform=\"translate(0.75 0.823242)\" d=\"M8.75 0L15 6.25M15 6.25L8.75 12.5M15 6.25L0 6.25\" fill-rule=\"evenodd\"/>
    </svg> <span class=\\\"text\\\">${message.inline('regenerate')?markup_string}</span>"?no_esc data_hidden="client-secret-hidden"/]
    [@control.hidden id="client-secret-hidden" name="application.oauthConfiguration.clientSecret"/]
    [@control.select name="application.oauthConfiguration.clientAuthenticationPolicy" items=clientAuthenticationPolicies![] labelKey="oauth.clientAuthenticationPolicy" tooltip=function.message('{tooltip}oauth.clientAuthenticationPolicy')/]
    [@control.select name="application.oauthConfiguration.proofKeyForCodeExchangePolicy"  items=proofKeyForCodeExchangePolicies![] labelKey="oauth.proofKeyForCodeExchangePolicy" tooltip=function.message('{tooltip}oauth.proofKeyForCodeExchangePolicy')/]
    [@control.checkbox name="application.oauthConfiguration.generateRefreshTokens" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}application.oauthConfiguration.generateRefreshTokens")/]
    [@control.checkbox name="application.oauthConfiguration.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}application.oauthConfiguration.debug')/]
    [@control.select items=authorizedURLValidationPolicies name="application.oauthConfiguration.authorizedURLValidationPolicy" wideTooltip=function.message('{tooltip}application.oauthConfiguration.authorizedURLValidationPolicy') /]
    [@control.select id="redirectURLs" items=application.oauthConfiguration.authorizedRedirectURLs multiple=true name="application.oauthConfiguration.authorizedRedirectURLs" class="select no-wrap" labelKey="oauth.redirectURLs"  tooltip=function.message('{tooltip}oauth.redirectURLs')/]
    [@control.select id="origins" items=application.oauthConfiguration.authorizedOriginURLs multiple=true name="application.oauthConfiguration.authorizedOriginURLs" class="select no-wrap" labelKey="oauth.origin" tooltip=function.message('{tooltip}oauth.origin')/]
    [@control.select id="resourceUris" items=application.oauthConfiguration.authorizedResourceUris multiple=true name="application.oauthConfiguration.authorizedResourceUris" class="select no-wrap" labelKey="oauth.resourceUris" tooltip=function.message('{tooltip}oauth.resourceUris')/]
    [@control.text name="application.oauthConfiguration.logoutURL" autocapitalize="none" autocomplete="on" autocorrect="off" labelKey="oauth.logoutURL" placeholder="e.g. https://www.example.com" tooltip=function.message('{tooltip}oauth.logoutURL')/]
    [@control.select name="application.oauthConfiguration.logoutBehavior" items=logoutBehaviors![] labelKey="oauth.logoutBehavior" tooltip=function.message('{tooltip}oauth.logoutBehavior')/]
    [@control.checkbox_list id="enabled-grants" items=availableGrants name="application.oauthConfiguration.enabledGrants" data_slide_open="device-verification-url" data_slide_open_value="device_code" /]
    <div id="device-verification-url" class="slide-open [#if application.oauthConfiguration.enabledGrants?seq_contains(fusionAuth.statics['io.fusionauth.domain.oauth2.GrantType'].device_code)]open[#else]hidden[/#if]">
      [@control.text name="application.oauthConfiguration.deviceVerificationURL" required=true autocapitalize="none" autocomplete="on" autocorrect="off" labelKey="oauth.deviceVerificationURL" placeholder="e.g. https://www.example.com/device" tooltip=function.message('{tooltip}oauth.deviceVerificationURL')/]
    </div>
    [@form.checkbox name="application.oauthConfiguration.requireRegistration" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}application.oauthConfiguration.requireRegistration")/]
    [@control.select name="application.lambdaConfiguration.userinfoPopulateId" items=userinfoLambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" tooltip=function.message('{tooltip}application.lambdaConfiguration.userinfoPopulateId')/]
  [/@form.inputFieldSet]
[/#macro]

[#macro roleConfiguration]
  [@form.inputFieldSet]
    [@form.dataTable id="role-table" dataType="role" sortable=false dataAttributes={"add-button": "role-add-button", "template": "role-row-template"}]
      <thead>
        <tr>
          [@form.staticHeader key="name"/]
          [@form.staticHeader key="default"/]
          [@form.staticHeader key="superRole"/]
          [@form.staticHeader key="description"/]
          [@form.staticHeader key="action" /]
        </tr>
      </thead>
      [@form.tableBody]
        [@form.tableRow class="empty-row"]
          [@form.dataCell colspan=5 ][@message.print key="no-roles"/][/@form.dataCell]
        [/@form.tableRow]
        [#if application?? && application.roles?size > 0]
          [#list application.roles as role]
          [@form.tableRow]
            [@form.dataCell][@controls.text autocapitalize="none" autocomplete="off" autocorrect="off" placeholder="${function.message('name')}" name="application.roles[${role_index}].name" value="${((role.name)!'')}" /][/@form.dataCell]
            [@form.dataCell][@controls.checkbox id="application.roles[${role_index}].isDefault" name="application.roles[${role_index}].isDefault" value="true" checked=(role.isDefault)!false /][/@form.dataCell]
            [@form.dataCell][@controls.checkbox id="application.roles[${role_index}].isSuperRole" name="application.roles[${role_index}].isSuperRole" value="true" checked=(role.isSuperRole)!false /][/@form.dataCell]
            [@form.dataCell]<input type="text" class="tight" autocomplete="off" placeholder="${function.message("description")}" name="application.roles[${role_index}].description" value="${((role.description)!'')}"/>[/@form.dataCell]
            [@form.actionCell][@button.iconLinkWithText href="#" icon="trash" color="red" textKey="delete" class="delete-button"/][/@form.actionCell]
          [/@form.tableRow]
          [/#list]
        [/#if]
      [/@form.tableBody]
    [/@form.dataTable]
    <script type="text/x-template" id="role-row-template">
      [@form.tableRow]
        [@form.dataCell][@controls.text autocapitalize="none" autocomplete="off" autocorrect="off" placeholder="${function.message('name')}" name="application.roles[{{index}}].name" /][/@form.dataCell]
        [@form.dataCell][@controls.checkbox id="application.roles[{{index}}].isDefault" name="application.roles[{{index}}].isDefault" value="true" /][/@form.dataCell]
        [@form.dataCell][@controls.checkbox id="application.roles[{{index}}].isSuperRole" name="application.roles[{{index}}].isSuperRole" value="true" /][/@form.dataCell]
        [@form.dataCell][@controls.text autocomplete="off" placeholder="${function.message('description')}" name="application.roles[{{index}}].description"/][/@form.dataCell]
        [@form.actionCell][@button.linkWithText href="#" textKey="delete" style="warning" class="delete-button"/][/@form.actionCell]
      [/@form.tableRow]
    </script>
    <div class="mt-6">
      [@button.iconLinkWithText href="#" id="role-add-button" icon="plus-circle" textKey="add-role"/]
    </div>
  [/@form.inputFieldSet]
[/#macro]

[#macro scopesConfiguration action]

[@form.inputFieldSet gap="0" class="mb-3"]
  [@control.select name="application.oauthConfiguration.relationship"  items=oauthApplicationRelationships![] labelKey="application.oauthConfiguration.relationship" wideTooltip=function.message('{tooltip}application.oauthConfiguration.relationship')  data_slide_open="consent-mode" data_slide_open_value="ThirdParty"/]
  <div id="consent-mode" class="slide-open [&.open]:mt-3 [#if application.oauthConfiguration.relationship == "ThirdParty"]open[#else]hidden[/#if] space-y-4">
    [@control.select name="application.oauthConfiguration.consentMode"  items=consentModes![] labelKey="application.oauthConfiguration.consentMode" wideTooltip=function.message('{tooltip}application.oauthConfiguration.consentMode')/]
  </div>
[/@form.inputFieldSet]

[@form.inputFieldSet]
  [@control.select name="application.oauthConfiguration.unknownScopePolicy"  items=unknownScopePolicies![] labelKey="application.oauthConfiguration.unknownScopePolicy" wideTooltip=function.message('{tooltip}application.oauthConfiguration.unknownScopePolicy')/]
  [@control.select name="application.oauthConfiguration.scopeHandlingPolicy"  items=scopeHandlingPolicies![] labelKey="application.oauthConfiguration.scopeHandlingPolicy" wideTooltip=function.message('{tooltip}application.oauthConfiguration.scopeHandlingPolicy')/]
  <div class="form-row">
    <div class="flex gap-2">
      <span class="text-xs font-medium text-slate-900">[@message.print key="provided-scopes"/]</span>
      [@wrappers.tooltipIcon id="provided-scopes" tooltipKey="{tooltip}application.oauthConfiguration.providedScopePolicy"/]
    </div>

    [#-- Capture scope labels --]
    [#assign scopeAddress][@message.print key="application.oauthConfiguration.providedScopePolicy.address"/][/#assign]
    [#assign scopeEmail][@message.print key="application.oauthConfiguration.providedScopePolicy.email"/][/#assign]
    [#assign scopePhone][@message.print key="application.oauthConfiguration.providedScopePolicy.phone"/][/#assign]
    [#assign scopeProfile][@message.print key="application.oauthConfiguration.providedScopePolicy.profile"/][/#assign]

    [#-- Capture checkbox controls --]
    [#assign addressEnabled][@control.checkbox name="application.oauthConfiguration.providedScopePolicy.address.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
    [#assign addressRequired][@control.checkbox name="application.oauthConfiguration.providedScopePolicy.address.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]

    [#assign emailEnabled][@control.checkbox name="application.oauthConfiguration.providedScopePolicy.email.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
    [#assign emailRequired][@control.checkbox name="application.oauthConfiguration.providedScopePolicy.email.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]

    [#assign phoneEnabled][@control.checkbox name="application.oauthConfiguration.providedScopePolicy.phone.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
    [#assign phoneRequired][@control.checkbox name="application.oauthConfiguration.providedScopePolicy.phone.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]

    [#assign profileEnabled][@control.checkbox name="application.oauthConfiguration.providedScopePolicy.profile.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
    [#assign profileRequired][@control.checkbox name="application.oauthConfiguration.providedScopePolicy.profile.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]

    [@form.dataTable dataType="scope" sortable=false tableClasses=""]
      [@form.tableBody]
        [@form.tableRow class="font-semibold border-b border-slate-300"]
          [@form.staticHeader key="scope" cssClasses="px-2 py-4 text-sm whitespace-normal text-slate-700 lg:w-full"/]
          [@form.staticHeader cssClasses="px-2"][@wrappers.controlLabel id="scope-policy-enabled" tooltipKey="{tooltip}application.oauthConfiguration.providedScopePolicy.enabled"][@message.print key="enabled"/][/@wrappers.controlLabel][/@form.staticHeader]
          [@form.staticHeader cssClasses="px-2"][@wrappers.controlLabel id="scope-policy-required" tooltipKey="{tooltip}application.oauthConfiguration.providedScopePolicy.required"][@message.print key="required"/][/@wrappers.controlLabel][/@form.staticHeader]
        [/@form.tableRow]
        [@form.tableRow]
          [@form.dataCell content=scopeAddress cssClasses="w-full"/]
          [@form.dataCell content=addressEnabled cssClasses="tight"/]
          [@form.dataCell content=addressRequired cssClasses="tight"/]
        [/@form.tableRow]
        [@form.tableRow]
          [@form.dataCell content=scopeEmail/]
          [@form.dataCell content=emailEnabled cssClasses="tight"/]
          [@form.dataCell content=emailRequired cssClasses="tight"/]
        [/@form.tableRow]
        [@form.tableRow]
          [@form.dataCell content=scopePhone/]
          [@form.dataCell content=phoneEnabled cssClasses="tight"/]
          [@form.dataCell content=phoneRequired cssClasses="tight"/]
        [/@form.tableRow]
        [@form.tableRow]
          [@form.dataCell content=scopeProfile/]
          [@form.dataCell content=profileEnabled cssClasses="tight"/]
          [@form.dataCell content=profileRequired cssClasses="tight"/]
        [/@form.tableRow]
      [/@form.tableBody]
    [/@form.dataTable]
  </div>
[/@form.inputFieldSet]
  [#if action == 'edit']
    <p class="text-sm text-slate-700 font-medium mt-6">
      [@form.link href="/admin/application/manage-scopes?applicationId=${applicationId}"][@message.print key="manage-scopes-cta-link"/][/@form.link][#t/]
      [@message.print key="manage-scopes-cta-suffix"/]
    </p>
  [/#if]
[/#macro]

[#function sortColumn name]
  [#-- Placeholder: application search sorting not currently implemented --]
  [#return ""/]
[/#function]

[#macro applicationsTable deactivated]
  [#-- @ftlvariable name="deactivated" type="boolean" --]

  [@form.paginatedTable dataType="application" includePagination=true tableClasses=""]
    <thead>
      <tr>
        [@form.sortableHeader property="name" messageKey="name" /]
        [@form.sortableHeader property="id" messageKey="id" hideOnMobile=true /]
        [@form.plainHeader key="roles" hideOnMobile=true /]
        [#if tenants?size > 1]
          [@form.sortableHeader property="tenant" messageKey="tenant" hideOnMobile=true /]
        [/#if]
        [@form.actionHeader/]
      </tr>
    </thead>
    [@form.tableBody]
      [#list results![] as application]
        [@form.tableRow]
          [@form.dataCell]${application.name}[/@form.dataCell]
          [@form.dataCell content=properties.display(application, 'id') hideOnMobile=true/]
          [@form.dataCell content=properties.displayNumber(application, 'roles') hideOnMobile=true /]
          [#if tenants?size > 1]
            [@form.dataCell content=(application.tenantId?has_content?then(helpers.tenantName(application.tenantId), "\x2013")) hideOnMobile=true/]
          [/#if]
          [@form.actionCell]
            [#if deactivated]
              [@button.actionMenu]
                [@button.actionMenuSection]
                  [@button.actionMenuItem href="/ajax/application/reactivate/${application.id}" icon="plus-circle" textKey="reactivate" ajaxForm=true/]
                [/@button.actionMenuSection]
                [@button.actionMenuSection]
                  [@button.actionMenuItem href=application.tenantId?has_content?then("../delete/${application.id}?tenantId=${application.tenantId}", "../delete/${application.id}") icon="remove" textKey="delete"/]
                [/@button.actionMenuSection]
              [/@button.actionMenu]
            [#else]
              [#if application.id != fusionAuthId && application.id != tenantManagerId]
                [@button.actionMenu]
                  [@button.actionMenuSection]
                    [#local editUrl=application.tenantId?has_content?then("edit?applicationId=${application.id}&tenantId=${application.tenantId}", "edit?applicationId=${application.id}")]
                    [#local deleteUrl=application.tenantId?has_content?then("delete?applicationId=${application.id}&tenantId=${application.tenantId}", "delete?applicationId=${application.id}")]
                    [@button.actionMenuItem href=editUrl icon="edit" textKey="edit"/]
                    [@button.actionMenuItem href="add?applicationId=${application.id}" icon="copy" textKey="duplicate"/]
                    [@button.actionMenuItem href="manage-roles?applicationId=${application.id}" icon="user" textKey="manage-roles"/]
                    [@button.actionMenuItem href="manage-scopes?applicationId=${application.id}" icon="code" textKey="manage-scopes"/]
                    [@button.actionMenuItem href="/ajax/application/view/${application.id}" icon="search" textKey="view" ajaxView=true ajaxWideDialog=true resizeDialog=true/]
                    [@button.actionMenuItem href="/ajax/application/deactivate/${application.id}" icon="minus-circle" textKey="deactivate" ajaxForm=true/]
                  [/@button.actionMenuSection]
                  [@button.actionMenuSection]
                    [@button.actionMenuItem href=deleteUrl icon="trash" textKey="delete"/]
                  [/@button.actionMenuSection]
                [/@button.actionMenu]
              [#elseif application.id == fusionAuthId]
                [@button.actionMenu]
                  [@button.actionMenuSection]
                    [@button.actionMenuItem href="edit?applicationId=${application.id}&tenantId=${application.tenantId}" icon="edit" textKey="edit"/]
                    [@button.actionMenuItem href="/ajax/application/view/${application.id}" icon="search" textKey="view" ajaxView=true ajaxWideDialog=true resizeDialog=true/]
                  [/@button.actionMenuSection]
                [/@button.actionMenu]
              [#else]
                [@button.actionMenu]
                  [@button.actionMenuSection]
                    [@button.actionMenuItem href="edit?applicationId=${application.id}" icon="edit" textKey="edit"/]
                    [@button.actionMenuItem href="/ajax/application/view/${application.id}" icon="search" textKey="view" ajaxView=true ajaxWideDialog=true resizeDialog=true/]
                    [@button.actionMenuItem href="/ajax/application/deactivate/${application.id}" icon="minus-circle" textKey="deactivate" ajaxForm=true/]
                  [/@button.actionMenuSection]
                [/@button.actionMenu]
              [/#if]
            [/#if]
          [/@form.actionCell]
        [/@form.tableRow]
      [#else]
        [@form.tableRow]
          [@form.dataCell colspan= 5][@message.print key="no-results"/][/@form.dataCell]
        [/@form.tableRow]
      [/#list]
    [/@form.tableBody]
  [/@form.paginatedTable]
[/#macro]

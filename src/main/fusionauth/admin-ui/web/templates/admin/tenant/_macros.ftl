[#ftl/]
[#-- @ftlvariable name="accessTokenKey" type="io.fusionauth.domain.Key" --]
[#-- @ftlvariable name="accessTokenVerificationKeys" type="java.util.List<io.fusionauth.domain.Key>" --]
[#-- @ftlvariable name="keys" type="java.util.List<io.fusionauth.domain.Key>" --]
[#-- @ftlvariable name="messengers" type="java.util.List<io.fusionauth.domain.messenger.BaseMessengerConfiguration>" --]
[#-- @ftlvariable name="smsMessengers" type="java.util.List<io.fusionauth.domain.messenger.BaseMessengerConfiguration>" --]
[#-- @ftlvariable name="voiceMessengers" type="java.util.List<io.fusionauth.domain.messenger.BaseMessengerConfiguration>" --]
[#-- @ftlvariable name="breachMatchModes" type="io.fusionauth.domain.PasswordBreachDetection.BreachMatchMode[]" --]
[#-- @ftlvariable name="breachActions" type="io.fusionauth.domain.PasswordBreachDetection.BreachAction[]" --]
[#-- @ftlvariable name="captchaMethods" type="io.fusionauth.domain.CaptchaMethod[]" --]
[#-- @ftlvariable name="connectorDomains" type="java.util.List<java.lang.String>" --]
[#-- @ftlvariable name="connectors" type="java.util.List<io.fusionauth.domain.connector.BaseConnectorConfiguration>" --]
[#-- @ftlvariable name="defaultTenantId" type="java.util.UUID" --]
[#-- @ftlvariable name="editPasswordOption" type="io.fusionauth.app.action.admin.tenant.BaseFormAction.EditPasswordOption" --]
[#-- @ftlvariable name="emailSecurityTypes" type="io.fusionauth.domain.EmailConfiguration.EmailSecurityType[]" --]
[#-- @ftlvariable name="emailTemplates" type="java.util.List<io.fusionauth.domain.email.MessageTemplate>" --]
[#-- @ftlvariable name="entityTypes" type="java.util.List<io.fusionauth.domain.EntityType>" --]
[#-- @ftlvariable name="eventTypes" type="java.util.List<io.fusionauth.domain.event.EventType>" --]
[#-- @ftlvariable name="expiryUnits" type="io.fusionauth.domain.ExpiryUnit[]" --]
[#-- @ftlvariable name="forms" type="java.util.List<io.fusionauth.domain.form.Form>" --]
[#-- @ftlvariable name="idTokenKey" type="io.fusionauth.domain.Key" --]
[#-- @ftlvariable name="idTokenVerificationKeys" type="java.util.List<io.fusionauth.domain.Key>" --]
[#-- @ftlvariable name="ipAccessControlLists" type="java.util.List<io.fusionauth.domain.IPAccessControlList>" --]
[#-- @ftlvariable name="multiFactorLoginPolicies" type="io.fusionauth.domain.MultiFactorLoginPolicy[]" --]
[#-- @ftlvariable name="loginValidationLambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]
[#-- @ftlvariable name="smsMessageTemplates" type="java.util.List<io.fusionauth.domain.message.MessageTemplate>" --]
[#-- @ftlvariable name="voiceMessageTemplates" type="java.util.List<io.fusionauth.domain.message.MessageTemplate>" --]
[#-- @ftlvariable name="scimGroupRequestLambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]
[#-- @ftlvariable name="scimGroupResponseLambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]
[#-- @ftlvariable name="scimUserRequestLambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]
[#-- @ftlvariable name="scimUserResponseLambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]
[#-- @ftlvariable name="tenant" type="io.fusionauth.domain.Tenant" --]
[#-- @ftlvariable name="transactionTypes" type="io.fusionauth.domain.TransactionType[]" --]
[#-- @ftlvariable name="tokenExchangePolicyEngines" type="io.fusionauth.domain.TokenExchangePolicyEngine[]" --]
[#-- @ftlvariable name="tokenExchangePolicyLambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]
[#-- @ftlvariable name="tokenExchangePopulateLambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]
[#-- @ftlvariable name="uniqueUsernameStrategies" type="io.fusionauth.domain.TenantUsernameConfiguration.UniqueUsernameStrategy[]" --]
[#-- @ftlvariable name="unverifiedBehaviors" type="io.fusionauth.domain.UnverifiedBehavior[]" --]
[#-- @ftlvariable name="verificationStrategies" type="io.fusionauth.domain.VerificationStrategy[]" --]
[#-- @ftlvariable name="webauthnAuthenticatorAttachments" type="java.util.List<io.fusionauth.domain.webauthn.AuthenticatorAttachmentPreference>" --]
[#-- @ftlvariable name="webauthnUserVerificationRequirements" type="java.util.List<io.fusionauth.domain.webauthn.UserVerificationRequirement>" --]
[#-- @ftlvariable name="webhooks" type="java.util.List<io.fusionauth.domain.Webhook>" --]
[#-- @ftlvariable name="results" type="java.util.List<io.fusionauth.domain.Tenant>" --]
[#-- @ftlvariable name="reactorStatus" type="io.fusionauth.domain.reactor.ReactorStatus" --]


[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/search.ftl" as search/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/wrappers.ftl" as wrappers /]
[#import "../../_components/controls.ftl" as controls/]
[#import "../../_components/layout.ftl" as componentLayout/]
[#import "../application/_macros.ftl" as appMacros/]
[#import "../../_components/component-templates.ftl" as componentTemplates/]

[#macro tenantFields action]
  <div class="flex flex-col gap-2">
      [@form.inputFieldSet ]

          [#if action=="edit"]
              [@control.hidden name="tenantId"/]
          [#-- Hard code the Id so we don't get browser warnings because two elements will have the same Id. --]
              [@control.text disabled=true id="_tenantId" name="tenantId" tooltip=message.inline('{tooltip}tenantId')/]
          [#else]
              [@control.text name="tenantId" autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=message.inline('{tooltip}tenantId')/]
          [/#if]
          [@control.text required=true name="tenant.name" autofocus="autofocus" tooltip=message.inline('{tooltip}tenantName')/]
      [/@form.inputFieldSet]

      [@form.inputFieldSet ]
      [#-- New tab panel component replacing legacy list --]
          [#assign tabKeys = ['general','connectors','identities','email','family','multi-factor','webauthn','oauth','jwt','password','webhooks','scim','security','advanced']]
          [@controls.tabsPanel id="edit-tenant" keys=tabKeys ; key]
              [#if key == 'general']
                  [@generalConfiguration/]
              [#elseif key == 'connectors']
                  [@connectorConfiguration/]
              [#elseif key == 'identities']
                  [@identityConfiguration/]
              [#elseif key == 'email']
                  [@emailConfiguration action/]
              [#elseif key == 'family']
                  [@familyConfiguration/]
              [#elseif key == 'multi-factor']
                  [@mfaConfiguration/]
              [#elseif key == 'webauthn']
                  [@webauthnConfiguration/]
              [#elseif key == 'oauth']
                  [@oauthConfiguration/]
              [#elseif key == 'jwt']
                  [@jwtConfiguration/]
              [#elseif key == 'password']
                  [@passwordConfiguration/]
              [#elseif key == 'webhooks']
                  [@webhookConfiguration/]
              [#elseif key == 'scim']
                  [@scimConfiguration/]
              [#elseif key == 'security']
                  [@securityConfiguration/]
              [#elseif key == 'advanced']
                  [@advancedConfiguration/]
              [/#if]
          [/@controls.tabsPanel]
      [/@form.inputFieldSet]
  </div>
[/#macro]

[#macro connectorConfiguration]
    [#assign desc]
        [@form.paragraph][@message.print key="{description}connector-settings"/][/@form.paragraph]
        <div>
          <a href="#" data-spoiler="connector-settings-long-description" data-spoiler-storage-key="io.fusionauth.tenant.connectorDescription"
             aria-controls="connector-settings-long-description"
             class="inline-flex items-center gap-1 text-sm font-medium text-indigo-600 hover:text-indigo-800 [&:has(+.open)_svg]:rotate-180 [&_svg]:transition-transform">
            ${message.inline("{tell-me-more}connector-settings")?markup_string?lower_case?cap_first}
            [@helpers.heroicon type="mini" sprite="chevron-down"/]
          </a>
          <div id="connector-settings-long-description" class="slide-open h-0">
            [@form.paragraph class="mt-2 rounded-md bg-indigo-50 px-4 py-3 leading-relaxed"][@message.print key="{description}connector-settings-long"/][/@form.paragraph]
          </div>
        </div>
    [/#assign]
    [@form.inputFieldSet legendKey="connector-settings" description=desc tooltipKey="{tooltip}connector-settings"]

        [@form.dataTable id="connector-policy-table" dataType="connector-policy" sortable=false dataAttributes={"template": "connector-policy-row-template"} roundedBorders=true]
          <thead>
          [@form.tableRow]
              [@form.staticHeader cssClasses="w-20"]&nbsp;[/@form.staticHeader]
              [@form.staticHeader key="name"/]
              [@form.staticHeader key="type"/]
              [@form.staticHeader key="tenant.connectorPolicies.domains"]
                  [@wrappers.tooltipIcon id="tenant.connectorPolicies.domains" tooltipKey="{tooltip}tenant.connectorPolicies.domains" /]
              [/@form.staticHeader]
              [@form.staticHeader key="tenant.connectorPolicies.migrate"]
                  [@wrappers.tooltipIcon id="tenant.connectorPolicies.migrate" tooltipKey="{tooltip}tenant.connectorPolicies.migrate" /]
              [/@form.staticHeader]
              [@form.staticHeader key="action"/]
          [/@form.tableRow]
          </thead>
            [@form.tableBody]
                [#list tenant.connectorPolicies as connectorPolicy]
                    [#local fusionAuthConnector = connectorPolicy.connectorId == fusionAuth.statics['io.fusionauth.domain.connector.BaseConnectorConfiguration'].FUSIONAUTH_CONNECTOR_ID /]
                    [#list connectors as c ]
                        [#if c.id == connectorPolicy.connectorId]
                            [#local connector = c/]
                        [/#if]
                    [/#list]

                [#-- Build cell contents --]
                    [#assign _reorderCell]
                        [@button.upDownButton idx="${connectorPolicy?index}"/]
                    [/#assign]
                    [#assign _nameCell][@form.paragraph]${properties.display(connector, "name")}[/@form.paragraph][/#assign]
                    [#assign _typeCell][@form.paragraph]${properties.display(connector, "type")}[/@form.paragraph][/#assign]
                    [#assign _domainsCell][@form.paragraph]${properties.display(connectorPolicy, "domains")}[/@form.paragraph][/#assign]
                    [#assign _migrateCell][@form.paragraph]${properties.display(connectorPolicy, "migrate", "false", false)}[/@form.paragraph][/#assign]

                    [@form.tableRow class="connector-policy" dataAttributes={"connector-id": connectorPolicy.connectorId}]
                        [@control.hidden name="tenant.connectorPolicies[${connectorPolicy_index}].connectorId"/]
                        [@control.hidden name="connectorDomains[${connectorPolicy_index}]" /]
                        [@control.hidden name="tenant.connectorPolicies[${connectorPolicy_index}].migrate"/]

                        [@form.dataCell content=_reorderCell/]
                        [@form.dataCell content=_nameCell/]
                        [@form.dataCell content=_typeCell/]
                        [@form.dataCell content=_domainsCell/]
                        [@form.dataCell content=_migrateCell/]
                        [@form.actionCell]
                            [#if !fusionAuthConnector]
                                [@button.actionMenu]
                                    [@button.actionMenuItem href="/ajax/tenant/connector-policy/edit" icon="pencil" textKey="edit" class="edit-button"/]
                                    [@button.actionMenuItem href="#" icon="trash" textKey="delete" class="delete-button"/]
                                [/@button.actionMenu]
                            [/#if]
                        [/@form.actionCell]
                    [/@form.tableRow]
                [/#list]
            [/@form.tableBody]
        [/@form.dataTable]
    [/@form.inputFieldSet]

  <script type="text/x-template" id="connector-policy-row-template">
    [@form.tableRow class="connector-policy" dataAttributes={"connector-id": "{{connectorId}}"}]
      [@wrappers.hidden name="tenant.connectorPolicies[{{index}}].connectorId" value="{{connectorId}}"  /]
      [@wrappers.hidden name="connectorDomains[{{index}}]" value="{{connectorDomains}}" /]
      [@wrappers.hidden name="tenant.connectorPolicies[{{index}}].migrate" value="{{connectorMigrate}}" /]
      [@form.dataCell]
        <div class="re-orderable">
          [@button.upDownButton idx="{{index}}" /]
        </div>
      [/@form.dataCell]
      [@form.dataCell][@form.paragraph]{{connectorName}}[/@form.paragraph][/@form.dataCell]
      [@form.dataCell][@form.paragraph]{{connectorType}}[/@form.paragraph][/@form.dataCell]
      [@form.dataCell][@form.paragraph]{{connectorDomains}}[/@form.paragraph][/@form.dataCell]
      [@form.dataCell][@form.paragraph]{{#if connectorMigrate}}Yes{{else}}No{{/if}}[/@form.paragraph][/@form.dataCell]
      [@form.dataCell]
      [@button.actionMenu]
      [@button.actionMenuSection]
      [@button.actionMenuItem href="/ajax/tenant/connector-policy/edit" icon="pencil" color="blue" textKey="edit" class="edit-button"/]
      [/@button.actionMenuSection]
      [@button.actionMenuSection]
      [@button.actionMenuItem href="#" icon="trash" textKey="delete" class="delete-button"/]
      [/@button.actionMenuSection]
      [/@button.actionMenu]
      [/@form.dataCell]
      [/@form.tableRow]
  </script>

  <div class="mt-6">
      [@button.iconLinkWithText href="/ajax/tenant/connector-policy/add" textKey="{button}add-connector-policy" id="add-connector-policy" icon="plus-circle" /]
  </div>

    [@form.paragraph id="add-connector-policy-disabled" class="hidden"][@message.print key="{disabled}add-connector-policy"/][/@form.paragraph]
[/#macro]

[#macro webhookConfiguration]
    [@form.inputFieldSet legendKey="webhook-settings" descKey="{description}webhook-settings" tooltipKey="{tooltip}webhook-settings"]

        [#if webhooks?? && webhooks?size > 0]

            [@controls.checkboxGroup id="webhook-enabled-setting" labelKey="webhooks"]
                [#list webhooks as webhook]
                    [#local checked = webhook.global || (webhook.tenantIds?? && webhook.tenantIds.contains(tenantId))/]
                    [@controls.checkbox
                    id="webhook-${webhook.id}"
                    name="webhookIds"
                    value="${webhook.id}"
                    label="${webhook.url}${webhook.global?then(message.inline('webhook-configured-for-all-tenants'), '')}"
                    checked=checked
                    disabled=webhook.global/]
                [/#list]
            [/@controls.checkboxGroup]

        [#else]
            [@form.paragraph][@message.print key="no-webhooks"/][/@form.paragraph]
        [/#if]

    [/@form.inputFieldSet]

    [@form.inputFieldSet legendKey="webhook-transactions" descKey="{description}webhook-transactions" tooltipKey="{tooltip}webhook-transactions"]
        [@form.dataTable roundedBorders=true]
          <thead>
          <tr>
              [@form.staticHeader key="event" /]
              [@form.staticHeader key="description" /]
              [@form.staticHeader]
                  [@form.link href="#" dataAttributes={"toggle-column": ""}][@message.print key="enabled"/][/@form.link]
              [/@form.staticHeader]
              [@form.staticHeader key="transaction" /]
          </tr>
          </thead>
            [@form.tableBody]
                [#list eventTypes as type]
                    [#if type.instanceEvent]
                        [#continue /]
                    [/#if]
                    [@form.tableRow]
                        [@form.dataCell][@form.paragraph]${type.eventName()}[/@form.paragraph][/@form.dataCell]
                        [@form.dataCell][@message.print key="{description}${type}"/][/@form.dataCell]
                        [@form.dataCell][@control.checkbox name="tenant.eventConfiguration.events['${type}'].enabled" labelKey="empty" value="true" uncheckedValue="false" includeFormRow=false/][/@form.dataCell]
                        [@form.dataCell]
                            [#if type.eventName() == "user.action"]
                                [@control.select items=[] name="tenant.eventConfiguration.events['${type}'].transactionType" labelKey="empty" includeFormRow=false disabled=true headerValue="" headerL10n="tx-managed-by-user.action"/]
                            [#elseif type.transactionalEvent ]
                                [@control.select items=transactionTypes name="tenant.eventConfiguration.events['${type}'].transactionType" labelKey="empty" includeFormRow=false/]
                            [#else]
                                [@control.select items=transactionTypes name="tenant.eventConfiguration.events['${type}'].transactionType" labelKey="empty" headerValue="" headerL10n="not-transactional" includeFormRow=false disabled=true/]
                            [/#if]
                        [/@form.dataCell]
                    [/@form.tableRow]
                [/#list]
            [/@form.tableBody]
        [/@form.dataTable]
    [/@form.inputFieldSet]
[/#macro]

[#macro advancedConfiguration]
    [#assign desc]
      <div class="flex flex-col gap-4 mb-3">
          [@form.paragraph][@message.print key="{description}external-identifiers-1"/][/@form.paragraph]
          [@form.paragraph][@message.print key="{description}external-identifiers-2"/][/@form.paragraph]
      </div>
    [/#assign]
    [@form.inputFieldSet legendKey="external-identifiers-duration" description=desc tooltipKey="{tooltip}external-identifiers-duration"]

        [@control.text name="tenant.externalIdentifierConfiguration.authorizationGrantIdTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.authorizationGrantIdTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.authorizationGrantIdTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.changePasswordIdTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.changePasswordIdTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.changePasswordIdTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.deviceCodeTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.deviceCodeTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.deviceCodeTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.emailVerificationIdTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.emailVerificationIdTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.emailVerificationIdTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.externalAuthenticationIdTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.externalAuthenticationIdTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.externalAuthenticationIdTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.loginIntentTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.loginIntentTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.loginIntentTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.oneTimePasswordTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.oneTimePasswordTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.oneTimePasswordTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.passwordlessLoginTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.passwordlessLoginTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.passwordlessLoginTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.pendingAccountLinkTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.pendingAccountLinkTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.pendingAccountLinkTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.phoneVerificationIdTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.phoneVerificationIdTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.phoneVerificationIdTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.registrationVerificationIdTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.registrationVerificationIdTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.registrationVerificationIdTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.rememberOAuthScopeConsentChoiceTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.rememberOAuthScopeConsentChoiceTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.rememberOAuthScopeConsentChoiceTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.samlv2AuthNRequestIdTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.samlv2AuthNRequestIdTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.samlv2AuthNRequestIdTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.setupPasswordIdTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.setupPasswordIdTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.setupPasswordIdTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.trustTokenTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.trustTokenTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.trustTokenTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.twoFactorIdTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.twoFactorIdTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.twoFactorIdTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.twoFactorOneTimeCodeIdTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.twoFactorOneTimeCodeIdTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.twoFactorOneTimeCodeIdTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.twoFactorTrustIdTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.twoFactorTrustIdTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.twoFactorTrustIdTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.webAuthnAuthenticationChallengeTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.webAuthnAuthenticationChallengeTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.webAuthnAuthenticationChallengeTimeToLiveInSeconds')/]
        [@control.text name="tenant.externalIdentifierConfiguration.webAuthnRegistrationChallengeTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.externalIdentifierConfiguration.webAuthnRegistrationChallengeTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.externalIdentifierConfiguration.webAuthnRegistrationChallengeTimeToLiveInSeconds')/]
    [/@form.inputFieldSet]

    [#assign desc]
      <div class="flex flex-col gap-4">
          [@form.paragraph][@message.print key="{description}external-identifiers-generator"/][/@form.paragraph]
          [@layout.slideDrawer key="{tell-me-more}external-identifiers-generator" sliderTarget="long-description" spoiler=true spoilerStorageKey="io.fusionauth.tenant.codeGeneratorDescription"]
              [@form.paragraph][@message.print key="{description}external-identifiers-generator-long"/][/@form.paragraph]
          [/@layout.slideDrawer]
      </div>
    [/#assign]
    [@form.inputFieldSet legendKey="external-identifiers-generator" description=desc tooltipKey="{tooltip}external-identifiers-generator"]

      <div class="flex items-end w-full">
        <div class="min-w-1/3">
            [@control.text name="tenant.externalIdentifierConfiguration.changePasswordIdGenerator.length" labelKey="tenant.externalIdentifierConfiguration.changePasswordIdTimeToLiveInSeconds" rightAddonRaw=" " required=true class="rounded-r-none! border-r-none!"/]
        </div>

        <div class="grow-2 w-full">
            [@control.select name="tenant.externalIdentifierConfiguration.changePasswordIdGenerator.type" items=secureGeneratorTypes labelKey="empty" includeFormRow=false class="text-slate-500! bg-slate-100! rounded-l-none! border-l-none! grow!"/]
        </div>
      </div>

      <div class="flex items-end w-full">
        <div class="min-w-1/3">
            [@control.text name="tenant.externalIdentifierConfiguration.emailVerificationIdGenerator.length" labelKey="tenant.externalIdentifierConfiguration.emailVerificationIdTimeToLiveInSeconds" rightAddonRaw=" " required=true class="rounded-r-none! border-r-none!"/]
        </div>

        <div class="grow-2 w-full">
            [@control.select name="tenant.externalIdentifierConfiguration.emailVerificationIdGenerator.type" items=secureGeneratorTypes labelKey="empty" includeFormRow=false class="text-slate-500! bg-slate-100! rounded-l-none! border-l-none! grow!"/]
        </div>
      </div>

      <div class="flex items-end w-full">
        <div class="min-w-1/3">
            [@control.text name="tenant.externalIdentifierConfiguration.emailVerificationOneTimeCodeGenerator.length" labelKey="tenant.externalIdentifierConfiguration.emailVerificationOneTimeCodeGenerator" rightAddonRaw=" " required=true class="rounded-r-none! border-r-none!"/]
        </div>

        <div class="grow-2 w-full">
            [@control.select name="tenant.externalIdentifierConfiguration.emailVerificationOneTimeCodeGenerator.type" items=secureGeneratorTypes labelKey="empty" includeFormRow=false class="text-slate-500! bg-slate-100! rounded-l-none! border-l-none! grow!"/]
        </div>
      </div>

      <div class="flex items-end w-full">
        <div class="min-w-1/3">
            [@control.text name="tenant.externalIdentifierConfiguration.passwordlessLoginGenerator.length" labelKey="tenant.externalIdentifierConfiguration.passwordlessLoginGenerator" rightAddonRaw=" " required=true class="rounded-r-none! border-r-none!"/]
        </div>

        <div class="grow-2 w-full">
            [@control.select name="tenant.externalIdentifierConfiguration.passwordlessLoginGenerator.type" items=secureGeneratorTypes labelKey="empty" includeFormRow=false class="text-slate-500! bg-slate-100! rounded-l-none! border-l-none! grow!"/]
        </div>
      </div>

      <div class="flex items-end w-full">
        <div class="min-w-1/3">
            [@control.text name="tenant.externalIdentifierConfiguration.passwordlessLoginOneTimeCodeGenerator.length" labelKey="tenant.externalIdentifierConfiguration.passwordlessLoginOneTimeCodeGenerator" rightAddonRaw=" " required=true class="rounded-r-none! border-r-none!"/]
        </div>

        <div class="grow-2 w-full">
            [@control.select name="tenant.externalIdentifierConfiguration.passwordlessLoginOneTimeCodeGenerator.type" items=secureGeneratorTypes labelKey="empty" includeFormRow=false class="text-slate-500! bg-slate-100! rounded-l-none! border-l-none! grow!"/]
        </div>
      </div>

      <div class="flex items-end w-full">
        <div class="min-w-1/3">
            [@control.text name="tenant.externalIdentifierConfiguration.phoneVerificationIdGenerator.length" labelKey="tenant.externalIdentifierConfiguration.phoneVerificationIdTimeToLiveInSeconds" rightAddonRaw=" " required=true class="rounded-r-none! border-r-none!"/]
        </div>

        <div class="grow-2 w-full">
            [@control.select name="tenant.externalIdentifierConfiguration.phoneVerificationIdGenerator.type" items=secureGeneratorTypes labelKey="empty" includeFormRow=false class="text-slate-500! bg-slate-100! rounded-l-none! border-l-none! grow!"/]
        </div>
      </div>

      <div class="flex items-end w-full">
        <div class="min-w-1/3">
            [@control.text name="tenant.externalIdentifierConfiguration.phoneVerificationOneTimeCodeGenerator.length" labelKey="tenant.externalIdentifierConfiguration.phoneVerificationOneTimeCodeGenerator" rightAddonRaw=" " required=true class="rounded-r-none! border-r-none!"/]
        </div>

        <div class="grow-2 w-full">
            [@control.select name="tenant.externalIdentifierConfiguration.phoneVerificationOneTimeCodeGenerator.type" items=secureGeneratorTypes labelKey="empty" includeFormRow=false class="text-slate-500! bg-slate-100! rounded-l-none! border-l-none! grow!"/]
        </div>
      </div>

      <div class="flex items-end w-full">
        <div class="min-w-1/3">
            [@control.text name="tenant.externalIdentifierConfiguration.registrationVerificationIdGenerator.length" labelKey="tenant.externalIdentifierConfiguration.registrationVerificationIdTimeToLiveInSeconds" rightAddonRaw=" " required=true class="rounded-r-none! border-r-none!"/]
        </div>

        <div class="grow-2 w-full">
            [@control.select name="tenant.externalIdentifierConfiguration.registrationVerificationIdGenerator.type" items=secureGeneratorTypes labelKey="empty" includeFormRow=false class="text-slate-500! bg-slate-100! rounded-l-none! border-l-none! grow!"/]
        </div>
      </div>

      <div class="flex items-end w-full">
        <div class="min-w-1/3">
            [@control.text name="tenant.externalIdentifierConfiguration.registrationVerificationOneTimeCodeGenerator.length" labelKey="tenant.externalIdentifierConfiguration.registrationVerificationOneTimeCodeGenerator" rightAddonRaw=" " required=true class="rounded-r-none! border-r-none!"/]
        </div>

        <div class="grow-2 w-full">
            [@control.select name="tenant.externalIdentifierConfiguration.registrationVerificationOneTimeCodeGenerator.type" items=secureGeneratorTypes labelKey="empty" includeFormRow=false class="text-slate-500! bg-slate-100! rounded-l-none! border-l-none! grow!"/]
        </div>
      </div>

      <div class="flex items-end w-full">
        <div class="min-w-1/3">
            [@control.text name="tenant.externalIdentifierConfiguration.setupPasswordIdGenerator.length" labelKey="tenant.externalIdentifierConfiguration.setupPasswordIdTimeToLiveInSeconds" rightAddonRaw=" " required=true class="rounded-r-none! border-r-none!"/]
        </div>

        <div class="grow-2 w-full">
            [@control.select name="tenant.externalIdentifierConfiguration.setupPasswordIdGenerator.type" items=secureGeneratorTypes labelKey="empty" includeFormRow=false class="text-slate-500! bg-slate-100! rounded-l-none! border-l-none! grow!"/]
        </div>
      </div>

      <div class="flex items-end w-full">
        <div class="min-w-1/3">
            [@control.text name="tenant.externalIdentifierConfiguration.deviceUserCodeIdGenerator.length" labelKey="tenant.externalIdentifierConfiguration.deviceUserCode" rightAddonRaw=" " required=true class="rounded-r-none! border-r-none!"/]
        </div>

        <div class="grow-2 w-full">
            [@control.select name="tenant.externalIdentifierConfiguration.deviceUserCodeIdGenerator.type" items=secureGeneratorTypes labelKey="empty" includeFormRow=false class="text-slate-500! bg-slate-100! rounded-l-none! border-l-none! grow!"/]
        </div>
      </div>

      <div class="flex items-end w-full">
        <div class="min-w-1/3">
            [@control.text name="tenant.externalIdentifierConfiguration.twoFactorOneTimeCodeIdGenerator.length" labelKey="tenant.externalIdentifierConfiguration.twoFactorOneTimeCodeIdTimeToLiveInSeconds" rightAddonRaw=" " required=true class="rounded-r-none! border-r-none!"/]
        </div>

        <div class="grow-2 w-full">
            [@control.select name="tenant.externalIdentifierConfiguration.twoFactorOneTimeCodeIdGenerator.type" items=secureGeneratorTypes labelKey="empty" includeFormRow=false class="text-slate-500! bg-slate-100! rounded-l-none! border-l-none! grow!"/]
        </div>
      </div>
    [/@form.inputFieldSet]

    [@form.inputFieldSet legendKey="smtp-settings" descKey="{description}smtp-settings-advanced" tooltipKey="{tooltip}smtp-settings-advanced"]
        [@control.textarea name="tenant.emailConfiguration.properties"/]
    [/@form.inputFieldSet]
[/#macro]

[#macro generalConfiguration]
    [@form.inputFieldSet legendKey="general-settings" descKey="{description}general-settings"]
        [@control.text name="tenant.issuer" required=true placeholder=message.inline("{placeholder}tenant.issuer") tooltip=message.inline("{tooltip}tenant.issuer")/]
        [@control.text name="tenant.baseURL" autocapitalize="none" autocomplete="on" autocorrect="off" placeholder=message.inline("{placeholder}tenant.baseURL") tooltip=message.inline("{tooltip}tenant.baseURL")/]
        [@control.select name="tenant.themeId" items=themes valueExpr="id" textExpr="name" tooltip=message.inline("{tooltip}tenant.themeId")/]
    [/@form.inputFieldSet]

    [@form.inputFieldSet legendKey="form-settings" descKey="{description}form-settings" tooltipKey="{tooltip}form-settings"]
        [@control.select name="tenant.formConfiguration.adminUserFormId" items=forms valueExpr="id" textExpr="name" tooltip=function.message("{tooltip}tenant.formConfiguration.adminUserFormId")/]
    [/@form.inputFieldSet]

    [@form.inputFieldSet legendKey="username-settings" descKey="{description}username-settings" tooltipKey="{tooltip}username-settings"]
        [@control.checkbox name="tenant.usernameConfiguration.unique.enabled" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}tenant.usernameConfiguration.unique.enabled") data_slide_open="username-unique-config"/]
    [/@form.inputFieldSet]

  <div id="username-unique-config" class="mt-3 slide-open grid grid-cols-1 lg:grid-cols-3 gap-3 [#if tenant.usernameConfiguration.unique.enabled] open[#else] hidden[/#if]">
      [@control.select name="tenant.usernameConfiguration.unique.strategy" items=uniqueUsernameStrategies tooltip=message.inline("{tooltip}tenant.usernameConfiguration.unique.strategy")/]
      [@control.select name="tenant.usernameConfiguration.unique.numberOfDigits" items=[3,4,5,6,7,8,9,10] tooltip=message.inline("{tooltip}tenant.usernameConfiguration.unique.numberOfDigits")/]
      [@control.text name="tenant.usernameConfiguration.unique.separator" required=true maxlength=1 placeholder=message.inline("{placeholder}tenant.usernameConfiguration.unique.separator") tooltip=message.inline("{tooltip}tenant.usernameConfiguration.unique.separator")/]
  </div>
[/#macro]

[#macro identityConfiguration]
[@form.paragraph][@message.print key="{description}identities-settings"/][/@form.paragraph]
[@form.inputFieldSet legendKey="messaging-settings" tooltipKey="{tooltip}messaging-settings"]

    [@form.inputFieldSet cols=2]

        [@wrappers.controlLabel]
            [@message.print key="email"/]
        [/@wrappers.controlLabel]
        [@wrappers.controlLabel id="tenant_phoneConfiguration_messengerId" tooltipKey="{tooltip}tenant.phoneConfiguration.messengerId"]
            [@message.print key="phone"/]
        [/@wrappers.controlLabel]

        [@form.paragraph class="config-field email-link self-center"]
            [@message.print key="email-configuration" /]
        [/@form.paragraph]
        [@control.select name="tenant.phoneConfiguration.messengerId" tooltipKey="" items=messengers![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-messenger" labelKey="empty" includeFormRow=false /]

    [/@form.inputFieldSet]
[/@form.inputFieldSet]

[@form.inputFieldSet legendKey="identity-verification-settings" tooltipKey="{tooltip}identity-verification-settings"]

    [@form.inputFieldSet cols=2]
        [@form.paragraph][@message.print key="email"/][/@form.paragraph]
        [@form.paragraph][@message.print key="phone"/][/@form.paragraph]

      <div class="w-full">
          [@control.checkbox name="tenant.emailConfiguration.verifyEmail" tooltip="${function.message('{tooltip}verify-identity')}" value="true" uncheckedValue="false" labelKey="verify-identity" includeFormRow=false/]
      </div>
      <div class="w-full">
          [@control.checkbox name="tenant.phoneConfiguration.verifyPhoneNumber" tooltip="${function.message('{tooltip}verify-identity')}" value="true" uncheckedValue="false" labelKey="verify-identity" includeFormRow=false/]
      </div>

      <div class="w-full email-verification">
          [@control.checkbox name="tenant.emailConfiguration.implicitEmailVerificationAllowed" tooltip="${function.message('{tooltip}implicit-verification-allowed')}" value="true" uncheckedValue="false" labelKey="implicit-verification-allowed" includeFormRow=false/]
      </div>
      <div class="w-full phone-verification">
          [@control.checkbox name="tenant.phoneConfiguration.implicitPhoneVerificationAllowed" tooltip="${function.message('{tooltip}implicit-verification-allowed')}" value="true" uncheckedValue="false" labelKey="implicit-verification-allowed" includeFormRow=false/]
      </div>

      <div class="w-full email-verification">
          [@control.checkbox name="tenant.emailConfiguration.verifyEmailWhenChanged" tooltip="${function.message('{tooltip}verify-when-changed')}" value="true" uncheckedValue="false" labelKey="verify-when-changed" includeFormRow=false/]
      </div>
      <div class="w-full phone-verification">
          [@form.paragraph class="self-center"][@message.print key="tenant.phoneConfiguration.verifyPhoneNumberWhenChanged"/][/@form.paragraph]
      </div>

      <div class="w-full email-verification">
          [@control.select items=emailTemplates name="tenant.emailConfiguration.verificationEmailTemplateId" tooltip="${function.message('{tooltip}verification-template')}" valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-email-template-required" labelKey="verification-template" includeFormRow=false/]
      </div>
      <div class="w-full phone-verification">
          [@control.select items=smsMessageTemplates name="tenant.phoneConfiguration.verificationTemplateId" tooltip="${function.message('{tooltip}verification-template')}" valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-message-template-required" labelKey="verification-template" includeFormRow=false/]
      </div>

      <div class="w-full email-verification">
        <label class="block text-[11px] font-medium mb-1 lg:hidden">[@message.print key="email"/]</label>
          [@control.select items=emailTemplates name="tenant.emailConfiguration.emailVerifiedEmailTemplateId" tooltip="${function.message('{tooltip}verification-complete-template')}" valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-email-template-disabled" labelKey="verification-complete-template" includeFormRow=false/]
      </div>
      <div class="w-full phone-verification">
          [@control.select items=smsMessageTemplates name="tenant.phoneConfiguration.verificationCompleteTemplateId" tooltip="${function.message('{tooltip}verification-complete-template')}" valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-message-template-disabled" labelKey="verification-complete-template" includeFormRow=false/]
      </div>

      <div class="w-full email-verification">
          [@control.select name="tenant.emailConfiguration.verificationStrategy" tooltip="${function.message('{tooltip}verification-strategy')}" items=verificationStrategies labelKey="verification-strategy" includeFormRow=false/]
      </div>
      <div class="w-full phone-verification">
          [@control.select name="tenant.phoneConfiguration.verificationStrategy" tooltip="${function.message('{tooltip}verification-strategy')}" items=verificationStrategies labelKey="verification-strategy" includeFormRow=false/]
      </div>

      <div class="w-full email-verification">
          [@control.select name="tenant.emailConfiguration.unverified.behavior" tooltip="${function.message('{tooltip}unverified-behavior')}" items=unverifiedBehaviors labelKey="unverified-behavior" includeFormRow=false/]
      </div>
      <div class="w-full phone-verification">
          [@control.select name="tenant.phoneConfiguration.unverified.behavior" tooltip="${function.message('{tooltip}unverified-behavior')}" items=unverifiedBehaviors labelKey="unverified-behavior" includeFormRow=false/]
      </div>

      <div class="w-full email-allow-change">
          [@control.checkbox name="tenant.emailConfiguration.unverified.allowEmailChangeWhenGated" value="true" uncheckedValue="false" tooltip="${function.message('{tooltip}unverified-allow-email-change-when-gated')}" labelKey="unverified-allow-email-change-when-gated" includeFormRow=false/]
      </div>
      <div class="w-full phone-allow-change">
          [@control.checkbox name="tenant.phoneConfiguration.unverified.allowPhoneNumberChangeWhenGated" value="true" uncheckedValue="false" tooltip="${function.message('{tooltip}unverified-allow-phone-change-when-gated')}" labelKey="unverified-allow-phone-change-when-gated" includeFormRow=false/]
      </div>

      <div class="w-full combo-verification col-span-2">
          [@control.checkbox name="tenant.userDeletePolicy.unverified.enabled" tooltip="${function.message('{tooltip}tenant.userDeletePolicy.unverified.enabled')}" value="true" uncheckedValue="false" labelKey="tenant.userDeletePolicy.unverified.enabled" includeFormRow=false/]
      </div>

      <div class="w-full delete-unverified col-span-2">
          [@control.text name="tenant.userDeletePolicy.unverified.numberOfDaysToRetain" tooltip="${function.message('{tooltip}tenant.userDeletePolicy.unverified.enabled')}" rightAddonText="${function.message('DAYS')}" autocapitalize="none" autocorrect="off" required=true labelKey="tenant.userDeletePolicy.unverified.enabled" includeFormRow=false/]
      </div>
    [/@form.inputFieldSet]
[/@form.inputFieldSet]

[@form.inputFieldSet legendKey="template-settings" descKey="{description}template-settings" tooltipKey="{tooltip}template-settings"]

[#assign templateNames = fusionAuth.statics['io.fusionauth.api.service.system.TenantService'].PhoneTemplateIdFieldNames/]
[#assign disablesFeature = ["forgotPasswordTemplateId", "setPasswordTemplateId"]/]

[#assign hasEmail = emailTemplates?has_content/]
[#assign hasPhone = smsMessageTemplates?has_content/]
[#if !hasEmail]
  <div class="flex items-center gap-2 text-sm text-slate-600">
    [@message.print key="no-email-templates"/]
    [@wrappers.tooltipIcon id="no-email-templates" tooltip=message.inline('{tooltip}no-email-templates')/]
  </div>
[/#if]
[#if !hasPhone]
  <div class="flex items-center gap-2 text-sm text-slate-600">
    [@message.print key="no-message-templates"/]
    [@wrappers.tooltipIcon id="no-message-templates" tooltip=message.inline('{tooltip}no-message-templates')/]
  </div>
[/#if]

[@form.inputFieldSet cols=(hasEmail && hasPhone)?then(3, 2) gap="2" class="items-center lg:gap-x-4 lg:gap-y-3"]
  [#if hasEmail || hasPhone]
    <span class="hidden lg:block"></span>
    [#if hasEmail]<span class="hidden lg:block text-sm font-semibold">[@message.print key="email"/]</span>[/#if]
    [#if hasPhone]<span class="hidden lg:block text-sm font-semibold">[@message.print key="phone"/]</span>[/#if]
  [/#if]
  [#list templateNames?filter(t -> t != "verificationTemplateId" && t != "verificationCompleteTemplateId") as templateName]
    [#assign emailTemplateName = (templateName == "identityUpdateTemplateId")?then("emailUpdateEmailTemplateId", templateName?replace("TemplateId", "EmailTemplateId"))/]
    [#assign noneSelected = disablesFeature?seq_contains(templateName)?then("none-selected-email-template-disabled", "none-selected-template")/]
    [#if hasEmail || hasPhone]
      <div class="mt-3 lg:mt-0 [&>div]:mb-0">
        [@wrappers.controlLabel id="tenant-identityConfiguration-${templateName}" tooltipKey="{tooltip}tenant.identityConfiguration.${templateName}"]
          [@message.print key="tenant.identityConfiguration.${templateName}"/]
        [/@wrappers.controlLabel]
      </div>
    [/#if]
    [#if hasEmail]
      <div class="min-w-0">
        <span class="lg:hidden text-sm font-medium">[@message.print key="email"/]</span>
        [@control.select name="tenant.emailConfiguration.${emailTemplateName}" items=emailTemplates valueExpr="id" textExpr="name" headerValue="" headerL10n=noneSelected labelKey="empty" includeFormRow=false/]
      </div>
    [#else]
      [@control.hidden name="tenant.emailConfiguration.${emailTemplateName}"/]
    [/#if]
    [#if hasPhone]
      <div class="min-w-0">
        <span class="lg:hidden text-sm font-medium">[@message.print key="phone"/]</span>
        [@control.select name="tenant.phoneConfiguration.${templateName}" items=smsMessageTemplates valueExpr="id" textExpr="name" headerValue="" headerL10n=noneSelected labelKey="empty" includeFormRow=false includeFor=false/]
      </div>
    [#else]
      [@control.hidden name="tenant.phoneConfiguration.${templateName}"/]
    [/#if]
  [/#list]
[/@form.inputFieldSet]
[/@form.inputFieldSet]
    [/#macro]

    [#macro emailConfiguration action includeAdvancedOptions=true includeVerification=true includeTemplates=true]
        [@form.inputFieldSet legendKey="smtp-settings" descKey="{description}smtp-settings" tooltipKey="{tooltip}smtp-settings"]
            [@control.text name="tenant.emailConfiguration.host" /]
            [@control.text name="tenant.emailConfiguration.port" /]
            [@control.text name="tenant.emailConfiguration.username" autocomplete="username"/]
            [#if action == "edit"]
                [@control.checkbox name="editPasswordOption" value="update" uncheckedValue="useExisting" data_slide_open="password-fields" tooltip=message.inline("{tooltip}editPasswordOption")/]
              <div id="password-fields" class="slide-open [#if editPasswordOption == "update"]open[#else]hidden[/#if]">
                  [@control.password name="tenant.emailConfiguration.password" value="" required=true autocomplete="new-password" /]
              </div>
            [#else]
            [#-- Add - just show the password field, it is optional --]
                [@control.password name="tenant.emailConfiguration.password" value="" required=false autocomplete="new-password" /]
            [/#if]

            [@control.select items=emailSecurityTypes name="tenant.emailConfiguration.security" tooltip=function.message("{tooltip}tenant.emailConfiguration.security")/]
            [@control.text name="tenant.emailConfiguration.defaultFromEmail" tooltip=message.inline("{tooltip}tenant.emailConfiguration.defaultFromEmail")/]
            [@control.text name="tenant.emailConfiguration.defaultFromName" tooltip=message.inline("{tooltip}tenant.emailConfiguration.defaultFromName")/]
            [#if includeAdvancedOptions]
                [@control.textarea name="additionalEmailHeaders" tooltip=function.message("{tooltip}additionalEmailHeaders")/]
                [@control.checkbox name="tenant.emailConfiguration.debug" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}tenant.emailConfiguration.debug")/]
            [/#if]
            [@button.linkWithText href="/ajax/tenant/smtp/test?tenantId=${(tenant.id)!''}" id="send-test-email" textKey="send-test-email" class="justify-self-start"/]
        [/@form.inputFieldSet]
    [/#macro]

    [#macro familyConfiguration]
        [@form.inputFieldSet]
            [@form.legend descKey="{description}family-settings"][@message.print key="family-settings"/][/@form.legend]

            [@control.checkbox name="tenant.familyConfiguration.enabled" value="true" uncheckedValue="false" data_slide_open="family-configuration-options"/]
          <div id="family-configuration-options" class="slide-open [#if tenant.familyConfiguration.enabled]open[#else]hidden[/#if]">
              [@form.inputFieldSet ]
                  [@control.text name="tenant.familyConfiguration.maximumChildAge" required=true tooltip=function.message('{tooltip}tenant.familyConfiguration.maximumChildAge')/]
                  [@control.text name="tenant.familyConfiguration.minimumOwnerAge" required=true tooltip=function.message('{tooltip}tenant.familyConfiguration.minimumOwnerAge')/]
                  [@control.checkbox name="tenant.familyConfiguration.allowChildRegistrations" value="true" uncheckedValue="false" required=true tooltip=function.message('{tooltip}tenant.familyConfiguration.allowChildRegistrations') data_slide_open="child-registration" data_slide_closed="no-child-registration"/]
                <div id="no-child-registration" class="slide-open [#if !tenant.familyConfiguration.allowChildRegistrations]open[#else]hidden[/#if]">
                    [@control.select name="tenant.familyConfiguration.familyRequestEmailTemplateId" items=emailTemplates valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-email-template-disabled" tooltip=function.message('{tooltip}tenant.familyConfiguration.familyRequestEmailTemplateId')/]
                </div>
                <div id="child-registration" class="slide-open [#if tenant.familyConfiguration.allowChildRegistrations]open[#else]hidden[/#if]">
                    [@form.inputFieldSet ]
                        [@control.select name="tenant.familyConfiguration.confirmChildEmailTemplateId" items=emailTemplates valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-email-template-disabled" tooltip=function.message('{tooltip}tenant.familyConfiguration.confirmChildEmailTemplateId')/]
                        [@control.select name="tenant.familyConfiguration.parentRegistrationEmailTemplateId" items=emailTemplates valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-email-template-disabled" tooltip=function.message('{tooltip}tenant.familyConfiguration.parentRegistrationEmailTemplateId')/]
                        [@control.checkbox name="tenant.familyConfiguration.parentEmailRequired" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}tenant.familyConfiguration.parentEmailRequired')/]
                    [/@form.inputFieldSet]
                </div>
                  [@control.checkbox name="tenant.familyConfiguration.deleteOrphanedAccounts" value="true" uncheckedValue="false" data_slide_open="delete-orphaned-settings" tooltip=function.message("{tooltip}tenant.familyConfiguration.deleteOrphanedAccounts")/]
                <div id="delete-orphaned-settings" class="slide-open [#if tenant.familyConfiguration.deleteOrphanedAccounts]open[#else]hidden[/#if]">
                    [@control.text name="tenant.familyConfiguration.deleteOrphanedAccountsDays" rightAddonText="${function.message('DAYS')}" autocapitalize="none" autocorrect="off" required=true tooltip=function.message("{tooltip}tenant.familyConfiguration.deleteOrphanedAccountsDays")/]
                </div>
              [/@form.inputFieldSet]
          </div>
        [/@form.inputFieldSet]
    [/#macro]

    [#macro mfaConfiguration]
        [@form.paragraph][@message.print key="{description}multi-factor-settings"/][/@form.paragraph]

        [@form.inputFieldSet legendKey="multi-factor-policies" descKey="{description}multi-factor-policies" tooltipKey="{tooltip}multi-factor-policies"]
            [@control.select name="tenant.multiFactorConfiguration.loginPolicy" items=multiFactorLoginPolicies![] wideTooltip=function.message("{tooltip}tenant.multiFactorConfiguration.loginPolicy")/]
            [@control.select name="tenant.lambdaConfiguration.multiFactorRequirementId" items=multiFactorRequirementLambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" tooltip=function.message("{tooltip}tenant.lambdaConfiguration.multiFactorRequirementId")/]
            [@control.checkbox name="tenant.multiFactorConfiguration.debug" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}tenant.multiFactorConfiguration.debug")/]
            [@form.legend descKey="{description}multi-factor-authenticator-settings"][@message.print key="multi-factor-authenticator-settings"/][/@form.legend]
            [@control.checkbox name="tenant.multiFactorConfiguration.authenticator.enabled" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}tenant.multiFactorConfiguration.authenticator.enabled")/]
        [/@form.inputFieldSet]

        [@form.inputFieldSet legendKey="multi-factor-email-settings" descKey="{description}multi-factor-email-settings" tooltipKey="{tooltip}multi-factor-email-settings"]

            [@control.checkbox name="tenant.multiFactorConfiguration.email.enabled" value="true" uncheckedValue="false" data_slide_open="multi-factor-email" tooltip=function.message("{tooltip}tenant.multiFactorConfiguration.email.enabled")/]
          <div id="multi-factor-email" class="slide-open [#if tenant.multiFactorConfiguration.email.enabled]open[#else]hidden[/#if]">
              [@form.inputFieldSet ]
                  [@control.select name="tenant.multiFactorConfiguration.email.templateId" items=emailTemplates![] required=true valueExpr="id" textExpr="name" headerValue="" headerL10n="selection-required" tooltip=function.message("{tooltip}tenant.multiFactorConfiguration.email.templateId")/]
              [/@form.inputFieldSet]
          </div>
        [/@form.inputFieldSet]

        [@form.inputFieldSet legendKey="multi-factor-phone-settings" descKey="{description}multi-factor-phone-settings" tooltipKey="{tooltip}multi-factor-phone-settings"]
            [@control.checkbox name="tenant.multiFactorConfiguration.sms.enabled" value="true" uncheckedValue="false" data_slide_open="multi-factor-sms" tooltip=function.message("{tooltip}tenant.multiFactorConfiguration.sms.enabled")/]
          <div id="multi-factor-sms" class="slide-open [#if tenant.multiFactorConfiguration.sms.enabled]open[#else]hidden[/#if]">
              [@form.inputFieldSet ]
                  [@control.select name="tenant.multiFactorConfiguration.sms.messengerId" items=smsMessengers![] required=true valueExpr="id" textExpr="name" headerValue="" headerL10n="selection-required" tooltip=function.message("{tooltip}tenant.multiFactorConfiguration.sms.messengerId")/]
                  [@control.select name="tenant.multiFactorConfiguration.sms.templateId" items=smsMessageTemplates![] required=true valueExpr="id" textExpr="name" headerValue="" headerL10n="selection-required" tooltip=function.message("{tooltip}tenant.multiFactorConfiguration.sms.templateId")/]
              [/@form.inputFieldSet]
          </div>

          <div class="border-t border-slate-200 my-3"></div>

            [@control.checkbox name="tenant.multiFactorConfiguration.voice.enabled" value="true" uncheckedValue="false" data_slide_open="multi-factor-voice" tooltip=function.message("{tooltip}tenant.multiFactorConfiguration.voice.enabled")/]
          <div id="multi-factor-voice" class="slide-open [#if tenant.multiFactorConfiguration.voice.enabled]open[#else]hidden[/#if]">
              [@form.inputFieldSet ]
                  [@control.select name="tenant.multiFactorConfiguration.voice.messengerId" items=voiceMessengers![] required=true valueExpr="id" textExpr="name" headerValue="" headerL10n="selection-required" tooltip=function.message("{tooltip}tenant.multiFactorConfiguration.voice.messengerId")/]
                  [@control.select name="tenant.multiFactorConfiguration.voice.templateId" items=voiceMessageTemplates![] required=true valueExpr="id" textExpr="name" headerValue="" headerL10n="selection-required" tooltip=function.message("{tooltip}tenant.multiFactorConfiguration.voice.templateId")/]
              [/@form.inputFieldSet]
          </div>
        [/@form.inputFieldSet]
    [/#macro]

    [#macro webauthnConfiguration]
    [#-- Free license feature alert. Show alert when attempting to configure WebAuthn. --]
        [@message.freeLicenseFeatureAlert alertMessageKey="{free-license-feature}webauthn" fieldName="tenant.webAuthnConfiguration.enabled" errorCode="[notLicensed]tenant.webAuthnConfiguration.enabled"/]
        [@form.inputFieldSet legendKey="webauthn-settings" descKey="{description}webauthn-settings"]
            [@control.checkbox name="tenant.webAuthnConfiguration.enabled" value="true" uncheckedValue="false" data_slide_open="additional-webauthn-options"/]
        [/@form.inputFieldSet]
      <div id="additional-webauthn-options" class="slide-open [#if tenant.webAuthnConfiguration.enabled]open[#else]hidden[/#if] mt-3">
          [@form.inputFieldSet ]
              [@control.text name="tenant.webAuthnConfiguration.relyingPartyId" tooltip=message.inline("{tooltip}tenant.webAuthnConfiguration.relyingPartyId")/]
              [@control.text name="tenant.webAuthnConfiguration.relyingPartyName" placeholder="${tenant.issuer!''}" tooltip=message.inline("{tooltip}tenant.webAuthnConfiguration.relyingPartyName")/]
              [@control.select id="webauthn-allowed-origins" items=tenant.webAuthnConfiguration.allowedOrigins![] multiple=true name="tenant.webAuthnConfiguration.allowedOrigins" class="select no-wrap" data_allowed_origins_add_label=message.inline('{addlabel}tenant.webAuthnConfiguration.allowedOrigins') data_allowed_origins_placeholder=message.inline('{placeholder}tenant.webAuthnConfiguration.allowedOrigins') tooltip=function.message('{tooltip}tenant.webAuthnConfiguration.allowedOrigins')/]
              [@control.checkbox name="tenant.webAuthnConfiguration.debug" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}tenant.webAuthnConfiguration.debug")/]
          [/@form.inputFieldSet]

          [@form.inputFieldSet legendKey="webauthn-bootstrap-settings" descKey="{description}webauthn-bootstrap-settings" tooltipKey="{tooltip}webauthn-bootstrap-settings"]
              [@control.checkbox name="tenant.webAuthnConfiguration.bootstrapWorkflow.enabled" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}tenant.webAuthnConfiguration.bootstrapWorkflow.enabled")/]
              [@control.select items=webauthnAuthenticatorAttachments name="tenant.webAuthnConfiguration.bootstrapWorkflow.authenticatorAttachmentPreference" wideTooltip=function.message("{tooltip}tenant.webAuthnConfiguration.bootstrapWorkflow.authenticatorAttachmentPreference") /]
              [@control.select items=webauthnUserVerificationRequirements name="tenant.webAuthnConfiguration.bootstrapWorkflow.userVerificationRequirement" wideTooltip=function.message("{tooltip}tenant.webAuthnConfiguration.userVerificationRequirement") /]
          [/@form.inputFieldSet]

          [@form.inputFieldSet legendKey="webauthn-reauthentication-settings" descKey="{description}webauthn-reauthentication-settings" tooltipKey="{tooltip}webauthn-reauthentication-settings"]

              [@control.checkbox name="tenant.webAuthnConfiguration.reauthenticationWorkflow.enabled" value="true" uncheckedValue="false"/]
              [@control.select items=webauthnAuthenticatorAttachments name="tenant.webAuthnConfiguration.reauthenticationWorkflow.authenticatorAttachmentPreference" wideTooltip=function.message("{tooltip}tenant.webAuthnConfiguration.reauthenticationWorkflow.authenticatorAttachmentPreference") /]
              [@control.select items=webauthnUserVerificationRequirements name="tenant.webAuthnConfiguration.reauthenticationWorkflow.userVerificationRequirement" wideTooltip=function.message("{tooltip}tenant.webAuthnConfiguration.userVerificationRequirement") /]
          [/@form.inputFieldSet]
      </div>
    [/#macro]

    [#macro oauthConfiguration]

        [@form.inputFieldSet legendKey="oauth-settings" descKey="{description}oauth-settings" tooltipKey="{tooltip}oauth-settings"]
            [@control.text name="tenant.httpSessionMaxInactiveInterval" rightAddonText="${function.message('SECONDS')}" title="${helpers.approximateFromSeconds(tenant.httpSessionMaxInactiveInterval)}" autocapitalize="none" autocorrect="off" placeholder="e.g. 3600" tooltip=function.message('{tooltip}tenant.httpSessionMaxInactiveInterval')/]
            [@control.text name="tenant.logoutURL" autocapitalize="none" autocorrect="off" placeholder="e.g. http://www.example.com" tooltip=function.message('{tooltip}tenant.logoutURL')/]
            [@control.select items=clientCredentialsLambdas![] name="tenant.oauthConfiguration.clientCredentialsAccessTokenPopulateLambdaId" textExpr="name" valueExpr="id" headerL10n="none-selected-lambda-disabled" headerValue="" required=false tooltip=function.message('{tooltip}tenant.oauthConfiguration.clientCredentialsAccessTokenPopulateLambdaId')/]
        [/@form.inputFieldSet]

        [@form.inputFieldSet legendKey="token-exchange-settings" descKey="{description}token-exchange-settings" tooltipKey="{tooltip}token-exchange-settings"]
            [#if !(reactorStatus?? && reactorStatus.tokenExchange == 'ACTIVE')]
                [@message.alert message=message.inline('{notice}token-exchange-license') type="info" icon="info-circle" includeDismissButton=false/]
            [/#if]
            [@componentLayout.switchGroup
            name="tenant.tokenExchangeConfiguration.enabled"
            dataSlideOpen="token-exchange-configuration"
            disabled=!(reactorStatus?? && reactorStatus.tokenExchange == 'ACTIVE') && !tenant.tokenExchangeConfiguration.enabled
            open=tenant.tokenExchangeConfiguration.enabled
            tooltip=function.message('{tooltip}tenant.tokenExchangeConfiguration.enabled')]
                [@form.inputFieldSet]
                    [@control.select name="tenant.tokenExchangeConfiguration.policyEngine" items=tokenExchangePolicyEngines required=true headerValue="" headerL10n="selection-required" data_slide_open="token-exchange-policy-lambda" data_slide_open_value="LAMBDA" tooltip=function.message('{tooltip}tenant.tokenExchangeConfiguration.policyEngine')/]
                    <div id="token-exchange-policy-lambda" class="slide-open [#if (tenant.tokenExchangeConfiguration.policyEngine!'') == 'LAMBDA']open[#else]hidden[/#if]">
                        [@control.select name="tenant.tokenExchangeConfiguration.policyEngineLambdaId" items=tokenExchangePolicyLambdas![] valueExpr="id" textExpr="name" required=true headerValue="" headerL10n="none-selected-lambda-required" tooltip=function.message('{tooltip}tenant.tokenExchangeConfiguration.policyEngineLambdaId')/]
                    </div>
                    [#-- The ENTITY engine only accepts tokens issued by this tenant, so allowed issuers do not apply. Issuers are still
                         submitted and validated with ENTITY, so stay visible on an error to let the user see and correct it. --]
                    <div id="token-exchange-allowed-issuers-container" class="slide-open [#if (tenant.tokenExchangeConfiguration.policyEngine!'') == 'LAMBDA' || fieldMessages['tenant.tokenExchangeConfiguration.allowedIssuers']?has_content]open[#else]hidden[/#if]">
                        [@control.select id="token-exchange-allowed-issuers" items=tenant.tokenExchangeConfiguration.allowedIssuers![] multiple=true name="tenant.tokenExchangeConfiguration.allowedIssuers" class="select no-wrap" data_token_exchange_allowed_issuers_add_label=message.inline('{addlabel}tenant.tokenExchangeConfiguration.allowedIssuers') tooltip=function.message('{tooltip}tenant.tokenExchangeConfiguration.allowedIssuers')/]
                    </div>
                    [@control.select name="tenant.tokenExchangeConfiguration.populateLambdaId" items=tokenExchangePopulateLambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" tooltip=function.message('{tooltip}tenant.tokenExchangeConfiguration.populateLambdaId')/]
                    [@control.text name="tenant.tokenExchangeConfiguration.maxClaimDepth" required=true tooltip=function.message('{tooltip}tenant.tokenExchangeConfiguration.maxClaimDepth')/]
                    [@control.checkbox name="tenant.tokenExchangeConfiguration.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}tenant.tokenExchangeConfiguration.debug')/]
                [/@form.inputFieldSet]
            [/@componentLayout.switchGroup]
        [/@form.inputFieldSet]

        [@form.inputFieldSet legendKey="advanced-sso-settings" descKey="{description}advanced-sso-settings" tooltipKey="{tooltip}advanced-sso-settings"]
            [@control.checkbox name="tenant.ssoConfiguration.allowAccessTokenBootstrap" value="true" uncheckedValue="false" wideTooltip=function.message("{tooltip}tenant.ssoConfiguration.allowAccessTokenBootstrap")/]
        [/@form.inputFieldSet]

    [/#macro]

    [#macro passwordConfiguration]
        [@form.inputFieldSet legendKey="failed-login-settings" descKey="{description}failed-login-settings" tooltipKey="{tooltip}failed-login-settings"]
            [@control.select items=failedAuthenticationUserActions name="tenant.failedAuthenticationConfiguration.userActionId" selected=tenant.failedAuthenticationConfiguration.userActionId valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-user-action" tooltip=function.message('{tooltip}tenant.failedAuthenticationConfiguration.userActionId')/]
          <div id="failed-authentication-options" class="slide-open [#if (tenant.failedAuthenticationConfiguration.userActionId??)!false]open[/#if]">
              [@control.text name="tenant.failedAuthenticationConfiguration.tooManyAttempts" tooltip=function.message("{tooltip}tenant.failedAuthenticationConfiguration.tooManyAttempts") autocapitalize="none" autocorrect="off" required=true/]
              [@control.text name="tenant.failedAuthenticationConfiguration.resetCountInSeconds" rightAddonText="${function.message('SECONDS')}" tooltip=function.message("{tooltip}tenant.failedAuthenticationConfiguration.resetCountInSeconds") autocapitalize="none" autocorrect="off" required=true/]
              [@control.text name="tenant.failedAuthenticationConfiguration.actionDuration" tooltip=function.message("{tooltip}tenant.failedAuthenticationConfiguration.actionDuration") autocapitalize="none" autocorrect="off" required=true/]
              [@control.select items=expiryUnits name="tenant.failedAuthenticationConfiguration.actionDurationUnit"/]
              [@control.checkbox name="tenant.failedAuthenticationConfiguration.actionCancelPolicy.onPasswordReset" value="true" uncheckedValue="false"  tooltip=function.message("{tooltip}tenant.failedAuthenticationConfiguration.actionCancelPolicy.onPasswordReset") /]
              [@control.checkbox name="tenant.failedAuthenticationConfiguration.emailUser" value="true" uncheckedValue="false"  tooltip=function.message("{tooltip}tenant.failedAuthenticationConfiguration.emailUser") /]
          </div>
        [/@form.inputFieldSet]

        [#assign desc]
          <div class="flex h-full w-full mb-3">
            <div class="mr-4 max-h-11 max-w-11 min-h-11 min-w-11 flex items-center justify-center grow">
              <img src="/images/icon-reactor-gray.svg" alt="FusionAuth Reactor Logo" class="w-full h-full">
            </div>
            <div class="flex">
                [@form.paragraph size="sm"][@message.print key="{description}breached-password-detection-settings"/][/@form.paragraph]
            </div>
          </div>
        [/#assign]

        [@form.inputFieldSet legendKey="breached-password-detection-settings" description=desc tooltipKey="{tooltip}breached-password-detection-settings"]

            [@control.checkbox name="tenant.passwordValidationRules.breachDetection.enabled" value="true" uncheckedValue="false"  data_slide_open="tenant_passwordBreach"/]
          <div id="tenant_passwordBreach" class="slide-open [#if tenant.passwordValidationRules.breachDetection.enabled]open[#else]hidden[/#if] mb-3">
              [@form.inputFieldSet]
                  [@control.select items=breachMatchModes name="tenant.passwordValidationRules.breachDetection.matchMode" wideTooltip=function.message("{tooltip}tenant.passwordValidationRules.breachDetection.matchMode") /]
                  [@control.select items=breachActions name="tenant.passwordValidationRules.breachDetection.onLogin" data_slide_open="breach_action_notifyUser" data_slide_open_value="NotifyUser" tooltip=function.message("{tooltip}tenant.passwordValidationRules.breachDetection.onLogin")/]
                <div id="breach_action_notifyUser" class="slide-open [#if (tenant.passwordValidationRules.breachDetection.onLogin == "NotifyUser")!false]open[#else]hidden[/#if]">
                    [@control.select items=emailTemplates name="tenant.passwordValidationRules.breachDetection.notifyUserEmailTemplateId" valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-email-template-required" required=true tooltip=function.message("{tooltip}tenant.passwordValidationRules.breachDetection.notifyUserEmailTemplateId") /]
                </div>
              [/@form.inputFieldSet]
          </div>
        [/@form.inputFieldSet]

        [@form.inputFieldSet legendKey="password-settings" descKey="{description}password-settings"]
            [@control.text name="tenant.passwordValidationRules.minLength" autocapitalize="none" autocorrect="off" required=true/]
            [@control.text name="tenant.passwordValidationRules.maxLength" autocapitalize="none" autocorrect="off" required=true/]
            [@control.checkbox name="tenant.passwordValidationRules.requireMixedCase" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}tenant.passwordValidationRules.requireMixedCase')/]
            [@control.checkbox name="tenant.passwordValidationRules.requireNonAlpha" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}tenant.passwordValidationRules.requireNonAlpha')/]
            [@control.checkbox name="tenant.passwordValidationRules.requireNumber" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}tenant.passwordValidationRules.requireNumber')/]
            [@control.checkbox name="tenant.minimumPasswordAge.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}tenant.minimumPasswordAge.enabled') data_slide_open="tenant_minimumPasswordAge"/]
          <div id="tenant_minimumPasswordAge" class="slide-open [#if tenant.minimumPasswordAge.enabled]open[#else]hidden[/#if]">
              [@control.text name="tenant.minimumPasswordAge.seconds" rightAddonText="${function.message('SECONDS')}" autocapitalize="none" autocorrect="off" required=true tooltip=function.message("{tooltip}tenant.minimumPasswordAge.seconds")/]
          </div>
            [@control.checkbox name="tenant.maximumPasswordAge.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}tenant.maximumPasswordAge.enabled') data_slide_open="tenant_maximumPasswordAge"/]
          <div id="tenant_maximumPasswordAge" class="slide-open [#if tenant.maximumPasswordAge.enabled]open[#else]hidden[/#if]">
              [@control.text name="tenant.maximumPasswordAge.days" rightAddonText="${function.message('DAYS')}" autocapitalize="none" autocorrect="off" required=true tooltip=function.message('{tooltip}tenant.maximumPasswordAge.days')/]
          </div>
            [@control.checkbox name="tenant.passwordValidationRules.disallowUserLoginId" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}tenant.passwordValidationRules.disallowUserLoginId')/]
            [@control.checkbox name="tenant.passwordValidationRules.rememberPreviousPasswords.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}tenant.passwordValidationRules.rememberPreviousPasswords.enabled') data_slide_open="tenant_passwordValidationRules_previousPasswords"/]
          <div id="tenant_passwordValidationRules_previousPasswords" class="slide-open [#if tenant.passwordValidationRules.rememberPreviousPasswords.enabled]open[#else]hidden[/#if]">
              [@control.text name="tenant.passwordValidationRules.rememberPreviousPasswords.count" autocapitalize="none" autocorrect="off" required=true/]
          </div>
            [@control.checkbox name="tenant.passwordValidationRules.validateOnLogin" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}tenant.passwordValidationRules.validateOnLogin")/]
        [/@form.inputFieldSet]
        [@form.legend descKey="{description}password-encryption-settings"][@message.print key="password-encryption-settings"/][/@form.legend]
        [@form.inputFieldSet]
            [@control.select items=passwordEncryptors name="tenant.passwordEncryptionConfiguration.encryptionScheme" tooltip=function.message("{tooltip}tenant.passwordEncryptionConfiguration.encryptionScheme")/]
            [@control.text name="tenant.passwordEncryptionConfiguration.encryptionSchemeFactor" autocapitalize="none" autocorrect="off" required=true tooltip=function.message("{tooltip}tenant.passwordEncryptionConfiguration.encryptionSchemeFactor")/]
            [@control.checkbox name="tenant.passwordEncryptionConfiguration.modifyEncryptionSchemeOnLogin" value="true" uncheckedValue="false" tooltip=function.message("{tooltip}tenant.passwordEncryptionConfiguration.modifyEncryptionSchemeOnLogin")/]
        [/@form.inputFieldSet]
    [/#macro]

    [#macro jwtConfiguration]

        [@form.inputFieldSet legendKey="jwt-settings" descKey="{description}jwt-settings" tooltipKey="{tooltip}jwt-settings"]
            [@control.text name="tenant.jwtConfiguration.timeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.jwtConfiguration.timeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}jwtConfiguration.timeToLiveInSeconds')/]
          <div class="mt-4 space-y-4">
            <div>
                [#assign tenantAccessTokenSigningKeyDisplay = (accessTokenKey?? && accessTokenKey.displayName?has_content)?then(accessTokenKey.displayName, '')/]
                [@controls.autocomplete
                  id="tenantAccessTokenKeyId"
                  name="tenant.jwtConfiguration.accessTokenKeyId"
                  label=message.inline("tenant.jwtConfiguration.accessTokenKeyId")
                  placeholder=message.inline("select-signing-key")
                  href="/ajax/tenant/key/search?type=AccessTokenSigning"
                  tooltip=message.inline("{tooltip}tenant.jwtConfiguration.accessTokenKeyId")
                  queryParam="name"
                  value="${tenant.jwtConfiguration.accessTokenKeyId!''}" displayValue="${tenantAccessTokenSigningKeyDisplay}"]
                [/@controls.autocomplete]
            </div>
            <div>
                [@wrappers.controlLabel id="tenant-jwtConfiguration-accessTokenVerificationKeyIds" tooltipKey="{tooltip}tenant.jwtConfiguration.accessTokenVerificationKeyIds"]
                    [@message.print key="tenant.jwtConfiguration.accessTokenVerificationKeyIds"/]
                [/@wrappers.controlLabel]
                [@helpers.indexedErrors field="tenant.jwtConfiguration.accessTokenVerificationKeyIds"/]
                [@form.dataTable id="jwt-access-token-verification-key-table" sortable=false roundedBorders=true tableClasses="mt-3"]
                <thead>
                  <tr>
                      [@componentTemplates.verificationKeyTableHeader headerCssClasses="bg-slate-100"/]
                  </tr>
                </thead>
                  <tbody id="jwt-access-token-verification-key-table-body" data-jwt-signing-key-table-body="access-token">
                  [#list accessTokenVerificationKeys![] as key]
                      [@componentTemplates.verificationKeyStaticRow key=key/]
                  [/#list]
                  [@form.tableRow class="add-row"]
                    [@form.dataCell]
                      [@controls.autocomplete
                        id="tenantAccessTokenVerificationKeyIds"
                        placeholder=message.inline("select-verification-key")
                        href="/ajax/tenant/key/search?type=AccessTokenVerification"
                        queryParam="name"
                        value="" displayValue=""]
                      [/@controls.autocomplete]
                    [/@form.dataCell]
                    [@form.dataCell]
                        [@controls.linkButton text=message.inline("add") id="tenant-access-token-key-add-button"/]
                    [/@form.dataCell]
                  [/@form.tableRow]
                </tbody>
              [/@form.dataTable]
                [@componentTemplates.verificationKeyRowTemplate templateId="jwt-verification-key-row-template"/]
            </div>

            <div>
                [#assign tenantIdTokenSigningKeyDisplay = (idTokenKey?? && idTokenKey.displayName?has_content)?then(idTokenKey.displayName, '')/]
                [@controls.autocomplete
                  id="tenantIdTokenKeyId"
                  name="tenant.jwtConfiguration.idTokenKeyId"
                  label=message.inline("tenant.jwtConfiguration.idTokenKeyId")
                  placeholder=message.inline("select-signing-key")
                  href="/ajax/tenant/key/search?type=IdTokenSigning"
                  queryParam="name"
                  tooltip=message.inline("{tooltip}tenant.jwtConfiguration.idTokenKeyId")
                  value="${tenant.jwtConfiguration.idTokenKeyId!''}"
                  displayValue="${tenantIdTokenSigningKeyDisplay}"]
                [/@controls.autocomplete]
            </div>
            <div>
                [@wrappers.controlLabel id="tenant-jwtConfiguration-idTokenVerificationKeyIds" tooltipKey="{tooltip}tenant.jwtConfiguration.idTokenVerificationKeyIds"]
                  [@message.print key="tenant.jwtConfiguration.idTokenVerificationKeyIds"/]
                [/@wrappers.controlLabel]
                [@helpers.indexedErrors field="tenant.jwtConfiguration.idTokenVerificationKeyIds"/]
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
                        id="tenantIdTokenVerificationKeyIds"
                        placeholder=message.inline("select-verification-key")
                        href="/ajax/tenant/key/search?type=IdTokenVerification"
                        queryParam="name"
                        value="" displayValue=""]
                      [/@controls.autocomplete]
                    [/@form.dataCell]
                    [@form.dataCell]
                        [@controls.linkButton text=message.inline("add") id="tenant-id-token-key-add-button"/]
                    [/@form.dataCell]
                  [/@form.tableRow]
                </tbody>
              [/@form.dataTable]
            </div>
          </div>
        [/@form.inputFieldSet]

        [@form.inputFieldSet legendKey="refresh-token-settings" descKey="{description}refresh-token-settings" tooltipKey="{tooltip}refresh-token-settings"]
            [@control.select name="tenant.jwtConfiguration.refreshTokenExpirationPolicy" items=refreshTokenExpirationPolicies wideTooltip=function.message('{tooltip}jwtConfiguration.refreshTokenExpirationPolicy') data_slide_open="sliding-window-max-ttl" data_slide_open_value="SlidingWindowWithMaximumLifetime"/]

            [@control.text name="tenant.jwtConfiguration.refreshTokenTimeToLiveInMinutes" title="${helpers.approximateFromMinutes(tenant.jwtConfiguration.refreshTokenTimeToLiveInMinutes)}" rightAddonText="${function.message('MINUTES')}" autocapitalize="none" autocorrect="off" required=true tooltip=function.message('{tooltip}jwtConfiguration.refreshTokenTimeToLiveInMinutes')/]
          <div id="sliding-window-max-ttl" class="slide-open ${(tenant.jwtConfiguration.refreshTokenExpirationPolicy == "SlidingWindowWithMaximumLifetime")?then('open', 'hidden')}">
              [@control.text name="tenant.jwtConfiguration.refreshTokenSlidingWindowConfiguration.maximumTimeToLiveInMinutes" required=true title="${helpers.approximateFromMinutes(tenant.jwtConfiguration.refreshTokenSlidingWindowConfiguration.maximumTimeToLiveInMinutes!0)}" rightAddonText="${function.message('MINUTES')}" required=false tooltip=function.message('{tooltip}jwtConfiguration.refreshTokenSlidingWindowConfiguration.maximumTimeToLiveInMinutes')/]
          </div>

            [@control.select name="tenant.jwtConfiguration.refreshTokenUsagePolicy" items=refreshTokenUsagePolicies tooltip=function.message('{tooltip}jwtConfiguration.refreshTokenUsagePolicy') data_slide_open="reuse-grace-period" data_slide_open_value="OneTimeUse"/]
          <div id="reuse-grace-period" class="slide-open ${(tenant.jwtConfiguration.refreshTokenUsagePolicy == "OneTimeUse")?then('open', 'hidden')}">
              [@control.text name="tenant.jwtConfiguration.refreshTokenOneTimeUseConfiguration.gracePeriodInSeconds" title="${helpers.approximateFromSeconds(tenant.jwtConfiguration.refreshTokenOneTimeUseConfiguration.gracePeriodInSeconds)}" rightAddonText="${function.message('SECONDS')}" autocapitalize="none" autocorrect="off" wideTooltip=function.message('{tooltip}jwtConfiguration.refreshTokenOneTimeUseConfiguration.gracePeriodInSeconds')/]
          </div>

            [@controls.booleanCheckboxList id="tenant_jwtConfiguration_refreshTokenRevocationPolicy" name="tenant.jwtConfiguration.refreshTokenRevocationPolicy" values=["onLoginPrevented", "onMultiFactorEnable", "onPasswordChanged", "onOneTimeTokenReuse"] tooltip=message.inline("{tooltip}jwtConfiguration.refreshTokenRevocationPolicy")/]
        [/@form.inputFieldSet]
    [/#macro]

    [#macro securityConfiguration]
        [@form.inputFieldSet legendKey="login-settings" tooltipKey="{tooltip}login-settings"]
            [@control.checkbox name="tenant.loginConfiguration.requireAuthentication" value="true" uncheckedValue="false" wideTooltip=function.message("{tooltip}tenant.loginConfiguration.requireAuthentication")/]
            [@control.select name="tenant.lambdaConfiguration.loginValidationId" items=loginValidationLambdas![] required=false valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" tooltip=function.message("{tooltip}tenant.lambdaConfiguration.loginValidationId")/]
        [/@form.inputFieldSet]

        [@form.inputFieldSet legendKey="access-control-lists-settings" descKey="{description}access-control-lists-settings" tooltipKey="{tooltip}access-control-lists-settings"]
            [@control.select name="tenant.accessControlConfiguration.uiIPAccessControlListId" items=ipAccessControlLists tooltip=function.message('{tooltip}tenant.accessControlConfiguration.uiIPAccessControlListId') valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-access-control-list" /]
        [/@form.inputFieldSet]

        [@form.inputFieldSet legendKey="captcha-settings" tooltipKey="{tooltip}captcha-settings"]
            [@control.checkbox name="tenant.captchaConfiguration.enabled" value="true" uncheckedValue="false" data_slide_open="threat-detection-captcha" tooltip=function.message("{tooltip}tenant.captchaConfiguration.enabled") /]
        [/@form.inputFieldSet]
      <div id="threat-detection-captcha" class="slide-open [#if tenant.captchaConfiguration.enabled]open[#else]hidden[/#if] mt-3">
          [@form.inputFieldSet ]
              [@control.select name="tenant.captchaConfiguration.captchaMethod" items=captchaMethods tooltip=function.message('{tooltip}tenant.captchaConfiguration.captchaMethod')/]
              [@control.text name="tenant.captchaConfiguration.siteKey" required=true tooltip=function.message('{tooltip}tenant.captchaConfiguration.siteKey')/]
              [@control.text name="tenant.captchaConfiguration.secretKey" required=true tooltip=function.message('{tooltip}tenant.captchaConfiguration.secretKey')/]
              [@control.text name="tenant.captchaConfiguration.threshold" tooltip=function.message('{tooltip}tenant.captchaConfiguration.threshold')/]
          [/@form.inputFieldSet]
      </div>

        [@form.inputFieldSet legendKey="device-trust-settings" tooltipKey="{tooltip}device-trust-settings"]
            [@control.text name="tenant.ssoConfiguration.deviceTrustTimeToLiveInSeconds" title="${helpers.approximateFromSeconds(tenant.ssoConfiguration.deviceTrustTimeToLiveInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}tenant.ssoConfiguration.deviceTrustTimeToLiveInSeconds')/]
        [/@form.inputFieldSet]

        [@form.inputFieldSet legendKey="blocked-domains-settings" tooltipKey="{tooltip}blocked-domains-settings"]
          <p class="mt-0 mb-4 text-sm text-slate-500">[@message.print key="{description}blocked-domains-settings"/]</p>
            [@control.textarea name="blockedDomains" tooltip=message.inline("{tooltip}blockedDomains")/]
        [/@form.inputFieldSet]

        [@form.inputFieldSet legendKey="client-risk-configuration-settings" descKey="{description}client-risk-configuration-settings"]
            [@control.checkbox name="tenant.clientRiskConfiguration.enabled" value="true" uncheckedValue="false" data_slide_open="client-risk-configuration-signals" tooltip=function.message("{tooltip}tenant.clientRiskConfiguration.enabled")/]
          <div id="client-risk-configuration-signals" class="slide-open [#if tenant.clientRiskConfiguration.enabled]open[#else]hidden[/#if] mt-3">
              [@controls.checkboxGroup id="tenant_clientRiskConfiguration_signals"]
                  [#list ["blocklistedIp", "botDetected", "dormantAccount", "dormantPassword", "impossibleTravel", "recentIdentityChange", "recentPasswordChange", "suspiciousUserAgent", "unrecognizedDevice", "untrustedDevice"] as signal]
                      [#local fqName = "tenant.clientRiskConfiguration." + signal/]
                      [#local tooltipKey = "{tooltip}" + fqName/]
                      [@controls.checkbox id=fqName name=fqName checked=(("(tenant.clientRiskConfiguration." + signal + ")")?eval) value="true" uncheckedValue="false" labelKey=fqName tooltipKey=tooltipKey/]
                  [/#list]
              [/@controls.checkboxGroup]
          </div>
        [/@form.inputFieldSet]

        [@form.inputFieldSet legendKey="rate-limit-settings" descKey="{description}rate-limit-settings" tooltipKey="{tooltip}rate-limit-settings"]
            [@form.dataTable roundedBorders=true]
              <thead>
              <tr>
                  [@form.staticHeader key="rate-limiting-action" /]
                  [@form.staticHeader key="enabled" /]
                  [@form.staticHeader key="rate-limiting-limit" /]
                  [@form.staticHeader key="rate-limiting-time" /]
              </tr>
              </thead>
                [@form.tableBody]
                    [#list ["cimdClientRegistration", "failedLogin", "forgotPassword", "passwordlessLogin", "sendEmailVerification", "sendPasswordless", "sendPasswordlessPhone", "sendPhoneVerification", "sendRegistrationVerification", "sendTwoFactor"] as rateLimit]
                        [@form.tableRow]
                            [#local ttl = ("((tenant.rateLimitConfiguration." + rateLimit + ".timePeriodInSeconds)!'')")?eval /]
                            [#local tooltipKey = "{tooltip}tenant.rateLimitConfiguration.${rateLimit}"/]
                            [@form.dataCell]
                            [#-- id matches the id generated by control.checkbox name="tenant.rateLimitConfiguration.${rateLimit}.enabled" below --]
                                [@wrappers.controlLabel id="tenant_rateLimitConfiguration_${rateLimit}_enabled" tooltipKey=tooltipKey]
                                    [@message.print key="tenant.rateLimitConfiguration.${rateLimit}"/]
                                [/@wrappers.controlLabel]
                            [/@form.dataCell]
                            [@form.dataCell]
                                [@control.checkbox name="tenant.rateLimitConfiguration.${rateLimit}.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/]
                            [/@form.dataCell]
                            [@form.dataCell]
                                [@control.text name="tenant.rateLimitConfiguration.${rateLimit}.limit" labelKey="empty" includeFormRow=false/]
                            [/@form.dataCell]
                            [@form.dataCell]
                              <div class="min-w-36">
                                  [@control.text name="tenant.rateLimitConfiguration.${rateLimit}.timePeriodInSeconds" labelKey="empty" includeFormRow=false title="${helpers.approximateFromSeconds(ttl)}" rightAddonText="${function.message('SECONDS')}"/]
                              </div>
                            [/@form.dataCell]
                        [/@form.tableRow]
                    [/#list]
                [/@form.tableBody]
            [/@form.dataTable]
        [/@form.inputFieldSet]
    [/#macro]

    [#macro scimConfiguration]
        [@form.inputFieldSet legendKey="scim-server-settings" descKey="{description}scim-server-settings" tooltipKey="{tooltip}scim-server-settings"]

            [@control.checkbox name="tenant.scimServerConfiguration.enabled" value="true" uncheckedValue="false" data_slide_open="scim-server-config"/]
          <div id="scim-server-config" class="slide-open [#if tenant.scimServerConfiguration.enabled] open[#else] hidden[/#if]">
              [@form.inputFieldSet]
                  [@control.select name="tenant.scimServerConfiguration.clientEntityTypeId" items=entityTypes![] required=true valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-scim-client-entity-type-required" tooltip=function.message('{tooltip}tenant.scimServerConfiguration.clientEntityTypeId') /]
                  [@control.select name="tenant.scimServerConfiguration.serverEntityTypeId" items=entityTypes![] required=true valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-scim-server-entity-type-required" tooltip=function.message('{tooltip}tenant.scimServerConfiguration.serverEntityTypeId') /]
                  [@control.select name="tenant.lambdaConfiguration.scimUserRequestConverterId" items=scimUserRequestLambdas![] required=true valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-required" tooltip=function.message('{tooltip}tenant.lambdaConfiguration.scimUserRequestConverterId') /]
                  [@control.select name="tenant.lambdaConfiguration.scimUserResponseConverterId" items=scimUserResponseLambdas![] required=true valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-required" tooltip=function.message('{tooltip}tenant.lambdaConfiguration.scimUserResponseConverterId') /]
                  [@control.select name="tenant.lambdaConfiguration.scimEnterpriseUserRequestConverterId" items=scimUserRequestLambdas![] required=true valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-required" tooltip=function.message('{tooltip}tenant.lambdaConfiguration.scimEnterpriseUserRequestConverterId') /]
                  [@control.select name="tenant.lambdaConfiguration.scimEnterpriseUserResponseConverterId" items=scimUserResponseLambdas![] required=true valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-required"  tooltip=function.message('{tooltip}tenant.lambdaConfiguration.scimEnterpriseUserResponseConverterId') /]
                  [@control.select name="tenant.lambdaConfiguration.scimGroupRequestConverterId" items=scimGroupRequestLambdas![] required=true valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-required" tooltip=function.message('{tooltip}tenant.lambdaConfiguration.scimGroupRequestConverterId') /]
                  [@control.select name="tenant.lambdaConfiguration.scimGroupResponseConverterId" items=scimGroupResponseLambdas![] required=true valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-required" tooltip=function.message('{tooltip}tenant.lambdaConfiguration.scimGroupResponseConverterId') /]
                  [@control.textarea name="scimSchemas" placeholder=function.message('{placeholder}tenant.scimServerConfiguration.schemas') tooltip=function.message('{tooltip}tenant.scimServerConfiguration.schemas') /]
              [/@form.inputFieldSet]
          </div>

        [/@form.inputFieldSet]
    [/#macro]

    [#macro tenantPanel action='${request.contextPath}/admin/tenant/' ajax=false method='GET']
        [@form.searchForm id="tenant-form" actionPath=action method=method searchResults="tenant-content"
        clearHref="${request.contextPath}/admin/tenant/?clear=true"
        searchName="s.name" searchPlaceHolderKey="{placeholder}s.name"; section]
            [#if section == "controls"]
                [@wrappers.hidden name="s.numberOfResults" /]
                [@wrappers.hidden name="s.startRow" value='0'/]
            [/#if]
        [/@form.searchForm]

      <div id='tenant-content'>
          [@form.paginatedTable]
            <thead>
            <tr>
                [@form.sortableHeader property="name" messageKey="name"/]
                [@form.sortableHeader property="id" messageKey="id" hideOnMobile=true /]
                [@form.actionHeader/]
            </tr>
            </thead>
              [@form.tableBody]
                  [#list results![] as tenant]
                      [@form.tableRow]
                          [@form.dataCell]
                              ${properties.display(tenant, 'name')}
                              [#if tenant.state == 'PendingDelete'] &nbsp; <span class='small red stamp'><i class='fa fa-cog'></i> [@message.print key='deleting'/]</span>&nbsp;[/#if]
                          [/@form.dataCell]
                          [@form.dataCell hideOnMobile=true]${properties.display(tenant, 'id')}[/@form.dataCell]
                          [@form.dataCell]
                              [#nested tenant]
                          [/@form.dataCell]
                      [/@form.tableRow]
                  [#else]
                      [@form.tableRow]
                          [@form.dataCell]
                              [@message.print key='no-results'/]
                          [/@form.dataCell]
                      [/@form.tableRow]
                  [/#list]
              [/@form.tableBody]
          [/@form.paginatedTable]
      </div>
    [/#macro]

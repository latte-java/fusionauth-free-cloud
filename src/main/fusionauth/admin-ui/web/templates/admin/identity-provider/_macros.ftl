[#ftl/]
[#-- @ftlvariable name="applications" type="io.fusionauth.domain.Application[]" --]
[#-- @ftlvariable name="c14nMethods" type="io.fusionauth.domain.CanonicalizationMethod[]" --]
[#-- @ftlvariable name="clientAuthenticationMethods" type="java.util.List<io.fusionauth.domain.provider.IdentityProviderOauth2Configuration.ClientAuthenticationMethod>" --]
[#-- @ftlvariable name="defaultIdentityProviderTenantConfiguration" type="io.fusionauth.domain.provider.IdentityProviderTenantConfiguration" --]
[#-- @ftlvariable name="domains" type="java.lang.String" --]
[#-- @ftlvariable name="identityProvider" type="io.fusionauth.domain.provider.BaseIdentityProvider" --]
[#-- @ftlvariable name="identityProviders" type="java.util.List<io.fusionauth.domain.provider.BaseIdentityProvider>" --]
[#-- @ftlvariable name="results" type="java.util.List<io.fusionauth.domain.provider.BaseIdentityProvider>" --]
[#-- @ftlvariable name="lambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]
[#-- @ftlvariable name="loginMethods" type="io.fusionauth.domain.provider.IdentityProviderLoginMethod[]" --]
[#-- @ftlvariable name="linkingStrategies" type="io.fusionauth.domain.provider.IdentityProviderLinkingStrategy[]" --]
[#-- @ftlvariable name="redirectURL" type="java.lang.String" --]
[#-- @ftlvariable name="steamAPIModes" type="io.fusionauth.domain.provider.SteamAPIMode[]" --]
[#-- @ftlvariable name="type" type="io.fusionauth.domain.provider.IdentityProviderType" --]
[#-- @ftlvariable name="useOppenIdDiscovery" type="boolean" --]
[#-- @ftlvariable name="destinationAssertionPolicies" type="io.fusionauth.domain.SAMLv2DestinationAssertionPolicy[]"--]
[#-- @ftlvariable name="externalJwtVerificationKeys" type="java.util.List<io.fusionauth.domain.Key>" --]
[#-- @ftlvariable name="samlv2VerificationKeys" type="java.util.List<io.fusionauth.domain.Key>" --]

[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/dialog.ftl" as dialog/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/wrappers.ftl" as wrappers/]
[#import "../../_components/controls.ftl" as controls/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_components/component-templates.ftl" as componentTemplates/]

[#macro externalJWTFields identityProvider domains action]
  [@control.checkbox name="identityProvider.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.enabled')/]
  <div id="externaljwt-enabled-settings" class="mt-3">
    [@form.inputFieldSet]
      [#if action=="edit"]
        [@control.hidden name="identityProviderId"/]
        [@control.text disabled=true name="identityProviderId" tooltip=message.inline('{tooltip}readOnly')/]
        [@control.hidden name="identityProvider.source"/]
        [@control.text disabled=true name="identityProvider.source" tooltip=message.inline('{tooltip}readOnly')/]
      [#else]
        [@control.text name="identityProviderId" autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=message.inline('{tooltip}id')/]
        [@control.text name="identityProvider.source" tooltip=message.inline('{tooltip}identityProvider.source')/]
      [/#if]
      [#if identityProvider.tenantId?has_content]
        [@control.text name="" labelKey="tenant" value=helpers.tenantName(identityProvider.tenantId) autocapitalize="none" autocomplete="off" autocorrect="off" disabled=true tooltip=function.message('{tooltip}readOnly')/]
      [/#if]
      [@control.text name="identityProvider.name" autocapitalize="on" autocomplete="on" autocorrect="off" autofocus="autofocus" required=true tooltip=message.inline('{tooltip}displayOnly')/]
      [@control.select items=lambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" name="identityProvider.lambdaConfiguration.reconcileId" tooltip=message.inline('{tooltip}identityProvider.lambdaConfiguration.reconcileId')/]
      [@control.select name="identityProvider.linkingStrategy" items=linkingStrategies wideTooltip=function.message('{tooltip}identityProvider.linkingStrategy') disabled=(action=="edit" && identityProvider.enabled)/]
      [@control.checkbox name="identityProvider.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.debug')/]
    [/@form.inputFieldSet]

    [@controls.tabsPanel id="idp-tabs" keys=["applications", "tenants", "jwt", "managed-domains", "claim-mapping", "oauth2"] ; key]
      [#if key == "applications"]
       [@form.inputFieldSet legendKey="idp-application-settings" descKey="{description}idp-application-settings"]
        [@form.dataTable]
          <thead>
          <tr>
            [@form.plainHeader key="name"/]
            [#if tenants?size > 1]
              [@form.plainHeader key="tenant" hideOnMobile=true/]
            [/#if]
            [@form.plainHeader key="enabled"/]
            [@form.plainHeader key="create-registration"/]
          </tr>
          </thead>
          [@form.tableBody]
            [#list applications as application]
              [#local id = application.id/]
              [#if application.state == "Active"]
                [@form.tableRow]
                  [@form.dataCell content=properties.display(application, "name")/]
                  [#if tenants?size > 1]
                    [@form.dataCell content=helpers.tenantName(application.tenantId) hideOnMobile=true/]
                  [/#if]
                  [@form.dataCell][@control.checkbox name="identityProvider.applicationConfiguration[${id}].enabled" labelKey="empty" uncheckedValue="false" value="true" includeFormRow=false /][/@form.dataCell]
                  [#-- Do not allow createRegistration for the FusionAuth Application or CIMD backing Applications --]
                  [@form.dataCell][@control.checkbox name="identityProvider.applicationConfiguration[${id}].createRegistration" labelKey="empty" uncheckedValue="false" value="true" includeFormRow=false disabled=(id == fusionAuthId || application.cimd)/][/@form.dataCell]
               [/@form.tableRow]
              [#else]
                [@control.hidden name="identityProvider.applicationConfiguration[${id}].enabled" /]
                [@control.hidden name="identityProvider.applicationConfiguration[${id}].createRegistration" /]
              [/#if]
            [/#list]
          [/@form.tableBody]
      [/@form.dataTable]
      [/@form.inputFieldSet]
      [#elseif key == "tenants"]
        [@socialTenantConfig identityProvider=identityProvider/]
      [#elseif key == "jwt"]
        [@form.inputFieldSet]
          [@control.text name="identityProvider.oauth2.uniqueIdClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.uniqueIdClaim')/]
          [@control.text name="identityProvider.oauth2.emailClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.emailClaim')/]
          [@control.text name="identityProvider.oauth2.emailVerifiedClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.emailVerifiedClaim')/]
          [@control.text name="identityProvider.oauth2.usernameClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.usernameClaim')/]
          [@control.text name="identityProvider.headerKeyParameter" autocapitalize="none" autocomplete="on" autocorrect="off" placeholder=message.inline('{placeholder}identityProvider.headerKeyParameter') tooltip=message.inline('{tooltip}identityProvider.headerKeyParameter')/]
          <div class="mt-4 space-y-4">
            <div>
                [@wrappers.controlLabel id="identityProvider-externalJwt-verificationKeyIds" includeFor=false tooltipKey="{tooltip}external-jwt-verification-keys"]
                    [@message.print key="identityProvider.verificationKeyIds"/]
                [/@wrappers.controlLabel]
              <input class="hidden" name="identityProvider.defaultKeyId" value="${identityProvider.defaultKeyId!''}"/>
              [@message.showFieldErrors fieldName="identityProvider.defaultKeyId"/]
                [#-- Surface both the required-key error (base field) and any per-key errors (indexed entries) next to the key selector. --]
                [@helpers.indexedErrors field="identityProvider.verificationKeyIds"/]
              [@form.dataTable id="external-jwt-verification-key-table" sortable=false roundedBorders=true tableClasses="mt-3"]
                <thead>
                  <tr>
                      [@componentTemplates.verificationKeyWithDefaultsTableHeader keyColumnHeaderKey="verification-key"/]
                  </tr>
                </thead>
                <tbody id="external-jwt-verification-key-table-body" data-jwt-signing-key-table-body="external-jwt-verification">
                  [#list externalJwtVerificationKeys![] as key]
                      [@componentTemplates.verificationKeyStaticRow
                      key=key
                      isDefault=(key.id == identityProvider.defaultKeyId!'')
                      hasDefaults=true /]
                  [/#list]
                  [@form.tableRow class="add-row"]
                    [@form.dataCell]
                      [@controls.autocomplete
                        id="externalJwtVerificationKeyIds"
                        placeholder=message.inline("select-verification-key")
                        href="/ajax/identity-provider/key/search?type=ExternalJwtVerification"
                        queryParam="name"
                        value="" displayValue=""]
                      [/@controls.autocomplete]
                    [/@form.dataCell]
                      [@form.dataCell cssClasses="text-center"]
                          [@controls.radioButton id="external-jwt-signing-key-set-default"/]
                    [/@form.dataCell]
                    [@form.dataCell]
                        [@controls.linkButton text=message.inline("add") id="external-jwt-key-add-button"/]
                    [/@form.dataCell]
                  [/@form.tableRow]
                </tbody>
              [/@form.dataTable]
                [@componentTemplates.verificationKeyRowTemplate
                templateId="external-jwt-verification-key-row-template"
                hasDefaults=true
                /]
            </div>
          </div>
        [/@form.inputFieldSet]

        [@form.inputFieldSet legendKey="deprecated" descKey="{description}uniqueIdClaim-deprecated"]
          [@control.text name="identityProvider.uniqueIdentityClaim" autocapitalize="none" autocomplete="on" autocorrect="off" tooltip=message.inline('{tooltip}identityProvider.uniqueIdentityClaim')/]
        [/@form.inputFieldSet]
      [#elseif key == "managed-domains"]
        <div class="mb-6">
          [@form.paragraph][@message.print key="{description}external-jwt-domains"/][/@form.paragraph]
        </div>
        [@form.inputFieldSet]
        [@control.textarea name="domains" labelKey="empty"/]
        [/@form.inputFieldSet]
      [#elseif key == "claim-mapping"]
        [@form.paragraph][@message.print key="{description}claim-mapping"/][/@form.paragraph]
        [@form.dataTable id="claims-map-table" dataAttributes={"template": "claim-map-template"}]
          <thead>
          <tr>
            [@form.plainHeader key="claim-key"/]
            [@form.plainHeader key="claim-value"/]
            [@form.actionHeader/]
          </tr>
          </thead>
          [@form.tableBody]
            [@form.tableRow class="empty-row"]
              [@form.dataCell colspan=3][@message.print key="no-claims"/][/@form.dataCell]
            [/@form.tableRow]
            [#list identityProvider.claimMap as incomingClaim, fusionAuthClaim]
            [@form.tableRow dataAttributes={"data-incoming-claim": "${(incomingClaim)!}", "data-fusionauth-claim": "${fusionAuthClaim}"}]
              [@form.dataCell]
                ${incomingClaim}
                <input id="identityProviders.claimMap_${incomingClaim}" type="hidden" name="identityProvider.claimMap['${incomingClaim}']" value="${fusionAuthClaim}"/>
              [/@form.dataCell]
              [@form.dataCell]
                ${fusionAuthClaim}
              [/@form.dataCell]
              [@form.actionCell]
                [@button.linkWithText href="#" textKey="delete" style="warning" /]
              [/@form.actionCell]
            [/@form.tableRow]
            [/#list]
            [/@form.tableBody]
          [/@form.dataTable]
        [@button.iconLinkWithText href="/ajax/identity-provider/claim/add" textKey="{button}add-claim" id="add-claim" icon="plus-circle" identityProviderId="${(identityProvider.id)!''}"/]
        <script id="claim-map-template" type="text/x-template">
          [@form.tableRow]
            [@form.dataCell]
              {{incomingClaim}}
              [@wrappers.hidden name="identityProvider.claimMap['{{incomingClaim}}']" id="identityProviders.claimMap_{{incomingClaim}}" value="{{fusionAuthClaim}}"/]
            [/@form.dataCell]
            [@form.dataCell]
              {{fusionAuthClaim}}
            [/@form.dataCell]
            [@form.actionCell]
              [@button.linkWithText href="#" textKey="delete" style="warning" /]
            [/@form.actionCell]
          [/@form.tableRow]
        </script>
      [#elseif key == "oauth2"]
        [@form.inputFieldSet]
          [@form.paragraph][@message.print key="{description}oauth2"/][/@form.paragraph]
          [@control.text name="identityProvider.oauth2.authorization_endpoint" autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=message.inline('{tooltip}identityProvider.oauth2.authorization_endpoint')/]
          [@control.text name="identityProvider.oauth2.token_endpoint" autocapitalize="none" autocomplete="off" autocorrect="off" tooltip=message.inline('{tooltip}identityProvider.oauth2.token_endpoint')/]
        [/@form.inputFieldSet]
      [/#if]
    [/@controls.tabsPanel]
  </div>

  <div id="key-view" class="prime-dialog hidden wide">
    [@dialog.view titleKey="view-key"]
      <div class="mt-2">
        [@properties.table]
          <tr>
            <td class="top no-wrap">
              [@message.print key="label.keyId"/]
              [@message.print key="propertySeparator"/]
            </td>
            <td class="top" id="view-key-id"></td>
          </tr>
          <tr>
            <td class="top no-wrap">
              [@message.print key="label.encodedKey"/]
              [@message.print key="propertySeparator"/]
            </td>
            <td><pre class="code not-pushed" id="view-encoded-key"></pre></td>
          </tr>
        [/@properties.table]
      </div>
    [/@dialog.view]
  </div>

[/#macro]

[#macro socialAppConfig identityProvider showOverride=true showLegend=true idpInitiatedEnabled=false]
    [@form.inputFieldSet legendKey="${showLegend?then('applications', '')}" descKey="${showLegend?then('{description}idp-application-settings', '')}"]
        [@form.dataTable]
      <thead>
      <tr>
        [@form.plainHeader key="name"/]
        [#if tenants?size > 1]
          [@form.plainHeader key="tenant" hideOnMobile=true/]
        [/#if]
        [@form.plainHeader key="enabled"/]
        [@form.plainHeader key="create-registration"/]
        [@form.actionHeader/]
      </tr>
      </thead>
      [@form.tableBody]
        [#list applications as application]
          [#local id = application.id/]
          [#if application.state == "Active"]
            [@form.tableRow]
              [@form.dataCell]
                <div class="flex flex-col">
                  <span>${properties.display(application, "name")}</span>
                  [#-- Display unsupported error for enabled application configuration under the name rather than small 'Enabled' cell --]
                  [@helpers.errors field="identityProvider.applicationConfiguration[${id}].enabled"/]
                </div>
              [/@form.dataCell]
              [#if tenants?size > 1]
                [@form.dataCell hideOnMobile=true] ${application.tenantId?has_content?then(helpers.tenantName(application.tenantId), "-")} [/@form.dataCell]
              [/#if]
              [@form.dataCell]
                <div class="flex items-center gap-1">
                  [#-- Hide validation errors in the small 'Enabled' cell --]
                  [@control.checkbox name="identityProvider.applicationConfiguration[${id}].enabled" labelKey="empty" uncheckedValue="false" value="true" includeFormRow=false hideErrors=true /]
                  [#if idpInitiatedEnabled && application.cimd]
                    [@wrappers.tooltipIcon id="enabled-idp-initiated-cimd-${id}" tooltip=message.inline('{tooltip}enabled-idp-initiated-cimd-disabled')/]
                  [/#if]
                </div>
              [/@form.dataCell]
              [#-- Default enabled for new configurations, except for FusionAuth and CIMD, default to disabled. The end user has to opt-in and enable this capability. --]
              [#local createRegistrationChecked = id != fusionAuthId && !application.cimd]
              [#if identityProvider.applicationConfiguration(id)??]
                [#local createRegistrationChecked = identityProvider.applicationConfiguration(id).createRegistration/]
              [/#if]
              [@form.dataCell]
                <div class="flex items-center gap-1">
                  [@control.checkbox name="identityProvider.applicationConfiguration[${id}].createRegistration" checked=createRegistrationChecked labelKey="empty" uncheckedValue="false" value="true" includeFormRow=false disabled=application.cimd/]
                  [#if application.cimd]
                    [@wrappers.tooltipIcon id="create-registration-cimd-${id}" tooltip=message.inline('{tooltip}createRegistration-cimd-disabled')/]
                  [/#if]
                </div>
              [/@form.dataCell]
              [@form.dataCell]
              [#if showOverride]
                <a href="#" class="slide-open-toggle text-indigo-600 font-normal text-sm " data-expand-open="${id}-advanced">
                  <div class="flex items-center gap-1"><div class="chevron" aria-hidden="true"><i class="fa fa-angle-right"></i></div>[@message.print key="overrides"/]</div>
                </a>
              [/#if]
              [/@form.dataCell]
            [/@form.tableRow]

            [#if showOverride]
              [@form.tableRow class="override-row" disableHover=true]
              <td colspan="${(tenants?size > 1)?then(5, 4)}">
                <div id="${id}-advanced" class="slide-open h-0">
                  <div class="px-3 py-6">
                  [#nested id application.state == "Active"/]
                  </div>
                </div>
              </td>
              [/@form.tableRow]
            [/#if]
          [#else]
            [@control.hidden name="identityProvider.applicationConfiguration[${id}].enabled" /]
            [@control.hidden name="identityProvider.applicationConfiguration[${id}].createRegistration" /]
            [#nested id application.state == "Active"/]
          [/#if]
        [/#list]
      [/@form.tableBody]
    [/@form.dataTable]
  [/@form.inputFieldSet]
[/#macro]

[#macro socialTenantConfig identityProvider]
    [#if identityProvider.tenantId?has_content]
        [@form.inputFieldSet legendKey="idp-tenant-settings" descKey="{description}idp-tenant-settings"]
            [@form.dataTable]
      <thead>
        <tr>
          [@form.plainHeader key="name"/]
          [@form.plainHeader key="id"/]
          [@form.plainHeader key="limit-user-links"/]
          [@form.plainHeader key="max-link-count"/]
        </tr>
      </thead>
      [@form.tableBody]
        [@form.tableRow dataAttributes={"tenant-id": "${identityProvider.tenantId}"}]
          [@form.dataCell]${properties.display(tenants(identityProvider.tenantId), "name")}[/@form.dataCell]
          [@form.dataCell]${identityProvider.tenantId}[/@form.dataCell]
          [@form.dataCell][@control.checkbox name="identityProvider.tenantConfiguration[${identityProvider.tenantId}].limitUserLinkCount.enabled" value="true" uncheckedValue="false" labelKey="empty" tooltip=message.inline('{tooltip}identityProvider.tenantConfiguration.limitUserLinkCount.enabled') includeFormRow=false/][/@form.dataCell]
          [@form.dataCell][@control.text name="identityProvider.tenantConfiguration[${identityProvider.tenantId}].limitUserLinkCount.maximumLinks" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="empty" tooltip=message.inline('{tooltip}identityProvider.tenantConfiguration.limitUserLinkCount.maximumLinks') includeFormRow=false/][/@form.dataCell]
        [/@form.tableRow]
      [/@form.tableBody]
    [/@form.dataTable]
  [/@form.inputFieldSet]
[#else]
  [@form.inputFieldSet legendKey="idp-tenant-settings" descKey="{description}idp-tenant-settings"]
    [@form.dataTable id="idp-tenant-config-table" dataAttributes={"id": "idp-tenant-config-table", "template": "idp-tenant-config-row-template", "add-button": "idp-tenant-config-add-button", "default-max-count": "${defaultIdentityProviderTenantConfiguration.limitUserLinkCount.maximumLinks}", "no-results": "${message.inline('no-search-results')}"}]
      <thead>
        [@form.tableRow disableHover=true]
          [@form.plainHeader key="name"/]
          [@form.plainHeader key="id"/]
          [@form.plainHeader key="limit-user-links"/]
          [@form.plainHeader key="max-link-count"/]
          [@form.actionHeader/]
        [/@form.tableRow]
      </thead>
      [@form.tableBody]
        [@form.tableRow class="empty-row"]
          [@form.dataCell colspan=5][@message.print key="no-ip-tenant-configuration"/][/@form.dataCell]
        [/@form.tableRow]
      [#list identityProvider.tenantConfiguration as tenantId, tenantConfiguragion]
          [@form.tableRow dataAttributes={"tenant-id": "${tenantId}"}]
            [@form.dataCell]${properties.display(tenants(tenantId), "name")}[/@form.dataCell]
            [@form.dataCell]${tenantId}[/@form.dataCell]
            [@form.dataCell][@control.checkbox name="identityProvider.tenantConfiguration[${tenantId}].limitUserLinkCount.enabled" value="true" uncheckedValue="false" labelKey="empty" tooltip=message.inline('{tooltip}identityProvider.tenantConfiguration.limitUserLinkCount.enabled') includeFormRow=false/][/@form.dataCell]
            [@form.dataCell][@control.text name="identityProvider.tenantConfiguration[${tenantId}].limitUserLinkCount.maximumLinks" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="empty" tooltip=message.inline('{tooltip}identityProvider.tenantConfiguration.limitUserLinkCount.maximumLinks') includeFormRow=false/][/@form.dataCell]
            [@form.actionCell]
              [@button.linkWithText href="#" textKey="delete" style="warning" class="delete-button"/]
            [/@form.actionCell]
          [/@form.tableRow]
      [/#list]
      [/@form.tableBody]

    <script type="text/x-template" id="idp-tenant-config-row-template">
      [@form.tableRow]
        [@form.dataCell]
          <div class="relative">
            [@controls.text name="" placeholder="Search" class="tenant-search" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false"/]
          </div>
          <input type="hidden" class="tenant-search-hidden"/>
        [/@form.dataCell]
        [@form.dataCell]&ndash;[/@form.dataCell]
        [@form.dataCell cssClasses="icon"]
          <input type="hidden" name="__cb_identityProvider.tenantConfiguration[].limitUserLinkCount.enabled" value="false">
          [@wrappers.tooltip id="identityProvider_tenantConfiguration[]_limitUserLinkCount_enabled-tooltip" text="${message.inline('{tooltip}identityProvider.tenantConfiguration.limitUserLinkCount.enabled')}"/]
          <div popovertarget="identityProvider_tenantConfiguration[]_limitUserLinkCount_enabled-tooltip">[@controls.toggle id="identityProvider_tenantConfiguration[]_limitUserLinkCount_enabled" value="true" /]</div>
        [/@form.dataCell]
        [@form.dataCell][@controls.text name="identityProvider.tenantConfiguration[].limitUserLinkCount.maximumLinks" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" /][/@form.dataCell]
        [@form.actionCell][@button.linkWithText href="#" textKey="delete" style="warning" class="delete-button"/][/@form.actionCell]
      [/@form.tableRow]
    </script>
    [/@form.dataTable]
  [/@form.inputFieldSet]
  <div class="mt-6">
    [@button.iconLinkWithText href="#" color="blue" id="idp-tenant-config-add-button" icon="plus-circle" textKey="{button}add-tenant-configuration"/]
  </div>
[/#if]

[/#macro]

[#macro appleFields identityProvider action]
  [@control.checkbox name="identityProvider.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.enabled')/]
  <div id="apple-enabled-settings" class="mt-3">
    [@form.inputFieldSet]
      [#if action=="edit"]
        [@control.hidden name="identityProviderId"/]
        [@control.text disabled=true name="identityProviderId" tooltip=message.inline('{tooltip}readOnly')/]
        [@control.hidden name="identityProvider.source"/]
        [@control.text disabled=true name="identityProvider.source" tooltip=message.inline('{tooltip}readOnly')/]
      [#else]
        [@control.text name="identityProviderId" tooltip=message.inline('{tooltip}id')/]
        [@control.text name="identityProvider.source" tooltip=message.inline('{tooltip}identityProvider.source')/]
      [/#if]
      [#if identityProvider.tenantId?has_content]
        [@control.text name="" labelKey="tenant" value=helpers.tenantName(identityProvider.tenantId) autocapitalize="none" autocomplete="off" autocorrect="off" disabled=true tooltip=function.message('{tooltip}readOnly')/]
      [/#if]
      [@control.text name="identityProvider.name" autocapitalize="on" autocomplete="on" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}displayOnly')/]
      [@control.text name="identityProvider.bundleId" autocapitalize="off" autocomplete="off" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.bundleId')/]
      [@control.text name="identityProvider.servicesId" autocapitalize="off" autocomplete="off" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.servicesId')/]
      [@control.text name="identityProvider.teamId" autocapitalize="on" autocomplete="on" autocorrect="on" required=true tooltip=message.inline('{tooltip}identityProvider.teamId')/]
      [@control.text name="identityProvider.buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" placeholder=message.inline('{placeholder}appleButtonText') tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
      [@control.text name="identityProvider.scope" autocapitalize="off" autocomplete="on" autocorrect="on" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.scope')/]
      [@control.select name="identityProvider.keyId" items=appleSigningKeys![] valueExpr="id" textExpr="name" headerValue="" headerL10n="select-apple-private-key" labelKey="identityProvider.signingKeyId" required=true tooltip=message.inline('{tooltip}identityProvider.signingKeyId')/]
      [@control.select name="identityProvider.linkingStrategy" items=linkingStrategies wideTooltip=function.message('{tooltip}identityProvider.linkingStrategy') disabled=(action=="edit" && identityProvider.enabled)/]
      [@control.select items=lambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" name="identityProvider.lambdaConfiguration.reconcileId" tooltip=message.inline('{tooltip}identityProvider.lambdaConfiguration.reconcileId')/]
      [@control.checkbox name="identityProvider.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.debug')/]
    [/@form.inputFieldSet]

     [@controls.tabsPanel id="idp-tabs" keys=["applications", "tenants"] ; key]
       [#if key == "applications"]
         [@socialAppConfig identityProvider=identityProvider showLegend=false; id, active]
           [@form.inputFieldSet ]
             [#if active]
               [@control.text name="identityProvider.applicationConfiguration[${id}].bundleId" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.bundleId" tooltip=message.inline('{tooltip}identityProvider.bundleId')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].servicesId" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.servicesId" tooltip=message.inline('{tooltip}identityProvider.servicesId')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].teamId" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.teamId" tooltip=message.inline('{tooltip}identityProvider.teamId')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].buttonText" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.buttonText" tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].scope" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.scope" tooltip=message.inline('{tooltip}identityProvider.scope')/]
               [@control.select name="identityProvider.applicationConfiguration[${id}].keyId" items=appleSigningKeys![] valueExpr="id" textExpr="name" headerValue="" headerL10n="not-specified-use-default" labelKey="identityProvider.signingKeyId" tooltip=message.inline('{tooltip}identityProvider.signingKeyId')/]
             [#else]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].bundleId" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].servicesId" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].teamId" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].buttonText" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].scope" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].keyId" /]
             [/#if]
           [/@form.inputFieldSet]
         [/@socialAppConfig]
       [#elseif key == "tenants"]
         [@socialTenantConfig identityProvider=identityProvider/]
       [/#if]
     [/@controls.tabsPanel]

  </div>
[/#macro]

[#macro hyprFields identityProvider action]
  [@form.paragraph class="mb-3"]
    [@message.print key="hypr-link"/]
    [@form.link href="https://www.hypr.com/fusionauth-passwordless-mfa/" target="_blank"]https://www.hypr.com/fusionauth-passwordless-mfa/[/@form.link]
  [/@form.paragraph]
  [@control.checkbox name="identityProvider.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.enabled')/]
  <div id="hypr-enabled-settings" class="mt-3">
    [@form.inputFieldSet]
      [#if action=="edit"]
        [@control.hidden name="identityProviderId"/]
        [@control.text disabled=true name="identityProviderId" tooltip=message.inline('{tooltip}readOnly')/]
        [@control.hidden name="identityProvider.source"/]
        [@control.text disabled=true name="identityProvider.source" tooltip=message.inline('{tooltip}readOnly')/]
      [#else]
        [@control.text name="identityProviderId" tooltip=message.inline('{tooltip}id')/]
        [@control.text name="identityProvider.source" tooltip=message.inline('{tooltip}identityProvider.source')/]
      [/#if]
      [#if identityProvider.tenantId?has_content]
        [@control.text name="" labelKey="tenant" value=helpers.tenantName(identityProvider.tenantId) autocapitalize="none" autocomplete="off" autocorrect="off" disabled=true tooltip=function.message('{tooltip}readOnly')/]
      [/#if]
      [@control.text name="identityProvider.name" autocapitalize="on" autocomplete="on" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}displayOnly')/]
      [@control.text name="identityProvider.relyingPartyApplicationId" autocapitalize="off" autocomplete="off" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.relyingPartyApplicationId')/]
      [@control.text name="identityProvider.relyingPartyURL" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.relyingPartyURL')/]
      [@control.checkbox name="identityProvider.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.debug')/]
      [@control.select items=lambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" name="identityProvider.lambdaConfiguration.reconcileId" tooltip=message.inline('{tooltip}identityProvider.lambdaConfiguration.reconcileId')/]
    [/@form.inputFieldSet]

     [@controls.tabsPanel id="idp-tabs" keys=["applications"] ; key]
       [#if key == "applications"]
         [@socialAppConfig identityProvider=identityProvider showLegend=false; id, active]
           [@form.inputFieldSet ]
             [#if active]
               [@control.text name="identityProvider.applicationConfiguration[${id}].relyingPartyApplicationId" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.relyingPartyApplicationId" tooltip=message.inline('{tooltip}identityProvider.relyingPartyApplicationId')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].relyingPartyURL" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.relyingPartyURL" tooltip=message.inline('{tooltip}identityProvider.relyingPartyURL')/]
             [#else]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].relyingPartyApplicationId" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].relyingPartyURL" /]
             [/#if]
           [/@form.inputFieldSet]
         [/@socialAppConfig]
       [/#if]
     [/@controls.tabsPanel]

  </div>
[/#macro]

[#macro googleFields identityProvider action]

  [@control.checkbox name="identityProvider.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.enabled')/]
  <div id="google-enabled-settings" class="mt-3">
    [@form.inputFieldSet]
      [#if action=="edit"]
        [@control.hidden name="identityProviderId"/]
        [@control.text disabled=true name="identityProviderId" tooltip=message.inline('{tooltip}readOnly')/]
        [@control.hidden name="identityProvider.source"/]
        [@control.text disabled=true name="identityProvider.source" tooltip=message.inline('{tooltip}readOnly')/]
      [#else]
        [@control.text name="identityProviderId" tooltip=message.inline('{tooltip}id')/]
        [@control.text name="identityProvider.source" tooltip=message.inline('{tooltip}identityProvider.source')/]
      [/#if]
      [#if identityProvider.tenantId?has_content]
        [@control.text name="" labelKey="tenant" value=helpers.tenantName(identityProvider.tenantId) autocapitalize="none" autocomplete="off" autocorrect="off" disabled=true tooltip=function.message('{tooltip}readOnly')/]
      [/#if]
      [@control.text name="identityProvider.name" autocapitalize="on" autocomplete="on" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}displayOnly')/]
      [@control.text name="identityProvider.client_id" autocapitalize="off" autocomplete="off" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.client_id')/]
      [@control.text name="identityProvider.client_secret" autocapitalize="off" autocomplete="off" autocorrect="off" required=true spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.client_secret')/]
      [@control.select name="identityProvider.loginMethod" items=loginMethods![] tooltip=function.message('{tooltip}identityProvider.loginMethod') data_slide_open="google-redirect-settings" data_slide_open_value="UseRedirect"/]

      <div id="google-redirect-settings" class="slide-open [#if identityProvider.loginMethod == "UseRedirect"]open[#else]hidden[/#if]">
        [@form.inputFieldSet ]
          [@control.text name="identityProvider.buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" placeholder=message.inline('{placeholder}googleButtonText') tooltip=message.inline('{tooltip}identityProvider.googleButtonText')/]
          [@control.text name="identityProvider.scope" autocapitalize="off" autocomplete="on" autocorrect="on" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.googleScope')/]
        [/@form.inputFieldSet]
      </div>

      [@control.select name="identityProvider.linkingStrategy" items=linkingStrategies wideTooltip=function.message('{tooltip}identityProvider.linkingStrategy') disabled=(action=="edit" && identityProvider.enabled)/]
      [@control.select items=lambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" name="identityProvider.lambdaConfiguration.reconcileId" tooltip=message.inline('{tooltip}identityProvider.lambdaConfiguration.reconcileId')/]
      [@control.checkbox name="identityProvider.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.debug')/]
    [/@form.inputFieldSet]

    [@controls.tabsPanel id="idp-tabs" keys=["applications", "tenants", "options"] ; key]
      [#if key == "applications"]
        [@socialAppConfig identityProvider=identityProvider showLegend=false; id, active]
          [@form.inputFieldSet ]
            [#if active]
              [@control.text name="identityProvider.applicationConfiguration[${id}].client_id" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.client_id" tooltip=message.inline('{tooltip}identityProvider.client_id')/]
              [@control.text name="identityProvider.applicationConfiguration[${id}].client_secret" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.client_secret" tooltip=message.inline('{tooltip}identityProvider.client_secret')/]
              [@control.select name="identityProvider.applicationConfiguration[${id}].loginMethod" items=loginMethods![] labelKey="identityProvider.loginMethod" tooltip=function.message('{tooltip}identityProvider.loginMethod') headerL10n="not-specified-use-default" headerValue=""  data_slide_open="google-redirect-settings-${id}" data_slide_open_value="UseRedirect"/]
              <div id="google-redirect-settings-${id}" class="slide-open [#if (identityProvider.applicationConfiguration[id].loginMethod)!'' == "UseRedirect"]open[#else]hidden[/#if]">
                [@form.inputFieldSet]
                  [@control.text name="identityProvider.applicationConfiguration[${id}].buttonText" labelKey="identityProvider.loginMethod" autocapitalize="on" autocomplete="on" autocorrect="on" labelKey="identityProvider.buttonText" tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
                  [@control.text name="identityProvider.applicationConfiguration[${id}].scope" autocapitalize="off" autocomplete="on" autocorrect="on" spellcheck="false" labelKey="identityProvider.scope" tooltip=message.inline('{tooltip}identityProvider.scope')/]
                [/@form.inputFieldSet]
              </div>
              [#-- Not currently showing a TextEditor / CodeMirror here because we could have 1000's of applications. If we want to use that widget here,--]
              [#-- we will want to lazily initialize this widget when the user expands the override. We should convert the app config to the way we built out the tenant config.--]
              [@control.textarea name="identityProvider.applicationConfiguration[${id}].properties.api" labelKey="identityProvider.properties.api" class="textarea resize vertical" wideTooltip=message.inline('{tooltip}identityProvider.properties.api') /]
              [@control.textarea name="identityProvider.applicationConfiguration[${id}].properties.button" labelKey="identityProvider.properties.button" class="textarea resize vertical" wideTooltip=message.inline('{tooltip}identityProvider.properties.button')/]
            [#else]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].client_id" /]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].client_secret" /]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].buttonText" /]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].scope" /]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].loginMethod" /]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].properties.api" /]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].properties.button" /]
            [/#if]
          [/@form.inputFieldSet]
        [/@socialAppConfig]
      [#elseif key == "tenants"]
        [@socialTenantConfig identityProvider=identityProvider/]
      [#elseif key == "options"]
       [@form.inputFieldSet]
         <div class="form-row mb-0">
           [@control.textarea name="identityProvider.properties.api" wideTooltip=message.inline('{tooltip}identityProvider.properties.api') includeFormRow=false/]
         </div>
         <div class="form-row mb-[15px]">
           <label></label>
           <div class="d-inline-block">[@form.paragraph][@message.print key="{description}google.properties.api"/][/@form.paragraph]</div>
         </div>
         <div class="form-row mb-0">
           [@control.textarea name="identityProvider.properties.button" wideTooltip=message.inline('{tooltip}identityProvider.properties.button') includeFormRow=false/]
         </div>
         <div class="form-row mb-[15px]">
           <label></label>
           <div class="d-inline-block">[@form.paragraph][@message.print key="{description}google.properties.button"/][/@form.paragraph]</div>
         </div>
       [/@form.inputFieldSet]
      [/#if]
    [/@controls.tabsPanel]
  </div>
[/#macro]

[#macro linkedInFields identityProvider action]

  [@control.checkbox name="identityProvider.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.enabled')/]
  <div id="linkedin-enabled-settings" class="mt-3">

    [@form.inputFieldSet]
      [#if action=="edit"]
        [@control.hidden name="identityProviderId"/]
        [@control.text disabled=true name="identityProviderId" tooltip=message.inline('{tooltip}readOnly')/]
        [@control.hidden name="identityProvider.source"/]
        [@control.text disabled=true name="identityProvider.source" tooltip=message.inline('{tooltip}readOnly')/]
      [#else]
        [@control.text name="identityProviderId" tooltip=message.inline('{tooltip}id')/]
        [@control.text name="identityProvider.source" tooltip=message.inline('{tooltip}identityProvider.source')/]
      [/#if]
      [#if identityProvider.tenantId?has_content]
        [@control.text name="" labelKey="tenant" value=helpers.tenantName(identityProvider.tenantId) autocapitalize="none" autocomplete="off" autocorrect="off" disabled=true tooltip=function.message('{tooltip}readOnly')/]
      [/#if]
      [@control.text name="identityProvider.name" autocapitalize="on" autocomplete="on" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}displayOnly')/]
      [@control.text name="identityProvider.client_id" autocapitalize="off" autocomplete="off" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.client_id')/]
      [@control.text name="identityProvider.client_secret" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.client_secret') required=true/]
      [@control.text name="identityProvider.buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" placeholder=message.inline('{placeholder}linkedInButtonText') tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
      [@control.text name="identityProvider.scope" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.scope')/]
      [@control.select name="identityProvider.linkingStrategy" items=linkingStrategies wideTooltip=function.message('{tooltip}identityProvider.linkingStrategy') disabled=(action=="edit" && identityProvider.enabled)/]
      [@control.select items=lambdas valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" name="identityProvider.lambdaConfiguration.reconcileId" tooltip=message.inline('{tooltip}identityProvider.lambdaConfiguration.reconcileId')/]
      [@control.checkbox name="identityProvider.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.debug')/]
    [/@form.inputFieldSet]

    [@controls.tabsPanel id="idp-tabs" keys=["applications", "tenants"] ; key]
      [#if key == "applications"]
        [@socialAppConfig identityProvider=identityProvider showLegend=false; id, active]
          [@form.inputFieldSet ]
            [#if active]
              [@control.text name="identityProvider.applicationConfiguration[${id}].client_id" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey='identityProvider.client_id' tooltip=message.inline('{tooltip}identityProvider.client_id')/]
              [@control.text name="identityProvider.applicationConfiguration[${id}].client_secret" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey='identityProvider.client_secret' tooltip=message.inline('{tooltip}identityProvider.client_secret')/]
              [@control.text name="identityProvider.applicationConfiguration[${id}].buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" labelKey='identityProvider.buttonText' placeholder=message.inline('{placeholder}openIdButtonText') tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
              [@control.text name="identityProvider.applicationConfiguration[${id}].scope" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey='identityProvider.scope' tooltip=message.inline('{tooltip}identityProvider.scope')/]
            [#else]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].client_id" /]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].client_secret"/]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].buttonText" /]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].scope" /]
            [/#if]
          [/@form.inputFieldSet]
        [/@socialAppConfig]
      [#elseif key == "tenants"]
        [@socialTenantConfig identityProvider=identityProvider/]
      [/#if]
    [/@controls.tabsPanel]

  </div>
[/#macro]

[#macro twitterFields identityProvider action]

  [@control.checkbox name="identityProvider.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.enabled')/]
  <div id="twitter-enabled-settings" class="mt-3">
    [@form.inputFieldSet]
      [#if action=="edit"]
        [@control.hidden name="identityProviderId"/]
        [@control.text disabled=true name="identityProviderId" tooltip=message.inline('{tooltip}readOnly')/]
        [@control.hidden name="identityProvider.source"/]
        [@control.text disabled=true name="identityProvider.source" tooltip=message.inline('{tooltip}readOnly')/]
      [#else]
        [@control.text name="identityProviderId" tooltip=message.inline('{tooltip}id')/]
        [@control.text name="identityProvider.source" tooltip=message.inline('{tooltip}identityProvider.source')/]
      [/#if]
      [#if identityProvider.tenantId?has_content]
        [@control.text name="" labelKey="tenant" value=helpers.tenantName(identityProvider.tenantId) autocapitalize="none" autocomplete="off" autocorrect="off" disabled=true tooltip=function.message('{tooltip}readOnly')/]
      [/#if]
      [@control.text name="identityProvider.name" autocapitalize="on" autocomplete="on" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}displayOnly')/]
      [@control.text name="identityProvider.consumerKey" autofocus="autofocus" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.consumerKey')/]
      [@control.text name="identityProvider.consumerSecret" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.consumerSecret')/]
      [@control.text name="identityProvider.buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" placeholder=message.inline('{placeholder}twitterButtonText')  tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
      [@control.select name="identityProvider.linkingStrategy" items=linkingStrategies wideTooltip=function.message('{tooltip}identityProvider.linkingStrategy') disabled=(action=="edit" && identityProvider.enabled)/]
      [@control.select items=lambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" name="identityProvider.lambdaConfiguration.reconcileId" tooltip=message.inline('{tooltip}identityProvider.lambdaConfiguration.reconcileId')/]
      [@control.checkbox name="identityProvider.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.debug')/]
    [/@form.inputFieldSet]

     [@controls.tabsPanel id="idp-tabs" keys=["applications", "tenants"] ; key]
       [#if key == "applications"]
         [@socialAppConfig identityProvider=identityProvider showLegend=false; id, active]
           [@form.inputFieldSet ]
             [#if active]
               [@control.text name="identityProvider.applicationConfiguration[${id}].consumerKey" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey='identityProvider.consumerKey' tooltip=message.inline('{tooltip}identityProvider.consumerKey')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].consumerSecret" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey='identityProvider.consumerSecret' tooltip=message.inline('{tooltip}identityProvider.consumerSecret')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" labelKey='identityProvider.buttonText' placeholder=message.inline('{placeholder}twitterButtonText')  tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
             [#else]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].consumerKey" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].consumerSecret" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].buttonText" /]
             [/#if]
           [/@form.inputFieldSet]
         [/@socialAppConfig]
       [#elseif key == "tenants"]
         [@socialTenantConfig identityProvider=identityProvider/]
       [/#if]
     [/@controls.tabsPanel]

  </div>
[/#macro]

[#macro facebookFields identityProvider action]
  [@control.checkbox name="identityProvider.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.enabled')/]
  <div id="facebook-enabled-settings" class="mt-3">
    [@form.inputFieldSet]
      [#if action=="edit"]
        [@control.hidden name="identityProviderId"/]
        [@control.text disabled=true name="identityProviderId" tooltip=message.inline('{tooltip}readOnly')/]
        [@control.hidden name="identityProvider.source"/]
        [@control.text disabled=true name="identityProvider.source" tooltip=message.inline('{tooltip}readOnly')/]
      [#else]
        [@control.text name="identityProviderId" tooltip=message.inline('{tooltip}id')/]
        [@control.text name="identityProvider.source" tooltip=message.inline('{tooltip}identityProvider.source')/]
      [/#if]
      [#if identityProvider.tenantId?has_content]
        [@control.text name="" labelKey="tenant" value=helpers.tenantName(identityProvider.tenantId) autocapitalize="none" autocomplete="off" autocorrect="off" disabled=true tooltip=function.message('{tooltip}readOnly')/]
      [/#if]
      [@control.text name="identityProvider.name" autocapitalize="on" autocomplete="on" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}displayOnly')/]
      [@control.text name="identityProvider.appId" autocapitalize="off" autocomplete="off" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.appId')/]
      [@control.text name="identityProvider.client_secret" labelKey="identityProvider.appSecret" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.client_secret')/]
      [@control.text name="identityProvider.buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" placeholder=message.inline('{placeholder}facebookButtonText')  tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
      [@control.text name="identityProvider.fields" autocapitalize="off" autocomplete="off" autocorrect="off"  spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.fields')/]
      [@control.select name="identityProvider.loginMethod" items=loginMethods![] tooltip=function.message('{tooltip}identityProvider.loginMethod')/]
      [@control.text name="identityProvider.permissions" autocapitalize="off" autocomplete="off" autocorrect="off"  spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.permissions')/]
      [@control.select name="identityProvider.linkingStrategy" items=linkingStrategies wideTooltip=function.message('{tooltip}identityProvider.linkingStrategy') disabled=(action=="edit" && identityProvider.enabled)/]
      [@control.select items=lambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" name="identityProvider.lambdaConfiguration.reconcileId" tooltip=message.inline('{tooltip}identityProvider.lambdaConfiguration.reconcileId')/]
      [@control.checkbox name="identityProvider.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.debug')/]
    [/@form.inputFieldSet]

    [@controls.tabsPanel id="idp-tabs" keys=["applications", "tenants"] ; key]
      [#if key == "applications"]
        [@socialAppConfig identityProvider=identityProvider showLegend=false; id, active]
          [@form.inputFieldSet ]
            [#if active]
              [@control.text name="identityProvider.applicationConfiguration[${id}].appId" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey='identityProvider.appId' tooltip=message.inline('{tooltip}identityProvider.appId')/]
              [@control.text name="identityProvider.applicationConfiguration[${id}].client_secret" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey='identityProvider.client_secret' tooltip=message.inline('{tooltip}identityProvider.client_secret')/]
              [@control.text name="identityProvider.applicationConfiguration[${id}].buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" labelKey='identityProvider.buttonText' placeholder=message.inline('{placeholder}facebookButtonText')  tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
              [@control.text name="identityProvider.applicationConfiguration[${id}].fields" autocapitalize="off" autocomplete="off" autocorrect="off"  spellcheck="false" labelKey='identityProvider.fields' tooltip=message.inline('{tooltip}identityProvider.fields')/]
              [@control.text name="identityProvider.applicationConfiguration[${id}].permissions" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey='identityProvider.permissions' tooltip=message.inline('{tooltip}identityProvider.permissions')/]
              [@control.select name="identityProvider.applicationConfiguration[${id}].loginMethod" items=loginMethods![] labelKey="identityProvider.loginMethod" tooltip=function.message('{tooltip}identityProvider.loginMethod') headerL10n="not-specified-use-default" headerValue=""/]
            [#else]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].appId" /]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].buttonText" /]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].client_secret" /]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].fields" /]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].permissions" /]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].loginMethod" /]
            [/#if]
          [/@form.inputFieldSet]
        [/@socialAppConfig]
      [#elseif key == "tenants"]
        [@socialTenantConfig identityProvider=identityProvider/]
      [/#if]
    [/@controls.tabsPanel]
  </div>
[/#macro]

[#macro nintendoFields identityProvider action]

  [@control.checkbox name="identityProvider.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.enabled')/]
  <div id="nintendo-enabled-settings" class="mt-3">
    [@form.inputFieldSet]
      [#if action=="edit"]
        [@control.hidden name="identityProviderId"/]
        [@control.text disabled=true name="identityProviderId" tooltip=message.inline('{tooltip}readOnly')/]
        [@control.hidden name="identityProvider.source"/]
        [@control.text disabled=true name="identityProvider.source" tooltip=message.inline('{tooltip}readOnly')/]
      [#else]
        [@control.text name="identityProviderId" tooltip=message.inline('{tooltip}id')/]
        [@control.text name="identityProvider.source" tooltip=message.inline('{tooltip}identityProvider.source')/]
      [/#if]
      [#if identityProvider.tenantId?has_content]
        [@control.text name="" labelKey="tenant" value=helpers.tenantName(identityProvider.tenantId) autocapitalize="none" autocomplete="off" autocorrect="off" disabled=true tooltip=function.message('{tooltip}readOnly')/]
      [/#if]
      [@control.text name="identityProvider.name" autocapitalize="on" autocomplete="on" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}displayOnly')/]
      [@control.text name="identityProvider.client_id" autocapitalize="off" autocomplete="off" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.client_id')/]
      [@control.text name="identityProvider.client_secret" autocapitalize="off" autocomplete="off" autocorrect="off" required=true spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.client_secret')/]
      [@control.text name="identityProvider.buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" placeholder=message.inline('{placeholder}nintendoButtonText') tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
      [@control.text name="identityProvider.scope" autocapitalize="off" autocomplete="on" autocorrect="on" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.scope')/]
      [@control.select name="identityProvider.linkingStrategy" items=linkingStrategies wideTooltip=function.message('{tooltip}identityProvider.linkingStrategy') disabled=(action=="edit" && identityProvider.enabled)/]
      [@control.select items=lambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" name="identityProvider.lambdaConfiguration.reconcileId" tooltip=message.inline('{tooltip}identityProvider.lambdaConfiguration.reconcileId')/]
      [@control.checkbox name="identityProvider.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.debug')/]
    [/@form.inputFieldSet]

     [@controls.tabsPanel id="idp-tabs" keys=["applications", "tenants", "options"] ; key]
       [#if key == "applications"]
         [@socialAppConfig identityProvider=identityProvider showLegend=false; id, active]
           [@form.inputFieldSet ]
             [#if active]
               [@control.text name="identityProvider.applicationConfiguration[${id}].client_id" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.client_id" tooltip=message.inline('{tooltip}identityProvider.client_id')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].client_secret" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.client_secret" tooltip=message.inline('{tooltip}identityProvider.client_secret')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" labelKey="identityProvider.buttonText" tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].scope" autocapitalize="off" autocomplete="on" autocorrect="on" spellcheck="false" labelKey="identityProvider.scope" tooltip=message.inline('{tooltip}identityProvider.scope')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].uniqueIdClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.uniqueIdClaim" tooltip=message.inline('{tooltip}identityProvider.uniqueIdClaim')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].emailClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.emailClaim" tooltip=message.inline('{tooltip}identityProvider.emailClaim')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].usernameClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.usernameClaim" tooltip=message.inline('{tooltip}identityProvider.usernameClaim')/]
            [#else]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].client_id" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].client_secret" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].buttonText" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].scope" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].uniqueIdClaim" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].emailClaim" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].usernameClaim" /]
             [/#if]
           [/@form.inputFieldSet]
         [/@socialAppConfig]
       [#elseif key == "tenants"]
         [@socialTenantConfig identityProvider=identityProvider/]
       [#elseif key == "options"]
         [@form.inputFieldSet]
           [@control.text name="identityProvider.uniqueIdClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.uniqueIdClaim')/]
           [@control.text name="identityProvider.emailClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.emailClaim')/]
           [@control.text name="identityProvider.usernameClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.usernameClaim')/]
         [/@form.inputFieldSet]
       [/#if]
     [/@controls.tabsPanel]

  </div>
[/#macro]

[#macro openIdFields identityProvider domains action]

  [@control.checkbox name="identityProvider.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.enabled')/]
  <div id="openid-enabled-settings" class="mt-3">
    [@form.inputFieldSet]
      [#if action=="edit"]
        [@control.hidden name="identityProviderId"/]
        [@control.text disabled=true name="identityProviderId" tooltip=message.inline('{tooltip}readOnly')/]
        [@control.hidden name="identityProvider.source"/]
        [@control.text disabled=true name="identityProvider.source" tooltip=message.inline('{tooltip}readOnly')/]
      [#else]
        [@control.text name="identityProviderId" tooltip=message.inline('{tooltip}id')/]
        [@control.text name="identityProvider.source" tooltip=message.inline('{tooltip}identityProvider.source')/]
      [/#if]
      [#if identityProvider.tenantId?has_content]
        [@control.text name="" labelKey="tenant" value=helpers.tenantName(identityProvider.tenantId) autocapitalize="none" autocomplete="off" autocorrect="off" disabled=true tooltip=function.message('{tooltip}readOnly')/]
      [/#if]
      [@control.text name="identityProvider.name" autocapitalize="on" autocomplete="on" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}displayOnly')/]
      [@control.text name="identityProvider.oauth2.client_id" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.oauth2.client_id')/]

      [@control.select items=clientAuthenticationMethods name="identityProvider.oauth2.clientAuthenticationMethod"  wideTooltip=function.message('{tooltip}identityProvider.oauth2.clientAuthenticationMethod')/]
      <div id="openid-client-secret" class="slide-open [#if identityProvider.oauth2.clientAuthenticationMethod != 'none']open[#else]hidden[/#if]">
        [@control.text name="identityProvider.oauth2.client_secret" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.client_secret') required=true/]
      </div>

      [#assign useOpenIdDiscovery = identityProvider.oauth2.issuer?has_content/]
      [@control.checkbox name="useOpenIdDiscovery" value="true" uncheckedValue="false" checked=useOpenIdDiscovery labelKey="discover-endpoints" data_slide_open="issuer-configuration" data_slide_closed="issuer-endpoint-configuration" tooltip=message.inline('{tooltip}useOpenIdDiscovery')/]
      <div id="issuer-configuration" class="slide-open [#if useOpenIdDiscovery]open[#else]hidden[/#if]">
        [@control.text name="identityProvider.oauth2.issuer" autocapitalize="off" autocomplete="off" autocorrect="off" required=true spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.issuer')/]
      </div>

    [/@form.inputFieldSet]
    <div id="issuer-endpoint-configuration" class="slide-open [#if !useOpenIdDiscovery]open[#else]hidden[/#if] my-3">
      [@form.inputFieldSet]
        [@control.text name="identityProvider.oauth2.authorization_endpoint" autocapitalize="off" autocomplete="off" autocorrect="off" required=true spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.authorization_endpoint')/]
        [@control.text name="identityProvider.oauth2.token_endpoint" autocapitalize="off" autocomplete="off" autocorrect="off" required=true spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.token_endpoint')/]
        [@control.text name="identityProvider.oauth2.userinfo_endpoint" autocapitalize="off" autocomplete="off" autocorrect="off" required=true spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.userinfo_endpoint')/]
      [/@form.inputFieldSet]
    </div>

    [@form.inputFieldSet]
      [@control.text name="identityProvider.buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" placeholder=message.inline('{placeholder}openIdButtonText') tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
      [@control.text name="identityProvider.buttonImageURL" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.buttonImageURL')/]
      [@control.text name="identityProvider.oauth2.scope" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.scope')/]
      [@control.select name="identityProvider.linkingStrategy" items=linkingStrategies wideTooltip=function.message('{tooltip}identityProvider.linkingStrategy') disabled=(action=="edit" && identityProvider.enabled)/]
      [@control.select items=lambdas valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" name="identityProvider.lambdaConfiguration.reconcileId" tooltip=message.inline('{tooltip}identityProvider.lambdaConfiguration.reconcileId')/]
      [@control.checkbox name="identityProvider.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.debug')/]
    [/@form.inputFieldSet]

     [@controls.tabsPanel id="idp-tabs" keys=["applications", "tenants", "domains", "options"] ; key]
       [#if key == "applications"]
         [@socialAppConfig identityProvider=identityProvider showLegend=false; id, active]
           [@form.inputFieldSet ]
             [#if active]
               [@control.text name="identityProvider.applicationConfiguration[${id}].oauth2.client_id" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey='identityProvider.oauth2.client_id' tooltip=message.inline('{tooltip}identityProvider.oauth2.client_id')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].oauth2.client_secret" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey='identityProvider.oauth2.client_secret' tooltip=message.inline('{tooltip}identityProvider.oauth2.client_secret')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" labelKey='identityProvider.buttonText' placeholder=message.inline('{placeholder}openIdButtonText') tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].buttonImageURL" autocapitalize="on" autocomplete="on" autocorrect="on" spellcheck="false" labelKey='identityProvider.buttonImageURL' tooltip=message.inline('{tooltip}identityProvider.buttonImageURL')/]
               [@control.text name="identityProvider.applicationConfiguration[${id}].oauth2.scope" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey='identityProvider.oauth2.scope' tooltip=message.inline('{tooltip}identityProvider.oauth2.scope')/]
             [#else]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].oauth2.client_id" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].oauth2.client_secret"/]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].buttonText" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].buttonImageURL" /]
               [@control.hidden name="identityProvider.applicationConfiguration[${id}].oauth2.scope" /]
             [/#if]
           [/@form.inputFieldSet]
         [/@socialAppConfig]
       [#elseif key == "tenants"]
         [@socialTenantConfig identityProvider=identityProvider/]
       [#elseif key == "domains"]
        <div class="mb-6">
        [@form.paragraph]
          [@message.print key="{description}domains"/]
        [/@form.paragraph]
        </div>
         [@form.inputFieldSet]
           [@control.textarea name="domains" labelKey="empty"/]
         [/@form.inputFieldSet]
       [#elseif key == "options"]
         <div class="mb-3">
         [@form.inputFieldSet]
           [#-- POST handling --]
           [@control.checkbox name="identityProvider.postRequest" value="true" uncheckedValue="false" tooltip=message.inline('{tooltip}identityProvider.postRequest')/]
         [/@form.inputFieldSet]
         </div>
         [@form.inputFieldSet]
           [@control.text name="identityProvider.oauth2.uniqueIdClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.uniqueIdClaim')/]
           [@control.text name="identityProvider.oauth2.emailClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.emailClaim')/]
           [@control.text name="identityProvider.oauth2.emailVerifiedClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.emailVerifiedClaim')/]
           [@control.text name="identityProvider.oauth2.usernameClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.oauth2.usernameClaim')/]
         [/@form.inputFieldSet]
       [/#if]
     [/@controls.tabsPanel]

  </div>
[/#macro]

[#macro samlv2Fields identityProvider domains action]

  [@control.checkbox name="identityProvider.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.enabled')/]
  <div id="samlv2-enabled-settings" class="mt-3">
    [@form.inputFieldSet]
      [#if action=="edit"]
        [@control.hidden name="identityProviderId"/]
        [@control.text disabled=true name="identityProviderId" tooltip=message.inline('{tooltip}readOnly')/]
        [@control.hidden name="identityProvider.source"/]
        [@control.text disabled=true name="identityProvider.source" tooltip=message.inline('{tooltip}readOnly')/]
      [#else]
        [@control.text name="identityProviderId" tooltip=message.inline('{tooltip}id')/]
        [@control.text name="identityProvider.source" tooltip=message.inline('{tooltip}identityProvider.source')/]
      [/#if]
      [#if identityProvider.tenantId?has_content]
        [@control.text name="" labelKey="tenant" value=helpers.tenantName(identityProvider.tenantId) autocapitalize="none" autocomplete="off" autocorrect="off" disabled=true tooltip=function.message('{tooltip}readOnly')/]
      [/#if]
      [@control.text name="identityProvider.name" autocapitalize="on" autocomplete="on" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}displayOnly')/]
      [@control.text name="identityProvider.idpEndpoint" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.idpEndpoint')/]
      [@control.text name="identityProvider.issuer" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" required=false tooltip=message.inline('{tooltip}identityProvider.issuer')/]
      [@control.select name="identityProvider.nameIdFormat" labelKey="identityProvider.nameIdFormat" items={'urn:oasis:names:tc:SAML:2.0:nameid-format:persistent':'Persistent [urn:oasis:names:tc:SAML:2.0:nameid-format:persistent]', 'urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress':'Email [urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress]','':message.inline('other')}  tooltip=message.inline('{tooltip}identityProvider.nameIdFormat') data_slide_open="saml-nameid-format" data_slide_open_value=""/]
      [#local otherValue = identityProvider.nameIdFormat != 'urn:oasis:names:tc:SAML:2.0:nameid-format:persistent' && identityProvider.nameIdFormat != 'urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress' /]
      <div id="saml-nameid-format" class="slide-open[#if otherValue] open[#else] hidden[/#if]">
        [@control.text name="otherNameIdFormat" labelKey="value" /]
      </div>

      <div class="mt-4 space-y-4">
        <div>
            [@wrappers.controlLabel id="identityProvider-samlv2-verificationKeyIds" includeFor=false tooltipKey="{tooltip}saml-verification-keys"]
                [@message.print key="identityProvider.verificationKeyIds"/]
            [/@wrappers.controlLabel]
          <input class="hidden" name="identityProvider.keyId" value="${identityProvider.keyId!''}"/>
          [@message.showFieldErrors fieldName="identityProvider.keyId"/]
            [#-- Surface both the required-key error (base field) and any per-key errors (indexed entries) next to the key selector. --]
            [@helpers.indexedErrors field="identityProvider.verificationKeyIds"/]
          [@form.dataTable id="saml-verification-key-table" sortable=false roundedBorders=true tableClasses="mt-3"]
            <thead>
              <tr>
                  [@componentTemplates.verificationKeyWithDefaultsTableHeader keyColumnHeaderKey="verification-key"/]
              </tr>
            </thead>
            <tbody id="saml-verification-key-table-body" data-jwt-signing-key-table-body="saml-verification">
              [#list samlv2VerificationKeys![] as key]
                  [@componentTemplates.verificationKeyStaticRow
                  key=key
                  isDefault=(key.id == identityProvider.keyId!'')
                  hasDefaults=true /]
              [/#list]
              [@form.tableRow class="add-row"]
                [@form.dataCell]
                  [@controls.autocomplete
                    id="samlv2VerificationKeyIds"
                    placeholder=message.inline("select-verification-key")
                    href="/ajax/identity-provider/key/search?type=Samlv2ResponseVerification"
                    queryParam="name" /]
                [/@form.dataCell]
                  [@form.dataCell cssClasses="text-center"]
                      [@controls.radioButton id="saml-signing-key-set-default"/]
                [/@form.dataCell]
                [@form.dataCell]
                    [@controls.linkButton text=message.inline("add") id="saml-key-add-button"/]
                [/@form.dataCell]
              [/@form.tableRow]
            </tbody>
          [/@form.dataTable]
            [@componentTemplates.verificationKeyRowTemplate
            templateId="saml-verification-key-row-template"
            hasDefaults=true
            /]
        </div>
      </div>
      [@control.text name="identityProvider.buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" placeholder=message.inline('{placeholder}openIdButtonText') tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
      [@control.text name="identityProvider.buttonImageURL" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.buttonImageURL')/]

      [@control.checkbox name="identityProvider.idpInitiatedConfiguration.enabled" value="true" uncheckedValue="false" tooltip=message.inline('{tooltip}identityProvider.idpInitiatedConfiguration.enabled') data_slide_open="saml-idp-initiated-support"/]
      <div id="saml-idp-initiated-support" class="slide-open [#if identityProvider.idpInitiatedConfiguration.enabled]open[#else]hidden[/#if]">
        [@form.paragraph][@message.print key="{description}samlv2-idp-initiated"/][/@form.paragraph]
        [@layout.slideDrawer key="{tell-me-more}samlv2-idp-initiated" sliderTarget="samlv2-idp-initiated-long-description" spoiler=true spoilerStorageKey="io.fusionauth.idp.samlv2IdPInitiatedWarning"]
          [@form.paragraph class="mt-3"][@message.print key="{description}samlv2-idp-initiated-long"/][/@form.paragraph]
        [/@layout.slideDrawer]
        [@control.text name="identityProvider.idpInitiatedConfiguration.issuer" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.expectedIssuer')/]
      </div>

      [@control.select name="identityProvider.linkingStrategy" items=linkingStrategies wideTooltip=function.message('{tooltip}identityProvider.linkingStrategy') disabled=(action=="edit" && identityProvider.enabled)/]
      [@control.select items=lambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" name="identityProvider.lambdaConfiguration.reconcileId" tooltip=message.inline('{tooltip}identityProvider.lambdaConfiguration.reconcileId')/]
      [@control.checkbox name="identityProvider.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.debug')/]
    [/@form.inputFieldSet]

    [@controls.tabsPanel id="idp-tabs" keys=["applications", "tenants", "options", "managed-domains"] ; key]
      [#if key == "applications"]
        [@socialAppConfig identityProvider=identityProvider showLegend=false idpInitiatedEnabled=identityProvider.idpInitiatedConfiguration.enabled; id, active]
          [@form.inputFieldSet ]
            [#if active]
              [@control.text name="identityProvider.applicationConfiguration[${id}].buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" labelKey='identityProvider.buttonText' placeholder=message.inline('{placeholder}samlv2ButtonText') tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
              [@control.text name="identityProvider.applicationConfiguration[${id}].buttonImageURL" autocapitalize="on" autocomplete="on" autocorrect="on" spellcheck="false" labelKey='identityProvider.buttonImageURL' tooltip=message.inline('{tooltip}identityProvider.buttonImageURL')/]
            [#else]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].buttonText" /]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].buttonImageURL" /]
            [/#if]
          [/@form.inputFieldSet]
        [/@socialAppConfig]
      [#elseif key == "tenants"]
        [@socialTenantConfig identityProvider=identityProvider/]
      [#elseif key == "options"]
      [@form.inputFieldSet]
       [@control.text name="identityProvider.uniqueIdClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.uniqueIdClaim')/]
       [@control.checkbox name="identityProvider.useNameIdForEmail" value="true" uncheckedValue="false" tooltip=message.inline('{tooltip}identityProvider.useNameIdForEmail') data_slide_open="saml-email-claim" /]
       <div id="saml-email-claim" class="slide-open [#if !identityProvider.useNameIdForEmail]open[#else]hidden[/#if]">
         [@control.text name="identityProvider.emailClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.emailClaim')/]
       </div>
       [@control.text name="identityProvider.usernameClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.usernameClaim')/]

        [#-- POST handling --]
        [@control.checkbox name="identityProvider.postRequest" value="true" uncheckedValue="false" tooltip=message.inline('{tooltip}identityProvider.postRequest') data_slide_open="saml-request-signing-canonicalization" data_slide_closed="saml-http-redirect-bindings"/]

        [#-- Signed requests --]
        [@control.checkbox name="identityProvider.signRequest" value="true" uncheckedValue="false" tooltip=message.inline('{tooltip}identityProvider.signRequest') data_slide_open="saml-request-signing-key"/]
        <div id="saml-request-signing-key" class="slide-open [#if identityProvider.signRequest]open[#else]hidden[/#if]">
          [@control.select items=requestSigningKeys name="identityProvider.requestSigningKeyId" textExpr="name" valueExpr="id" headerValue="" headerL10n="select-samlv2-request-signing-key" required=true tooltip=message.inline('{tooltip}identityProvider.requestSigningKeyId')/]

          [#-- This will slide open if the signing div is open. Otherwise, it should remain hidden --]
          <div id="saml-request-signing-canonicalization" class="slide-open [#if identityProvider.postRequest]open[#else]hidden[/#if]">
            [@control.select items=c14nMethods name="identityProvider.xmlSignatureC14nMethod" tooltip=message.inline('{tooltip}identityProvider.xmlSignatureC14nMethod')/]
          </div>
        </div>

        [#-- Hint configuration. These only apply to HTTP redirect bindings --]
        <div id="saml-http-redirect-bindings" class="slide-open [#if !identityProvider.postRequest]open[#else]hidden[/#if]">
          [@form.inputFieldSet]
          [@control.checkbox name="identityProvider.loginHintConfiguration.enabled" value="true" uncheckedValue="false" tooltip=message.inline('{tooltip}identityProvider.loginHintConfiguration.enabled') data_slide_open="saml-login-hint-config"/]
          <div id="saml-login-hint-config" class="slide-open [#if identityProvider.loginHintConfiguration.enabled]open[/#if]">
            [@control.text name="identityProvider.loginHintConfiguration.parameterName" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.loginHintConfiguration.parameterName')/]
          </div>
          [/@form.inputFieldSet]
        </div>
        [@control.select id="destinationAssertionPolicies" data_slide_open="saml-alternate-destination-assertion-config" data_slide_open_value="AllowAlternates" class="select no-wrap" name="identityProvider.assertionConfiguration.destination.policy" items=destinationAssertionPolicies wideTooltip=message.inline('{tooltip}identityProvider.assertionConfiguration.destination.policy') /]
        <div id="saml-alternate-destination-assertion-config" class="slide-open ${(identityProvider.assertionConfiguration.destination.policy == "AllowAlternates")?then('open', '')}">
          [@control.select id="alternateDestinations" items=identityProvider.assertionConfiguration.destination.alternates multiple=true name="identityProvider.assertionConfiguration.destination.alternates" class="select no-wrap" labelKey="identityProvider.assertionConfiguration.destination.alternates"  tooltip=function.message('{tooltip}identityProvider.assertionConfiguration.destination.alternates') data_alternate_destination_add_label=function.message('{widget-add-label}identityProvider.assertionConfiguration.destination.alternates')/]
        </div>

        [#-- Assertion encryption --]
        [@control.checkbox name="identityProvider.assertionDecryptionConfiguration.enabled" value="true" uncheckedValue="false" tooltip=message.inline('{tooltip}identityProvider.assertionDecryptionConfiguration.enabled') data_slide_open="saml-assertion-decryption"/]

        <div id="saml-assertion-decryption" class="slide-open [#if identityProvider.assertionDecryptionConfiguration.enabled]open[#else]hidden[/#if]" >
          [@control.select items=decryptionKeys![] name="identityProvider.assertionDecryptionConfiguration.keyTransportDecryptionKeyId" valueExpr="id" textExpr="name" headerValue="" headerL10n="select-samlv2-decryption-key" required=true tooltip=message.inline('{tooltip}identityProvider.assertionDecryptionConfiguration.keyTransportDecryptionKeyId')/]
        </div>
      [/@form.inputFieldSet]
      [#elseif key == "managed-domains"]
        <div class="mb-6">
          [@form.paragraph]
            [@message.print key="{description}domains"/]
          [/@form.paragraph]
        </div>
        [@form.inputFieldSet]
          [@control.textarea name="domains" labelKey="empty"/]
        [/@form.inputFieldSet]
      [/#if]
    [/@controls.tabsPanel]

  </div>
[/#macro]

[#macro samlv2IdPInitiatedFields identityProvider domains action]
  [@form.paragraph][@message.print key="{description}samlv2-idp-initiated"/][/@form.paragraph]

  [@layout.slideDrawer key="{tell-me-more}samlv2-idp-initiated" sliderTarget="samlv2-idp-initiated-long-description" spoiler=true spoilerStorageKey="io.fusionauth.idp.samlv2IdPInitiatedWarning"]
    [@form.paragraph class="mt-3"][@message.print key="{description}samlv2-idp-initiated-long"/][/@form.paragraph]
  [/@layout.slideDrawer]


  [@control.checkbox name="identityProvider.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.enabled')/]
  <div id="samlv2-enabled-settings" class="mt-3">
    [@form.inputFieldSet]
      [#if action=="edit"]
        [@control.hidden name="identityProviderId"/]
        [@control.text disabled=true name="identityProviderId" tooltip=message.inline('{tooltip}readOnly')/]
        [@control.hidden name="identityProvider.source"/]
        [@control.text disabled=true name="identityProvider.source" tooltip=message.inline('{tooltip}readOnly')/]
      [#else]
        [@control.text name="identityProviderId" tooltip=message.inline('{tooltip}id')/]
        [@control.text name="identityProvider.source" tooltip=message.inline('{tooltip}identityProvider.source')/]
      [/#if]
      [#if identityProvider.tenantId?has_content]
        [@control.text name="" labelKey="tenant" value=helpers.tenantName(identityProvider.tenantId) autocapitalize="none" autocomplete="off" autocorrect="off" disabled=true tooltip=function.message('{tooltip}readOnly')/]
      [/#if]
      [@control.text name="identityProvider.name" autocapitalize="on" autocomplete="on" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}displayOnly')/]
      [@control.text name="identityProvider.issuer" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.issuer')/]
      <div class="mt-4 space-y-4">
        <div>
            [@wrappers.controlLabel id="identityProvider-samlv2IdPInitiated-verificationKeyIds" includeFor=false tooltipKey="{tooltip}saml-verification-keys"]
                [@message.print key="identityProvider.verificationKeyIds"/]
            [/@wrappers.controlLabel]
          <input class="hidden" name="identityProvider.keyId" value="${identityProvider.keyId!''}"/>
          [@message.showFieldErrors fieldName="identityProvider.keyId"/]
            [#-- Surface both the required-key error (base field) and any per-key errors (indexed entries) next to the key selector. --]
            [@helpers.indexedErrors field="identityProvider.verificationKeyIds"/]
          [@form.dataTable id="saml-verification-key-table" sortable=false roundedBorders=true tableClasses="mt-3"]
            <thead>
              <tr>
                  [@componentTemplates.verificationKeyWithDefaultsTableHeader keyColumnHeaderKey="verification-key"/]
              </tr>
            </thead>
            <tbody id="saml-verification-key-table-body" data-jwt-signing-key-table-body="saml-verification">
              [#list samlv2VerificationKeys![] as key]
                  [@componentTemplates.verificationKeyStaticRow
                  key=key
                  hasDefaults=true
                  isDefault=(key.id == identityProvider.keyId!'')
                  /]
              [/#list]
              [@form.tableRow class="add-row"]
                [@form.dataCell]
                  [@controls.autocomplete
                    id="samlv2VerificationKeyIds"
                    placeholder=message.inline("select-verification-key")
                    href="/ajax/identity-provider/key/search?type=Samlv2ResponseVerification"
                    queryParam="name"
                    value="" displayValue=""]
                  [/@controls.autocomplete]
                [/@form.dataCell]
                  [@form.dataCell cssClasses="text-center"]
                      [@controls.radioButton id="saml-signing-key-set-default"/]
                [/@form.dataCell]
                [@form.dataCell]
                    [@controls.linkButton text=message.inline("add") id="saml-key-add-button"/]
                [/@form.dataCell]
              [/@form.tableRow]
            </tbody>
          [/@form.dataTable]
            [@componentTemplates.verificationKeyRowTemplate
            templateId="saml-verification-key-row-template"
            hasDefaults=true
            /]
        </div>
      </div>
      [@control.select name="identityProvider.linkingStrategy" items=linkingStrategies wideTooltip=function.message('{tooltip}identityProvider.linkingStrategy') disabled=(action=="edit" && identityProvider.enabled)/]
      [@control.select items=lambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" name="identityProvider.lambdaConfiguration.reconcileId" tooltip=message.inline('{tooltip}identityProvider.lambdaConfiguration.reconcileId')/]
      [@control.checkbox name="identityProvider.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.debug')/]
    [/@form.inputFieldSet]

    [@controls.tabsPanel id="idp-tabs" keys=["applications", "tenants", "options"] ; key]
      [#if key == "applications"]
        [@form.paragraph class="mb-3"][@message.print key="{description}samlv2-idp-initiated-applications-cimd"/][/@form.paragraph]
        [@socialAppConfig identityProvider=identityProvider showOverride=false showLegend=false idpInitiatedEnabled=true; id, active/]
      [#elseif key == "tenants"]
        [@socialTenantConfig identityProvider=identityProvider/]
      [#elseif key == "options"]
        [@form.inputFieldSet]
          [@control.text name="identityProvider.uniqueIdClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.uniqueIdClaim')/]
          [@control.checkbox name="identityProvider.useNameIdForEmail" value="true" uncheckedValue="false" tooltip=message.inline('{tooltip}identityProvider.useNameIdForEmail') data_slide_open="saml-email-claim"/]
          [@control.text name="identityProvider.emailClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.emailClaim')/]
          [@control.text name="identityProvider.usernameClaim" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.usernameClaim')/]

          [@control.checkbox name="identityProvider.assertionDecryptionConfiguration.enabled" value="true" uncheckedValue="false" tooltip=message.inline('{tooltip}identityProvider.assertionDecryptionConfiguration.enabled') data_slide_open="saml-assertion-decryption"/]
          <div id="saml-assertion-decryption" class="slide-open [#if identityProvider.assertionDecryptionConfiguration.enabled]open[#else]hidden[/#if]" >
            [@control.select items=decryptionKeys![] name="identityProvider.assertionDecryptionConfiguration.keyTransportDecryptionKeyId" valueExpr="id" textExpr="name" headerValue="" headerL10n="select-samlv2-decryption-key" required=true tooltip=message.inline('{tooltip}identityProvider.assertionDecryptionConfiguration.keyTransportDecryptionKeyId')/]
          </div>
        [/@form.inputFieldSet]
      [/#if]
    [/@controls.tabsPanel]
  </div>
[/#macro]

[#macro baseOauthFields identityProvider action oauthName]
  <div class="mb-4">[@form.paragraph][@message.print key="{description}${oauthName}-settings"/][/@form.paragraph]</div>
  [@control.checkbox name="identityProvider.enabled" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.enabled')/]
  <div id="${oauthName}-enabled-settings" class="mt-3">
    [@form.inputFieldSet]
      [#if action=="edit"]
        [@control.hidden name="identityProviderId"/]
        [@control.text disabled=true name="identityProviderId" tooltip=message.inline('{tooltip}readOnly')/]
        [@control.hidden name="identityProvider.source"/]
        [@control.text disabled=true name="identityProvider.source" tooltip=message.inline('{tooltip}readOnly')/]
      [#else]
        [@control.text name="identityProviderId" tooltip=message.inline('{tooltip}id')/]
        [@control.text name="identityProvider.source" tooltip=message.inline('{tooltip}identityProvider.source')/]
      [/#if]
      [#if identityProvider.tenantId?has_content]
        [@control.text name="" labelKey="tenant" value=helpers.tenantName(identityProvider.tenantId) autocapitalize="none" autocomplete="off" autocorrect="off" disabled=true tooltip=function.message('{tooltip}readOnly')/]
      [/#if]
      [@control.text name="identityProvider.name" autocapitalize="on" autocomplete="on" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}displayOnly')/]
      [@control.text name="identityProvider.client_id" autocapitalize="off" autocomplete="off" autocorrect="off" autofocus="autofocus" spellcheck="false" required=true tooltip=message.inline('{tooltip}identityProvider.client_id')/]
      [#if oauthName == "steam"]
        [@control.select name="identityProvider.apiMode" items=steamAPIModes![] tooltip=message.inline('{tooltip}identityProvider.apiMode')/]
        [@control.text name="identityProvider.webAPIKey" autocapitalize="off" autocomplete="off" autocorrect="off" required=true spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.webAPIKey')/]
      [#else]
        [@control.text name="identityProvider.client_secret" autocapitalize="off" autocomplete="off" autocorrect="off" required=true spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.client_secret')/]
      [/#if]
      [@control.text name="identityProvider.buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" placeholder=message.inline('{placeholder}${oauthName}ButtonText') tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
      [#if oauthName != "steam"]
      [@control.text name="identityProvider.scope" autocapitalize="off" autocomplete="on" autocorrect="on" spellcheck="false" tooltip=message.inline('{tooltip}identityProvider.scope')/]
      [/#if]
      [@control.select name="identityProvider.linkingStrategy" items=linkingStrategies wideTooltip=function.message('{tooltip}identityProvider.linkingStrategy') disabled=(action=="edit" && identityProvider.enabled)/]
      [@control.select items=lambdas![] valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" name="identityProvider.lambdaConfiguration.reconcileId" tooltip=message.inline('{tooltip}identityProvider.lambdaConfiguration.reconcileId')/]
      [@control.checkbox name="identityProvider.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}identityProvider.debug')/]
    [/@form.inputFieldSet]

    [@controls.tabsPanel id="idp-tabs" keys=["applications", "tenants"] ; key]
      [#if key == "applications"]
        [@socialAppConfig identityProvider=identityProvider showLegend=false; id, active]
          [@form.inputFieldSet ]
            [#if active]
              [@control.text name="identityProvider.applicationConfiguration[${id}].client_id" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.client_id" tooltip=message.inline('{tooltip}identityProvider.client_id')/]
              [#if oauthName=="steam"]
                [@control.select name="identityProvider.applicationConfiguration[${id}].apiMode" headerValue="" headerL10n="not-specified-use-default"  labelKey="identityProvider.apiMode" items=steamAPIModes![] tooltip=message.inline('{tooltip}identityProvider.apiMode')/]
                [@control.text name="identityProvider.applicationConfiguration[${id}].webAPIKey" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.webAPIKey" tooltip=message.inline('{tooltip}identityProvider.webAPIKey')/]
              [#else]
                [@control.text name="identityProvider.applicationConfiguration[${id}].client_secret" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" labelKey="identityProvider.client_secret" tooltip=message.inline('{tooltip}identityProvider.client_secret')/]
              [/#if]
              [@control.text name="identityProvider.applicationConfiguration[${id}].buttonText" autocapitalize="on" autocomplete="on" autocorrect="on" labelKey="identityProvider.buttonText" tooltip=message.inline('{tooltip}identityProvider.buttonText')/]
              [#if oauthName != "steam"]
              [@control.text name="identityProvider.applicationConfiguration[${id}].scope" autocapitalize="off" autocomplete="on" autocorrect="on" spellcheck="false" labelKey="identityProvider.scope" tooltip=message.inline('{tooltip}identityProvider.scope')/]
              [/#if]
            [#else]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].client_id" /]
              [#if oauthName=="steam"]
                [@control.hidden name="identityProvider.applicationConfiguration[${id}].webAPIKey" /]
              [#else]
                [@control.hidden name="identityProvider.applicationConfiguration[${id}].client_secret" /]
              [/#if]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].buttonText" /]
              [#if oauthName != "steam"]
              [@control.hidden name="identityProvider.applicationConfiguration[${id}].scope" /]
              [/#if]
              [#if identityProvider.loginMethod??]
                [@control.hidden name="identityProvider.applicationConfiguration[${id}].loginMethod" /]
              [/#if]
            [/#if]
          [/@form.inputFieldSet]
        [/@socialAppConfig]
      [#elseif key == "tenants"]
        [@socialTenantConfig identityProvider=identityProvider/]
      [/#if]
    [/@controls.tabsPanel]

  </div>
[/#macro]

[#macro identityProviderFields identityProvider action domains=""]
  [@control.hidden name="identityProvider.tenantId"/]
  [@control.hidden name="type"/]

  [#switch type!""]
    [#case "Apple"]
      [@appleFields identityProvider=identityProvider action=action/]
      [#break]
    [#case "EpicGames"]
      [@baseOauthFields identityProvider=identityProvider action=action oauthName="epicgames"/]
      [#break]
    [#case "Facebook"]
      [@facebookFields identityProvider=identityProvider action=action/]
      [#break]
    [#case "Google"]
      [@googleFields identityProvider=identityProvider action=action/]
      [#break]
    [#case "HYPR"]
      [@hyprFields identityProvider=identityProvider action=action/]
      [#break]
    [#case "LinkedIn"]
      [@linkedInFields identityProvider=identityProvider action=action/]
      [#break]
    [#case "Nintendo"]
      [@nintendoFields identityProvider=identityProvider action=action/]
      [#break]
    [#case "OpenIDConnect"]
      [@openIdFields identityProvider=identityProvider domains=domains action=action/]
      [#break]
    [#case "SAMLv2"]
      [@samlv2Fields identityProvider=identityProvider domains=domains action=action/]
      [#break]
    [#case "SAMLv2IdPInitiated"]
      [@samlv2IdPInitiatedFields identityProvider=identityProvider domains=domains action=action/]
      [#break]
    [#case "SonyPSN"]
      [@baseOauthFields identityProvider=identityProvider action=action oauthName="sonypsn"/]
      [#break]
    [#case "Steam"]
      [@baseOauthFields identityProvider=identityProvider action=action oauthName="steam"/]
      [#break]
    [#case "Twitch"]
      [@baseOauthFields identityProvider=identityProvider action=action oauthName="twitch"/]
      [#break]
    [#case "Twitter"]
      [@twitterFields identityProvider=identityProvider action=action/]
      [#break]
    [#case "Xbox"]
      [@baseOauthFields identityProvider=identityProvider action=action oauthName="xbox"/]
      [#break]
    [#default]
      [@externalJWTFields identityProvider=identityProvider domains=domains action=action/]
  [/#switch]
[/#macro]

[#macro identityProvidersTable]
  [@form.paginatedTable id="identity-providers-table"]
    <thead>
      [@form.sortableHeader property="name" messageKey="name"/]
      [@form.sortableHeader property="id" messageKey="id" cssClasses="hidden @4xl/listing:table-cell"/]
      [@form.sortableHeader property="source" messageKey="source" cssClasses="hidden @2xl/listing:table-cell"/]
      [#if tenants?size > 1]
        [@form.sortableHeader property="tenant" messageKey="tenant" cssClasses="hidden @lg/listing:table-cell"/]
      [/#if]
      [@form.sortableHeader property="enabled" messageKey="enabled"/]
      [@form.actionHeader/]
    </thead>
    [@form.tableBody]
      [#list results![] as provider]
        [@form.tableRow]
          [@form.dataCell cssClasses="break-word"]
            <div class="flex items-center">
              <img class="size-[30px] mr-2 relative align-middle" src="${request.contextPath}/images/identityProviders/${provider.type?lower_case}.svg" alt="${message.inline(provider.type)}">
              [#-- This is sort of a hack, but .id will call id() which returns a random UUID if we have not set one for the "branded" IdP
                   So if the id returned is equal to the actual, then this is "branded" so lookup the name from the resource bundle --]
              [#if provider.getType().id == provider.id]
                ${message.inlineOptional(provider.getType(), provider.getType())}
              [#else]
                ${properties.display(provider, "name")}
              [/#if]
            </div>
          [/@form.dataCell]
          [@form.dataCell content=properties.display(provider, "id") cssClasses="hidden @4xl/listing:table-cell"/]
          [@form.dataCell content=properties.display(provider, "source") cssClasses="hidden @2xl/listing:table-cell"/]
          [#if tenants?size > 1]
            [@form.dataCell cssClasses="hidden @lg/listing:table-cell"]${provider.tenantId?has_content?then(helpers.tenantName(provider.tenantId), "-")}[/@form.dataCell]
          [/#if]
          [@form.dataCell content=properties.display(provider, "enabled")/]
          [@form.actionCell]
            [@button.actionMenu]
              [@button.actionMenuSection]
                [@button.actionMenuItem href="/admin/identity-provider/edit/${provider.type}/${provider.id}" icon="edit" textKey="edit"/]
                [@button.actionMenuItem href="/ajax/identity-provider/view/${provider.id}" icon="search" textKey="view" ajaxView=true ajaxWideDialog=true resizeDialog=true/]
              [/@button.actionMenuSection]
              [@button.actionMenuSection]
                [@button.actionMenuItem href="/admin/identity-provider/delete/${provider.id}" icon="trash" textKey="delete"/]
              [/@button.actionMenuSection]
            [/@button.actionMenu]
          [/@form.actionCell]
        [/@form.tableRow]
      [#else]
        [#assign columns = (tenants?size > 1)?then(5, 4)/]
        [@form.tableRow]
          [@form.dataCell colspan=columns]
            [@message.print "no-results"/]
          [/@form.dataCell]
        [/@form.tableRow]
      [/#list]
    [/@form.tableBody]
  [/@form.paginatedTable]
[/#macro]

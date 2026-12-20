[#ftl/]
[#-- @ftlvariable name="results" type="java.util.List<io.fusionauth.domain.CimdDomain>" --]
[#-- @ftlvariable name="s" type="io.fusionauth.domain.search.CimdDomainSearchCriteria" --]

[#import "../../_components/controls.ftl" as controls/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/wrappers.ftl" as wrappers/]
[#import "../../_utils/admin-button.ftl" as button/]

[#-- The global OAuthScopeConsentMode messages are full sentences, too long for a table cell. --]
[#macro consentModeBadge consentMode]
  [#if consentMode == "RememberDecision"]
    <span class="inline-flex items-center gap-1 whitespace-nowrap rounded-md bg-white px-2 py-1 text-xs font-medium text-slate-600 ring-1 ring-slate-500/20 ring-inset">
      [@helpers.icon fileName="bell-slash" size=3.5/]
      ${message.inline('consent-mode-remember')}
    </span>
  [#else]
    <span class="inline-flex items-center gap-1 whitespace-nowrap rounded-md bg-teal-50 px-2 py-1 text-xs font-medium text-teal-700 ring-1 ring-teal-600/20 ring-inset">
      [@helpers.icon fileName="bell" size=3.5/]
      ${message.inline('consent-mode-always-prompt')}
    </span>
  [/#if]
[/#macro]

[#macro cimdDomainsTable]
  [@form.paginatedTable id="cimd-domain-table" dataType="cimd-domain"]
    <thead>
      <tr>
        [@form.staticHeader key="name"/]
        [@form.staticHeader key="cimdDomain.domain"/]
        [@form.staticHeader key="cimdDomain.consentMode" cssClasses="hidden @xl/listing:table-cell"/]
        [#if tenants?size > 1]
          [@form.staticHeader key="tenant" cssClasses="hidden @3xl/listing:table-cell"/]
        [/#if]
        [@form.staticHeader key="action"/]
      </tr>
    </thead>
    [@form.tableBody]
      [#if !(results![])?has_content]
        [@form.tableRow class="empty-row"]
          [@form.dataCell colspan=(tenants?size > 1)?then(5, 4)][@message.print key="no-results"/][/@form.dataCell]
        [/@form.tableRow]
      [#else]
        [#list results as cimdDomain]
          [@form.tableRow]
            [@form.dataCell]
              <div class="text-sm font-medium text-slate-900">${cimdDomain.name?esc?markup_string}</div>
              <div class="text-xs text-slate-500 font-mono">${cimdDomain.id}</div>
            [/@form.dataCell]
            [@form.dataCell]${cimdDomain.domain?esc?markup_string}[/@form.dataCell]
            [@form.dataCell cssClasses="hidden @xl/listing:table-cell"]
              [@consentModeBadge cimdDomain.consentMode/]
            [/@form.dataCell]
            [#if tenants?size > 1]
              [@form.dataCell content=(cimdDomain.tenantId?has_content?then(helpers.tenantName(cimdDomain.tenantId), "\x2013")) cssClasses="hidden @3xl/listing:table-cell"/]
            [/#if]
            [@form.actionCell]
              [@button.actionMenu]
                [@button.actionMenuSection]
                  [@button.actionMenuItem href="/admin/cimd-domain/edit?domainId=${cimdDomain.id}" icon="edit" textKey="edit"/]
                  [@button.actionMenuItem href="/admin/cimd-domain/manage-scopes?domainId=${cimdDomain.id}" icon="code" textKey="manage-scopes"/]
                  [@button.actionMenuItem href="/ajax/cimd-domain/view/${cimdDomain.id}" icon="search" textKey="view" ajaxView=true ajaxWideDialog=true resizeDialog=true/]
                [/@button.actionMenuSection]
                [@button.actionMenuSection]
                  [@button.actionMenuItem href="/admin/cimd-domain/delete/${cimdDomain.id}" icon="trash" textKey="delete"/]
                [/@button.actionMenuSection]
              [/@button.actionMenu]
            [/@form.actionCell]
          [/@form.tableRow]
        [/#list]
      [/#if]
    [/@form.tableBody]
  [/@form.paginatedTable]
[/#macro]

[#macro configurations action]
  [#-- @ftlvariable name="action" type="java.lang.String" --]
  [@controls.tabsPanel id="cimd-domain-configurations" keys=['general', 'scopes', 'lambdas'] ; key]
    [#if key == 'general']
      [@generalConfiguration action/]
    [#elseif key == 'scopes']
      [@scopesConfiguration action/]
    [#elseif key == 'lambdas']
      [@lambdasConfiguration/]
    [/#if]
  [/@controls.tabsPanel]
[/#macro]

[#macro generalConfiguration action]
  [#-- @ftlvariable name="action" type="java.lang.String" --]
  [#-- @ftlvariable name="domain" type="io.fusionauth.domain.CimdDomain" --]
  <p class="mt-0 mb-6 font-normal text-sm">
      [@message.print key="{description}general"/]
  </p>

  [@form.inputFieldSet legendKey="domain-configuration"]
    <div>
      [#if action == "add"]
        [@control.text name="domain.domain" autocapitalize="none" autocomplete="off" autocorrect="off" autofocus="autofocus" required=true tooltip=function.message('{tooltip}domain.domain')/]
      [#else]
        [@control.hidden name="domain.domain"/]
        [@control.text name="domain.domain" autocapitalize="none" autocomplete="off" autocorrect="off" disabled=true tooltip=function.message('{tooltip}domain.domain')/]
      [/#if]
      [@form.paragraph id="cimd-domain-open-mode-description" color="slate-500" class="mt-1"]
        [@message.print key="{description}domain.domain"/]
      [/@form.paragraph]
    </div>
  [/@form.inputFieldSet]

  [@form.inputFieldSet legendKey="oauth-settings"]
    [@control.select id="resourceUris" items=domain.authorizedResourceUris multiple=true name="domain.authorizedResourceUris" class="select no-wrap" tooltip=function.message('{tooltip}domain.authorizedResourceUris')/]
    [@control.checkbox name="domain.allowLocalhostRedirectUris" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}domain.allowLocalhostRedirectUris')/]
    [@control.checkbox name="domain.debug" value="true" uncheckedValue="false" tooltip=function.message('{tooltip}domain.debug')/]
  [/@form.inputFieldSet]

  [@form.inputFieldSet legendKey="cache-settings"]
    <div>
      [@control.text name="cimdDomain.minCacheTtlInSeconds" value="900" disabled=true title="${helpers.approximateFromSeconds(900)}" rightAddonText="${function.message('SECONDS')}" tooltip=function.message('{tooltip}domain.minCacheTtlInSeconds')/]
    </div>
    <div>
      [@control.text name="domain.maxCacheTtlInSeconds" title="${helpers.approximateFromSeconds(domain.maxCacheTtlInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}domain.maxCacheTtlInSeconds')/]
    </div>
    <div>
      [@control.text name="domain.gracePeriodInSeconds" title="${helpers.approximateFromSeconds(domain.gracePeriodInSeconds)}" rightAddonText="${function.message('SECONDS')}" required=true tooltip=function.message('{tooltip}domain.gracePeriodInSeconds')/]
      [@form.paragraph id="cimd-domain-grace-period-description" color="slate-500" class="mt-1"]
        [@message.print key="{description}domain.gracePeriodInSeconds"/]
      [/@form.paragraph]
    </div>
  [/@form.inputFieldSet]
[/#macro]

[#macro scopesConfiguration action]
  [#-- @ftlvariable name="action" type="java.lang.String" --]
  [#-- @ftlvariable name="consentModes" type="java.util.List<io.fusionauth.domain.oauth2.OAuthScopeConsentMode>" --]
  [#-- @ftlvariable name="domain" type="io.fusionauth.domain.CimdDomain" --]
  <p class="mt-0 mb-6 font-normal text-sm">
      [@message.print key="{description}scopes"/]
  </p>

  [@form.inputFieldSet gap="0" class="mb-3" legendKey="scope-settings"]
    [@control.select name="domain.consentMode" items=consentModes labelKey="domain.consentMode" tooltip=function.message('{tooltip}domain.consentMode')/]
  [/@form.inputFieldSet]

  <div class="form-row">
    <div class="flex gap-2">
      <span class="text-xs font-medium text-slate-900">[@message.print key="provided-scopes"/]</span>
      [@wrappers.tooltipIcon id="provided-scopes" tooltipKey="{tooltip}domain.providedScopePolicy"/]
    </div>

    [#assign scopeAddress][@message.print key="domain.providedScopePolicy.address"/][/#assign]
    [#assign scopeEmail][@message.print key="domain.providedScopePolicy.email"/][/#assign]
    [#assign scopePhone][@message.print key="domain.providedScopePolicy.phone"/][/#assign]
    [#assign scopeProfile][@message.print key="domain.providedScopePolicy.profile"/][/#assign]
    [#assign scopeOfflineAccess]
      <div class="flex gap-2 items-center">
        [@message.print key="domain.providedScopePolicy.offlineAccess"/]
        [@wrappers.tooltipIcon id="offline-access" tooltipKey="{tooltip}domain.offlineAccessScope"/]
      </div>
    [/#assign]
    [#assign alwaysEnabled][@message.print key="{description}scopes-always-enabled"/][/#assign]

    [#assign addressEnabled][@control.checkbox name="domain.providedScopePolicy.address.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
    [#assign addressRequired][@control.checkbox name="domain.providedScopePolicy.address.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
    [#assign emailEnabled][@control.checkbox name="domain.providedScopePolicy.email.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
    [#assign emailRequired][@control.checkbox name="domain.providedScopePolicy.email.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
    [#assign phoneEnabled][@control.checkbox name="domain.providedScopePolicy.phone.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
    [#assign phoneRequired][@control.checkbox name="domain.providedScopePolicy.phone.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
    [#assign profileEnabled][@control.checkbox name="domain.providedScopePolicy.profile.enabled" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]
    [#assign profileRequired][@control.checkbox name="domain.providedScopePolicy.profile.required" value="true" uncheckedValue="false" labelKey="empty" includeFormRow=false/][/#assign]

    [@form.dataTable dataType="scope" sortable=false tableClasses=""]
      [@form.tableBody]
        [@form.tableRow class="font-semibold border-b border-slate-300"]
          [@form.staticHeader key="scope" cssClasses="px-2 py-4 text-sm whitespace-normal text-slate-700 lg:w-full"/]
          [@form.staticHeader cssClasses="px-2"][@wrappers.controlLabel id="scope-policy-enabled" tooltipKey="{tooltip}domain.providedScopePolicy.enabled"][@message.print key="enabled"/][/@wrappers.controlLabel][/@form.staticHeader]
          [@form.staticHeader cssClasses="px-2"][@wrappers.controlLabel id="scope-policy-required" tooltipKey="{tooltip}domain.providedScopePolicy.required"][@message.print key="required"/][/@wrappers.controlLabel][/@form.staticHeader]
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
        [@form.tableRow]
          [@form.dataCell content=scopeOfflineAccess cssClasses="tight"/]
          [@form.dataCell content=alwaysEnabled colspan=2 cssClasses="tight"/]
        [/@form.tableRow]
      [/@form.tableBody]
    [/@form.dataTable]
    [#if action == "add"]
      [@form.paragraph color="slate-500" class="mt-2"]
        [@message.print key="{description}scopes-save-first"/]
      [/@form.paragraph]
    [/#if]
  </div>
[/#macro]

[#macro lambdasConfiguration]
  [#-- @ftlvariable name="jwtLambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]
  [#-- @ftlvariable name="registrationLambdas" type="java.util.List<io.fusionauth.domain.Lambda>" --]
  <p class="mt-0 mb-6 font-normal text-sm">
      [@message.print key="{description}lambdas"/]
  </p>

  [@form.inputFieldSet legendKey="registration-settings"]
    [@control.select name="domain.registrationLambdaId" items=registrationLambdas valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" tooltip=function.message('{tooltip}domain.registrationLambdaId')/]
  [/@form.inputFieldSet]

  [@form.inputFieldSet legendKey="jwt-settings"]
    [@control.select name="domain.jwtPopulateLambdaId" items=jwtLambdas valueExpr="id" textExpr="name" headerValue="" headerL10n="none-selected-lambda-disabled" tooltip=function.message('{tooltip}domain.jwtPopulateLambdaId')/]
  [/@form.inputFieldSet]
[/#macro]

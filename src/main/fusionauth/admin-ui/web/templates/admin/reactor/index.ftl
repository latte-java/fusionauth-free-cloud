[#ftl/]
[#setting url_escaping_charset='UTF-8'/]
[#setting number_format="#,###"]

[#-- @ftlvariable name="allowSubClaimOverride" type="boolean" --]
[#-- @ftlvariable name="breachedRequiringActionQueryString" type="java.lang.String" --]
[#-- @ftlvariable name="noInternet" type="boolean" --]
[#-- @ftlvariable name="metrics" type="io.fusionauth.domain.reactor.ReactorMetrics" --]
[#-- @ftlvariable name="status" type="io.fusionauth.domain.reactor.ReactorStatus" --]
[#-- @ftlvariable name="tenants" type="java.util.Map<java.util.UUID, io.fusionauth.domain.Tenant>" --]
[#-- @ftlvariable name="totalActionRequired" type="int" --]
[#-- @ftlvariable name="totalMFAChallenges" type="long" --]
[#-- @ftlvariable name="totalMFAFailed" type="long" --]
[#-- @ftlvariable name="totalMFASucceeded" type="long" --]
[#-- @ftlvariable name="totalPasswordsBreached" type="int" --]
[#-- @ftlvariable name="totalPasswordsChecked" type="int" --]

[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_components/controls.ftl" as controls /]
[#import "../../_utils/wrappers.ftl" as wrappers /]
[#import "../../_components/reactor.ftl" as components /]

[#-- Page-level unlicensed state --]
[@layout.html]
    [@layout.head]
      <script type="module" src="${request.contextPath}/js/entrypoints/admin/reactor/index.js?version=${version}"></script>
    [/@layout.head]
    [@layout.body]
        [@layout.pageHeader titleKey="page-title" includeSave=false includeCancel=false breadcrumbs={"/admin/reactor/": "reactor"} /]
        [@layout.main]
            [@panel.contentContainer]
              <fieldset class="space-y-3" data-relocate-tooltips>
                [#-- What your plan includes --]
                <div>
                  <div class="border-b border-slate-200 flex items-center justify-between pb-3">
                    <h2 class="text-lg font-semibold tracking-[-0.01em] text-slate-900">[@message.print key="plan-includes"/]</h2>
                    [#if status.licensed]
                      [@button.actionMenu title="${message.inline('actions')}"]
                        [@button.actionMenuSection]
                          [@button.actionMenuItem href="/ajax/reactor/regenerate-key?csrfToken=${csrfToken}" id="regenerate-key" textKey="regenerate-key" ajaxForm=true ajaxWideDialog=true/]
                        [/@button.actionMenuSection]
                        [@button.actionMenuSection]
                          [@button.actionMenuItem href="/admin/reactor/deactivate" id="deactivate-license" textKey="deactivate" class="text-rose-700 hover:text-rose-800 hover:bg-rose-50"/]
                        [/@button.actionMenuSection]
                      [/@button.actionMenu]
                    [/#if]
                  </div>
                  <div class="pt-6">
                    <div>
                      <h3 class="sr-only">[@message.print key="licensed"/]</h3>

                      [#-- Top banner, driven by reactor keys --]
                      [#if status.imfaWebhooks == "ACTIVE" && components._tdStatus == "ACTIVE"]
                        [#-- Enterprise with TD --]
                        [@components.banner rows=[
                          {
                            "testId": "enterprise-td-top-banner-1",
                            "messageKey": "enterprise-top-banner",
                            "links": ["#breached-password-dashboard", "#intelligent-mfa-dashboard"]
                        }] /]
                      [#elseif status.imfaWebhooks == "ACTIVE"]
                        [#-- Enterprise without TD --]
                          [@components.banner rows=[
                            {
                              "testId": "enterprise-no-td-top-banner-1",
                              "messageKey": "enterprise-no-td-banner-row1",
                              "links": ["#breached-password-dashboard", "#intelligent-mfa-dashboard"]
                            }, {
                              "testId": "enterprise-no-td-top-banner-2",
                              "messageKey": "enterprise-no-td-banner-row2",
                              "links": [message.inline('{link}account-support')]
                          }] /]
                      [#elseif components._isStarterPlan || ((status.breachedPasswordDetection == "ACTIVE" || status.breachedPasswordDetection == "DISCONNECTED") && !(status.licenseAttributes?has_content && (status.licenseAttributes["LicensedPlan"]!"") == PLAN_COMMUNITY))]
                        [#-- Starter plan, or breached active without advancedOAuthScopes and imfaWebhooks --]
                        [@components.banner rows=[
                          {
                            "testId": "starter-top-banner-1",
                            "messageKey": "starter-breached-banner-link",
                            "links": ["#breached-password-dashboard"]
                          }, {
                            "testId": "starter-top-banner-2",
                            "messageKey": "starter-imfa-banner-suffix",
                            "links": [message.inline('{link}pricing')]
                        }] /]
                      [#elseif status.licensed && (status.licenseAttributes?has_content && (status.licenseAttributes["LicensedPlan"]!"") == "Community")]
                        [#-- Community: licensed free key, no breached --]
                        [@components.banner rows=[
                          {
                            "testId": "community-top-banner-1",
                            "messageKey": "community-top-banner",
                            "links": ["#intelligent-mfa-dashboard", "#breached-password-dashboard", message.inline('{link}pricing')]
                          }]
                        /]
                      [#elseif !status.licensed]
                        [#-- Unlicensed --]
                        [@components.banner rows=[
                          {
                            "testId": "unlicensed-top-banner-1",
                            "messageKey": "community-license-prompt",
                            "links": [message.inline('{link}license-key')]
                          }, {
                            "testId": "unlicensed-top-banner-2",
                            "messageKey": "unlicensed-top-banner-row2",
                            "links": ["#intelligent-mfa-dashboard", "#breached-password-dashboard", message.inline('{link}pricing')]
                          }]
                        /]
                      [#else]
                        [#-- Licensed, but no plan-specific banner state matched: Enterprise upsell only --]
                        [@components.banner rows=[
                          {
                            "testId": "licensed-top-banner-1",
                            "messageKey": "starter-imfa-banner-suffix",
                            "links": [message.inline('{link}pricing')]
                          }]
                        /]
                      [/#if]

                    [#-- Plan name --]
                    [#assign _displayPlan = (status.licenseAttributes?has_content && status.licenseAttributes["LicensedPlan"]??)?then(status.licenseAttributes["LicensedPlan"], "")/]

                    <div class="flex items-center text-sm text-slate-700 mb-2">
                      <span class="font-semibold">[@message.print key="current-plan"/]</span>
                      [#if !status.licensed]
                        <svg class="shrink-0 ml-2 stroke-active-icon opacity-80" width="16" height="16" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M9 12.75 11.25 15 15 9.75M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z"/></svg>
                        <span class="ml-1">[@message.print key="community-unlicensed"/]</span>
                      [#elseif _displayPlan?has_content]
                        <svg class="shrink-0 ml-2 fill-active-icon opacity-80" width="16" height="16" viewBox="0 0 24 24"><path fill-rule="evenodd" d="M2.25 12c0-5.385 4.365-9.75 9.75-9.75s9.75 4.365 9.75 9.75-4.365 9.75-9.75 9.75S2.25 17.385 2.25 12Zm13.36-1.814a.75.75 0 1 0-1.22-.872l-3.236 4.53L9.53 12.22a.75.75 0 0 0-1.06 1.06l2.25 2.25a.75.75 0 0 0 1.14-.094l3.75-5.25Z" clip-rule="evenodd"/></svg>
                        <span class="ml-1">${_displayPlan}</span>
                      [#else]
                        <svg class="shrink-0 ml-2 fill-active-icon opacity-80" width="16" height="16" viewBox="0 0 24 24"><path fill-rule="evenodd" d="M2.25 12c0-5.385 4.365-9.75 9.75-9.75s9.75 4.365 9.75 9.75-4.365 9.75-9.75 9.75S2.25 17.385 2.25 12Zm13.36-1.814a.75.75 0 1 0-1.22-.872l-3.236 4.53L9.53 12.22a.75.75 0 0 0-1.06 1.06l2.25 2.25a.75.75 0 0 0 1.14-.094l3.75-5.25Z" clip-rule="evenodd"/></svg>
                        <span class="ml-1">[@message.print key="licensed-badge"/]</span>
                      [/#if]
                    </div>

                    [#-- Unlicensed: banner + license key input --]
                    [#if !status.licensed]
                      [@control.form action="${request.contextPath}/admin/reactor/activate" method="POST" class="full tight"]
                        <div class="mt-4">
                          <label for="activate-license" class="block text-sm font-semibold text-slate-700 mb-1">[@message.print key="licenseId"/]</label>
                          <div class="flex gap-3 items-start">
                            <div class="flex-1">
                              <input type="text" name="licenseId" id="activate-license" placeholder="${message.inline('license-key-placeholder')}" autocapitalize="none" autocomplete="off" autocorrect="off" autofocus="autofocus" required class="w-full rounded-md border px-3 py-2 text-sm text-slate-900 placeholder:text-slate-400 focus:ring-1 ${fieldMessages['licenseId']?has_content?then('border-danger focus:border-danger focus:ring-danger','border-slate-300 focus:border-indigo-500 focus:ring-indigo-500')}"/>
                              [@message.showFieldErrors fieldName="licenseId"/]
                            </div>
                            [@button.buttonWithText type="submit" textKey="activate" dataAttributes={"activating": "${message.inline('activating')}"}/]
                          </div>
                          [#assign getLicenseLink]
                            [@button.inlineLink href=message.inline('{link}license-key') target="_blank" class="text-sm text-indigo-500 hover:text-indigo-700 font-medium"][@message.print key="get-license-link"/][/@button.inlineLink]
                          [/#assign]
                          <p class="text-sm text-slate-500 mt-2">[@message.print key="no-license-key"/] [#noautoesc]${getLicenseLink?markup_string?trim}[/#noautoesc].</p>
                        </div>
                        <details class="group mt-4">
                          <summary class="text-sm text-indigo-500 hover:text-indigo-700 font-medium cursor-pointer list-none [&::-webkit-details-marker]:hidden">
                            <span class="inline-flex items-center gap-1">
                              <svg class="shrink-0 transition-transform duration-200 group-open:rotate-180" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="m19.5 8.25-7.5 7.5-7.5-7.5"/></svg>
                              [@message.print key="more-options"/]
                            </span>
                          </summary>
                          <div class="mt-3 pl-5">
                            [@controls.checkbox id="license-checkbox" name="" labelKey="haveAirGappedLicense" dataAttributes={"slide-open": "license-text"}/]
                            <div id="license-text" class="slide-open hidden flex flex-col gap-2 mt-2">
                              [@form.paragraph][@message.print key="{description}license"/][/@form.paragraph]
                              [@control.text name="license" autocapitalize="none" autocomplete="off" autocorrect="off" includeFormRow=true/]
                            </div>
                          </div>
                        </details>
                      [/@control.form]
                    [#else]
                      [#-- Licensed: show license type and expiration --]
                      [#if status.licenseAttributes?has_content && status.licenseAttributes["LicenseType"]??]
                        <div class="text-sm text-slate-700 mb-2 flex items-center gap-2">
                          <span class="font-semibold">[@message.print key="license-type-label"/]</span>
                          [#if status.licenseAttributes["LicenseType"] != "Production"]
                            <span class="text-slate-700">${status.licenseAttributes["LicenseType"]}</span> [@message.print key="license-type-non-production"/]
                          [#else]
                            <span class="text-slate-700">[@message.print key="license-type-production"/]</span>
                          [/#if]
                        </div>
                      [/#if]
                      [#if status.expiration??]
                        <div class="text-sm text-slate-700 mb-2 flex items-center gap-2">
                          <span class="font-semibold">[@message.print key="expires-label"/]</span> ${properties.display(status, "expiration")}
                        </div>
                      [/#if]
                    [/#if]

                    [#-- Instance ID (always shown) --]
                    <hr class="border-slate-200 my-4"/>
                    <div class="text-sm text-slate-700 mb-2 flex items-center gap-2">
                      <span class="font-semibold">[@message.print key="instance-id-label"/]</span>
                      <span class="text-slate-500 font-mono text-xs" id="instance-id-value">${instance.id}</span>
                      <button type="button" id="copy-instance-id" data-copy-target="instance-id-value" data-copied-text="${message.inline('copied-tooltip')}" aria-label="${message.inline('copy-tooltip')}"
                        class="group relative inline-flex items-center cursor-pointer px-1 py-0.5 rounded hover:bg-indigo-50">
                        <span class="copy-tip absolute bottom-full left-1/2 -translate-x-1/2 bg-slate-800 text-white text-xs px-2 py-1 rounded whitespace-nowrap mb-1 pointer-events-none hidden group-hover:block">[@message.print key="copy-tooltip"/]</span>
                        <svg class="shrink-0 stroke-subtle-icon group-hover:stroke-indigo-500" width="14" height="14" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M15.75 17.25v3.375c0 .621-.504 1.125-1.125 1.125h-9.75a1.125 1.125 0 0 1-1.125-1.125V7.875c0-.621.504-1.125 1.125-1.125H6.75a9.06 9.06 0 0 1 1.5.124m7.5 10.376h3.375c.621 0 1.125-.504 1.125-1.125V11.25c0-4.46-3.243-8.161-7.5-8.876a9.06 9.06 0 0 0-1.5-.124H9.375c-.621 0-1.125.504-1.125 1.125v3.5m7.5 10.375H9.375a1.125 1.125 0 0 1-1.125-1.125v-9.25m12 6.625v-1.875a3.375 3.375 0 0 0-3.375-3.375h-1.5a1.125 1.125 0 0 1-1.125-1.125v-1.5a3.375 3.375 0 0 0-3.375-3.375H9.75"/></svg>
                      </button>
                    </div>

                  </div>
                    [#-- Features & support (sibling card) --]
                    [@components.featuresCard]
                      [#list components.getFeatureSections() as section]
                        [@components.featureSection key=section.key count=section.rows?filter(row -> (row.visible)!true)?size tierBadge=(section.tierBadge)!""]
                          [@components.featureRows rows=section.rows defaultStatus=(section.status)!""/]
                        [/@components.featureSection]
                      [/#list]
                    [/@components.featuresCard]

                  </div>[#-- end outer padding --]
                </div>

              </fieldset>

              [#-- Intelligent MFA dashboard --]
              [@components.imfaDashboard tenants=tenants metrics=metrics totalMFAFailed=totalMFAFailed totalMFASucceeded=totalMFASucceeded totalMFAChallenges=totalMFAChallenges/]

              [#-- Breached password dashboard --]
              [@components.breachedPasswordDashboard tenants=tenants metrics=metrics totalActionRequired=totalActionRequired totalPasswordsBreached=totalPasswordsBreached totalPasswordsChecked=totalPasswordsChecked breachedRequiringActionQueryString=breachedRequiringActionQueryString/]

            [/@panel.contentContainer]
        [/@layout.main]
    [/@layout.body]
[/@layout.html]

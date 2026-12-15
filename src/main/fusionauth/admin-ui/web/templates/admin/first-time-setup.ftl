[#ftl/]
[#-- @ftlvariable name="application" type="io.fusionauth.domain.Application" --]
[#-- @ftlvariable name="apiKey" type="io.fusionauth.domain.APIKey" --]
[#-- @ftlvariable name="firstTimeSetup" type="io.fusionauth.api.service.system.SetupService.FirstTimeSetup" --]
[#-- @ftlvariable name="reactorStatus" type="io.fusionauth.domain.reactor.ReactorStatus" --]
[#-- @ftlvariable name="step" type="java.lang.String" --]
[#-- @ftlvariable name="tenant" type="io.fusionauth.domain.Tenant" --]

[#import "../_utils/admin-button.ftl" as button/]
[#import "../_utils/form.ftl" as form/]
[#import "../_layouts/admin.ftl" as layout/]
[#import "../_utils/message.ftl" as message/]
[#import "../_utils/panel.ftl" as panel/]
[#import "../_utils/properties.ftl" as properties/]
[#import "application/_macros.ftl" as appMacros/]
[#import "../admin/_macros.ftl" as adminMacros/]
[#import "tenant/_macros.ftl" as tenantMacros/]
[#import "_macros.ftl" as setupMacros/]
[#import "../_components/controls.ftl" as controls/]

[@layout.html]
[@layout.head]
  <script src="${request.contextPath}/js/admin/FirstTimeSetup.js?version=${version}"></script>
[/@layout.head]
[@layout.body outputAlerts=false]
  [@layout.main]
    [@layout.pageHeader titleKey="page-title" descKey="intro"/]
    [@panel.contentContainer]

      [@panel.full ]
        <div class="flex w-full flex-col gap-8 md:flex-row md:gap-10">
          <div class="vertical-tabs shrink-0 md:w-56">
            <ul class="vertical-tabs flex flex-col gap-y-1">
              [@setupMacros.tabItem "application" step firstTimeSetup/]
              [@setupMacros.tabItem "apiKey" step firstTimeSetup/]
              [@setupMacros.tabItem "email" step firstTimeSetup/]
              [@setupMacros.tabItem "license" step firstTimeSetup/]
              [@setupMacros.tabItem "summary" step firstTimeSetup/]
            </ul>
          </div>
          <div class="min-w-0 max-w-[44rem] flex-1">
          [@control.form id="first-time-setup-form" action="${request.contextPath}/admin/first-time-setup" method="POST" class="full"]
            [@control.hidden name="step"/]
            [@control.hidden name="tenantId" value=ftlCurrentTenant.id/]

            <div class="d-flex column">
              <div class="min-h-52">
                [#-- Application --]
                <div id="application" class="vertical-tab prime-tab-content mb-3 ${(step == "application")?then("flex selected", "hidden")}">
                  [@form.inputFieldSet gap="6" ]
                    [@controls.titleLabel][@message.print key="heading.application"/][/@controls.titleLabel]
                      [@adminMacros.paragraph textKey="intro.application-1"/]
                      [@control.text name="application.name" autocapitalize="on" autocomplete="on" autocorrect="off" required=true autofocus="autofocus" tooltip=function.message('{tooltip}application.name') /]
                      <div class="flex flex-col gap-y-1">
                        [@control.select id="redirectURLs" items=application.oauthConfiguration.authorizedRedirectURLs multiple=true name="application.oauthConfiguration.authorizedRedirectURLs" class="select no-wrap" labelKey="application.oauthConfiguration.authorizedRedirectURLs" tooltip=function.message('{tooltip}oauth.redirectURLs') /]
                        <p class="text-xs font-normal text-slate-500">[@control.message key="intro.application-2"/]</p>
                      </div>
                  [/@form.inputFieldSet]
                </div>

                [#-- API Key --]
                <div id="apiKey" class="vertical-tab prime-tab-content flex-col gap-y-3 ${(step == "apiKey")?then("flex selected", "hidden")}">
                  <div class="flex flex-col gap-y-6">
                    [@controls.titleLabel][@message.print key="heading.apiKey"/][/@controls.titleLabel]
                    [@form.inputFieldSet gap="4" ]
                      [@adminMacros.paragraph textKey="intro.apiKey-1"/]
                      [@adminMacros.paragraph textKey="intro.apiKey-2"/]
                      [@adminMacros.paragraph textKey="intro.apiKey-3"/]
                    [/@form.inputFieldSet]
                    <div class="-mt-3">
                      [@control.text name="apiKey.key" autocapitalize="none" autocomplete="off" autocorrect="off" autofocus="autofocus" /]
                    </div>
                  </div>
                </div>

                [#-- Email Configuration --]
                <div id="email" class="vertical-tab prime-tab-content flex-col gap-y-6 ${(step == "email")?then("flex", "hidden")}">
                  [@form.inputFieldSet gap="6" ]
                    [@controls.titleLabel][@message.print key="heading.email"/][/@controls.titleLabel]
                    [@adminMacros.paragraph textKey="{description}smtp-settings-1"/]
                    [@adminMacros.paragraph textKey="{description}smtp-settings-2"/]
                  [/@form.inputFieldSet]

                  [#-- One grid, so every row is as wide as the heading. The host takes the room and the port is short,
                       as on a mail client. --]
                  <div class="grid grid-cols-1 gap-x-4 gap-y-5 sm:grid-cols-6">
                    <div class="sm:col-span-4">
                      [@control.text name="tenant.emailConfiguration.host" autofocus="autofocus" required=true /]
                    </div>
                    <div class="sm:col-span-2">
                      [@control.text name="tenant.emailConfiguration.port" placeholder="587" required=true /]
                    </div>
                    <div class="sm:col-span-6">
                      [@control.select items=emailSecurityTypes name="tenant.emailConfiguration.security" tooltip=function.message("{tooltip}tenant.emailConfiguration.security")/]
                    </div>
                    <div class="sm:col-span-3">
                      [@control.text name="tenant.emailConfiguration.username" autocomplete="username"/]
                    </div>
                    <div class="sm:col-span-3">
                      [@control.password name="tenant.emailConfiguration.password" value="" required=false autocomplete="new-password" /]
                    </div>
                    <div class="sm:col-span-3">
                      [@control.text name="tenant.emailConfiguration.defaultFromName" tooltip=message.inline("{tooltip}tenant.emailConfiguration.defaultFromName")/]
                    </div>
                    <div class="sm:col-span-3">
                      [@control.text name="tenant.emailConfiguration.defaultFromEmail" tooltip=message.inline("{tooltip}tenant.emailConfiguration.defaultFromEmail")/]
                    </div>
                  </div>

                  <div>
                    [@button.iconLinkWithText href="/ajax/tenant/smtp/test?tenantId=${(tenant.id)!''}" id="send-test-email" textKey="send-test-email" style="secondary" useIcon="false" ajaxForm=true /]
                  </div>
                </div>

                [#-- FIXME  this is the reactor stuff not the FTS license text? --]

                [#-- License --]
                <div id="license" class="vertical-tab prime-tab-content flex-col gap-y-3 ${(step == "license")?then("flex selected", "hidden")}">
                  <div class="flex flex-col gap-y-4">
                    [@controls.titleLabel][@message.print key="heading.license"/][/@controls.titleLabel]
                    [#if firstTimeSetup.state.license == "COMPLETE"]
                      [@setupMacros.license reactorStatus/]
                    [#else]
                      <div class="flex flex-col gap-y-4">
                      [@adminMacros.paragraph textKey="intro.license"/]
                      [@adminMacros.paragraph textKey="{description}license-activate-2"/]
                        <ul>
                          <li class="text-sm font-normal text-slate-700">[@message.print key="{description}license-activate-2-option-1"/]</li>
                          <li class="text-sm font-normal text-slate-700">[@message.print key="{description}license-activate-2-option-2"/]</li>
                          <li class="text-sm font-normal text-slate-700">[@message.print key="{description}license-activate-2-option-3"/]</li>
                        </ul>
                        [@adminMacros.paragraph textKey="{description}license-activate-3"/]
                        </div>
                      <div>
                        [@control.text name="licenseKey" autocapitalize="off" autocomplete="off" autocorrect="off" autofocus="autofocus"/]
                      </div>
                    [/#if]
                  </div>
                </div>

                [#-- Summary --]
                <div id="summary" class="vertical-tab prime-tab-content flex-col gap-y-3 ${(step == "summary")?then("flex", "hidden")}">
                  <div class="flex flex-col">

                  [@form.inputFieldSet gap="2"]
                    [@controls.titleLabel][@message.print key="heading.summary"/][/@controls.titleLabel]
                     [@form.paragraph class="mt-6"]${message.inline("next.steps")?no_esc}[/@form.paragraph]
                    [@setupMacros.integrationSummary tenant application/]
                  [/@form.inputFieldSet]
                  [@form.inputFieldSet ]
                    <div></div>
                    [@adminMacros.paragraph textKey="api.key.authenticate"/]
                  [/@form.inputFieldSet]
                  </div>
                </div>

              </div>
              <div class="mt-6">
                [@setupMacros.formButtons step firstTimeSetup.state.getState(step)!""/]
              </div>
            </div>
           [/@control.form]
        </div>
        </div>
      [/@panel.full]
    [/@panel.contentContainer]
  [/@layout.main]
[/@layout.body]
[/@layout.html]

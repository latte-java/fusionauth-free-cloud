[#ftl/]
[#-- @ftlvariable name="apiKeySetup" type="boolean" --]
[#-- @ftlvariable name="applicationSetup" type="boolean" --]
[#-- @ftlvariable name="dailyActiveUserReport" type="io.fusionauth.app.action.admin.IndexAction.IndexReport" --]
[#-- @ftlvariable name="firstTimeSetup" type="io.fusionauth.api.service.system.SetupService.FirstTimeSetup" --]
[#-- @ftlvariable name="fusionAuthTenantId" type="java.util.UUID" --]
[#-- @ftlvariable name="loginData" type="io.fusionauth.app.service.ReportUtil.ReportData" --]
[#-- @ftlvariable name="logins" type="io.fusionauth.domain.DisplayableRawLogin[]" --]
[#-- @ftlvariable name="loginReport" type="io.fusionauth.app.action.admin.IndexAction.IndexReport" --]
[#-- @ftlvariable name="proxyConfigReport" type="io.fusionauth.app.action.admin.ProxyConfigTestAction.ProxyConfigReport" --]
[#-- @ftlvariable name="registrationReport" type="io.fusionauth.app.action.admin.IndexAction.IndexReport" --]
[#-- @ftlvariable name="tenantSetup" type="boolean" --]
[#-- @ftlvariable name="totalsReport" type="io.fusionauth.app.action.admin.IndexAction.IndexReport" --]

[#import "../_utils/admin-button.ftl" as button/]
[#import "../_layouts/admin.ftl" as layout/]
[#import "../_utils/helpers.ftl" as helpers/]
[#import "../_utils/message.ftl" as message/]
[#import "../_utils/panel.ftl" as panel/]
[#import "../_utils/form.ftl" as form/]
[#import "../_utils/properties.ftl" as properties/]
[#import "../_utils/report.ftl" as report/]
[#import "./_macros.ftl" as macros/]

[@layout.html]
[@layout.head]
  <script type="module" src="${request.contextPath}/js/entrypoints/admin/index.js?version=${version}"
          data-login-labels="${fusionAuth.stringify(loginData.labels)}"
          data-login-counts="${fusionAuth.stringify(loginData.counts)}"
          data-threat-detection="${(reactorStatus.threatDetection == "ACTIVE")?c}"></script>
[/@layout.head]
[@layout.body]
  [@layout.pageHeader tooltipKey="{tooltip}page-dashboard"/]
  [@layout.main]

    [#-- Is the Proxy Config Screwed up? Let's check it. --]
    <div id="proxy-report-result" data-nonce="${context.getAttribute("ProxyTestNonce")}">
    </div>
    <iframe id="proxy-report-iframe" width="0" height="0" data-src="${request.contextPath}/admin/proxy-config-test" class="hidden"></iframe>

    [#if !firstTimeSetup.complete]
      [#-- First time setup, on the brand background like the top of the account home page. --]
      [#assign percentComplete = firstTimeSetup.percentComplete()?string.percent/]
      <div class="px-4 sm:px-6 lg:px-8 content-container">
        <section class="bg-brand max-md:[--brand-pattern:none] bg-position-[right_-16rem_top_-22rem,0_0,0_0] bg-size-[44rem_auto,auto,auto] my-6 flex flex-col gap-8 overflow-hidden rounded px-8 py-10 text-slate-300 shadow-panel md:flex-row md:items-center md:justify-between lg:px-12">
          <div class="max-w-xl">
            <p class="inline-flex items-center gap-2 rounded-full border border-white/20 bg-white/10 px-3 py-1 text-xs font-semibold uppercase tracking-wider text-white">
              <span class="size-2 rounded-full bg-highlight"></span>
              [@message.print key="first-time-setup"/]
            </p>
            <header>
              [@control.form id="first-time-setup-panel-dismiss-form" action="${request.contextPath}/admin/" method="POST"]
                <h2 class="first-time-setup mt-5 text-[2rem] font-semibold leading-[1.1] tracking-[-0.02em] text-white">
                  [@message.print key="finish-first-time-setup"/]
                </h2>
              [/@control.form]
            </header>
            <p class="mt-4 text-[1.0625rem] leading-[1.6]">
              Finish setting up FusionAuth by creating an application, adding an API key, configuring the email server, and optionally activating your license and then get coding!
            </p>
            <p class="mt-2 text-sm text-slate-400">
              If you don't need help, click 'Skip it' and get to work!
            </p>
            <footer class="mt-7 flex items-center gap-3">
              [@button.linkWithText textKey="setup" href="/admin/first-time-setup" style="cta" class="min-w-28"/]
              [@button.linkWithText textKey="skip-it" href="/ajax/first-time-setup/complete" style="ghost" id="complete-first-time-setup" class="min-w-28"/]
            </footer>
          </div>

          [#-- Progress ring --]
          <div id="percent-complete" class="flex shrink-0 items-center justify-center md:pr-8">
            <div
              data-progress="${percentComplete}"
              class="flex size-[160px] rounded-full bg-[conic-gradient(#f97316_var(--progress),_rgb(255_255_255_/_0.12)_0deg)] text-[0px]">
              <div class="m-[10px] flex w-full flex-col items-center justify-center rounded-full bg-slate-900/90">
                <span class="text-[2.5rem] font-semibold leading-none tracking-[-0.02em] text-white">${percentComplete}</span>
                <span class="mt-1.5 text-xs font-semibold uppercase tracking-wider text-slate-400">Complete</span>
              </div>
            </div>
          </div>
        </section>
      </div>
    [/#if]

    [#-- The figures, on the brand background like the top of the account home page. During first time setup, whose
         panel above shows the pattern, this one leaves the pattern out, so that it shows once. --]
    [#assign patternClass = firstTimeSetup.complete?then("max-md:[--brand-pattern:none]", "[--brand-pattern:none]")/]
    <div class="px-4 sm:px-6 lg:px-8 content-container">
      <div class="my-6 grid grid-cols-1 gap-6 sm:grid-cols-2 xl:grid-cols-4 bg-brand ${patternClass} bg-position-[right_-16rem_top_-22rem,0_0,0_0] bg-size-[44rem_auto,auto,auto] rounded p-6 shadow-panel lg:p-8">
        [@macros.reportCard value=totalsReport.count titleKey="total-users" includeChange=false onBrand=true color="green" changeValue=totalsReport.change increase=totalsReport.increase
            iconPath="M15 19.128a9.38 9.38 0 0 0 2.625.372 9.337 9.337 0 0 0 4.121-.952 4.125 4.125 0 0 0-7.533-2.493M15 19.128v-.003c0-1.113-.285-2.16-.786-3.07M15 19.128v.106A12.318 12.318 0 0 1 8.624 21c-2.331 0-4.512-.645-6.374-1.766l-.001-.109a6.375 6.375 0 0 1 11.964-3.07M12 6.375a3.375 3.375 0 1 1-6.75 0 3.375 3.375 0 0 1 6.75 0Zm8.25 2.25a2.625 2.625 0 1 1-5.25 0 2.625 2.625 0 0 1 5.25 0Z"/]
        [@macros.reportCard value=loginReport.count titleKey="logins-today" includeChange=true onBrand=true color="green" changeValue=loginReport.change increase=loginReport.increase
            iconPath="M8.25 9V5.25A2.25 2.25 0 0 1 10.5 3h6a2.25 2.25 0 0 1 2.25 2.25v13.5A2.25 2.25 0 0 1 16.5 21h-6a2.25 2.25 0 0 1-2.25-2.25V15M12 9l3 3m0 0-3 3m3-3H2.25"/]
        [@macros.reportCard value=registrationReport.count titleKey="registrations-today" includeChange=true onBrand=true color="green" changeValue=registrationReport.change increase=registrationReport.increase
            iconPath="M18 7.5v3m0 0v3m0-3h3m-3 0h-3m-2.25-4.125a3.375 3.375 0 1 1-6.75 0 3.375 3.375 0 0 1 6.75 0ZM3 19.235v-.11a6.375 6.375 0 0 1 12.75 0v.109A12.318 12.318 0 0 1 9.374 21c-2.331 0-4.512-.645-6.374-1.766Z"/]
        [@macros.reportCard value=dailyActiveUserReport.count titleKey="daily-active-users" includeChange=true onBrand=true color="green" changeValue=dailyActiveUserReport.change increase=dailyActiveUserReport.increase
            iconPath="m3.75 13.5 10.5-11.25L12 10.5h8.25L9.75 21.75 12 13.5H3.75Z"/]
      </div>
    </div>

    [#if reactorStatus.threatDetection == "ACTIVE" ]
      [#assign currentLocation = fusionAuth.currentLocation()!{}/]
      [@panel.contentContainer padding="p-0"]
        <div id="login-heat-map" class="h-[500px] w-full" data-initial-longitude="${(currentLocation.longitude)!''}" data-initial-latitude="${(currentLocation.latitude)!''}"></div>
      [/@panel.contentContainer]
    [/#if]

    [@panel.section titleKey="logins-by-hour" id="hourly-logins" bodyClass="px-8 py-6" ; part]
      [#if part == "actions"]
        [@report.typeToggle /]
      [#elseif part == "body"]
        <main class="h-[320px]">
          <canvas id="login-chart"></canvas>
        </main>
      [/#if]
    [/@panel.section]

    [#if logins?has_content]
      [@panel.section titleKey="recent-logins" linkKey="all-login-records" linkHref="${request.contextPath}/admin/system/login-record/" bodyClass="px-8 py-6" ; part]
        [#if part == "body"]
          [@form.dataTable]
            <thead>
              <tr>
                [@form.plainHeader key="user" /]
                [@form.plainHeader key="application" hideOnMobile=true /]
                [@form.plainHeader key="time" /]
                [#if reactorStatus.threatDetection == "ACTIVE"]
                  [@form.plainHeader key="location" hideOnMobile=true /]
                [/#if]
                [@form.plainHeader key="ip-address" hideOnMobile=true /]
              </tr>
            </thead>
            [@form.tableBody]
              [#list logins[0..*10] as login]
                [@form.tableRow]
                  [@form.dataCell cssClasses="font-medium text-slate-900"][@properties.truncate login "loginId"  40/][/@form.dataCell]
                  [@form.dataCell hideOnMobile=true][@properties.truncate login "applicationName" 40/][/@form.dataCell]
                  [@form.dataCell]${properties.displayZonedDateTime(login, "instant")}[/@form.dataCell]
                  [#if reactorStatus.threatDetection == "ACTIVE"]
                    [@form.dataCell hideOnMobile=true]${properties.display(login, "location.displayString")}[/@form.dataCell]
                  [/#if]
                  [@form.dataCell hideOnMobile=true] ${properties.display(login, "ipAddress")} [/@form.dataCell]
                [/@form.tableRow]
              [/#list]
            [/@form.tableBody]
          [/@form.dataTable]
        [/#if]
      [/@panel.section]
    [/#if]
  [/@layout.main]

[/@layout.body]
[/@layout.html]

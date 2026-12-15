[#ftl/]
[#-- @ftlvariable name="firstTimeSetup" type="io.fusionauth.api.service.system.SetupService.FirstTimeSetup" --]

[#import "../_utils/admin-button.ftl" as button/]
[#import "../_utils/form.ftl" as form/]
[#import "../_utils/helpers.ftl" as helpers/]
[#import "../_utils/message.ftl" as message/]
[#import "../_utils/properties.ftl" as properties/]
[#import "../_components/controls.ftl" as controls/]

[#macro completedCheckMark stepState isCurrentStep=false]
  [#if stepState == "INCOMPLETE"]
    <svg aria-hidden="true" focusable="false" width="16" height="16" viewBox="0 0 16 16" xmlns="http://www.w3.org/2000/svg">
      <rect x="0.4375" y="0.4375" width="15.125" height="15.125" rx="3"
            fill="#FFFFFF" stroke="#CBD5E1" stroke-width="1"/>
    </svg>
  [#else]
    [#if isCurrentStep]
      <svg aria-hidden="true" focusable="false" width="14" height="14" viewBox="0 0 14 14" xmlns="http://www.w3.org/2000/svg">
        <rect x="0" y="0" width="14" height="14" rx="3" fill="#6366f1"/>
        <polyline points="4.25 7.9594294 6.39073908 10.1 10.25 4.6"
                  stroke="#FFFFFF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"
                  fill="none"/>
      </svg>
    [#else]
      <svg aria-hidden="true" focusable="false" width="14" height="14" viewBox="0 0 14 14" xmlns="http://www.w3.org/2000/svg">
        <rect x="0" y="0" width="14" height="14" rx="3" fill="#cad5e1"/>
        <polyline points="4.25 7.9594294 6.39073908 10.1 10.25 4.6"
                  stroke="#94a3b8" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"
                  fill="none"/>
      </svg>
    [/#if]
  [/#if]
[/#macro]

[#macro license reactorStatus]
  [@properties.table classes="properties"]
    [#assign licensedStatus]
      ${properties.display(reactorStatus, "licensed", "\x2013", true, true)}
      [#if reactorStatus.licenseAttributes?has_content && reactorStatus.licenseAttributes["LicensedPlan"]??]
         &nbsp;${reactorStatus.licenseAttributes["LicensedPlan"]}[#rt]
      [/#if]
      [#-- Display when not using a production license --]
      [#if reactorStatus.licenseAttributes?has_content && reactorStatus.licenseAttributes["LicenseType"] != "Production"]
         .&nbsp; ${reactorStatus.licenseAttributes["LicenseType"]}, usage will not count towards your billable MAU.[#lt]
      [/#if]
    [/#assign]
    [@properties.row nameKey="licensed" value=licensedStatus/]
  [/@properties.table]
[/#macro]

[#macro paragraph textKey="" text=""]
<p class="text-sm font-normal text-slate-700">
  [#if text?has_content]
    ${text?no_esc}
  [#elseif textKey?has_content]
    [@message.print key=textKey/]
  [/#if]
</p>
[/#macro]

[#macro integrationSummary tenant application]
  [#--  Show this when the app has been created, and is missing an authorized redirect URL --]
  [#if application?? && application.id?? && !application.oauthConfiguration.authorizedRedirectURLs?has_content]
  [@form.paragraph]
  Please note, your application is missing a redirect URL. Once you know it, click [@form.link target="_blank" href="${request.contextPath!''}/admin/application/edit?applicationId=${application.id}&tenantId=${application.tenantId}#oauth-configuration"]here[/@form.link] and add it to the <strong>Authorized redirect URLs</strong> config in your application and click <strong>Save</strong>. This value will be provided if you follow a Quickstart.
  [/@form.paragraph]
  [/#if]

  [@controls.tabsPanel id="summary-tabs" keys=["generic"] ; key]

  [#if key == "generic"]
    [#assign clientIdNotSetMsg]<span class="text-slate-400">[@message.print key="clientId.notSet"/]</span>[/#assign]
    [#assign clientSecretNotSetMsg]<span class="text-slate-400">[@message.print key="clientSecret.notSet"/]</span>[/#assign]
    [#assign authorizedRedirectURLsNotSetMsg]<span class="text-slate-400">[@message.print key="authorizedRedirectURLs.notSet"/]</span>[/#assign]
    [@properties.table classes="properties"]
      [#if application?? && application.id?? && application.oauthConfiguration.clientId??]
        [@properties.rowEval nameKey="application.oauthConfiguration.clientId" object=application propertyName="oauthConfiguration.clientId"/]
      [#else]
        [@properties.row nameKey="application.oauthConfiguration.clientId" value=clientIdNotSetMsg?no_esc/]
      [/#if]
      [#if application?? && application.id?? && application.oauthConfiguration.clientSecret??]
        [@properties.rowEval nameKey="application.oauthConfiguration.clientSecret" object=application propertyName="oauthConfiguration.clientSecret"/]
      [#else]
        [@properties.row nameKey="application.oauthConfiguration.clientSecret" value=clientSecretNotSetMsg?no_esc/]
      [/#if]
      [#if application?? && application.id?? && application.oauthConfiguration.authorizedRedirectURLs??]
        [@properties.rowEval nameKey="application.oauthConfiguration.authorizedRedirectURLs" object=application propertyName="oauthConfiguration.authorizedRedirectURLs"/]
      [#else]
        [@properties.row nameKey="application.oauthConfiguration.authorizedRedirectURLs" value=authorizedRedirectURLsNotSetMsg?no_esc/]
      [/#if]
    [/@properties.table]
  [/#if]
  [/@controls.tabsPanel]
[/#macro]

[#macro general_details tenant application]
  [@properties.table classes="properties"]
    [@properties.rowEval nameKey="application.name" object=application propertyName="name"/]
    [@properties.rowEval nameKey="tenant.issuer" object=tenant propertyName="issuer"/]
  [/@properties.table]
[/#macro]

[#macro formButtons step stepState]
  [#if step == "summary"]
    <div class="flex gap-x-2 w-full>">
      [@button.linkWithText href="/ajax/first-time-setup/complete" textKey="complete" id="complete-first-time-setup"/]
      [@button.linkWithText href="${request.contextPath}/admin/" textKey="return-to-dashboard" id="return-to-dashboard" style="secondary"/]
    </div>
    <p class="text-sm font-normal text-slate-700 mt-6">Note that completing this step will remove the First time setup menu item from the left navigation. Do this once you complete your integration using the above details.</p>
  [#else]
    <div class="flex gap-x-2 w-full>">
      [#if stepState != "COMPLETED"]
        [@button.buttonWithText textKey="next" type="submit"/]
      [/#if]
      [@button.linkWithText href="${request.contextPath}/admin/first-time-setup?skip=${step}" textKey="skip" id="skipButton" style="secondary"/]
    </div>

    [#if stepState != "COMPLETED"]
      <p class="text-sm font-normal text-slate-700 mt-6">
        [#if step == "apiKey"]
        You may manage this API key or create additional API keys later by clicking on <strong>Settings > API Keys</strong> in the left navigation.
        [#elseif step == "application"]
        You may manage this application or create additional applications later by clicking on <strong>Applications</strong> in the left navigation.
        [#elseif step == "email"]
        You may also configure the email server at a later time by clicking on <strong>Tenants</strong> in the left navigation and navigating to the email tab in the tenant configuration.
        [#elseif step == "license"]
        You may also activate your license later by clicking on <strong>Reactor</strong> in the left navigation.
        [/#if]
      </p>
    [/#if]

  [/#if]
[/#macro]

[#macro reportCard value titleKey includeChange color changeValue="" increase=true icon="" iconPath="" iconSize="small" onBrand=false]
  [#-- A figure on a card that matches compactCard in integration/_macros.ftl: the icon box, the title, then the
       figure. color only tints the icon: gray, green, red or orange. iconPath is the path of a 24 by 24 outline icon.
       iconSize is "small", for a small icon at the top right on the row of the title, or "large", for the icon box
       above the title. onBrand is for a card on the dark brand background. --]
  [#local cardClass = onBrand?then("border-white/12 bg-white/6 backdrop-blur-sm", "border-gray-200 bg-white")/]
  [#local titleClass = onBrand?then("text-slate-300", "text-slate-700")/]
  [#local figureClass = onBrand?then("text-white", "text-slate-900")/]
  [#local upClass = onBrand?then("bg-teal-400/15 text-teal-200", "bg-teal-100 text-teal-700")/]
  [#local downClass = onBrand?then("bg-red-400/15 text-red-200", "bg-red-50 text-red-700")/]
  [#if onBrand]
    [#local chipClass = "bg-white/10 text-highlight"/]
  [#elseif color == "red"]
    [#local chipClass = "bg-red-50 text-red-600"/]
  [#elseif color == "orange"]
    [#local chipClass = "bg-orange-500/10 text-orange-600"/]
  [#elseif color == "gray"]
    [#local chipClass = "bg-slate-100 text-slate-500"/]
  [#else]
    [#local chipClass = "bg-sky-100 text-indigo-600"/]
  [/#if]

  <div class="relative flex w-full flex-col rounded-lg border ${cardClass} p-6 transition duration-200 ease-out hover:-translate-y-1 hover:shadow-lg motion-reduce:transition-none motion-reduce:hover:translate-y-0">
    [#if iconSize == "small"]
      <div class="mb-2 flex items-start justify-between gap-3">
        <h3 class="pt-1 text-base font-medium ${titleClass}">[@message.print key=titleKey/]</h3>
        [#if iconPath?has_content]
          <span class="flex size-9 shrink-0 items-center justify-center rounded ${chipClass}">
            <svg aria-hidden="true" class="size-5" fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24"><path d="${iconPath}" stroke-linecap="round" stroke-linejoin="round"/></svg>
          </span>
        [#elseif icon?has_content]
          <span class="flex size-9 shrink-0 items-center justify-center rounded ${chipClass}">[@helpers.icon fileName=icon size=5 w=20 h=20/]</span>
        [/#if]
      </div>
    [#else]
      [#if iconPath?has_content]
        <div class="mb-4 flex h-12 w-12 shrink-0 items-center justify-center overflow-hidden rounded-lg ${chipClass}">
          <svg aria-hidden="true" class="size-6" fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24"><path d="${iconPath}" stroke-linecap="round" stroke-linejoin="round"/></svg>
        </div>
      [#elseif icon?has_content]
        <div class="mb-4 flex h-12 w-12 shrink-0 items-center justify-center overflow-hidden rounded-lg ${chipClass}">[@helpers.icon fileName=icon size=6 w=24 h=24/]</div>
      [/#if]
      <h3 class="mb-2 text-base font-medium ${titleClass}">[@message.print key=titleKey/]</h3>
    [/#if]

    <p id="${titleKey}-count" class="text-[2rem] font-semibold leading-none tracking-[-0.02em] ${figureClass}">${value}</p>

    [#-- The change from the day before. A tile without one keeps the line, so the four tiles are the same height. --]
    <div class="mt-3 flex h-5 items-center gap-1.5 text-sm">
      [#if includeChange]
        [#if changeValue?has_content]
          [#if increase]
            <span class="inline-flex items-center gap-1 rounded-full px-2 py-0.5 text-xs font-semibold ${upClass}">
              <svg aria-hidden="true" width="10" height="10" viewBox="0 0 12 12" class="stroke-current"><path fill="none" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" d="M6 10V2M2 6l4-4 4 4"/></svg>
              ${changeValue}%
            </span>
          [#else]
            <span class="inline-flex items-center gap-1 rounded-full px-2 py-0.5 text-xs font-semibold ${downClass}">
              <svg aria-hidden="true" width="10" height="10" viewBox="0 0 12 12" class="stroke-current"><path fill="none" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" d="M6 2v8M2 6l4 4 4-4"/></svg>
              ${changeValue}%
            </span>
          [/#if]
        [#else]
          <span class="text-slate-400">[@message.print key="not-available"/]</span>
        [/#if]
      [/#if]
    </div>
  </div>
[/#macro]

[#macro tabItem name step firstTimeSetup]
[#-- A step of First Time Setup, drawn like an item of the left nav: the mark, then the name, and the whole row is the
     link. A finished step is dimmed and is not a link. --]
[#local stepState = (name == "summary")?then("INCOMPLETE", firstTimeSetup.state.getState(name)) /]
[#local isCurrentStep = (name == step)/]
[#local linkClass = "flex w-full items-center gap-x-3 rounded-md px-3 py-2.5 text-sm font-medium " + isCurrentStep?then("bg-slate-100 text-indigo-600", "text-slate-700")/]
<li class="w-full ${isCurrentStep?then("selected", "")}">
  [#if stepState == "INCOMPLETE"]
  <a href="/admin/first-time-setup?step=${name}" class="${linkClass} hover:bg-slate-100" [#if isCurrentStep]aria-current="step"[/#if]>[@completedCheckMark stepState isCurrentStep/] [@message.print key="heading.${name}"/]</a>
  [#else]
  <a disabled=disabled class="${linkClass} opacity-70">[@completedCheckMark stepState isCurrentStep/] [@message.print key="heading.${name}"/]</a>
  [/#if]
</li>
[/#macro]

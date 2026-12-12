[#ftl/]
[#-- Plan & Features page macros. Kept out of admin/_macros.ftl, which is imported by 70+ unrelated
     templates, so that file only holds macros shared across pages. --]

[#import "../_utils/admin-button.ftl" as button/]
[#import "../_utils/form.ftl" as form/]
[#import "../_utils/helpers.ftl" as helpers/]
[#import "../_utils/message.ftl" as message/]
[#import "../_utils/properties.ftl" as properties/]
[#import "../_utils/wrappers.ftl" as wrappers/]

[#-- Resolves a feature's displayed status: unlicensed FreeKey features show as "FREE"
     (available via a free license key) rather than "DISABLED" (locked/paid-tier gated). Rows with no tier
     badge are always-on and keep their status. --]
[#function effectiveFeatureStatus statusEnum tierBadge]
  [#-- @ftlvariable name="statusEnum" type="java.lang.String" --]
  [#-- @ftlvariable name="tierBadge" type="java.lang.String" --]
  [#if statusEnum?has_content && tierBadge?has_content && !status.licensed]
    [#return (tierBadge == "FreeKey")?then("FREE", "DISABLED")/]
  [/#if]
  [#return statusEnum/]
[/#function]

[#macro banner rows=[]]
  [#-- @ftlvariable name="rows" type="java.util.List" the list of banner rows to render --]
  [#list rows]
    [@bannerWrapper]
      [#items as row]
        [@bannerRow testId=row.testId messageKey=row.messageKey links=row.links /]
        [#sep]
        <div class="border-t border-t-active-border mx-4"></div>
      [/#items]
    [/@bannerWrapper]
  [/#list]
[/#macro]

[#-- Emphasized inline link used inside the plan-status banners (wraps button.inlineLink) --]
[#macro bannerLink href]
[#-- @ftlvariable name="href" type="java.lang.String" --]
  [@button.inlineLink href=href class="font-semibold text-active-text hover:underline"][#nested /][/@button.inlineLink]
[/#macro]

[#macro bannerRow testId messageKey links]
  [#-- @ftlvariable name="testId" type="java.lang.String" the data-testid attribute --]
  [#-- @ftlvariable name="messageKey" type="java.lang.String" the i18n message key for the section --]
  [#-- @ftlvariable name="links" type="java.util.List" --]
  <div class="flex items-start gap-2 px-4 py-3" data-testid="${testId}">
    <svg class="shrink-0 mt-px stroke-active-icon" width="18" height="18" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M9 12.75 11.25 15 15 9.75m-3-7.036A11.959 11.959 0 0 1 3.598 6 11.99 11.99 0 0 0 3 9.749c0 5.592 3.824 10.29 9 11.623 5.176-1.332 9-6.03 9-11.622 0-1.31-.21-2.571-.598-3.751h-.152c-3.196 0-6.1-1.248-8.25-3.285Z"/></svg>
    <p class="text-sm text-slate-700">[@components.linkedMessage key="${messageKey}" links=links/]</p>
  </div>
[/#macro]

[#macro bannerWrapper]
  <div class="rounded-md bg-active-bg border border-active-border mb-4">
    [#nested /]
  </div>
[/#macro]

[#-- Renders a message whose sentence contains links. The link text stays inside the message, marked
     [[like this]], so the sentence reads whole for the writer; the hrefs are passed in the same order.
     Absolute (http) hrefs open in a new tab. --]
[#macro linkedMessage key links=[]]
[#-- @ftlvariable name="key" type="java.lang.String" --]
[#-- @ftlvariable name="links" type="java.util.List" --]
  [#local parts = message.inline(key)?markup_string?split("[[")/]
  [#list parts as part]
    [#if part?index == 0]
      [#noautoesc]${part}[/#noautoesc][#t]
    [#else]
      [#local rawHref = links[part?index - 1]/]
      [#local href = rawHref?is_markup_output?then(rawHref?markup_string, rawHref)/]
      [#local link]
        [@button.inlineLink href=href target=href?starts_with("http")?then("_blank", "") class="font-semibold text-active-text hover:underline"][#noautoesc]${part?keep_before("]]")}[/#noautoesc][/@button.inlineLink]
      [/#local]
      [#noautoesc]${link?markup_string?trim}${part?keep_after("]]")}[/#noautoesc][#t]
    [/#if]
  [/#list]
[/#macro]

[#-- Shared by featureRow/featureRowNested so the five tierBadge flavors are defined in one place. "AddOn" is styled like Enterprise
     but reads "Add-on": the feature is sold on top of an Enterprise contract, and links to the same pricing page. --]
[#macro _tierBadgeDisplay tierBadge nameKey]
[#-- @ftlvariable name="tierBadge" type="java.lang.String" --]
[#-- @ftlvariable name="nameKey" type="java.lang.String" --]
  [#if tierBadge?has_content]
    [#if tierBadge == "Starter"]
      [@button.badgeWithIcon badge="${message.inline('badge-starter')}" badgeLink=message.inline('{link}pricing') badgeLinkTarget="_blank" type="starter" popovertarget="badge-${nameKey}-tooltip"/]
      [@wrappers.tooltip id="badge-${nameKey}-tooltip" key="badge-tip-requires-starter"/]
    [#elseif tierBadge == "Enterprise"]
      [@button.badgeWithIcon badge="${message.inline('badge-enterprise')}" badgeLink=message.inline('{link}pricing') badgeLinkTarget="_blank" type="enterprise" popovertarget="badge-${nameKey}-tooltip"/]
      [@wrappers.tooltip id="badge-${nameKey}-tooltip" key="badge-tip-requires-enterprise"/]
    [#elseif tierBadge == "Free"]
      [@button.badgeWithIcon badge="${message.inline('badge-community')}" badgeLink=message.inline('{link}pricing') badgeLinkTarget="_blank" type="free" popovertarget="badge-${nameKey}-tooltip"/]
      [@wrappers.tooltip id="badge-${nameKey}-tooltip" key="badge-tip-requires-license"/]
    [#elseif tierBadge == "FreeKey"]
      [@button.badgeWithIcon badge="${message.inline('badge-free-license')}" badgeLink=message.inline('{link}license-key') badgeLinkTarget="_blank" type="free" popovertarget="badge-${nameKey}-tooltip"/]
      [@wrappers.tooltip id="badge-${nameKey}-tooltip" key="badge-tip-requires-license"/]
    [#elseif tierBadge == "AddOn"]
      [@button.badgeWithIcon badge="${message.inline('badge-addon')}" badgeLink=message.inline('{link}pricing') badgeLinkTarget="_blank" type="enterprise" popovertarget="badge-${nameKey}-tooltip"/]
      [@wrappers.tooltip id="badge-${nameKey}-tooltip" key="badge-tip-addon"/]
    [/#if]
  [/#if]
[/#macro]

[#-- In-app action (Configure, Explore, View dashboard). A gear marks actions that open settings; docs links have no icon. --]
[#macro actionLink href icon=false]
[#-- @ftlvariable name="href" type="java.lang.String" --]
[#-- @ftlvariable name="icon" type="boolean" --]
  [@button.inlineLink href=href class="inline-flex items-center gap-1.5 -mx-2 px-2 py-1.5 rounded-md text-sm font-medium text-action-secondary-text hover:text-action-secondary-text-hover hover:bg-action-secondary-bg-hover focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-action-secondary-border-hover"][#if icon]<svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" aria-hidden="true" class="size-4 shrink-0"><use xlink:href="/assets/icons/heroicons-outline.svg#cog-6-tooth"></use></svg>[/#if][#nested /][/@button.inlineLink]
[/#macro]

[#-- Feature row with tooltip on the label --]
[#macro featureRow nameKey tooltipKey statusEnum="" linkKey="" configureKey="" tierBadge="" linkTextKey="" limitNote="" limitNoteLink="" pocLink=false]
[#-- @ftlvariable name="nameKey" type="java.lang.String" --]
[#-- @ftlvariable name="tooltipKey" type="java.lang.String" --]
[#-- @ftlvariable name="statusEnum" type="java.lang.String" --]
[#-- @ftlvariable name="linkKey" type="java.lang.String" --]
[#-- @ftlvariable name="configureKey" type="java.lang.String" --]
[#-- @ftlvariable name="tierBadge" type="java.lang.String" --]
[#-- @ftlvariable name="linkTextKey" type="java.lang.String" --]
[#-- @ftlvariable name="limitNote" type="java.lang.String" --]
[#-- @ftlvariable name="limitNoteLink" type="java.lang.String" --]
[#-- @ftlvariable name="pocLink" type="boolean" --]
<tr class="border-t border-slate-200 first:border-t-0" data-testid="feature-row-${nameKey}">
  [#local _effectiveStatus = effectiveFeatureStatus(statusEnum, tierBadge)/]
  <td class="top text-sm font-normal py-3.5 px-5 lg:min-w-64 whitespace-nowrap [#if _effectiveStatus == "DISABLED"]text-slate-500[#else]text-slate-700[/#if]">
    <div class="flex items-center gap-2 h-5">
      [#if _effectiveStatus?has_content][@statusIcon status=_effectiveStatus nameKey=nameKey/][/#if]
      [@message.print key=nameKey/]
      [@wrappers.tooltipIcon id="tip-${nameKey}" tooltipKey=tooltipKey wide=true/]
      [@_tierBadgeDisplay tierBadge=tierBadge nameKey=nameKey/]
      [#if limitNote?has_content]
        <span class="text-slate-300 ml-1.5 mr-1">|</span>[#if limitNoteLink?has_content][@button.inlineLink href="${limitNoteLink}" target="_blank" class="text-sm text-indigo-500 hover:text-indigo-700 font-normal relative top-px"]${limitNote}[/@button.inlineLink][#else]<span class="text-xs text-slate-500 font-normal relative top-px">${limitNote}</span>[/#if]
      [/#if]
    </div>
  </td>
  <td class="text-sm text-slate-700 py-3.5 px-5 w-full text-right whitespace-nowrap">
  <div class="flex items-center justify-end gap-3 h-5">
    [#if configureKey?has_content]
      [#assign _configLink = message.inline(configureKey)?markup_string/]
      [#if _configLink?starts_with("#")]
        [@actionLink href="${_configLink}"][@message.print key="view-dashboard"/][/@actionLink]
      [#elseif !_effectiveStatus?has_content || _effectiveStatus == "ACTIVE" || _effectiveStatus == "DISCONNECTED"]
        [@actionLink href="${_configLink}" icon=true][@message.print key="configure"/][/@actionLink]
      [#else]
        [@actionLink href="${_configLink}" icon=true][@message.print key="explore"/][/@actionLink]
      [/#if]
    [/#if]
    [#if configureKey?has_content && (pocLink || linkKey?has_content)]<span class="text-slate-300">|</span>[/#if]
    [#if pocLink]
      [@button.inlineLink href="${message.inline('{link}request-poc')}" target="_blank" id="request-poc-link-${nameKey}" class="text-sm text-indigo-500 hover:text-indigo-700 hover:underline font-medium"][@message.print key="request-poc"/][/@button.inlineLink]
      [#if linkKey?has_content]<span class="text-slate-300">|</span>[/#if]
    [/#if]
    [#if linkKey?has_content]
      [@button.inlineLink href="${message.inline(linkKey)}" target="_blank" class="text-sm text-indigo-500 hover:text-indigo-700 hover:underline font-medium"][#if linkTextKey?has_content][@message.print key=linkTextKey/][#else][@message.print key="learn-more"/][/#if][/@button.inlineLink]
    [/#if]
  </div>
  </td>
</tr>
[/#macro]

[#-- Feature row with tooltip on label, nested value content --]
[#macro featureRowNested nameKey tooltipKey statusEnum="" linkKey="" configureKey="" statusNote="" tierBadge=""]
[#-- @ftlvariable name="nameKey" type="java.lang.String" --]
[#-- @ftlvariable name="tooltipKey" type="java.lang.String" --]
[#-- @ftlvariable name="statusEnum" type="java.lang.String" --]
[#-- @ftlvariable name="linkKey" type="java.lang.String" --]
[#-- @ftlvariable name="configureKey" type="java.lang.String" --]
[#-- @ftlvariable name="statusNote" type="java.lang.String" --]
[#-- @ftlvariable name="tierBadge" type="java.lang.String" --]
<tr class="border-t border-slate-200 first:border-t-0" data-testid="feature-row-${nameKey}">
  [#local _effectiveStatus = effectiveFeatureStatus(statusEnum, tierBadge)/]
  <td class="top text-sm font-normal py-3.5 px-5 lg:min-w-64 whitespace-nowrap [#if _effectiveStatus == "DISABLED"]text-slate-500[#else]text-slate-700[/#if]">
    <div class="flex items-center gap-2 h-5">
      [#if _effectiveStatus?has_content][@statusIcon status=_effectiveStatus nameKey=nameKey/][/#if]
      [@message.print key=nameKey/]
      [@wrappers.tooltipIcon id="tip-${nameKey}" tooltipKey=tooltipKey wide=true/]
      [#if statusNote?has_content]<span class="text-xs rounded bg-active-bg text-active-text border border-active-border px-2.5 py-0.5">${statusNote}</span>[/#if]
      [@_tierBadgeDisplay tierBadge=tierBadge nameKey=nameKey/]
    </div>
  </td>
  <td class="text-sm text-slate-700 py-3.5 px-5 w-full text-right whitespace-nowrap">
  <div class="flex items-center justify-end gap-3 h-5">
    [#if configureKey?has_content]
      [#if _effectiveStatus?has_content && (_effectiveStatus == "ACTIVE" || _effectiveStatus == "DISCONNECTED")]
        [@actionLink href="${message.inline(configureKey)}" icon=true][@message.print key="configure"/][/@actionLink]
      [#else]
        [@actionLink href="${message.inline(configureKey)}" icon=true][@message.print key="explore"/][/@actionLink]
      [/#if]
    [/#if]
    [#if configureKey?has_content]<span class="text-slate-300">|</span>[/#if]
    [#nested]
    [#if linkKey?has_content]
      <span class="text-slate-300">|</span>
      [@button.inlineLink href="${message.inline(linkKey)}" target="_blank" class="text-sm text-indigo-500 hover:text-indigo-700 hover:underline font-medium"][@message.print key="learn-more"/][/@button.inlineLink]
    [/#if]
  </div>
  </td>
</tr>
[/#macro]

[#-- Renders feature rows from data (see featureSections in admin/reactor/index.ftl). Each row hash has: key,
     optional status, link, configure, tier, linkText, poc, limitNote (message key) with optional limitValue, links (two-link rows) and
     visible. link/configure are true (use the row key) or the name of another key. --]
[#macro featureRows rows defaultStatus=""]
[#-- @ftlvariable name="rows" type="java.util.List" --]
[#-- @ftlvariable name="defaultStatus" type="java.lang.String" --]
  [#list rows as row]
    [#if (row.visible)!true]
      [#local tooltipKey = "{tooltip}" + row.key/]
      [#local linkKey = (row.link??)?then("{link}" + (row.link?is_boolean)?then(row.key, row.link), "")/]
      [#local configureKey = (row.configure??)?then("{configureLink}" + (row.configure?is_boolean)?then(row.key, row.configure), "")/]
      [#if (row.links![])?has_content]
        [@featureRowNested nameKey=row.key tooltipKey=tooltipKey statusEnum=(row.status)!defaultStatus linkKey=linkKey configureKey=configureKey tierBadge=(row.tier)!""]
          [#list row.links as linkName]
            [#if linkName?index > 0]<span class="text-slate-300">|</span>[/#if]
            [@button.inlineLink href=message.inline("{link}" + linkName) target="_blank" class="text-sm text-indigo-500 hover:text-indigo-700 hover:underline font-medium"][@message.print key="link-" + linkName/][/@button.inlineLink]
          [/#list]
        [/@featureRowNested]
      [#else]
        [@featureRow nameKey=row.key tooltipKey=tooltipKey statusEnum=(row.status)!defaultStatus linkKey=linkKey configureKey=configureKey tierBadge=(row.tier)!"" linkTextKey=(row.linkText)!"" limitNote=(row.limitNote??)?then((row.limitValue??)?then(message.inline(row.limitNote, row.limitValue), message.inline(row.limitNote)), "") pocLink=(row.poc)!false/]
      [/#if]
    [/#if]
  [/#list]
[/#macro]

[#-- Section with border --]
[#-- Section header icons, keyed by section id --]
[#global _SECTION_ICONS = {
  "section-core": '<svg class="shrink-0" width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M6.429 9.75 2.25 12l4.179 2.25m0-4.5 5.571 3 5.571-3m-11.142 0L2.25 7.5 12 2.25l9.75 5.25-4.179 2.25m0 0L21.75 12l-4.179 2.25m0 0L21.75 16.5 12 21.75 2.25 16.5l4.179-2.25m0 0 5.571 3 5.571-3"/></svg>',
  "section-authentication": '<svg class="shrink-0" width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M9 12.75 11.25 15 15 9.75m-3-7.036A11.959 11.959 0 0 1 3.598 6 11.99 11.99 0 0 0 3 9.749c0 5.592 3.824 10.29 9 11.623 5.176-1.332 9-6.03 9-11.622 0-1.31-.21-2.571-.598-3.751h-.152c-3.196 0-6.1-1.248-8.25-3.285Z"/></svg>',
  "section-help-resources": '<svg class="shrink-0" width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M12 6.042A8.967 8.967 0 0 0 6 3.75c-1.052 0-2.062.18-3 .512v14.25A8.987 8.987 0 0 1 6 18c2.305 0 4.408.867 6 2.292m0-14.25a8.966 8.966 0 0 1 6-2.292c1.052 0 2.062.18 3 .512v14.25A8.987 8.987 0 0 0 18 18a8.967 8.967 0 0 0-6 2.292m0-14.25v14.25"/></svg>',
  "section-support-paid": '<svg class="shrink-0" width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M9 12.75 11.25 15 15 9.75m-3-7.036A11.959 11.959 0 0 1 3.598 6 11.99 11.99 0 0 0 3 9.749c0 5.592 3.824 10.29 9 11.623 5.176-1.332 9-6.03 9-11.622 0-1.31-.21-2.571-.598-3.751h-.152c-3.196 0-6.1-1.248-8.25-3.285Z"/></svg>',
  "section-mfa": '<svg class="shrink-0" width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M15.75 5.25a3 3 0 0 1 3 3m3 0a6 6 0 0 1-7.029 5.912c-.563-.097-1.159.026-1.563.43L10.5 17.25H8.25v2.25H6v2.25H2.25v-2.818c0-.597.237-1.17.659-1.591l6.499-6.499c.404-.404.527-1 .43-1.563A6 6 0 0 1 21.75 8.25Z"/></svg>',
  "section-security": '<svg class="shrink-0" width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M12 9v3.75m-9.303 3.376c-.866 1.5.217 3.374 1.948 3.374h14.71c1.73 0 2.813-1.874 1.948-3.374L13.949 3.378c-.866-1.5-3.032-1.5-3.898 0L2.697 16.126ZM12 15.75h.007v.008H12v-.008Z"/></svg>',
  "section-customization-extensibility": '<svg class="shrink-0" width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M9.594 3.94c.09-.542.56-.94 1.11-.94h2.593c.55 0 1.02.398 1.11.94l.213 1.281c.063.374.313.686.645.87.074.04.147.083.22.127.325.196.72.257 1.075.124l1.217-.456a1.125 1.125 0 0 1 1.37.49l1.296 2.247a1.125 1.125 0 0 1-.26 1.431l-1.003.827c-.293.241-.438.613-.43.992a7.723 7.723 0 0 1 0 .255c-.008.378.137.75.43.991l1.004.827c.424.35.534.955.26 1.43l-1.298 2.247a1.125 1.125 0 0 1-1.369.491l-1.217-.456c-.355-.133-.75-.072-1.076.124a6.47 6.47 0 0 1-.22.128c-.331.183-.581.495-.644.869l-.213 1.281c-.09.543-.56.94-1.11.94h-2.594c-.55 0-1.019-.398-1.11-.94l-.213-1.281c-.062-.374-.312-.686-.644-.87a6.52 6.52 0 0 1-.22-.127c-.325-.196-.72-.257-1.076-.124l-1.217.456a1.125 1.125 0 0 1-1.369-.49l-1.297-2.247a1.125 1.125 0 0 1 .26-1.431l1.004-.827c.292-.24.437-.613.43-.991a6.932 6.932 0 0 1 0-.255c.007-.38-.138-.751-.43-.992l-1.004-.827a1.125 1.125 0 0 1-.26-1.43l1.297-2.247a1.125 1.125 0 0 1 1.37-.491l1.216.456c.356.133.751.072 1.076-.124.072-.044.146-.086.22-.128.332-.183.582-.495.644-.869l.214-1.28Z"/><path stroke-linecap="round" stroke-linejoin="round" d="M15 12a3 3 0 1 1-6 0 3 3 0 0 1 6 0Z"/></svg>',
  "section-enterprise": '<svg class="shrink-0" width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M3.75 21h16.5M4.5 3h15M5.25 3v18m13.5-18v18M9 6.75h1.5m-1.5 3h1.5m-1.5 3h1.5m3-6H15m-1.5 3H15m-1.5 3H15M9 21v-3.375c0-.621.504-1.125 1.125-1.125h3.75c.621 0 1.125.504 1.125 1.125V21"/></svg>'
}/]

[#macro featureSection key openByDefault=true tierBadge=""]
[#-- @ftlvariable name="key" type="java.lang.String" --]
[#-- @ftlvariable name="openByDefault" type="boolean" --]
[#-- @ftlvariable name="tierBadge" type="java.lang.String" --]
<details [#if openByDefault]open[/#if] class="group feature-section border-b border-slate-200 last:border-b-0">
  <summary class="list-none [&::-webkit-details-marker]:hidden cursor-pointer flex items-center justify-between py-4">
    <h3 class="text-base font-semibold text-slate-600 inline-flex items-center gap-3">
      ${((_SECTION_ICONS[key])!"")?no_esc}
      [@message.print key=key/]
      [#if tierBadge == "Community"]
        [@button.badgeWithIcon badge="${message.inline('badge-community')}" type="free"/]
      [#elseif tierBadge == "Enterprise"]
        [@button.badgeWithIcon badge="${message.inline('badge-enterprise')}" badgeLink=message.inline('{link}pricing') badgeLinkTarget="_blank" type="enterprise" popovertarget="badge-${key}-tooltip"/]
        [@wrappers.tooltip id="badge-${key}-tooltip" key="badge-tip-requires-enterprise"/]
      [/#if]
    </h3>
    <svg class="shrink-0 transition-transform duration-200 group-open:rotate-180 stroke-subtle-icon" width="20" height="20" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="m19.5 8.25-7.5 7.5-7.5-7.5"/></svg>
  </summary>
  <table class="w-full properties">
    [#nested /]
  </table>
</details>
[/#macro]

[#-- Status icon with tooltip using existing badge tooltip pattern --]
[#macro statusIcon status nameKey=""]
[#-- @ftlvariable name="status" type="java.lang.String" --]
[#-- @ftlvariable name="nameKey" type="java.lang.String" --]
  [#if status == "ACTIVE" || status == "DISCONNECTED"]
    <span class="inline-flex shrink-0 cursor-default" data-status="active" role="img" aria-label="${message.inline('status-included')}" [#if nameKey?has_content]popovertarget="status-tip-${nameKey}"[/#if]>
      <svg class="fill-active-icon opacity-80" width="18" height="18" viewBox="0 0 20 20" xmlns="http://www.w3.org/2000/svg"><path fill-rule="evenodd" d="M10 18a8 8 0 1 0 0-16 8 8 0 0 0 0 16Zm3.857-9.809a.75.75 0 0 0-1.214-.882l-3.483 4.79-1.88-1.88a.75.75 0 1 0-1.06 1.061l2.5 2.5a.75.75 0 0 0 1.137-.089l4-5.5Z" clip-rule="evenodd"/></svg>
    </span>
    [#if nameKey?has_content][@wrappers.tooltip id="status-tip-${nameKey}" key="status-included"/][/#if]
  [#elseif status == "FREE"]
    <span class="inline-flex shrink-0 cursor-default" data-status="free" role="img" aria-label="${message.inline('status-free')}" [#if nameKey?has_content]popovertarget="status-tip-${nameKey}"[/#if]>
      <svg class="stroke-active-icon opacity-80" width="18" height="18" fill="none" stroke-width="1.5" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><path stroke-linecap="round" stroke-linejoin="round" d="M9 12.75 11.25 15 15 9.75M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z"/></svg>
    </span>
    [#if nameKey?has_content][@wrappers.tooltip id="status-tip-${nameKey}" key="status-free"/][/#if]
  [#elseif status == "PENDING"]
    <span class="inline-flex shrink-0 cursor-default" data-status="pending" role="img" aria-label="${message.inline('status-pending')}" [#if nameKey?has_content]popovertarget="status-tip-${nameKey}"[/#if]>
      <svg class="stroke-pending-icon" width="18" height="18" fill="none" stroke-width="1.5" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><path stroke-linecap="round" stroke-linejoin="round" d="M16.023 9.348h4.992v-.001M2.985 19.644v-4.992m0 0h4.992m-4.993 0 3.181 3.183a8.25 8.25 0 0 0 13.803-3.7M4.031 9.865a8.25 8.25 0 0 1 13.803-3.7l3.181 3.182m0-4.991v4.99"/></svg>
    </span>
    [#if nameKey?has_content][@wrappers.tooltip id="status-tip-${nameKey}" key="status-pending"/][/#if]
  [#else]
    <span class="inline-flex shrink-0 cursor-default" data-status="disabled" role="img" aria-label="${message.inline('status-not-included')}" [#if nameKey?has_content]popovertarget="status-tip-${nameKey}"[/#if]>
      <svg class="fill-lock-icon" width="18" height="18" viewBox="0 0 20 20" xmlns="http://www.w3.org/2000/svg"><path fill-rule="evenodd" d="M10 1a4.5 4.5 0 0 0-4.5 4.5V9H5a2 2 0 0 0-2 2v6a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-6a2 2 0 0 0-2-2h-.5V5.5A4.5 4.5 0 0 0 10 1Zm3 8V5.5a3 3 0 1 0-6 0V9h6Z" clip-rule="evenodd"/></svg>
    </span>
    [#if nameKey?has_content][@wrappers.tooltip id="status-tip-${nameKey}" key="status-not-included"/][/#if]
  [/#if]
[/#macro]

[#-- Features & support card shell. Nested content is the section list. Uses plain marker classes
     (features-card-toggle / features-card-chevron) instead of Tailwind's group-open:, which matches any open
     "group" ancestor and would rotate every child chevron because this wrapper is always open. Its chevron is
     driven by a rule in fusionauth-admin.css. --]
[#macro featuresCard]
<details open class="features-card-toggle feature-section mt-8">
  <summary class="list-none [&::-webkit-details-marker]:hidden flex items-center justify-between cursor-pointer pb-3 border-b border-slate-200">
    <h3 class="text-lg font-semibold tracking-[-0.01em] text-slate-900">[@message.print key="features-section-header"/]</h3>
    <svg class="features-card-chevron shrink-0 transition-transform duration-200 stroke-subtle-icon" width="20" height="20" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="m19.5 8.25-7.5 7.5-7.5-7.5"/></svg>
  </summary>
  <div>
  <div class="flex flex-col">
    [#nested]
  </div>[#-- end flex col --]
  </div>[#-- end content padding --]
</details>[#-- end Features & support card --]
[/#macro]

[#-- iMFA dashboard. tenants/metrics/total* counts are passed explicitly rather than read as bare
     globals, so this macro doesn't silently depend on the root data-model of the calling page. --]
[#macro imfaDashboard tenants metrics totalMFAFailed totalMFASucceeded totalMFAChallenges]
[#-- @ftlvariable name="tenants" type="java.util.Map<java.util.UUID, io.fusionauth.domain.Tenant>" --]
[#-- @ftlvariable name="metrics" type="io.fusionauth.domain.reactor.ReactorMetrics" --]
[#-- @ftlvariable name="totalMFAFailed" type="java.lang.Long" --]
[#-- @ftlvariable name="totalMFASucceeded" type="java.lang.Long" --]
[#-- @ftlvariable name="totalMFAChallenges" type="java.lang.Long" --]
<details open id="intelligent-mfa-dashboard" class="group feature-section mt-10">
  <summary class="[&::-webkit-details-marker]:hidden border-b border-slate-200 flex items-center justify-between pb-3 cursor-pointer list-none">
    <h2 class="text-lg font-semibold text-slate-800 inline-flex items-center gap-2">[@message.print key="mfa-metrics"/][@wrappers.tooltipIcon id="tip-imfa-dashboard" tooltipKey="{tooltip}intelligent-mfa-dashboard-section" wide=true/]</h2>
    <svg class="shrink-0 transition-transform duration-200 group-open:rotate-180 stroke-subtle-icon" width="20" height="20" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="m19.5 8.25-7.5 7.5-7.5-7.5"/></svg>
  </summary>

  <div class="py-6 px-5">
    <div class="pt-6">
      [#if (status.imfaWebhooks != "ACTIVE")]
        <div class="flex items-start gap-2 px-4 py-3 rounded-md bg-active-bg border border-active-border mb-4" data-testid="imfa-dashboard-banner">
          <svg class="shrink-0 mt-px stroke-active-icon" width="18" height="18" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M9 12.75 11.25 15 15 9.75m-3-7.036A11.959 11.959 0 0 1 3.598 6 11.99 11.99 0 0 0 3 9.749c0 5.592 3.824 10.29 9 11.623 5.176-1.332 9-6.03 9-11.622 0-1.31-.21-2.571-.598-3.751h-.152c-3.196 0-6.1-1.248-8.25-3.285Z"/></svg>
          <p class="text-sm text-slate-700">[@linkedMessage key="imfa-dashboard-banner" links=[message.inline('{link}pricing')]/]</p>
        </div>
      [/#if]
      <p class="text-sm font-semibold text-slate-800 mb-4">[@message.print key="mfa-challenges-all-tenants"/]</p>
      <div class="flex gap-4">
        [#-- Failed --]
        <div class="flex-1 rounded text-center py-5 px-4 bg-slate-50">
          <div class="flex items-center justify-center gap-2 mb-3">
            <svg class="stroke-danger-icon" width="22" height="22" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M12 9v3.75m9-.75a9 9 0 1 1-18 0 9 9 0 0 1 18 0Zm-9 3.75h.008v.008H12v-.008Z"/></svg>
            <span class="text-base font-normal uppercase tracking-wide text-slate-600">[@message.print key="mfa-metrics-failed"/]</span>
          </div>
          [#if (status.imfaWebhooks == "ACTIVE")]<span class="text-4xl font-medium block text-center text-slate-600">${totalMFAFailed?string('#,###')}</span>[#else]<span class="text-4xl font-medium text-slate-400 block text-center ml-4">[@message.print key="na"/]</span>[/#if]
        </div>
        [#-- Succeeded --]
        <div class="flex-1 rounded text-center py-5 px-4 bg-slate-50">
          <div class="flex items-center justify-center gap-2 mb-3">
            <svg class="stroke-active-icon opacity-80" width="22" height="22" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M9 12.75 11.25 15 15 9.75M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z"/></svg>
            <span class="text-base font-normal uppercase tracking-wide text-slate-600">[@message.print key="mfa-metrics-succeeded"/]</span>
          </div>
          [#if (status.imfaWebhooks == "ACTIVE")]<span class="text-4xl font-medium block text-center text-slate-600">${totalMFASucceeded?string('#,###')}</span>[#else]<span class="text-4xl font-medium text-slate-400 block text-center ml-4">[@message.print key="na"/]</span>[/#if]
        </div>
        [#-- Challenged --]
        <div class="flex-1 rounded text-center py-5 px-4 bg-slate-50">
          <div class="flex items-center justify-center gap-2 mb-3">
            <svg class="stroke-neutral-icon" width="22" height="22" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M9 12.75 11.25 15 15 9.75m-3-7.036A11.959 11.959 0 0 1 3.598 6 11.99 11.99 0 0 0 3 9.749c0 5.592 3.824 10.29 9 11.623 5.176-1.332 9-6.03 9-11.622 0-1.31-.21-2.571-.598-3.751h-.152c-3.196 0-6.1-1.248-8.25-3.285Z"/></svg>
            <span class="text-base font-normal uppercase tracking-wide text-slate-600">[@message.print key="mfa-metrics-challenges"/]</span>
          </div>
          [#if (status.imfaWebhooks == "ACTIVE")]<span class="text-4xl font-medium block text-center text-slate-600">${totalMFAChallenges?string('#,###')}</span>[#else]<span class="text-4xl font-medium text-slate-400 block text-center ml-4">[@message.print key="na"/]</span>[/#if]
        </div>
      </div>

      <hr class="border-slate-200 mb-6"/>
      <p class="text-sm font-semibold text-slate-800 mb-3">[@message.print key="mfa-challenges-per-tenant"/]</p>

      [@form.dataTable]
        <thead>
        <tr>
          [@form.plainHeader key="name" /]
          [@form.plainHeader key="mfa-metrics-failed" /]
          [@form.plainHeader key="mfa-metrics-succeeded" /]
          [@form.plainHeader key="mfa-metrics-challenges" /]
        </tr>
        </thead>
        [@form.tableBody]
          [#list tenants?values as tenant]
            [@form.tableRow]
              [@form.dataCell]${properties.display(tenant, "name")}[/@form.dataCell]
              [@form.dataCell]
                [#assign failedCount = properties.display(metrics.mfaMetrics(tenant.id)!{}, "failedAttemptCount") /]
                [#if failedCount != "0" && failedCount != "\x2013"]
                  <span class="inline-flex items-center gap-1">
                    [@helpers.icon fileName="exclamation-triangle" size=4 w=16 h=16/]
                    ${failedCount}
                  </span>
                [#else]
                  ${failedCount}
                [/#if]
              [/@form.dataCell]
              [@form.dataCell]
                [#assign succeededCount = properties.display(metrics.mfaMetrics(tenant.id)!{}, "successCount") /]
                [#if succeededCount != "0" && succeededCount != "\x2013"]
                  <span class="inline-flex items-center gap-1">
                    [@helpers.icon fileName="check2-circle" size=4 w=16 h=16/]
                    ${succeededCount}
                  </span>
                [#else]
                  ${succeededCount}
                [/#if]
              [/@form.dataCell]
              [@form.dataCell]
                [#assign challengeCount = properties.display(metrics.mfaMetrics(tenant.id)!{}, "challengeCount") /]
                [#if challengeCount != "0" && challengeCount != "\x2013"]
                  <span class="inline-flex items-center gap-1">
                    [@helpers.icon fileName="shield-check" size=4 w=16 h=16/]
                    ${challengeCount}
                  </span>
                [#else]
                  ${challengeCount}
                [/#if]
              [/@form.dataCell]
            [/@form.tableRow]
          [/#list]
        [/@form.tableBody]
      [/@form.dataTable]
    </div>
  </div>
</details>
[/#macro]

[#-- Breached password dashboard. tenants/metrics/total* counts are passed explicitly, as in imfaDashboard above.
     breachedRequiringActionQueryString is IndexAction's @FTLVariable exposing
     ElasticsearchUserSearchEngine.BREACHED_REQUIRING_ACTION_QUERY_STRING, so the query can't drift. --]
[#macro breachedPasswordDashboard tenants metrics totalActionRequired totalPasswordsBreached totalPasswordsChecked breachedRequiringActionQueryString]
[#-- @ftlvariable name="tenants" type="java.util.Map<java.util.UUID, io.fusionauth.domain.Tenant>" --]
[#-- @ftlvariable name="metrics" type="io.fusionauth.domain.reactor.ReactorMetrics" --]
[#-- @ftlvariable name="totalActionRequired" type="int" --]
[#-- @ftlvariable name="totalPasswordsBreached" type="int" --]
[#-- @ftlvariable name="totalPasswordsChecked" type="int" --]
[#-- @ftlvariable name="breachedRequiringActionQueryString" type="java.lang.String" --]
[#local breachedLink = "/admin/user/?queryString=${breachedRequiringActionQueryString?url}"/]
<details open id="breached-password-dashboard" class="group feature-section mt-10">
  <summary class="[&::-webkit-details-marker]:hidden border-b border-slate-200 flex items-center justify-between pb-3 cursor-pointer list-none">
    <h2 class="text-lg font-semibold text-slate-800 inline-flex items-center gap-2">[@message.print key="breached-dashboard-header"/][@wrappers.tooltipIcon id="tip-breached-dashboard" tooltipKey="{tooltip}breached-password-dashboard" wide=true/]</h2>
    <svg class="shrink-0 transition-transform duration-200 group-open:rotate-180 stroke-subtle-icon" width="20" height="20" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="m19.5 8.25-7.5 7.5-7.5-7.5"/></svg>
  </summary>

  <div class="py-6 px-5">
    <div class="pt-6">

      [#if (!status.licensed || (status.licenseAttributes?has_content && (status.licenseAttributes["LicensedPlan"]!"") == "Community"))]
        <div class="flex items-start gap-2 px-4 py-3 rounded-md bg-active-bg border border-active-border mb-4" data-testid="breached-dashboard-banner">
          <svg class="shrink-0 mt-px stroke-active-icon" width="18" height="18" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M15.75 5.25a3 3 0 0 1 3 3m3 0a6 6 0 0 1-7.029 5.912c-.563-.097-1.159.026-1.563.43L10.5 17.25H8.25v2.25H6v2.25H2.25v-2.818c0-.597.237-1.17.659-1.591l6.499-6.499c.404-.404.527-1 .43-1.563A6 6 0 0 1 21.75 8.25Z"/></svg>
          <p class="text-sm text-slate-700">[@linkedMessage key="breached-dashboard-banner" links=[message.inline('{link}pricing')]/]</p>
        </div>
      [/#if]

      <h3 class="text-base font-semibold text-slate-600 mb-3">[@message.print key="breach-overview-header"/]</h3>

      <div class="flex flex-col gap-4">
        [#if (status.licensed && !(status.licenseAttributes?has_content && (status.licenseAttributes["LicensedPlan"]!"") == "Community")) && totalActionRequired > 0]
          <div class="flex items-start gap-2 px-4 py-3 rounded-md bg-amber-50 border border-amber-200">
            <svg width="20" height="20" fill="none" stroke-width="1.5" viewBox="0 0 24 24" class="shrink-0 stroke-warning-icon"><path stroke-linecap="round" stroke-linejoin="round" d="M12 9v3.75m-9.303 3.376c-.866 1.5.217 3.374 1.948 3.374h14.71c1.73 0 2.813-1.874 1.948-3.374L13.949 3.378c-.866-1.5-3.032-1.5-3.898 0L2.697 16.126ZM12 15.75h.007v.008H12v-.008Z"/></svg>
            <div class="flex-1 text-sm text-amber-800 mt-px">
              [#if totalActionRequired > 1]
                [@button.inlineLink href=breachedLink class="font-semibold underline hover:opacity-80 text-amber-800"]${totalActionRequired?string('#,###')} [@message.print key="breach-warning-users"/][/@button.inlineLink] [@message.print key="breach-warning-plural"/]
              [#else]
                [@button.inlineLink href=breachedLink class="font-semibold underline hover:opacity-80 text-amber-800"][@message.print key="breach-warning-user"/][/@button.inlineLink] [@message.print key="breach-warning-singular"/]
              [/#if]
              <span>[@message.print key="breach-warning-action"/]</span>
            </div>
          </div>
        [/#if]
        <div class="flex gap-4">
          [#-- Breached --]
          <div class="flex-1 rounded text-center py-5 px-4 bg-slate-50">
            <div class="flex items-center justify-center gap-2 mb-3">
              <svg class="stroke-warning-icon" width="22" height="22" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M12 9v3.75m-9.303 3.376c-.866 1.5.217 3.374 1.948 3.374h14.71c1.73 0 2.813-1.874 1.948-3.374L13.949 3.378c-.866-1.5-3.032-1.5-3.898 0L2.697 16.126ZM12 15.75h.007v.008H12v-.008Z"/></svg>
              <span class="text-base font-normal uppercase tracking-wide text-slate-600">[@message.print key="total-breached"/]</span>
            </div>
            [#if (status.licensed && !(status.licenseAttributes?has_content && (status.licenseAttributes["LicensedPlan"]!"") == "Community"))][@button.inlineLink href=breachedLink id="breached-count-total" class="text-4xl font-medium block text-center hover:underline text-indigo-600"]${totalPasswordsBreached?string('#,###')}[/@button.inlineLink][#else]<span class="text-4xl font-medium text-slate-400 block text-center ml-4">[@message.print key="na"/]</span>[/#if]
          </div>
          [#-- Needs Action --]
          <div class="flex-1 rounded text-center py-5 px-4 bg-slate-50">
            <div class="flex items-center justify-center gap-2 mb-3">
              <svg class="stroke-danger-icon" width="22" height="22" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M12 9v3.75m9-.75a9 9 0 1 1-18 0 9 9 0 0 1 18 0Zm-9 3.75h.008v.008H12v-.008Z"/></svg>
              <span class="text-base font-normal uppercase tracking-wide text-slate-600">[@message.print key="total-remaining-breaches"/]</span>
            </div>
            [#if (status.licensed && !(status.licenseAttributes?has_content && (status.licenseAttributes["LicensedPlan"]!"") == "Community"))][@button.inlineLink href=breachedLink id="breached-count-action-required" class="text-4xl font-medium block text-center hover:underline text-indigo-600"]${totalActionRequired?string('#,###')}[/@button.inlineLink][#else]<span class="text-4xl font-medium text-slate-400 block text-center ml-4">[@message.print key="na"/]</span>[/#if]
          </div>
          [#-- Checked --]
          <div class="flex-1 rounded text-center py-5 px-4 bg-slate-50">
            <div class="flex items-center justify-center gap-2 mb-3">
              <svg class="stroke-neutral-icon" width="22" height="22" fill="none" stroke-width="1.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M9 12.75 11.25 15 15 9.75m-3-7.036A11.959 11.959 0 0 1 3.598 6 11.99 11.99 0 0 0 3 9.749c0 5.592 3.824 10.29 9 11.623 5.176-1.332 9-6.03 9-11.622 0-1.31-.21-2.571-.598-3.751h-.152c-3.196 0-6.1-1.248-8.25-3.285Z"/></svg>
              <span class="text-base font-normal uppercase tracking-wide text-slate-600">[@message.print key="total-checked"/]</span>
            </div>
            [#if (status.licensed && !(status.licenseAttributes?has_content && (status.licenseAttributes["LicensedPlan"]!"") == "Community"))]<span class="text-4xl font-medium block text-center text-slate-600">${totalPasswordsChecked?string('#,###')}</span>[#else]<span class="text-4xl font-medium text-slate-400 block text-center ml-4">[@message.print key="na"/]</span>[/#if]
          </div>
        </div>
      </div>

      [#-- Breakdown per tenant --]
      <div class="border-t border-slate-200 my-6"></div>
      <h3 class="text-base font-semibold text-slate-600 mb-4">[@message.print key="breach-details-header"/]</h3>

      [@form.dataTable]
        <thead>
        <tr class="bg-slate-50 border-y border-slate-200">
          [@form.plainHeader key="name" /]
          [@form.plainHeader key="enabled" /]
          [@form.plainHeader key="total-breached" /]
          [@form.plainHeader key="total-remaining-breaches" /]
          [@form.plainHeader key="total-checked" /]
        </tr>
        </thead>
        [@form.tableBody]
          [#list tenants?values as tenant]
            [@form.tableRow]
              [@form.dataCell]${properties.display(tenant, "name")}[/@form.dataCell]
              [@form.dataCell]${properties.display(tenant.passwordValidationRules.breachDetection, "enabled")}[/@form.dataCell]
              [@form.dataCell]${properties.display(metrics.breachedPasswordMetrics(tenant.id)!{}, "totalBreached()")}[/@form.dataCell]
              [@form.dataCell]${properties.display(metrics.breachedPasswordMetrics(tenant.id)!{}, "actionRequired")}[/@form.dataCell]
              [@form.dataCell]${properties.display(metrics.breachedPasswordMetrics(tenant.id)!{}, "passwordsCheckedCount")}[/@form.dataCell]
            [/@form.tableRow]
          [/#list]
        [/@form.tableBody]
      [/@form.dataTable]

    </div>
  </div>
</details>
[/#macro]

[#-- Starter plans never show Threat Detection as active: some Starter license JWTs incorrectly grant
     FusionAuthThreatDetection, so ignore status.threatDetection when the plan is Starter. --]
[#assign _isStarterPlan = status.licenseAttributes?has_content && (status.licenseAttributes["LicensedPlan"]!"") == "Starter"/]
[#assign _tdStatus = _isStarterPlan?then("DISABLED", status.threatDetection)/]

[#-- CIMD domains and token exchange have no reactor key yet: enabled on an Enterprise plan, locked otherwise.
     Replace _enterpriseStatus with status.<key> once the keys exist. --]
[#assign _enterpriseStatus = (status.licensed && status.licenseAttributes?has_content && (status.licenseAttributes["LicensedPlan"]!"") == "Enterprise")?then("ACTIVE", "DISABLED")/]

[#-- Plan & Features sections and their rows. A row's "status" is the reactor key it follows (status.<key>),
                           or _tdStatus for threat-detection features. A section-level "status" is the default for its rows
                           ("ACTIVE" for the always-on sections: Core platform, Help & resources). "link" and "configure"
                           default to the row key (true) or name another key. Rendered by macros.featureRows. --]
[#assign featureSections = [
    {"key": "section-core", "openByDefault": false, "tierBadge": "Community", "status": "ACTIVE", "rows": [
      {"key": "oauth-token-mgmt", "link": true, "configure": true},
      {"key": "password-rules", "link": true, "configure": true},
      {"key": "password-hashing", "link": true, "configure": true},
      {"key": "account-lockout", "link": true, "configure": true},
      {"key": "user-mgmt-core", "link": true, "configure": true},
      {"key": "family-modeling-coppa", "link": true, "configure": true},
      {"key": "privacy-compliance", "link": true, "configure": true},
      {"key": "theming-localization", "link": true, "configure": true},
      {"key": "sso", "link": true, "configure": true},
      {"key": "social-oidc-logins", "link": true, "configure": true},
      {"key": "saml-sp", "link": true, "configure": true},
      {"key": "passwordless-magic-links", "link": true, "configure": true},
      {"key": "authenticator-app", "link": true, "configure": true},
      {"key": "email-messaging-core", "link": true, "configure": true},
      {"key": "standard-webhooks", "link": true, "configure": true},
      {"key": "basic-lambdas", "link": true, "configure": true},
      {"key": "reports-core", "link": true, "configure": true},
      {"key": "deployment-flexibility", "links": ["self-hosted", "cloud"]},
      {"key": "terraform-provider", "link": "terraform"},
      {"key": "kickstart", "link": true}
    ]},
    {"key": "section-help-resources", "openByDefault": false, "tierBadge": "Community", "status": "ACTIVE", "rows": [
      {"key": "docs-api", "links": ["docs", "api-reference"]},
      {"key": "quickstarts", "link": true, "linkText": "explore-quickstarts-link"},
      {"key": "sdks-client-libs", "link": "sdks", "linkText": "browse-sdks-link"},
      {"key": "auth-articles", "links": ["auth-articles", "ai-articles"]},
      {"key": "community-forum", "link": true, "linkText": "ask-question-link"},
      {"key": "bugs-features", "link": "github-issues", "linkText": "github-issue-link"}
    ]},
    {"key": "section-support-paid", "openByDefault": false, "tierBadge": "Enterprise", "rows": [
      [#-- No reactor key for this feature (not gated by a license flag); tierBadge is a manual override, not derived from planStatus(). --]
      {"key": "dedicated-onboarding", "poc": true},
      {"key": "support-24-7", "link": true, "poc": true},
      {"key": "live-engineering", "poc": true},
      {"key": "dedicated-slack", "poc": true},
      {"key": "security-compliance", "poc": true},
      {"key": "availability-sla", "link": true},
      {"key": "ha-hosting", "link": true, "tier": "AddOn"},
      {"key": "hipaa-baa", "link": true}
    ]},
    {"key": "section-authentication", "rows": [
      {"key": "universalApplication", "status": status.universalApplication, "link": true, "configure": true, "tier": "FreeKey", "links": []},
      {"key": "cimd-domains", "status": status.cimd, "link": true, "configure": true, "tier": "Enterprise"},
      {"key": "token-exchange", "status": status.tokenExchange, "link": true, "configure": true, "tier": "Enterprise"},
      {"key": "webAuthnPlatform", "status": status.webAuthn, "link": true, "configure": true, "tier": "FreeKey", "links": []},
      {"key": "webAuthnBiometrics", "status": status.webAuthn, "link": true, "configure": true, "tier": "FreeKey", "links": []},
      {"key": "webAuthnRoaming", "status": status.webAuthnRoamingAuthenticators, "link": true, "configure": true, "tier": "Enterprise"},
      {"key": "saml-idp-initiated", "status": status.advancedIdentityProviders, "link": true, "configure": true, "tier": "Starter"},
      {"key": "gaming-platform-logins", "status": status.advancedIdentityProviders, "link": true, "configure": true, "tier": "Starter"},
      {"key": "captcha", "status": _tdStatus, "link": true, "configure": "threat-tenant", "tier": "Enterprise"}
    ]},
    {"key": "section-mfa", "rows": [
      {"key": "advancedMultiFactorAuthentication", "status": status.advancedMultiFactorAuthentication, "link": true, "configure": true, "tier": "Starter"},
      {"key": "intelligent-mfa", "status": status.intelligentMFA, "link": true, "configure": true, "tier": "Starter"},
      {"key": "intelligent-mfa-signal-overrides", "status": status.clientRiskConfiguration, "link": true, "configure": true, "tier": "Enterprise"},
      {"key": "applicationMfa", "status": status.applicationMultiFactorAuthentication, "link": true, "configure": true, "tier": "Enterprise"},
      {"key": "multiFactorLambdas", "status": status.multiFactorLambdas, "link": true, "configure": true, "tier": "Enterprise"},
      {"key": "mfa-event-webhooks", "status": status.imfaWebhooks, "link": true, "configure": true, "tier": "Enterprise"}
    ]},
    {"key": "section-security", "rows": [
      {"key": "breachedPasswordDetection", "status": status.breachedPasswordDetection, "link": true, "configure": true, "tier": "Starter"},
      {"key": "intelligent-mfa-dashboard", "status": status.imfaWebhooks, "link": true, "configure": true, "tier": "Enterprise"},
      {"key": "ipGeoLocation", "status": status.ipGeoLocation, "link": true, "configure": true, "tier": "Enterprise"},
      [#-- No dedicated admin UI route yet (will be the tenant Security tab); reuse {configureLink}threat-tenant to land on the Tenants list, as captcha/impossible-travel/threatDetection/ip-acl do. --]
      {"key": "ipReputation", "status": status.ipReputation, "link": true, "configure": "threat-tenant", "tier": "Starter"},
      {"key": "userAgentReputation", "status": status.userAgentReputation, "link": true, "configure": "threat-tenant", "tier": "Starter"},
      {"key": "impossible-travel", "status": _tdStatus, "link": true, "configure": "threat-tenant", "tier": "Enterprise"},
      {"key": "threatDetection", "status": _tdStatus, "link": true, "configure": "threat-tenant", "tier": "Enterprise"},
      {"key": "ip-acl", "status": _tdStatus, "link": true, "configure": "threat-tenant", "tier": "Enterprise"},
      {"key": "registration-locking", "status": _tdStatus, "link": true, "configure": "threat-tenant", "tier": "Enterprise"},
      {"key": "rate-limiting", "status": _tdStatus, "link": true, "configure": "threat-tenant", "tier": "Enterprise"},
      {"key": "threat-notification-emails", "status": _tdStatus, "link": true, "configure": "threat-tenant", "tier": "Enterprise"},
      {"key": "threat-notification-webhooks", "status": _tdStatus, "link": true, "configure": "webhooks", "tier": "Enterprise"}
    ]},
    {"key": "section-customization-extensibility", "rows": [
      {"key": "applicationThemes", "status": status.applicationThemes, "link": true, "configure": true, "tier": "Starter"},
      {"key": "advancedRegistration", "status": status.advancedRegistration, "link": true, "configure": true, "tier": "Starter"},
      {"key": "advancedLambdas", "status": status.advancedLambdas, "link": true, "configure": true, "tier": "Enterprise"},
      {"key": "connectors", "status": status.connectors, "link": true, "configure": true, "tier": "Starter", "limitNote": "limit-note-starter", "limitValue": 1},
      {"key": "advancedOAuthScopes", "status": status.advancedOAuthScopes, "link": true, "configure": true, "tier": "Enterprise"}
    ]},
    {"key": "section-enterprise", "rows": [
      {"key": "scimServer", "status": status.scimServer, "link": true, "configure": true, "tier": "Enterprise"},
      {"key": "tenantManagerApplication", "status": status.tenantManagerApplication, "link": true, "configure": true, "tier": "Enterprise"},
      {"key": "entityManagement", "status": status.entityManagement, "link": true, "configure": true, "tier": "Starter", "limitNote": "limit-note-starter", "limitValue": 100},
      {"key": "dPoP", "status": status.dPoP, "link": true, "tier": "Enterprise"},
      {"key": "legacyAdapter", "status": status.legacyAdapter, "link": true, "tier": "Enterprise", "visible": (allowSubClaimOverride!false)}
    ]}
  ]/]

[#function getFeatureSections]
    [#return featureSections/]
[/#function]

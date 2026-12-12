[#ftl/]
[#-- Card-rendering macros for the Integrations page (index.ftl), matching the convention in
     web/templates/admin/webhook/_macros.ftl. --]

[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/admin-button.ftl" as button/]

[#-- @ftlvariable name="LOGO_TYPE_LETTERMARK" type="java.lang.String" --]
[#-- @ftlvariable name="LOGO_TYPE_WORDMARK" type="java.lang.String" --]
[#-- @ftlvariable name="LOGO_TYPE_WORDMARK_COMPACT" type="java.lang.String" --]
[#assign LOGO_TYPE_LETTERMARK = "lettermark"/]
[#assign LOGO_TYPE_WORDMARK = "wordmark"/]
[#assign LOGO_TYPE_WORDMARK_COMPACT = "wordmark-compact"/]

[#-- Compact card: icon/logo + title + message + CTA(s). logoType sets the icon box shape --
     "lettermark" (default, square) for icon-style marks, "wordmark" (wide) for text-based logos,
     "wordmark-compact" (narrower wordmark) for the Partners roster's varied aspect ratios.
     hideTitle skips the h3 for wordmark logos that already spell out the title (don't set it
     when the title carries info the logo doesn't, e.g. "Amazon EKS" vs a logo that just says
     "AWS"). iconSize "small" shows the icon small at the top right instead of large above the title. --]
[#macro compactCard card]
  [#-- @ftlvariable name="card" type="java.util.Map<java.lang.String, java.lang.Object>" --]
  [#local logoType = card.logoType!LOGO_TYPE_LETTERMARK /]
  [#-- Height is fixed at h-12 across every type so every card's title starts at the same vertical
       position, regardless of whether its logo is a square lettermark or a wide wordmark -- only
       width varies, to keep wordmarks legible without squishing them into a square box. --]
  [#local boxClass = "w-12 h-12" /]
  [#if logoType == LOGO_TYPE_WORDMARK][#local boxClass = "w-40 h-12" /]
  [#elseif logoType == LOGO_TYPE_WORDMARK_COMPACT][#local boxClass = "w-28 h-12" /]
  [/#if]
  [#-- logoBoxClass overrides the type-derived box size for a logo whose aspect ratio doesn't match
       (e.g. the AWS wordmark is narrower than the standard wordmark box). --]
  [#if card.logoBoxClass??][#local boxClass = card.logoBoxClass /][/#if]
  [#-- Every card has a message -- padding is fixed, not conditional on its presence. compactPadding
       opts into tighter p-5 for lighter cards (icon + short message + button only, no logo), vs.
       the standard p-6 everyone else uses. --]
  [#-- FusionAuth Free Cloud: the card rises a little on hover. --]
  <div class="border border-gray-200 rounded-lg ${(card.compactPadding!false)?then('p-5', 'p-6')} hover:shadow-lg hover:-translate-y-1 transition duration-200 ease-out motion-reduce:transition-none motion-reduce:hover:translate-y-0 bg-white flex flex-col">
    [#-- FusionAuth Free Cloud: iconSize "small" puts a small icon at the top right, on the row of the title. The
         default, "large", keeps the icon box above the title. --]
    [#if (card.iconSize!"large") == "small"]
      <div class="flex items-start justify-between gap-3 mb-2">
        [#if !(card.hideTitle!false)]
          <h3 class="pt-1 text-base font-medium text-slate-700">${card.title}</h3>
        [/#if]
        [#if card.iconSvg??]
          <div class="flex size-9 shrink-0 items-center justify-center overflow-hidden rounded text-indigo-600 bg-sky-100 [&_svg]:size-5">
            ${card.iconSvg?no_esc}
          </div>
        [#elseif card.logoSrc??]
          <div class="flex size-9 shrink-0 items-center justify-center overflow-hidden rounded">
            <img class="w-full h-full object-contain ${card.logoClass!""}" src="${card.logoSrc}" alt="">
          </div>
        [/#if]
      </div>
    [#else]
      [#if card.iconSvg??]
        <div class="w-12 h-12 flex items-center justify-center flex-shrink-0 overflow-hidden rounded-lg mb-4 text-indigo-600 bg-sky-100">
          ${card.iconSvg?no_esc}
        </div>
      [#elseif card.logoSrc??]
        <div class="flex flex-nowrap items-start gap-1 mb-4">
          <div class="${boxClass} flex items-center justify-start flex-shrink-0 overflow-hidden rounded-lg">
            <img class="w-full h-full object-contain object-left ${card.logoClass!""}" src="${card.logoSrc}" alt="${(card.hideTitle!false)?then(card.title, '')}">
          </div>
          [#if card.badges??]
            [#list card.badges as badge]
              <img class="w-12 h-12 flex-shrink-0" src="${badge.src}" alt="${badge.alt}">
            [/#list]
          [/#if]
        </div>
      [/#if]
      [#if !(card.hideTitle!false)]
        <h3 class="text-base font-medium text-slate-700 mb-2">${card.title}</h3>
      [/#if]
    [/#if]
    [#if card.message??]
      <p class="text-sm font-normal text-gray-600 mb-4">${card.message?no_esc}</p>
    [/#if]
    <div class="flex flex-nowrap gap-3 mt-auto pt-4 items-center [&_svg]:size-4 [&_span]:whitespace-nowrap">
      [#if card.button1Text?? || card.button1TextKey??]
        [@button.secondaryIconLinkWithText href=card.button1Address!"#"
          text=card.button1Text?has_content?then(card.button1Text?no_esc, "")
          textKey=card.button1TextKey!""
          target=card.button1Target!"_blank"
          useIcon=card.button1Icon?has_content?then("true", "false")
          icon=card.button1Icon!""
          iconPosition=card.button1IconPosition!"left" /]
      [/#if]
      [#if card.button2Text??]
        [@button.inlineLink href=card.button2Address!"#" target=card.button2Target!"_blank" class="text-sm text-indigo-600 hover:text-indigo-500 hover:underline font-medium focus:outline-none focus:underline whitespace-nowrap"]${card.button2Text}[/@button.inlineLink]
      [/#if]
    </div>
  </div>
[/#macro]

[#-- Small icon + title + subtitle card, used for the Partners "areas of expertise" grid. --]
[#macro infoBox item]
  [#-- @ftlvariable name="item" type="java.util.Map<java.lang.String, java.lang.Object>" --]
  <div class="border border-slate-200 rounded-lg p-5 bg-white flex gap-3 items-start">
    <div class="w-9 h-9 flex-shrink-0 rounded-lg flex items-center justify-center ${item.iconColorClass} ${item.iconBgClass}">
      ${item.iconSvg?no_esc}
    </div>
    <div>
      <p class="text-base font-medium text-slate-700">${item.title}</p>
      <p class="text-sm text-slate-500">${item.subtitle}</p>
    </div>
  </div>
[/#macro]

[#-- Icon + title + body-text-with-inline-links card, used for Find-a-partner/Become-a-partner. --]
[#macro compactCardGrid cards=[] id=""]
  [#-- @ftlvariable name="cards" type="java.util.List" --]
  [#-- @ftlvariable name="id" type="java.lang.String" --]
  <div id="grid-${id}" class="grid gap-6 grid-cols-1 sm:grid-cols-2 lg:grid-cols-[repeat(auto-fill,minmax(300px,1fr))]">
    [#list cards as card]
      [@compactCard card=card/]
    [/#list]
  </div>
[/#macro]

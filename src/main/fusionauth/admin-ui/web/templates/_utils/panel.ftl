[#ftl/]

[#import "helpers.ftl" as helpers/]
[#import "message.ftl" as message/]

[#macro full titleKey="" titleValues=[] displayTotal=0 displayTotalItemsKey="page-title"]
  [#if titleKey != ""]
    <h2 class="text-xl font-semibold text-slate-900 mb-6">[@message.print key=titleKey values=titleValues/]</h2>
  [/#if]
  <main>
    [#nested/]
    [@totalItems displayTotal displayTotalItemsKey/]
  </main>
[/#macro]

[#macro totalItems total itemKey="page-title"]
[#-- Show this total after 5 items. Up until a handful, you can visually count quite easily. --]
[#if total gt 5]
    [#--
       Not sure why, but the default grouping separator should be a comma - but it is showing up as a space unless I explictly extend the decimal formatter and specify the groupingSeparator.
       See the same usage in totals.ftl and it works fine without having to specify the groupingSeparator. WTF?
     --]
  <span class="text-sm text-slate-700 font-normal">${total?string[",##0;; groupingSeparator=','"]}</span>
  <span class="text-sm text-slate-700 font-normal">[@message.print key=itemKey /]</span>
[/#if]
[/#macro]

[#macro card accent="" bgClass="bg-white" padding="p-8"]
  [#if accent == "red"]
    [#assign class = "bg-rose-400" /]
  [/#if]
  <div class="card overflow-hidden rounded ${bgClass} shadow-panel panel relative ${padding} flex flex-col card my-6">
    [#if accent?has_content]<div class="absolute h-2 top-0 left-0 right-0 w-full ${class}"></div>[/#if]
    [#nested/]
  </div>
[/#macro]

[#-- Intro paragraph at the top of a content container. --]
[#macro description key=""]
  <div class="mb-6">
    <p class="max-w-4xl text-[0.9375rem] leading-[1.6] text-slate-600 font-normal">
      [#if key?has_content]
        [@message.print key=key/]
      [#else]
        [#nested/]
      [/#if]
    </p>
  </div>
[/#macro]

[#macro contentContainer displayTotal=0 displayTotalItemsKey="page-title" accent="" bgClass="bg-white" padding="p-8"]
  [#-- If the body contains element with id prime-in-progress-overlay (which is added by PrimeJS), then show the wait overlay --]
  <div class="px-4 sm:px-6 lg:px-8 content-container">
    [@totalItems displayTotal displayTotalItemsKey/]
    [@card accent=accent bgClass=bgClass padding=padding]
      <div id="wait-overlay" class="hidden ${'group-has-[#prime-in-progress-overlay]/body:block'?j_string} size-full absolute inset-0 min-h-60 z-50 bg-slate-900/30 justify-center">
        <div class="relative h-10 top-1/4 mx-auto w-40">
          <img src="/images/bouncing-balls.gif"  alt=""/>
        </div>
      </div>
      [#nested/]
    [/@card]
  </div>
[/#macro]

[#-- A card with a heading row. Whatever is nested goes under the heading, edge to edge, so a table or a chart can
     fill the card. The link, when given, sits at the right of the heading. --]
[#macro section titleKey linkKey="" linkHref="" id="" bodyClass=""]
  <div class="px-4 sm:px-6 lg:px-8 content-container">
    <section [#if id?has_content]id="${id}"[/#if] class="card overflow-hidden rounded bg-white shadow-panel panel relative flex flex-col my-6">
      <header class="flex items-center justify-between gap-4 border-b border-slate-200 px-8 py-5">
        <h2 class="text-lg font-semibold tracking-[-0.01em] text-slate-900">[@message.print key=titleKey/]</h2>
        <div class="flex items-center gap-3">
          [#nested "actions"/]
          [#if linkKey?has_content]
            <a href="${linkHref}" class="group inline-flex items-center gap-1.5 text-sm font-semibold text-indigo-600 hover:text-indigo-800">
              [@message.print key=linkKey/]
              <svg aria-hidden="true" class="size-4 transition-transform group-hover:translate-x-0.5" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M13.5 4.5 21 12m0 0-7.5 7.5M21 12H3" stroke-linecap="round" stroke-linejoin="round"/></svg>
            </a>
          [/#if]
        </div>
      </header>
      <div class="${bodyClass}">
        [#nested "body"/]
      </div>
    </section>
  </div>
[/#macro]

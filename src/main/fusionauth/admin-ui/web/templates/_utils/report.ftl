[#ftl/]

[#import "message.ftl" as message/]
[#import "./form.ftl" as form /]
[#import "./wrappers.ftl" as wrappers /]
[#import "./helpers.ftl" as helpers /]

[#macro date_control]
  <div class="flex flex-col gap-0 justify-end">
    [@wrappers.controlLabel][@message.print key="range"/][/@wrappers.controlLabel]
    <div class="report-controls self-end flex w-full justify-between appearance-none rounded-md bg-white py-1.5 pr-3 pl-3 text-base text-slate-700 outline-1 -outline-offset-1 outline-slate-300 focus:outline-2 focus:-outline-offset-2 focus:outline-indigo-500 sm:text-sm/6 disabled:text-slate-400 disabled:bg-slate-50 disabled:outline-slate-200">
      <a href="#" aria-label="${message.inline('previous')}" class="flex items-center text-slate-600 hover:text-indigo-600">
        [@helpers.heroicon type="mini" sprite="chevron-left"/]
      </a>
      <span>Date</span>
      <a href="#" aria-label="${message.inline('next')}" class="flex items-center text-slate-600 hover:text-indigo-600">
        [@helpers.heroicon type="mini" sprite="chevron-right"/]
      </a>
    </div>
  </div>
[/#macro]

[#macro chart name]
<main id="${name}-report">
  [@control.form action="${request.contextPath}/ajax/report/${name}" class="report-filters"]

    [@form.inputFieldSet cols=2]
      [@control.select items=applications name="applicationId" textExpr="name" valueExpr="id" headerL10n="all-applications" headerValue=""/]
      [@control.select items=intervals name="interval"/]
      [#if name == "login"]
        <div class="flex flex-col gap-1 h-full">
          [@form.searchInput name="q" autocapitalize="off" autocomplete="off" autocorrect="off" spellcheck="false" placeholder=message.inline("{placeholder}q") search=true leftAddon="magnifying-glass"/]
          [@control.hidden name="userId"/]
        </div>

      [/#if]
      [@date_control/]
    [/@form.inputFieldSet]

  [/@control.form]

  <div class="report-chart mt-6 flex flex-col items-end">
    [@typeToggle/]
    <canvas></canvas>
  </div>

</main>
[/#macro]

[#macro typeToggle]
  <div class="chart-toggle flex">
    [#list ["bar", "line"] as type]
      [#local key = type + "-chart"/]
      [@wrappers.tooltip id=key+"-tooltip" key=key/]
      <a href="#" data-chart="${type}" aria-label="${message.inline(key)}" popovertarget="${key}-tooltip">
        <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          [#if type == "bar"]
            <path stroke-width="3" d="M4 16v-6m6 6V4m6 12V7"/>
          [#else]
            <path stroke-width="2" d="m2 15 6-7 4 3 6-7"/>
          [/#if]
        </svg>
      </a>
    [/#list]
  </div>
[/#macro]

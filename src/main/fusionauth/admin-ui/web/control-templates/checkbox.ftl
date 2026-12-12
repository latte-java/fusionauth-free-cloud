[#ftl/]
[#import "_macros.ftl" as macros/]
[#assign classList = macros.class('checkbox')/]
[#assign ifr = true/]
[#if attributes['includeFormRow']??]
  [#assign ifr = attributes['includeFormRow']/]
[/#if]
[#assign toggle = true/]
[#if attributes['toggle']??]
  [#assign toggle = attributes['toggle']/]
[/#if]
[#assign hideErrors = false/]
[#if attributes['hideErrors']??]
  [#assign hideErrors = attributes['hideErrors']/]
[/#if]
[#if ifr]
<div id="${attributes['id']}-form-row" class="form-row">
[/#if]
  [#if toggle]
  [@macros.dynamic_attributes/]
  [@macros.control_label textSize=attributes['textSize']!null /]
  <input type="hidden" name="__cb_${attributes['name']}" value="${uncheckedValue}"/>
  <div class="toggle group relative inline-flex w-11 shrink-0 rounded-full bg-slate-200 p-0.5 inset-ring inset-ring-slate-900/5 outline-offset-2 outline-indigo-500 transition-colors duration-200 ease-in-out has-checked:bg-indigo-600 has-focus-visible:outline-2 has-disabled:bg-slate-200 has-disabled:border-transparent has-disabled:cursor-not-allowed">
    <span class="size-5 rounded-full bg-white shadow-xs ring-1 ring-slate-900/5 transition-transform duration-200 ease-in-out group-has-checked:translate-x-5 group-has-disabled:bg-slate-300 group-has-disabled:shadow-sm group-has-disabled:ring-0"></span>
    <input type="checkbox" [@macros.append_attributes ["includeFormRow", "hideErrors"]/] class="peer absolute inset-0 appearance-none cursor-pointer focus:outline-hidden"/>
  </div>
  [#else]
    <label class="group flex items-center space-x-2 cursor-pointer">
      <div class="grid size-4 grid-cols-1 flex-shrink-0">
          <input class="col-start-1 row-start-1 appearance-none rounded-sm border border-slate-300 bg-white checked:border-indigo-500 checked:bg-indigo-600 indeterminate:border-indigo-500 indeterminate:bg-indigo-600 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-500 disabled:border-slate-300 disabled:bg-slate-200 disabled:checked:bg-slate-300 disabled:cursor-not-allowed forced-colors:appearance-auto"
                 type="checkbox"
                 [@macros.append_attributes ["includeFormRow", "hideErrors"]/]>
          <svg class="pointer-events-none col-start-1 row-start-1 size-3.5 self-center justify-self-center stroke-white group-has-disabled/div:stroke-slate-950/25"
               fill="none" viewBox="0 0 14 14" stroke="currentColor">
              <path class="opacity-0 group-has-checked:opacity-100" d="M3 8L6 11L11 3.5"
                    stroke-linecap="round" stroke-linejoin="round" stroke-width="2"/>
              <path class="opacity-0 group-has-indeterminate:opacity-100" d="M3 7H11"
                    stroke-linecap="round" stroke-linejoin="round" stroke-width="2"/>
          </svg>
      </div>

      <span class="text-sm font-medium text-slate-700">
        ${label?no_esc}[#if required!false]<span class="required text-rose-700">*</span>[/#if]
      </span>
    </label>
  [/#if]
  [#if !hideErrors]
    [@macros.errors/]
  [/#if]
[#if ifr]
</div>
[/#if]

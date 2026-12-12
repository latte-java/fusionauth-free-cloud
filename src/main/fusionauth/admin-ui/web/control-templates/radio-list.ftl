[#ftl/]
[#import "_macros.ftl" as macros/]
[#assign classList = macros.class('radio-list')/]
<div id="${attributes['id']}-form-row" class="form-row sm:flex sm:flex-col sm:items-start my-2">
  [@macros.dynamic_attributes/]
  [@macros.control_label includeFor=false textSize="sm"/]
  <div class="flex items-center space-x-5 mt-2">
  [#list options?keys as key]
    <div class="flex items-center">
        <input class="relative size-4 appearance-none rounded-full border border-slate-300 bg-white before:absolute before:inset-1 before:rounded-full before:bg-white not-checked:before:hidden checked:border-indigo-500 checked:bg-indigo-600 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-500 disabled:border-slate-300 disabled:bg-slate-100 disabled:before:bg-slate-400 forced-colors:appearance-auto forced-colors:before:hidden"
               name="${attributes['name']}" id="${attributes['id']}-${key}" value="${key}" [#if options[key].selected]checked[/#if] [@macros.append_attributes ["id"]/]
               type="radio">
        <label for="${attributes['id']}-${key}" class="ml-3 block text-sm font-medium text-slate-700">${options[key].text}</label>
    </div>
  [/#list]
  </div>
  <input type="hidden" name="__rb_${attributes['name']}" value="${uncheckedValue}"/>
  [@macros.errors/]
</div>

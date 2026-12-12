[#ftl/]
[#import "_macros.ftl" as macros/]

<div class="form-row">
  [#assign classList = macros.class('file')/]
  [@macros.dynamic_attributes/]
  [@macros.control_label/]
  <div class="file-upload flex w-full items-center gap-3 rounded border border-slate-300 bg-white p-1.5 focus-within:border-indigo-600 focus-within:ring-1 focus-within:ring-indigo-600">
    <label for="${attributes['id']}" class="inline-flex shrink-0 cursor-pointer items-center justify-center rounded border border-slate-300 bg-white px-3 py-1.5 text-sm font-semibold leading-5 text-slate-700 shadow-xs transition-colors hover:bg-slate-50 hover:text-slate-900">
      Choose file
    </label>
    <span id="${attributes['id']}-file-name" class="min-w-0 flex-1 truncate text-sm leading-5 text-slate-700">No file chosen</span>
    <input type="file" class="${classList} sr-only" [@macros.append_attributes/] data-file-name-display="${attributes['id']}-file-name"/>
  </div>
  [@macros.errors/]
</div>

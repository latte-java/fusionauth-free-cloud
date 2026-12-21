[#ftl/]

[#-- These are macros that do structural things on the page, not functional --]

[#-- Use the same container for switches with custom controls or an alternate closed panel. --]
[#macro switchPanel]
  <div class="switch-group bg-slate-50 border border-slate-200 rounded py-3 px-4">
    [#nested/]
  </div>
[/#macro]

[#macro switchGroup dataSlideOpen name tooltip="" disabled=false open=false class=""]
  [@switchPanel]
    [@control.checkbox name=name data_slide_open=dataSlideOpen tooltip=tooltip disabled=disabled value="true" uncheckedValue="false"/]
    <div id="${dataSlideOpen}" class="slide-open ${open?then('open', 'hidden')} my-4 ${class}">
      [#nested/]
    </div>
  [/@switchPanel]
[/#macro]

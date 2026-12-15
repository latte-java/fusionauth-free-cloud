[#ftl/]

[#-- These are macros that do structural things on the page, not functional --]

[#macro switchGroup dataSlideOpen name tooltip disabled=false open=false class=""]
  <div class="switch-group">

      [@control.checkbox
      data_slide_open=dataSlideOpen
      name=name
      tooltip=tooltip
      disabled=disabled
      value="true"
      uncheckedValue="false"
      /]
    <div id="${dataSlideOpen}" class="slide-open ${open?then('open', 'hidden')} my-4 ${class}">
        [#nested /]
    </div>
  </div>
[/#macro]

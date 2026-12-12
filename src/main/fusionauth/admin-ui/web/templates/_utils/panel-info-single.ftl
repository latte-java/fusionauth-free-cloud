[#ftl/]
[#import "message.ftl" as message/]
[#import "helpers.ftl" as helpers/]
[#import "admin-button.ftl" as button/]

[#macro standAloneCard borderColor="indigo" icon=""]
  [#-- Standalone card with left border, no outer panel background --]
  <div class="bg-white rounded p-6 flex gap-4 shadow-panel">
    [#if icon?has_content]
      <div class="w-10 h-10 flex items-center justify-center flex-shrink-0 overflow-hidden rounded-lg">
        [#if icon?contains("<svg")]
          [#-- Render SVG content as-is --]
          ${icon?no_esc}
        [#else]
          [#-- Render as card icon sprite --]
           [@helpers.heroicon type="cards" sprite=icon/]
        [/#if]
      </div>
    [/#if]
    [#nested/]
  </div>
[/#macro]

[#macro cardContent titleKey="" textKey="" button1TextKey="" button1AddressKey="" button1TargetKey="" button1Icon="" button2TextKey="" button2AddressKey="" button2TargetKey="" button2Icon="" button2IconPosition="left"]
  [#-- Content wrapper for standalone cards --]
  <div class="flex-1 flex flex-col">
    [#if titleKey?has_content]
      <div class="text-base font-semibold mb-2 text-slate-700">[@message.print key=titleKey/]</div>
    [/#if]
    [#if textKey?has_content]
      <p class="text-sm text-slate-700 mb-4">[@message.print key=textKey/]</p>
    [/#if]
    [#nested/]
    [#if button1TextKey?has_content || button2TextKey?has_content]
      <div class="flex gap-4 mt-auto pt-4 items-center">
        [#if button1TextKey?has_content]
          [#assign linkHref = "#"/]
          [#if button1AddressKey?has_content]
            [#assign linkHref][@message.print key=button1AddressKey/][/#assign]
          [/#if]
          [#assign linkTarget = ""/]

          [#if button1TargetKey?has_content]
            [#assign linkTarget][@message.print key=button1TargetKey/][/#assign]
          [/#if]

          [#if button1Icon?has_content]
            [#assign button1IconName][@message.print key=button1Icon/][/#assign]
            [#assign button1IconName = button1IconName?markup_string /]
            [#assign useButton1Icon = button1IconName?has_content?string("true", "false") /]
          [#else]
            [#assign useButton1Icon = "false" /]
            [#assign button1IconName = "" /]
          [/#if]
          [@button.iconLinkWithText href=linkHref textKey=button1TextKey target=linkTarget icon="${button1IconName!''}" useIcon="${useButton1Icon}"/]
        [/#if]

        [#if button2TextKey?has_content]
          [#assign button2Href = "#"/]
          [#if button2AddressKey?has_content]
            [#assign button2Href][@message.print key=button2AddressKey/][/#assign]
          [/#if]
          [#assign button2Target = ""/]

          [#if button2TargetKey?has_content]
            [#assign button2Target][@message.print key=button2TargetKey/][/#assign]
            [#assign button2Target = button2Target?markup_string /]
          [/#if]

          [@button.inlineLink href=button2Href target=button2Target][@message.print key=button2TextKey/][/@button.inlineLink]
        [/#if]
      </div>
    [/#if]
  </div>
[/#macro]

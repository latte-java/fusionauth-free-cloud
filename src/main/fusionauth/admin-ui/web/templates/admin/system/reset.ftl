[#ftl/]
[#-- @ftlvariable name="running" type="boolean" --]
[#-- @ftlvariable name="kickstartFiles" type="java.util.List<java.util.UUID>" --]

[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/wrappers.ftl" as wrappers/]

[@layout.html]
  [@layout.head]
  [#if running]
  <script type="module" src="${request.contextPath}/js/entrypoints/admin/system/reload.js?version=${version}"></script>
  [/#if]
  [/@layout.head]
  [@layout.body]
    <div class="px-4 sm:px-6 lg:px-8">
    [@message.alertTopBanner icon="exclamation-triangle" type="warning" includeDismissButton=true
      message="This feature is in tech preview, it is intended to assist you during development. If it breaks, please open a GH issue and let us know. Your uploaded kickstart files may or may not be preserved while this feature is in preview." /]
    </div>

    [@layout.pageForm action="reset" method="POST" enctype="multipart/form-data" class="full labels-left" id="reset" includeSave=!running includeCancel=true cancelURI="/admin" saveColor="red" saveKey="confirm" pageTooltipKey="{tooltip}page-reset" breadcrumbs={"": "system", "/admin/system/reset": "reset"}]
      [@form.paragraph class="mb-3"][@message.print key="confirmMessage"/][/@form.paragraph]
      [@form.inputFieldSet]
        [@control.select items=kickstartFiles name="kickstartId" textExpr="name" valueExpr="id" headerL10n="selection-required" headerValue="" required=true /]
        [@control.text autofocus="autofocus" name="confirm" autocapitalize="none" autocomplete="off" autocorrect="off" required=true/]
      [/@form.inputFieldSet]

      [@form.inputFieldSet legendKey="upload" description="You may upload a kickstart.json file in JSON format, or you may upload a zip file that includes the kickstart.json file in the root of the archive with any includes in relative paths."]

        [@control.file name="kickstart" required=true/]

        <div class="mt-3"></div>
        [@helpers.customFormRow "foo" "empty" ]
          [@button.iconButtonWithText type="submit" style="primary" icon="arrow-up-tray" textKey="upload" name="action" value="upload" ][/@button.iconButtonWithText]
        [/@helpers.customFormRow ]
      [/@form.inputFieldSet]

    [/@layout.pageForm]
  [/@layout.body]
[/@layout.html]

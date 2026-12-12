[#ftl/]
[#-- @ftlvariable name="acquisitionChannels" type="java.util.List<java.lang.String>" --]
[#-- @ftlvariable name="usageDataManaged" type="boolean" --]

[#import "../_layouts/admin.ftl" as layout/]
[#import "../_utils/admin-button.ftl" as button/]
[#import "../_utils/form.ftl" as form/]
[#import "../_utils/helpers.ftl" as helpers/]
[#import "../_utils/message.ftl" as message/]
[#import "../_utils/panel.ftl" as panel/]
[#import "../_utils/wrappers.ftl" as wrappers/]
[#import "../_layouts/setup.ftl" as setup /]

[@layout.html]
[@layout.head]
  <script src="${request.contextPath}/js/jstz-min-1.0.6.js"></script>
  <script src="${request.contextPath}/js/admin/SetupWizard.js?version=${version}"></script>
[/@layout.head]

  [@setup.setupLayout]
    [@control.form action="${request.contextPath}/admin/setup-wizard" method="POST" class="full"]
      [@control.hidden name="timezone"/]
      [#if setupTokenInputRequired]
        [@form.modalHeader style="big" class="pb-4 grow"][@message.print key="page-title"/][/@form.modalHeader]
        [@form.paragraph][@control.message key="intro.setupToken"/][/@form.paragraph]
        <fieldset class="mt-6 mb-3">
          [@control.text name="setupToken" autocapitalize="none" autocomplete="off" autocorrect="off" required=true autofocus="autofocus"/]
        </fieldset>
        <div class="form-row mt-4">
          [@button.buttonWithText type="submit"][@message.print key="continue"/][/@button.buttonWithText]
        </div>
      [#else]
        [@form.modalHeader class="pb-4 grow" style="big"][@message.print key="page-title"/][/@form.modalHeader]
        [#-- Note that we have some custom style here, this is intended, and we can revisit when we refresh the UI --]
        [@form.paragraph class="mb-9"][@control.message key="intro"/][/@form.paragraph]
        [@form.inputFieldSet]
          [@control.hidden name="setupToken"/]
          [@control.hidden name="adminUserInputEntered" value="true"/]
          <div class="border-b-1 border-slate-200 w-full pb-3 mb-1">
            <h3 class="text-slate-900 text-lg font-semibold w-full">
              [@message.print key="heading.administrator"/]
            </h3>
          </div>

          <p class="text-sm font-medium text-slate-700 mb-5">
            [@control.message key="intro.administrator"/]
          </p>
          <div class="row">
           <div class="flex-1">
              [@control.text name="user.email" autocapitalize="none" autocomplete="on" autocorrect="off" required=true autofocus="autofocus"/]
           </div>
          </div>
          <div class="flex gap-x-4">
            <div class="flex-1">
              [@control.text name="user.firstName" autocapitalize="none" autocomplete="on" autocorrect="off" required=true/]
            </div>
            <div class="flex-1">
              [@control.text name="user.lastName" autocapitalize="none" autocomplete="on" autocorrect="off" required=true /]
            </div>
          </div>
          <div class="flex gap-x-4">
            <div class="flex-1">
              [@control.password name="user.password" required=true/]
            </div>
            <div class="flex-1">
              [@control.password name="passwordConfirm" required=true/]
            </div>
          </div>
          <div class="border-b-1 border-slate-200 w-full pb-3 mb-5 mt-9">
            <h3 class="text-slate-900 text-lg font-semibold w-full">
              [@message.print key="heading.analytics-and-communication"/]
            </h3>
          </div>
          <div class="mb-3">
            [@control.select items=acquisitionChannels name="acquisition.channel" headerL10n="selection-required" headerValue="" required=true/]
          </div>
          <div class="mb-3" id="otherFieldControl">
            [@control.text name="acquisition.other" required=true/]
          </div>
          <input type="hidden" name="__cb_addToNewsletter" value="false">
          [@control.checkbox name="addToNewsletter" uncheckedValue="false" value="true" toggle=false/]
          <div class="flex items-center gap-2">
            [#assign tooltipKey = usageDataManaged?then("{tooltip}usageDataEnabled.managed", "{tooltip}usageDataEnabled")/]
            [@form.checkbox name="usageDataEnabled" uncheckedValue="false" value="true" disabled=usageDataManaged toggle=false wideTooltip=message.inline(tooltipKey) /]
            [@wrappers.tooltipIcon id="usageDataEnabledTooltip" tooltipKey=tooltipKey /]
          </div>

        [/@form.inputFieldSet]
        [#-- FIXME tooltips --]
        <div class="mt-6">
          [@form.checkbox name="acceptLicense" required=true uncheckedValue="false" value="true" toggle=false/]
        </div>
        <div class="form-row mt-6">
          [@button.buttonWithText textKey="next" type="submit" /]
        </div>
       [/#if]
    [/@control.form]
 [/@setup.setupLayout]
[/@layout.html]

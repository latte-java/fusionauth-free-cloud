[#ftl/]
[#-- @ftlvariable name="integrations" type="io.fusionauth.domain.Integrations" --]

[#import "../../_components/layout.ftl" as componentLayout/]
[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/form.ftl" as form/]

[@layout.html]
  [@layout.head/]
  [@layout.body]
    [@layout.pageForm action="cleanspeak" method="POST" id="cleanspeak-integration" includeSave=true includeCancel=true cancelURI="/admin/integration/" pageDescKey="{description}page-cleanspeak" breadcrumbs={"/admin/integration/": "integrations", "/admin/integration/cleanspeak": "page-title"}]

      [@componentLayout.switchGroup name="integrations.cleanspeak.enabled" dataSlideOpen="clean-speak-enabled-settings"
          open=(integrations.cleanspeak.enabled) tooltip=function.message('{tooltip}integrations.cleanspeak.enabled') class="mt-3"]
        [@form.inputFieldSet]
          [@control.text name="integrations.cleanspeak.url" autofocus=integrations.cleanspeak.enabled?then('autofocus', '') autocapitalize="none" autocomplete="on" autocorrect="off" required=true placeholder="http://localhost:8001" tooltip=function.message('{tooltip}integrations.cleanspeak.url')/]
          [@control.text name="integrations.cleanspeak.apiKey" autocapitalize="none" autocomplete="on" autocorrect="off" tooltip=function.message('{tooltip}integrations.cleanspeak.apiKey')/]
          [@componentLayout.switchGroup name="integrations.cleanspeak.usernameModeration.enabled" dataSlideOpen="clean-speak-username-moderation-settings"
              open=(integrations.cleanspeak.usernameModeration.enabled) tooltip=function.message('{tooltip}integrations.cleanspeak.usernameModeration.enabled')]
            [@control.select name="integrations.cleanspeak.usernameModeration.applicationId" textExpr="name" valueExpr="id" items=cleanSpeakApplications![] headerValue="" headerL10n="selection-required" tooltip=function.message('{tooltip}integrations.cleanspeak.usernameModeration.applicationId')/]
          [/@componentLayout.switchGroup]
        [/@form.inputFieldSet]
      [/@componentLayout.switchGroup]

    [/@layout.pageForm]
  [/@layout.body]
[/@layout.html]

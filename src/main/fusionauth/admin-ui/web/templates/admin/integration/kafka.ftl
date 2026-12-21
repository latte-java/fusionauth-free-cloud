[#ftl/]
[#-- @ftlvariable name="integrations" type="io.fusionauth.domain.Integrations" --]

[#import "../../_components/layout.ftl" as componentLayout/]
[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/form.ftl" as form/]

[@layout.html]
  [@layout.head]
  <script src="${request.contextPath}/js/admin/integrations/KafkaConfiguration.js?version=${version}"></script>
  <script type="module" src="${request.contextPath}/js/entrypoints/admin/integration/kafka.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageForm action="kafka" method="POST" id="kafka-integration" includeSave=true includeCancel=true cancelURI="/admin/integration/" pageDescKey="{description}page-kafka" breadcrumbs={"/admin/integration/": "integrations", "/admin/integration/kafka": "page-title"}]
      [@componentLayout.switchGroup name="integrations.kafka.enabled" dataSlideOpen="kafka-enabled-settings"
          open=(integrations.kafka.enabled) tooltip=function.message('{tooltip}integrations.kafka.enabled') class="mt-3"]
        [@form.inputFieldSet]
          [@control.text name="integrations.kafka.defaultTopic" autofocus=integrations.kafka.enabled?then('autofocus', '') autocapitalize="none" autocomplete="off" autocorrect="off" required=true tooltip=function.message('{tooltip}integrations.kafka.defaultTopic')/]
          [@control.textarea name="producerConfiguration"/]
        [/@form.inputFieldSet]

        [@form.inputFieldSet legendKey="verify-configuration" descKey="verify-configuration-description"]
          <div class="mt-6">
            [@button.linkWithText href="#" id="send-test-message" textKey="send-test-message" class="push-left"/]
          </div>
          <div id="kafka-ok" class="hidden">
            [@message.alert message=message.inline('test-success') type="info" icon="info-circle" includeDismissButton=false/]
          </div>
          <div id="kafka-error" class="hidden">
            [@message.alert message=message.inline('test-failure') type="error" icon="exclamation-circle" includeDismissButton=false/]
          </div>
          [#--noinspection HtmlFormInputWithoutLabel--]
          <textarea id="kafka-error-response" class="hidden"></textarea>

       [/@form.inputFieldSet]
      [/@componentLayout.switchGroup]
    [/@layout.pageForm]
  [/@layout.body]
[/@layout.html]

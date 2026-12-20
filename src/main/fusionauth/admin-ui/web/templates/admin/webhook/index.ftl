[#ftl/]
[#-- @ftlvariable name="fusionAuthId" type="java.util.UUID" --]
[#-- @ftlvariable name="results" type="java.util.List<io.fusionauth.domain.Webhook>" --]

[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/wrappers.ftl" as wrappers/]

[@layout.html]
  [@layout.head]
  <script type="module" src="${request.contextPath}/js/entrypoints/admin/webhook/index.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageHeader descKey="{description}page-webhook-index" titleKey="page-title" includeSave=false includeCancel=false includeAdd=true tooltipKey="{tooltip}page-webhooks" breadcrumbs={"": "settings", "/admin/webhook/": "webhooks"}/]
    [@layout.main]
      [@panel.contentContainer]

        [@form.searchForm id="webhook-form" actionPath="${request.contextPath}/admin/webhook/" method="GET" searchName="s.url"
               searchPlaceHolderKey="{placeholder}s.url" searchResults="webhook-content"
               clearHref="${request.contextPath}/admin/webhook/?clear=true" advancedControls=(tenants?size > 1); section]

          [#if section == "controls"]

            [@wrappers.hidden name="s.numberOfResults"/]
            [@wrappers.hidden name="s.startRow" value="0"/]

          [#elseif section == "advancedControls"]
            <div class="grid grid-cols-1 lg:grid-cols-2 gap-3">
              <div class="flex-1">
                [@form.select name="s.tenantId" labelKey="tenant" items=tenants textExpr="name" valueExpr="id" headerL10n="any" headerValue=""/]
              </div>
              <div class="flex-1">
                [@form.text name="s.description" autocapitalize="none" autocomplete="on" autocorrect="off" spellcheck="false"/]
              </div>
            </div>

          [/#if]
        [/@form.searchForm]

        <div id="webhook-content">
          [@form.paginatedTable dataType="webhook" includePagination=true tableClasses=""]
            <thead>
              <tr>
                [@form.sortableHeader property="url" messageKey="url"/]
                [@form.sortableHeader property="id" messageKey="id" cssClasses="hidden @5xl/listing:table-cell"/]
                [@form.plainHeader key="tenants" cssClasses="hidden @lg/listing:table-cell"/]
                [@form.sortableHeader property="description" messageKey="description" cssClasses="hidden @3xl/listing:table-cell"/]
                [@form.actionHeader/]
              </tr>
            </thead>
            [@form.tableBody]
              [#list results![] as webhook]
                [@form.tableRow]
                  [@form.dataCell cssClasses="break-word"]${webhook.url}[/@form.dataCell]
                  [@form.dataCell content=properties.display(webhook, "id") cssClasses="hidden @5xl/listing:table-cell"/]
                  [@form.dataCell cssClasses="hidden @lg/listing:table-cell"]
                    [#if webhook.global]
                      [@message.print key="all-tenants"/]
                    [#elseif webhook.tenantIds?size > 0]
                      [#assign tenantNames = ""/]
                      [#list webhook.tenantIds as tenantId]
                        [#assign tenantNames = tenantNames + helpers.tenantName(tenantId)/]
                        [#if !tenantId?is_last] [#assign tenantNames = tenantNames + ', '/][/#if]
                      [/#list]
                      [@helpers.truncate string=tenantNames maxLength=50/]
                    [#else]
                      ${"\x2013"}
                    [/#if]
                  [/@form.dataCell]
                  [@form.dataCell cssClasses="hidden @3xl/listing:table-cell"][@properties.truncate webhook, "description", 80/][/@form.dataCell]
                  [@form.actionCell]
                    [@button.actionMenu]
                      [@button.actionMenuSection]
                        [@button.actionMenuItem href="edit/${webhook.id}" icon="edit" textKey="edit"/]
                        [@button.actionMenuItem href="test/${webhook.id}" icon="exchange" textKey="test"/]
                        [@button.actionMenuItem href="/ajax/webhook/view/${webhook.id}" icon="search" textKey="view" ajaxView=true ajaxWideDialog=true resizeDialog=true/]
                      [/@button.actionMenuSection]
                      [@button.actionMenuSection]
                        [@button.actionMenuItem href="/ajax/webhook/delete/${webhook.id}" icon="trash" textKey="delete" ajaxForm=true/]
                      [/@button.actionMenuSection]
                    [/@button.actionMenu]
                  [/@form.actionCell]
                [/@form.tableRow]
              [#else]
                [@form.tableRow]
                  [@form.dataCell colspan=5]
                    [@message.print key="no-results"/]
                  [/@form.dataCell]
                [/@form.tableRow]
              [/#list]
            [/@form.tableBody]
          [/@form.paginatedTable]
        </div>

      [/@panel.contentContainer]
    [/@layout.main]
  [/@layout.body]
[/@layout.html]

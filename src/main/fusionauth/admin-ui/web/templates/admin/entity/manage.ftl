[#ftl/]
[#setting url_escaping_charset='UTF-8'/]
[#-- @ftlvariable name="entity" type="io.fusionauth.domain.Entity" --]
[#-- @ftlvariable name="entityId" type="java.util.UUID" --]
[#-- @ftlvariable name="hasGrants" type="boolean" --]
[#-- @ftlvariable name="tenantId" type="java.util.UUID" --]

[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/dialog.ftl" as dialog/]
[#--[#import "../../_utils/helpers.ftl" as helpers/]--]
[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/properties.ftl" as properties/]

[@layout.html]
  [@layout.head]
  <script type="module" src="${request.contextPath}/js/entrypoints/admin/entity/manage.js?version=${version}" data-entity-id="${entityId}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageHeader descKey="{description}page-entity-manage" titleKey="page-title" breadcrumbs={"": "entity-management", "/admin/entity/": "entities", "/admin/entity/manage/${entityId}?tenantId=${tenantId}": "manage"}/]
    [@layout.main]
      [@panel.contentContainer]
        [@panel.full]
          <div class="entity-details mb-6">
            [@properties.table]
              [@properties.row nameKey="name" value=entity.name/]
              [@properties.row nameKey="id" value=entity.id/]
              [@properties.row nameKey="clientId" value=entity.clientId/]
              [@properties.row nameKey="insertInstant" value=entity.insertInstant/]
              [@properties.row nameKey="lastUpdateInstant" value=entity.lastUpdateInstant/]
              [@properties.row nameKey="type" value=entity.type.name/]
              [@properties.rowEval nameKey="parentId" object=entity propertyName="parentId"/]
            [/@properties.table]
          </div>

          [@form.legend]
            [@message.print key="entity-grants"/]
          [/@form.legend]
          <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">
            [@message.print key="{description}entity-grants-section"/]
          </p></div>

            [#-- Searching only filters existing grants, so the search form is hidden until the entity has one. --]
            [#if hasGrants]
              [@form.searchForm id="entity-search-form" method="GET" actionPath="${request.contextPath}/ajax/entity/grant/search" searchName="s.name" searchPlaceHolderKey="{placeholder}queryString"]
                [@button.iconLinkWithText href="/admin/entity/grant/upsert?grant.recipientEntityId=${entityId}&tenantId=${tenantId}" icon="plus-circle" textKey="add" /]
              [/@form.searchForm]
            [#else]
              <div>
                [@button.iconLinkWithText href="/admin/entity/grant/upsert?grant.recipientEntityId=${entityId}&tenantId=${tenantId}" icon="plus-circle" textKey="add" /]
              </div>
            [/#if]

            <div id="entity-search-results">
            </div>

        [/@panel.full]
      [/@panel.contentContainer]

      <div id="error-dialog" class="prime-dialog hidden">
        [@dialog.basic titleKey="error" includeFooter=true]
          <p>
            [@message.print key="[AJAXError]"/]
          </p>
        [/@dialog.basic]
      </div>
    [/@layout.main]
  [/@layout.body]
[/@layout.html]


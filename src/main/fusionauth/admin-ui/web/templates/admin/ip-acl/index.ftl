[#ftl/]
[#-- @ftlvariable name="results" type="java.util.List<io.fusionauth.domain.IPAccessControlList>" --]

[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/wrappers.ftl" as wrappers/]
[#import "_macros.ftl" as ipAclMacros/]

[@layout.html]
  [@layout.head]
  <script type="module" src="${request.contextPath}/js/entrypoints/admin/ip-acl/index.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageHeader descKey="{description}page-ip-acl-index" includeAdd=true titleKey="page-title" breadcrumbs={"": "settings", "/admin/ip-acl/": "ip-acls"} tooltipKey="{tooltip}page-ip-acls"/]
    [@layout.main]
      [@panel.contentContainer]

        [@form.searchForm id="ip-acl-form" actionPath="${request.contextPath}/admin/ip-acl/" method="GET" searchName="s.name" searchLabelKey="empty"
               searchPlaceHolderKey="search-placeholder" searchResults="ip-acl-results"
               clearHref="${request.contextPath}/admin/ip-acl/?clear=true"; section]

          [#if section == "controls"]

            [@wrappers.hidden name="s.numberOfResults"/]
            [@wrappers.hidden name="s.startRow" value="0"/]

          [/#if]
        [/@form.searchForm]

        <div id="ip-acl-results">
          [@form.paginatedTable]
            <thead>
            <tr>
              [@form.sortableHeader property="name" messageKey="name"/]
              [@form.sortableHeader property="id" messageKey="id" hideOnMobile=true/]
              [@form.plainHeader key="acl-entries" hideOnMobile=true/]
              [@form.actionHeader/]
            </tr>
            </thead>

            [@form.tableBody]
              [#list results![] as ipAccessControlList]
                [@form.tableRow]
                  [@form.dataCell]${properties.display(ipAccessControlList, "name")}[/@form.dataCell]
                  [@form.dataCell hideOnMobile=true]${properties.display(ipAccessControlList, "id")}[/@form.dataCell]
                  [@form.dataCell hideOnMobile=true]${properties.displayNumber(ipAccessControlList, "entries")}[/@form.dataCell]
                  [@form.actionCell]
                    [@button.actionMenu]
                      [@button.actionMenuSection]
                        [@button.actionMenuItem href="/admin/ip-acl/edit/${ipAccessControlList.id}" icon="edit" textKey="edit"/]
                        [@button.actionMenuItem href="/admin/ip-acl/add/${ipAccessControlList.id}" icon="copy" textKey="duplicate"/]
                        [@button.actionMenuItem href="/ajax/ip-acl/test/${ipAccessControlList.id}" icon="flask" textKey="test" ajaxWideDialog=true ajaxForm=true /]
                        [@button.actionMenuItem href="/ajax/ip-acl/view/${ipAccessControlList.id}" icon="search" textKey="view" ajaxView=true ajaxWideDialog=true resizeDialog=true/]
                      [/@button.actionMenuSection]
                      [@button.actionMenuSection]
                        [@button.actionMenuItem href="/ajax/ip-acl/delete/${ipAccessControlList.id}" icon="trash" textKey="delete" ajaxForm=true/]
                      [/@button.actionMenuSection]
                    [/@button.actionMenu]
                  [/@form.actionCell]
                [/@form.tableRow]
              [#else]
                [@form.tableRow class="empty-row"]
                  [@form.dataCell colspan=4][@message.print key="no-acl-entries"/][/@form.dataCell]
                [/@form.tableRow]
              [/#list]
            [/@form.tableBody]
          [/@form.paginatedTable]
        </div>

      [/@panel.contentContainer]
    [/@layout.main]
  [/@layout.body]
[/@layout.html]

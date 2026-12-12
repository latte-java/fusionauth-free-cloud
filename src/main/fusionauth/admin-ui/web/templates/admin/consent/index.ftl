[#ftl/]

[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/wrappers.ftl" as wrappers/]
[#import "_macros.ftl" as consentMacros/]

[@layout.html]
  [@layout.head]
    <script type="module" src="${request.contextPath}/js/entrypoints/admin/consent/index.js?version=${version}"></script>
  [/@layout.head]
  [@layout.body]
    [@layout.pageHeader descKey="{description}page-consent-index" includeAdd=true titleKey="page-title" breadcrumbs={"": "settings", "/admin/consent/": "page-title"} tooltipKey="{tooltip}page-consents"/]
    [@layout.main]
      [@panel.contentContainer]

        [@form.searchForm id="consent-form" actionPath="${request.contextPath}/admin/consent/" method="GET" searchName="s.name"
               searchPlaceHolderKey="search-placeholder" searchResults="consent-content"
               clearHref="${request.contextPath}/admin/consent/?clear=true"; section]

          [#if section == "controls"]

            [@wrappers.hidden name="s.numberOfResults"/]
            [@wrappers.hidden name="s.startRow" value="0"/]

          [/#if]
        [/@form.searchForm]

          <div id="consent-content" class="mt-4">
          [@form.paginatedTable]
            <thead><tr>
              [@form.sortableHeader property="name" messageKey="name"/]
              [@form.sortableHeader property="id" messageKey="id" hideOnMobile=true/]
              [@form.plainHeader key="consent.values" hideOnMobile=true/]
              [@form.actionHeader/]
           </tr></thead>


            [@form.tableBody]
              [#list results![] as consent]
                [@form.tableRow]
                  [@form.dataCell]${properties.display(consent, "name")}[/@form.dataCell]
                  [@form.dataCell hideOnMobile=true]${properties.display(consent, "id")}[/@form.dataCell]
                  [@form.dataCell hideOnMobile=true]${properties.display(consent, "values")}[/@form.dataCell]
                  [@form.actionCell]
                    [@button.actionMenu]
                      [@button.actionMenuSection]
                        [@button.actionMenuItem href="/admin/consent/edit/${consent.id}" icon="edit" textKey="edit"/]
                        [@button.actionMenuItem href="/ajax/consent/view/${consent.id}" icon="search" textKey="view" ajaxView=true ajaxWideDialog=true resizeDialog=true/]
                      [/@button.actionMenuSection]
                      [@button.actionMenuSection]
                        [@button.actionMenuItem href="/admin/consent/delete/${consent.id}" icon="trash" textKey="delete"/]
                      [/@button.actionMenuSection]
                    [/@button.actionMenu]
                  [/@form.actionCell]
                [/@form.tableRow]
              [#else]
                [@form.tableRow]
                  [@form.dataCell colspan=4][@message.print "no-results"/][/@form.dataCell]
                [/@form.tableRow]
              [/#list]
            [/@form.tableBody]
          [/@form.paginatedTable]
        </div>
      [/@panel.contentContainer]
    [/@layout.main]
  [/@layout.body]
[/@layout.html]

[#ftl/]
[#-- @ftlvariable name="searchEngineType" type="java.lang.String" --]
[#-- @ftlvariable name="applications" type="java.util.List<io.fusionauth.domain.Application>" --]
[#-- @ftlvariable name="groups" type="java.util.List<io.fusionauth.domain.Group>" --]
[#-- @ftlvariable name="queryString" type="java.lang.String" --]
[#-- @ftlvariable name="results" type="java.util.List<io.fusionauth.domain.User>" --]
[#-- @ftlvariable name="roles" type="java.util.List<java.lang.String>" --]

[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/dialog.ftl" as dialog/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "../../_utils/search.ftl" as search/]
[#import "../../_components/controls.ftl" as controls /]

[#assign readOnly = !(fusionAuth.has_one_role("admin", "user_manager", "user_support_manager"))/]

[@layout.html]
  [@layout.head]
  <script src="${request.contextPath}/js/admin/AbstractAdvancedSearch.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/user/AdvancedUserSearch.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/user/UserSearch.js?version=${version}"></script>
  <script type="module" id="user-index-script" src="${request.contextPath}/js/entrypoints/admin/user/index.js?version=${version}" [#if queryString??]data-query-string="${queryString}"[/#if]></script>

  [#-- .prime-dialog --]
  [/@layout.head]
  [@layout.body]
    <div id="user-search-container">
      [@layout.pageHeader descKey="{description}page-user-index" breadcrumbs={"/admin/user/": "users"} tooltipKey="{tooltip}page-users"]
        <span data-number-selected class="text-sm mr-1"><span></span> Selected</span>
        [#if readOnly]
          <div class="bulk-actions hidden"></div>
        [#else]
          [#-- fixme button tooltips --]
          [@button.iconLinkWithText id="add-user-button" href="/admin/user/add" icon="plus-circle" textKey="add" /]
          <div class="bulk-actions flex-row items-center gap-x-2 hidden">
            [#-- We need to get the CSRF token into the form so we can pick it up for AJAX posts --]
            [@button.squareAjaxLink href="/ajax/group/member/add?csrfToken=${csrfToken}&bulkManagement=true" color="teal" icon="plus-circle-teal" tooltipKey="add-to-group" id="add-to-group" additionalClass="disabled" ajaxForm=true ajaxWideDialog=true/]
            [@button.squareAjaxLink href="/ajax/group/member/remove?csrfToken=${csrfToken}&bulkManagement=true" color="amber" icon="minus-circle-amber" tooltipKey="remove-from-group" id="remove-from-group" additionalClass="disabled" ajaxForm=true ajaxWideDialog=true/]
          </div>
        [/#if]
      [/@layout.pageHeader]

      [@layout.main]
        [@panel.contentContainer]

          [#-- todo focus --]
          [@form.searchForm id="user-search-form"
                 actionPath="${request.contextPath}/ajax/user/search" method="GET" searchResults="advanced-search-results" searchName="s.queryString"
                 searchPlaceHolderKey="{placeholder}queryString" advancedControls=(searchEngineType == "elasticsearch"); section]
            [#if section == "advancedControls"]
              <div class="flex w-full gap-3">
                [@control.select name="tenantId" labelKey="tenant" items=tenants textExpr="name" valueExpr="id" headerL10n="any" headerValue="" /]
                [@control.select items=groups![] name="groupId" textExpr="name" valueExpr="id" headerL10n="any" headerValue=""/]
              </div>
              <div class="flex w-full gap-3">
                [@control.select items=applications name="applicationId" textExpr="name" valueExpr="id" headerL10n="any" headerValue=""/]
                [@control.select items=roles![] name="role" headerL10n="any" headerValue=""/]
              </div>
              <div class="flex flex-col gap-x-4 gap-y-3">
                <div class="flex-1 flex gap-x-1 items-center">
                  <div class="group relative inline-flex w-11 shrink-0 rounded-full bg-slate-200 p-0.5 inset-ring inset-ring-slate-900/5 outline-offset-2 outline-indigo-500 transition-colors duration-200 ease-in-out has-checked:bg-indigo-600 has-focus-visible:outline-2">
                    <span class="size-5 rounded-full bg-white shadow-xs ring-1 ring-slate-900/5 transition-transform duration-200 ease-in-out group-has-checked:translate-x-5"></span>
                    <input aria-label="Use setting" id="show-raw-query" data-slide-open="raw-query"
                       class="absolute inset-0 appearance-none focus:outline-hidden cursor-pointer"
                       name="setting"
                       type="checkbox"/>
                  </div>
                  <span class="rail"></span>
                  <span class="pin"></span>
                  <label for="show-raw-query" class="text-sm">[@message.print key="show-elastic-query"/]</label>
                </div>

                <div id="raw-query" class="flex flex-col gap-y-3 slide-open overflow-hidden hidden">
                  <div>
                    <label data-label-json="${message.inline('raw-query-label')}" data-label-string="${message.inline('raw-queryString-label')}" class="text-sm font-medium text-slate-900 "></label>
                  </div>
                  [@controls.formattedText /]
                </div>
              </div>
            [/#if]

          [/@form.searchForm]

          <div id="advanced-search-results"></div>

          <div id="error-dialog" class="prime-dialog hidden">
            [@dialog.basic titleKey="error" includeFooter=true]
              <p>
                [@message.print key="[AJAXError]"/]
              </p>
            [/@dialog.basic]
          </div>
        [/@panel.contentContainer]
      [/@layout.main]
    </div>
  [/@layout.body]
[/@layout.html]

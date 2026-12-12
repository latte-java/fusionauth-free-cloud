[#ftl/]
[#-- @ftlvariable name="baseThemeId" type="java.util.UUID" --]
[#-- @ftlvariable name="themeId" type="java.util.UUID" --]
[#-- @ftlvariable name="sourceThemeId" type="java.util.UUID" --]
[#-- @ftlvariable name="isBaseTheme" type="boolean" --]
[#-- @ftlvariable name="isLicensed" type="boolean" --]
[#-- @ftlvariable name="existingTheme" type="boolean" --]
[#-- @ftlvariable name="templateCategoryMap" type="java.util.Map<String, Map<String, String>>" --]
[#-- @ftlvariable name="numericVars" type="io.fusionauth.app.service.theme.variables.NumericVar[]" --]
[#-- @ftlvariable name="colorVars" type="io.fusionauth.app.service.theme.variables.ColorVar[]" --]
[#-- @ftlvariable name="fontVars" type="io.fusionauth.app.service.theme.variables.FontVar[]" --]
[#-- @ftlvariable name="applicationId" type="java.util.UUID" --]
[#-- @ftlvariable name="hasDomainBasedIdentityProviders" type="boolean" --]
[#-- @ftlvariable name="showPasswordField" type="boolean" --]
[#-- @ftlvariable name="showPasswordValidationRules" type="boolean" --]
[#-- @ftlvariable name="method" type="java.lang.String" --]
[#-- @ftlvariable name="previewThemeId" type="java.util.UUID" --]
[#-- @ftlvariable name="theme" type="io.fusionauth.domain.Theme" --]
[#-- @ftlvariable name="userCodeLength" type="int" --]
[#-- @ftlvariable name="categoryNames" type="java.util.List<java.lang.String>" --]
[#-- @ftlvariable name="categoryOrder" type="java.lang.String" --]

[#import "../../_utils/dialog.ftl" as dialog/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/admin-button.ftl" as button/]
[#import "../../_utils/form.ftl" as form/]
[#import "../../_utils/wrappers.ftl" as wrappers/]
[#import "../../_components/controls.ftl" as controls/]
[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/message.ftl" as message/]
[#import "_macros.ftl" as themeMacros/]

[@layout.html]
  [@layout.head]
    <script src="${request.contextPath}/js/admin/PrebuiltStyles.js?version=${version}"></script>
    <script src="${request.contextPath}/js/admin/CustomizeTheme.js?version=${version}"></script>
    <script type="module" src="${request.contextPath}/js/entrypoints/admin/theme/customize.js?version=${version}"
            data-categories="${fusionAuth.stringify(categoryNames)}"
            data-method="${method}"
            data-preview-theme-id="${previewThemeId}"
            [#if themeId??]data-theme-id="${themeId}"[/#if]></script>
  [/@layout.head]

  [@layout.body]
    [#if themeId??]
      [#assign route = "customize/${themeId}"/]
    [#else]
      [#assign route = "customize" /]
    [/#if]

    [#assign idEditable = helpers.fieldHasError("themeId") || !(themeId??)/]

    [@layout.pageForm action=route method="POST" id="customize-form" panelTitleKey="" cancelURI="/admin/theme/" pageDescKey="{description}page-theme-customize" breadcrumbs={"": "customizations", "/admin/theme/": "themes", "/admin/theme/" + route : "customize"}]
      [@form.inputFieldSet]
        [#if existingTheme]
        [@control.hidden name="themeId"/]
        [@control.text name="themeId" disabled=true tooltip=function.message('{tooltip}readOnly')/]
        [#else]
        [@control.text name="themeId" tooltip=function.message('{tooltip}id')/]
        [/#if]
        [@control.text name="theme.name" autocapitalize="on" autocomplete="on" autocorrect="on" autofocus="autofocus" required=true tooltip=function.message('{tooltip}theme.name')/]
        [@control.hidden name="variables"/]
        [@control.hidden name="applicationId"/]
        [@control.hidden name="existingTheme"/]
      [/@form.inputFieldSet]
      <div class="">
        [@form.legend][@message.print key="theme-editor"/][/@form.legend]
        [#if isBaseTheme]
          [@message.alertColumn message=message.inline('{description}fusionAuthTheme') type="warning" icon="exclamation-triangle" includeDismissButton=false columnClass="mb-6"/]
        [/#if]
        <el-tab-group id="customize-tabs" class="flex gap-6 w-full justify-evenly min-h-[500px] h-[60vh]">
          <div class="section-selector bg-slate-100 grow-0 px-3 py-4 rounded shadow-inner min-w-60">
            <el-tab-list>
              <div class="tab-list-container flex flex-col gap-2">
                [@themeMacros.sideNavRow key="themes" activeImage="Themes-indigo-icon-hover" inactiveImage="Themes-slate-icon-default" /]
                [@themeMacros.sideNavRow key="images" activeImage="Images-indigo-icon-hover" inactiveImage="Images-slate-icon-default" /]
                [@themeMacros.sideNavRow key="styles" activeImage="Styles-indigo-icon-hover" inactiveImage="Styles-slate-icon-default" /]
                [@themeMacros.sideNavRow key="messages" activeImage="Messages-indigo-icon-hover" inactiveImage="Messages-slate-icon-default" /]
                [@themeMacros.sideNavRow key="pages" activeImage="Pages-indigo-icon-hover" inactiveImage="Pages-slate-icon-default" /]
              </div>
            </el-tab-list>
          </div>
          <div class="center-panel grow">
            <div id="iframe-container" class="h-full pointer-events-none"></div>
          </div>
          <el-tab-panels class="tab-content-container grow-0">
            [@themeMacros.simpleTab id="themes"]
              [@themeMacros.tabHeader][@message.print 'tab.themes' /][/@themeMacros.tabHeader]
              <div class="accordion bg-white p-4 rounded shadow flex flex-col">
                  <div id="theme-picker" class="flex flex-col gap-4">
                    [#list 1..3 as i]
                      <div class="preview-container w-52 max-w-[98%] rounded-md border border-slate-200 flex overflow-hidden flex-col hover:shadow-[4px_2px_4px_2px_gray] hover:border-blue-500">
                        <div class="content-window bg-slate-700 h-[100px]">
                          <div class="card h-20 bg-white relative w-[90%] left-[10%] top-5 flex justify-evenly">
                            <div class="letter-box flex items-end h-full mb-8">
                              <span class="primary-letter text-[60px] text-slate-700">A</span>
                              <span class="secondary-letter text-[50px] text-slate-500 underline ml-[.2rem] mb-[.2rem]">a</span>
                            </div>
                            <div class="color-container flex flex-col justify-evenly my-[.7rem]">
                              <div class="color-box top-color h-2 w-16 border border-blue-500"></div>
                              <div class="color-box middle-color h-2 w-16 border border-gray-400/43"></div>
                              <div class="color-box bottom-color h-2 w-16 border border-gray-500"></div>
                            </div>
                          </div>
                        </div>
                        <div class="name-container h-[50px] flex justify-center items-center bg-white border-t-[3px] border-t-white hover:border-t-blue-500">
                          <p class="theme-name text-lg font-bold font-sans hover:text-blue-500">Default</p>
                        </div>
                      </div>
                    [/#list]
                 </div>
               </div>
            [/@themeMacros.simpleTab]
            [@themeMacros.simpleTab id="images"]
              [@themeMacros.tabHeader][@message.print 'tab.images' /][/@themeMacros.tabHeader]
              <div class="accordion bg-white p-4 rounded shadow flex flex-col">

                [@themeMacros.accordionPanel key="themeLogo" title="images.themeLogo" open=true]
                  [@form.inputFieldSet]
                    [@themeMacros.urlInputRow "logo" /]
                    [@themeMacros.numericRow name="logoImageSize" variable="--img-logo-size" scale="20.0" /]
                  [/@form.inputFieldSet]
                [/@themeMacros.accordionPanel]

                [#assign hasFaviconError = helpers.fieldHasError("theme.variables.faviconImageURL")/]
                [@themeMacros.accordionPanel key="favicon" title="images.favicon" open=hasFaviconError]
                  [@form.inputFieldSet]
                    [@themeMacros.urlInputRow "favicon" /]
                  [/@form.inputFieldSet]
                [/@themeMacros.accordionPanel]

                [#assign hasBackgroundError = helpers.fieldHasError("theme.variables.backgroundImageURL")/]
                [@themeMacros.accordionPanel key="background" title="background-heading" open=hasBackgroundError]
                  <div class="flex flex-col gap-3">
                    [@themeMacros.urlInputRow "background" /]
                    <div class="px-2">
                      [@wrappers.controlLabel id="backgroundSizeSelector" tooltipKey="{tooltip}backgroundSize"]
                        [@message.print key="backgroundSize"/]
                      [/@wrappers.controlLabel]
                      [@controls.select id="backgroundSizeSelector"]
                        <option value="contain">Contain</option>
                        <option value="cover">Cover</option>
                        <option value="repeat">Repeat</option>
                      [/@controls.select]
                    </div>
                  </div>
                [/@themeMacros.accordionPanel]
              </div>

            [/@themeMacros.simpleTab]
            [@themeMacros.simpleTab  id="styles"]
              [@themeMacros.tabHeader][@message.print 'tab.styles' /][/@themeMacros.tabHeader]
              <div class="accordion bg-white p-4 rounded shadow flex flex-col">
                [@themeMacros.accordionPanel key="fonts" title="images.fonts" open=true]
                  <div class="flex flex-col gap-3">
                    [#list fontVars as fontVar]
                        <div class="px-2 flex flex-col gap-3">
                          <label id="${fontVar.name()}Selector" class="select font-selector overflow-visible" data-variable="${fontVar.variable}" data-name="${fontVar.name()}">
                            [@wrappers.controlLabel id='${fontVar.name()}-tooltip' tooltipKey='{tooltip}${fontVar.name()}' required=true]
                              [@message.print key='${fontVar.name()}'/]
                            [/@wrappers.controlLabel]
                            [@controls.select dataAttributes={"slide-open": "custom-font-${fontVar.name()}-container", "slide-open-value": "Custom"}]
                              [#if fontVar.isMonospace()]
                                <option data-font-family="Courier" data-font-type="sans-serif" data-mono="true">Courier</option>
                                <option data-font-family="Lucida Console" data-font-type="sans-serif" data-mono="true">Lucida Console</option>
                                <option data-font-family="Consolas" data-font-type="sans-serif" data-mono="true">Consolas</option>
                                <option data-custom="true">Custom</option>
                              [#else]
                                <option value="Helvetica" data-font-type="sans-serif" data-mono="true">Helvetica (sans-serif)</option>
                                <option value="Arial" data-font-type="sans-serif" data-mono="true">Arial (sans-serif)</option>
                                <option value="Arial Black" data-font-type="sans-serif" data-mono="true">Arial Black (sans-serif)</option>
                                <option value="Times" data-font-type="serif" data-mono="true">Times (serif)</option>
                                <option value="Palatino" data-font-type="serif" data-mono="true">Palatino (serif)</option>
                                <option value="Georgia" data-font-type="serif" data-mono="true">Georgia (serif)</option>
                                <option value="Custom" data-custom="true">Custom</option>
                              [/#if]
                            [/@controls.select]
                          </label>
                          <div class="slide-open hidden h-full overflow-visible" id="custom-font-${fontVar.name()}-container">
                            [@wrappers.controlLabel id="custom-font-${fontVar.name()}-input-label" tooltipKey='{tooltip}custom.${fontVar.name()}']
                              [@message.print key='custom.${fontVar.name()}'/]
                            [/@wrappers.controlLabel]
                            [@controls.text id="custom-font-${fontVar.name()}-input" /]
                          </div>
                        </div>
                    [/#list]
                  </div>
                [/@themeMacros.accordionPanel]

                [#assign hasMiscError = helpers.fieldHasError("theme.variables.borderRadius")/]
                [@themeMacros.accordionPanel key="misc" title="misc" open=hasMiscError]
                  <div class="flex flex-col gap-3">
                  [#if isLicensed]
                    <div class="px-2">
                      [@wrappers.controlLabel id="footerDisplayToggle-tooltip" tooltipKey="{tooltip}footerDisplay"]
                        [@message.print key="footerDisplay"/]
                      [/@wrappers.controlLabel]
                      <div class="toggle group relative inline-flex w-11 shrink-0 rounded-full bg-slate-200 p-0.5 inset-ring inset-ring-slate-900/5 outline-offset-2 outline-indigo-500 transition-colors duration-200 ease-in-out has-checked:bg-indigo-600 has-focus-visible:outline-2">
                        <span class="size-5 rounded-full bg-white shadow-xs ring-1 ring-slate-900/5 transition-transform duration-200 ease-in-out group-has-checked:translate-x-5"></span>
                        <input id="footerDisplayToggle" type="checkbox" class="absolute inset-0 appearance-none focus:outline-hidden"/>
                      </div>
                    </div>
                  [/#if]

                  [@themeMacros.numericRow name="borderRadius" variable="--rounded" required=true /]
                  </div>
                [/@themeMacros.accordionPanel]

                [#assign hasColorError = helpers.anyFieldHasErrors(colorVars?map(cv -> "theme.variables." + cv.name()))/]
                [@themeMacros.accordionPanel key="color" title="colors-heading" open=hasColorError]
                  <div class="flex flex-col gap-3">
                      [#list colorVars?filter(v -> !v.isFocusVariable()) as colorVar]
                          <div class="color-row icon"
                              data-name="${colorVar.name()}"
                              data-variable="${colorVar.variable}"
                              [#if colorVar.getFocusVariable()??]
                              data-focus-variable="${colorVar.getFocusVariable().variable!''}"
                              data-focus-variable-name="${colorVar.getFocusVariable().name()!''}"
                              [/#if]>
                            [@themeMacros.colorPicker
                              key='${colorVar.name()}'
                              label='${function.message(colorVar.name())}'
                              tooltip='${function.message("{tooltip}" + colorVar.name())}'
                              required=true
                            /]
                            [@helpers.errors field="theme.variables." + colorVar.name() /]
                          </div>
                      [/#list]
                  </div>
                [/@themeMacros.accordionPanel]
              </div>

            [/@themeMacros.simpleTab]
            [@themeMacros.simpleTab id="messages"]
              [@themeMacros.tabHeader][@message.print 'tab.messages' /][/@themeMacros.tabHeader]
              <div id="messages-container" class="bg-white p-4 rounded shadow flex flex-col w-full">
              [#if !isBaseTheme]
                <div class="w-full">
                [@form.dataTable id="localization-table" dataAttributes={"template": "localization-template"}]
                  <thead>
                  <tr>
                    [@form.plainHeader key="locale"/]
                    [@form.plainHeader key="action"/]
                  </tr>
                  </thead>
                  [@form.tableBody]
                  [#-- This empty row is not needed except to appease the JavaScript --]
                  [@form.tableRow class="hidden"]
                    <td colspan="2">[@message.print key="no-localized-versions"/]</td>
                  [/@form.tableRow]
                  [@form.tableRow dataAttributes={"messages": "${((theme.defaultMessages)!'')}", "is-default": "true"}]
                    [@form.dataCell]
                      [@message.print key="default"/]
                      <input id="theme.defaultMessages" type="hidden" name="theme.defaultMessages" value="${((theme.defaultMessages)!'')}"/>
                      [@helpers.errors field="theme.defaultMessages" /]
                    [/@form.dataCell]
                    [@form.dataCell]
                      <div class="locale-actions">
                        [@button.linkWithText style="" href="/ajax/theme/custom-messages?isDefault=true" textKey="edit" ajaxWideDialog=true ajaxForm=true/]
                      </div>
                    [/@form.dataCell]
                  [/@form.tableRow]
                  [#list theme.localizedMessages?keys![] as locale]
                    [@form.tableRow dataAttributes={"locale": locale, "messages": "${((theme.localizedMessages(locale))!'')}", "is-default": "false"}]
                      [@form.dataCell]
                        ${locale.displayName}
                        <input id="theme.localizedMessages${locale}" type="hidden" name="theme.localizedMessages['${locale}']" value="${((theme.localizedMessages(locale))!'')}"/>
                        [@helpers.errors field="theme.localizedMessages['${locale}']" /]
                      [/@form.dataCell]
                      [@form.dataCell]
                        <div class="flex gap-4 locale-actions">
                        [@button.linkWithText href="/ajax/theme/custom-messages" style="" textKey="edit" ajaxWideDialog=true ajaxForm=true/]
                        [@button.linkWithText href="/ajax/theme/delete-localization" style="warning" textKey="delete" class="delete-button"/]
                        </div>
                      [/@form.dataCell]
                    [/@form.tableRow]
                  [/#list]
                  [/@form.tableBody]
                [/@form.dataTable]
                </div>
              [/#if]

              [#-- Display the FusionAuth default messages so they can be copied / pasted and reviewed --]

              [#if isBaseTheme]
                [@control.textarea name="theme.defaultMessages" autocapitalize="none" autocorrect="off" required=false labelKey="empty" disabled=true/]
              [#else]
                <div class="mt-6">
                  [@button.linkWithText href="/ajax/theme/custom-messages" textKey="add-localization" id="add-localization" /]
                </div>
              [/#if]

              <script type="text/x-template" id="localization-template">
                [@form.tableRow]
                  [@form.dataCell]
                    {{localeDisplay}}
                    <input id="theme.localizedMessages{{locale}}" type="hidden" name="theme.localizedMessages['{{locale}}']" value="{{messages}}"/>
                  [/@form.dataCell]
                  [@form.dataCell]
                    <div class="flex gap-4 locale-actions">
                    [@button.linkWithText href="/ajax/theme/custom-messages" style="" textKey="edit" ajaxWideDialog=true ajaxForm=true/]
                    [@button.linkWithText href="/ajax/theme/delete-localization" style="warning" textKey="delete" class="delete-button"/]
                    </div>
                  [/@form.dataCell]
                [/@form.tableRow]
              </script>
            </div>
            [/@themeMacros.simpleTab]
            [@themeMacros.simpleTab id="pages"]
              <div class="pages-header mb-4">
                [@themeMacros.tabHeader][@message.print 'pages' /][/@themeMacros.tabHeader]
                [@button.iconButtonWithText id="open-preview-button" style="primary" icon="eye" textKey="browser-preview" tooltipKey='{tooltip}open.preview' /]
              </div>
              <div class="accordion bg-white p-4 rounded shadow flex flex-col overflow-y-scroll">

                [#list templateCategoryMap as category, templates]
                  [@themeMacros.accordionPanel key=category title=category]
                    <ul class="template-list">
                      [#list templates?keys as template]
                        <li class="template-list-item">
                          <a href="#" class="template-link pr-2 pl-6 group flex gap-x-3 rounded px-2 py-1 text-xs font-semibold text-slate-700 hover:bg-slate-100 hover:text-indigo-500 " data-template="${template}">
                            [@message.print 'theme.templates.' + template/]
                          </a>
                        </li>
                      [/#list]
                    </ul>
                  [/@themeMacros.accordionPanel]
                [/#list]
              </div>
            [/@themeMacros.simpleTab]
          </el-tab-panels>
        </el-tab-group>
      </div>
      <div id="confirm-theme-change-dialog" class="prime-dialog hidden">
        [@dialog.basic titleKey="confirm" includeFooter=false]
          <div class="confirm-text-container">
            <p>[@message.print 'confirm.unsaved'/]</p>
            <p class="my-4">[@message.print 'confirm.reset'/]</p>
            [@button.linkWithText id="confirm-theme-change" href="#" style="primary" textKey="confirm"/]
          </div>
        [/@dialog.basic]
      </div>
    [/@layout.pageForm]
    <template id="theme-thumbnail-template">

      <link rel="stylesheet" href="/css/theme-thumbnail.css?version=${version}" />
    </template>
  [/@layout.body]
[/@layout.html]

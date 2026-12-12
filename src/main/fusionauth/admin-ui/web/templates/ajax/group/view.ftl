[#ftl/]
[#-- @ftlvariable name="applications" type="java.util.Map<java.util.UUID, io.fusionauth.domain.Application>" --]
[#-- @ftlvariable name="group" type="io.fusionauth.domain.Group" --]

[#import "../../_components/controls.ftl" as controls/]
[#import "../../_utils/dialog.ftl" as dialog/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_utils/message.ftl" as message/]
[#import "../../_utils/properties.ftl" as properties/]

[@dialog.view]
  [#-- Top Level Attributes --]
  [@controls.viewSectionLabel]
    [@message.print key="fields"/]
  [/@controls.viewSectionLabel]

  [@properties.table]
    [@properties.rowEval nameKey="name" object=group propertyName="name"/]
    [@properties.rowEval nameKey="id" object=group propertyName="id"/]
    [@properties.row nameKey="tenant" value=helpers.tenantName(group.tenantId)/]
    [@properties.rowEval nameKey="insertInstant" object=group propertyName="insertInstant"/]
    [@properties.rowEval nameKey="lastUpdateInstant" object=group propertyName="lastUpdateInstant"/]
  [/@properties.table]

  [#-- Roles --]
  [@controls.viewSectionLabel]
    [@message.print key="application-roles"/]
  [/@controls.viewSectionLabel]
  <table class="w-full rounded-md overflow-hidden">
    <thead>
    <tr class="bg-slate-100">
      <th class="p-3 text-left text-sm font-semibold text-slate-900">[@message.print key="application"/]</th>
      <th class="p-3 py-3 text-left text-xs font-semibold text-slate-500 tracking-wider uppercase">[@message.print key="roles"/]</th>
    </tr>
    </thead>
    <tbody>
        [#list group.roles!{} as key, roles]
        <tr class="border-t border-slate-200">
          [#--noinspection FtlReferencesInspection--]
          <td class="text-sm font-medium text-slate-700 p-3"> ${properties.display(applications(key), "name")}</td>
          <td class="text-sm font-medium text-slate-700 p-3">
            [#list roles as role]
              ${role.name}${role?has_next?then(function.message('listSeparator'), '')}
            [/#list]
          </td>
        </tr>
        [#else]
        <tr>
          <td colspan="3" class="text-sm font-medium text-slate-700 p-3">[@message.print key="no-roles"/]</td>
        </tr>
        [/#list]
    </tbody>
  </table>

  [#if (group.data)?? && group.data?has_content]
    [@controls.viewSectionLabel]
      [@message.print key="data"/]
    [/@controls.viewSectionLabel]
  <pre class="code scrollable horizontal mt-3 w-full rounded-md bg-slate-50 px-3 py-1.5 text-base text-slate-900 outline-1 -outline-offset-1 outline-slate-300 focus:outline-2 focus:-outline-offset-2 focus:outline-indigo-500">${fusionAuth.stringify(group.data)}</pre>
  [/#if]
[/@dialog.view]

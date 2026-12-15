[#ftl/]

[#import "helpers.ftl" as helpers/]
[#import "message.ftl" as message/]
[#import "wrappers.ftl" as wrappers/]
[#import "admin-button.ftl" as button/]
[#import "../admin/_macros.ftl" as adminMacros/]
[#assign copyableId = 1/]

[#-- Macros --]

[#--
  Properties Table Row - Adds a single row to the properties table.
     -- This only handles strings so you should call either rowEval or display to get the value that is passed in here
 --]
[#assign rowCount = 1/]
[#macro row nameKey value="" classes="" id="" copyable=false]
[#assign localId=id/]
[#if id == ""]
  [#assign localId="property-row-${rowCount}"/]
  [#assign rowCount++/]
[/#if]
<tr class="border-t border-slate-200 first:border-t-0">
  <td class="py-3 pr-3 pl-0 align-top @xs:min-w-24 @lg:min-w-56">
    [@propertyLabel key=nameKey /]
  </td>
  <td class="${classes} p-3 w-full align-top" id="${localId}">
    [@propertyValue]
      [#if value?has_content]
        [#if copyable]
          [@copyableValue value=value/]
        [#else]
          ${value}
        [/#if]
      [#else]
        [#nested /]
      [/#if]
    [/@propertyValue]
  </td>
</tr>
[/#macro]

[#--
  Properties Table Row (with eval) - Adds a single row to the properties table.
     -- Handles String, int, long, ZonedDateTime, Collections
     -- Handles nested properties that may be null.
 --]
[#macro rowEval nameKey object propertyName="" booleanAsCheckmark=true booleanFalseAsX=false classes="" copyable=false]
  [@row nameKey=nameKey value=display(object, propertyName, "\x2013", booleanAsCheckmark, booleanFalseAsX) classes=classes copyable=copyable/]
[/#macro]

[#--
  Properties Table Row with raw values (no message lookup or eval) - Adds a single row to the properties table.
 --]
[#macro rowRaw name value classes=""]
<tr class="border-t border-slate-200 first:border-t-0 ">
  <td class="py-3 pr-3 pl-0 align-top lg:min-w-56">
    [@propertyLabel]
      ${name}[#t]
    [/@propertyLabel]
  </td>
  <td class="${classes}  p-3 w-full">
    [@propertyValue] ${value}[/@propertyValue]
  </td>
</tr>
[/#macro]

[#macro rowValueAndId nameKey object propertyName noneKey="" idLabelMap=[] classes=""]
  [#assign idValue=("((object." + propertyName + ")!'')")?eval/]
  <tr>
    <td class="top">
      [@message.print key=nameKey/]
      </td>
    <td class="${classes}">
      [#assign noValueMessage=noneKey?has_content?then(message.inline(noneKey), "\x2013")]
      [#if idValue?? && idValue?has_content && idValue.class.isEnum()]
        [#-- For enumerations, show the "label" for the ENUM value first, then show the actual ENUM value (.name()) since that
             is what will be see in API calls --]
        ${display(object, propertyName, noValueMessage)} <br> ${idValue}
      [#else]
        [#-- For everything else, we lookup the name from our map, then show the ID --]
        ${displayMapValue(idLabelMap, idValue, noValueMessage)}
        [#if idValue?has_content] <br> ${display(object, propertyName, noValueMessage)} [/#if]
      [/#if]
    </td>
  </tr>
[/#macro]

[#macro rowNestedValue nameKey classes=""]
<tr class="border-t border-slate-200 first:border-t-0">
  <td class="top text-sm font-medium text-slate-500 py-3 pr-3 pl-0 align-top lg:min-w-56">
    [@message.print key=nameKey/]
  </td>
  <td class="${classes} text-sm font-normal text-slate-900 p-3 w-full">
  [#nested]
  </td>
</tr>
[/#macro]

[#-- Properties Tables --]
[#macro table classes=""]
<div class="w-full @container">
  <table class="properties ${classes} w-full table divide-y divide-slate-300 table-auto">
    <tbody class="">
      [#nested/]
    </tbody>
  </table>
</div>

[/#macro]


[#-- Functions --]

[#--
  Safely display an object property, handling HTML escaping, and handling null and empty by displaying a dash character unless otherwise specified.
     -- Handles HTML Escaping
     -- Substitues null or empty values w/ a dash (or other default value if specified)
     -- Handles Strings, numbers, boolean and collection object types.
 --]
[#function display object propertyName default="\x2013" booleanAsCheckmark=true booleanFalseAsX=false]
  [#assign value=("((object." + propertyName + ")!'')")?eval/]
  [#-- ?has_content is false for boolean types, check it first --]
  [#if value?? && value?is_boolean]
    [#if booleanAsCheckmark]
      [#assign ret]
        [#noautoesc][@displayCheck value=value booleanFalseAsX=booleanFalseAsX/][/#noautoesc]
      [/#assign]
      [#return ret]
    [#else]
      [#return function.message(value?then('yes', 'no'))]
    [/#if]
  [#elseif value?has_content]
    [#if value.class?string?ends_with("java.time.ZonedDateTime")]
      [#-- FreeMarker doesn't have a good way to detect this type, so we're hacking it up nicely. --]
      [#return function.format_zoned_date_time(value, function.message('date-time-format'), zoneId)]
    [#elseif value?has_content && value.class?string?ends_with("java.time.LocalDate")]
      [#return function.format_local_date(value, function.message('date-format'))]
    [#elseif value?is_sequence || value?is_collection]
      [#-- Freemarker complains but Tyler says it is ok --]
      [#return value?join(function.message("listSeparator"), default?is_markup_output?then(default?markup_string, default))]
    [#elseif value?is_number]
      [#return value?string('#,###')]
    [#elseif value?? && value.class.isEnum() ]
      [#-- Translate it if possible, first looking for a message with class simpleName.name() like
      org.primeframework.mvc.control.form.AbstractListInput.makeOption does.
      If that doesn't exist, try just the enum name to locate a message. If no message exists
      after that, then just use the enum name.
      --]
      [#local messageWithEnumType = fusionAuth.optionalMessage("${value.class.simpleName}.${value}")/]
      [#if messageWithEnumType != ""]
        [#return messageWithEnumType]
      [/#if]
      [#local messageWithEnumName = fusionAuth.optionalMessage(value)/]
      [#return (messageWithEnumName == "")?then(value, messageWithEnumName)/]
    [#else]
      [#-- Freemarker complains but Tyler says it is ok --]
      [#return (value == default?is_markup_output?then(default?markup_string, default))?then(value, value?string)]
    [/#if]
  [#else]
    [#return default]
  [/#if]
[/#function]

[#function displayNumber object propertyName default="\x2013" zeroAsDfeault=false]
  [#assign value=("((object." + propertyName + ")!'')")?eval/]
  [#if value?has_content && value?is_number]
      [#if value == 0 && zeroAsDfeault]
        [#return default]
      [#else]
        [#return value?string('#,###')]
      [/#if]
 [#elseif value?has_content && (value?is_collection || value?is_sequence)]
    [#if value?size == 0 && zeroAsDfeault]
      [#return default]
    [#else]
      [#return value?size?string('#,###') /]
    [/#if]
  [#else]
    [#return default]
  [/#if]
[/#function]

[#function displayBoolean object propertyName booleanAsCheckmark=true]
  [#return display(object propertyName "\x2013" booleanAsCheckmark)]
[/#function]

[#function displayZonedDateTime object propertyName zonedDateTimeFormat="date-time-format" markExpired=false]
  [#assign value=("((object." + propertyName + ")!'')")?eval/]
  [#if value?has_content]
    [#if markExpired && function.is_zoned_date_time_before_now(value)]
      [#return "<span class=\"text-rose-600\">${function.format_zoned_date_time(value, function.message(zonedDateTimeFormat), zoneId)}</span>"?no_esc /]
    [#else]
      [#return function.format_zoned_date_time(value, function.message(zonedDateTimeFormat), zoneId)]
    [/#if]
  [#else]
    [#return "\x2013"]
  [/#if]
[/#function]

[#function expiration value]
  [#if function.is_zoned_date_time_before_now(value)]
   [#return "<span class=\"text-rose-600\">${function.format_zoned_date_time(value, function.message('date-time-format'), zoneId)}</span>"?no_esc /]
  [#else]
   [#return function.format_zoned_date_time(value, function.message('date-time-format'), zoneId)]
  [/#if]
[/#function]

[#macro displayCheck value booleanFalseAsX=false]
  [#-- @ftlvariable name="value" type="boolean" --]
  [#if value]
    <svg class="inline-block" width="18" height="18" fill="none" viewBox="0 0 18 18" xmlns="http://www.w3.org/2000/svg">
      <title>[@message.print 'yes' /]</title>
      <path d="M0 9c0 4.971 4.029 9 9 9s9-4.029 9-9c0-4.971-4.029-9-9-9S0 4.029 0 9zm6.075.787c-.281-.373-.204-.9.173-1.171.373-.281.9-.204 1.171.173L8.374 10.04 10.533 6.585c.246-.393.766-.517 1.164-.267.397.25.517.767.267 1.164L9.151 11.981c-.148.235-.401.383-.678.397-.278.014-.545-.112-.71-.336L6.075 9.787z" fill="#5EEAD4" fill-opacity="0.4"/>
      <path d="M11.696 6.314c.394.246.517.766.267 1.164L9.151 11.978c-.148.236-.401.383-.678.397-.278.014-.545-.112-.71-.337L6.075 9.787c-.281-.373-.204-.9.173-1.171.373-.281.9-.204 1.171.173L8.374 10.04 10.533 6.585c.246-.393.766-.517 1.164-.267z" fill="#0D9488"/>
    </svg>
  [#elseif booleanFalseAsX]
    <svg width="18px" height="18px" viewBox="0 0 18 18" version="1.1" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">
      <title>[@message.print 'no' /]</title>
        <g id="Symbols" stroke="none" stroke-width="1" fill="none" fill-rule="evenodd">
        <g id="UI-Components/Badges-Status/error-x-rose" fill="#FF637E" fill-rule="nonzero">
          <path d="M9,18 C13.9705627,18 18,13.9705627 18,9 C18,4.02943725 13.9705627,0 9,0 C4.02943725,0 0,4.02943725 0,9 C0,13.9705627 4.02943725,18 9,18 Z M6.15234375,6.15234375 C6.4828125,5.821875 7.0171875,5.821875 7.34414062,6.15234375 L8.99648438,7.8046875 L10.6488281,6.15234375 C10.9792969,5.821875 11.5136719,5.821875 11.840625,6.15234375 C12.1675781,6.4828125 12.1710937,7.0171875 11.840625,7.34414062 L10.1882813,8.99648437 L11.840625,10.6488281 C12.1710937,10.9792969 12.1710937,11.5136719 11.840625,11.840625 C11.5101563,12.1675781 10.9757813,12.1710937 10.6488281,11.840625 L8.99648437,10.1882813 L7.34414062,11.840625 C7.01367188,12.1710937 6.47929688,12.1710937 6.15234375,11.840625 C5.82539062,11.5101563 5.821875,10.9757813 6.15234375,10.6488281 L7.8046875,8.99648437 L6.15234375,7.34414062 C5.821875,7.01367188 5.821875,6.47929688 6.15234375,6.15234375 L6.15234375,6.15234375 Z" id="Shape"></path>
        </g>
      </g>
    </svg>
  [/#if]
[/#macro]

[#-- Safely display a value from a map, handling HTML escaping, and handling null and empty by displaying a dash character unless otherwise specified.  --]
[#function displayMapValue object key default="\x2013"]
  [#if object?has_content]
    [#return (object[key])!"${default}"]
  [#else]
    [#return default]
  [/#if]
[/#function]

[#-- Safely display an object, most likely a string, handling HTML escaping, and handling null and empty by displaying a dash character unless otherwise specified.  --]
[#function displayObject object default="\x2013"]
  [#if object?has_content]
    [#return (object)]
  [#else]
    [#return default]
  [/#if]
[/#function]

[#function phoneNumber value]
  [#if value == "\x2013"]
    [#return value]
  [#else]
    [#return "<a href=tel:${fusionAuth.phone_parser(value)}>${value}</a>"?no_esc]
  [/#if]
[/#function]

[#-- Truncate the object property at the max length and add a title tag if the length is exceeded. Handles HTML escaping, null or empty values. --]
[#macro truncate object property maxLength default="\x2013"]
  [#assign value=("((object." + property + ")!'')")?eval/]
  [#if value?has_content]
    [#if value?length lte maxLength]
      ${value}
    [#else]
      <span title="${value}">${value?substring(0, maxLength - 1)}&hellip;</span>
    [/#if]
  [#else]
    ${default}
  [/#if]
[/#macro]

[#-- Truncate the object property at the max length and add a title tag if the length is exceeded. Handles HTML escaping, null or empty values. --]
[#function truncateNoTitle object property maxLength default="\x2013"]
  [#assign value=("((object." + property + ")!'')")?eval/]
  [#if value?has_content]
    [#if value?length lte maxLength]
      [#return value]
    [#else]
      [#return value?substring(0, maxLength - 1) + '\x2026']
    [/#if]
  [#else]
    [#return default]
  [/#if]
[/#function]

[#macro definitionList key value translateKey=true horizontal=false labelTooltipKey=""]
<dl class="flex gap-4">
  <dt class="text-sm text-slate-700 font-bold">
    ${key}
    [#if labelTooltipKey != ""]
      [@wrappers.tooltipIcon id=key tooltipKey=labelTooltipKey /]
    [/#if]
  </dt>
  <dd class="text-sm text-slate-700 font-normal">
   [#if value?is_markup_output]
     ${value}
   [#elseif value?is_boolean]
     ${value?c}
   [#elseif value?has_content]
     ${value?string}
   [#else]
      &ndash;
   [/#if]
  </dd>
</dl>
[/#macro]

[#--Join a collection of items into a string delimited by the separator, a dash will be displayed if the collection is empty. --]
[#function join collection translate=false]
  [#if translate]
    [#local result = ""/]
    [#list collection as v]
      [#if !v?is_first]
        [#local result = result + function.message("listSeparator") + function.message(v)]
      [#else]
        [#local result = result + function.message(v)/]
      [/#if]
    [/#list]
    [#return result?has_content?then(result, "\x2013")]
  [#else]
    [#return collection?join(function.message("listSeparator"), "\x2013")]
  [/#if]
[/#function]

[#macro copyableValue value class="" attibutes=""]
  <div class="${class} d-flex flex justify-start items-center gap-2" ${attibutes}>
    <span class="text-gray-500" id="copyable-${copyableId}">${value}</span>
    [#-- line-height inherit will match the span above so the icon is in the middle. --]
    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16">
      <defs>
        <path id="a" d="M0 0h16v16H0z"/>
      </defs>
      <path fill="none" fill-rule="evenodd" stroke="#94a3b8" stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M10.5 11.5v2.25a.75.75 0 0 1-.75.75h-6.5a.75.75 0 0 1-.75-.75v-8.5a.75.75 0 0 1 .75-.75H4.5q.504 0 1 .083m5 6.917h2.25a.75.75 0 0 0 .75-.75V7.5a6 6 0 0 0-6-6H6.25a.75.75 0 0 0-.75.75v2.333m5 6.917H6.25a.75.75 0 0 1-.75-.75V4.583M13.5 9V7.75a2.25 2.25 0 0 0-2.25-2.25h-1a.75.75 0 0 1-.75-.75v-1A2.25 2.25 0 0 0 7.25 1.5H6.5"/>
    </svg>
    [#assign copyableId = copyableId + 1/]
  </div>
[/#macro]

[#macro propertyLabel key=""]
  <p class="text-sm font-medium text-slate-500">
    [#if key?has_content]
      [@message.print key=key /]
    [#else]
      [#nested /]
    [/#if]
  </p>
[/#macro]

[#macro propertyValue key=""]
  <p class="text-sm text-slate-900 font-normal">
    [#if key?has_content]
      [@message.print key=key /]
    [#else]
      [#nested /]
    [/#if]
  </p>
[/#macro]

[#macro renderedPre key="" classes=""]
  <div class="border border-slate-200 rounded bg-slate-50 mb-3 max-w-full overflow-x-hidden overflow-y-scroll ${classes}">
    <pre class="preview text-xs text-slate-700 font-medium w-full p-3 m-0 whitespace-pre-wrap break-all">
      [#if key?has_content]
        [@message.print key /]
      [#else]
        [#nested /]
      [/#if]
    </pre>
  </div>
[/#macro]


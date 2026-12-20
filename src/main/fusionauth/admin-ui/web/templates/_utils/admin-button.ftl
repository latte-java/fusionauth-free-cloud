[#ftl/]

[#import "message.ftl" as message/]
[#import "helpers.ftl" as helpers/]
[#import "wrappers.ftl" as wrappers/]
[#import "../_components/functions.ftl" as functions /]

[#-- Macros --]

[#macro action href icon key color="blue" additionalClass="" ajaxView=false ajaxWideDialog=false ajaxForm=false resizeDialog=false id="" attributes...]
[@wrappers.tooltip id="${id}-tooltip" key=key /]
<a [#if id?has_content]id="${id}"[/#if] href="${helpers.getContextPathPrefix(href)}${href}" [#t/]
   title="${function.message(key)}" popovertarget="${id}-tooltip" class="small-square button ${color} ${additionalClass}"[#t/]
   [#if ajaxView]data-ajax-view="true"[/#if][#t/]
   [#if ajaxWideDialog]data-ajax-wide-dialog="true"[/#if][#t/]
   [#if ajaxForm]data-ajax-form="true"[/#if][#t/]
   [#if resizeDialog]data-resize-dialog="true"[/#if][#t/]
${helpers.hashToAttributes(attributes)}><i class="fa fa-${icon}"></i></a>
[/#macro]

[#macro breadcrumbs breadcrumbs={} home="/admin/"]
  [#list breadcrumbs?keys]
      <nav aria-label="Breadcrumb" class="flex">
        <ol class="flex gap-2 items-center" role="list">
          <li>
            <div class="">
                <a class="text-slate-400 hover:text-indigo-600" href="${home}">
                    <svg aria-hidden="true" class="size-5 shrink-0" data-slot="icon" fill="currentColor"
                         viewBox="0 0 20 20">
                        <path clip-rule="evenodd"
                              d="M9.293 2.293a1 1 0 0 1 1.414 0l7 7A1 1 0 0 1 17 11h-1v6a1 1 0 0 1-1 1h-2a1 1 0 0 1-1-1v-3a1 1 0 0 0-1-1H9a1 1 0 0 0-1 1v3a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1v-6H3a1 1 0 0 1-.707-1.707l7-7Z"
                              fill-rule="evenodd"></path>
                    </svg>
                    <span class="sr-only">Home</span>
                </a>
            </div>
          </li>
          [#items as uri]
            <li>
                <div class="flex items-center">
                    <svg aria-hidden="true" class="size-5 shrink-0 text-slate-400" data-slot="icon"
                         fill="currentColor" viewBox="0 0 20 20">
                        <path clip-rule="evenodd"
                              d="M8.22 5.22a.75.75 0 0 1 1.06 0l4.25 4.25a.75.75 0 0 1 0 1.06l-4.25 4.25a.75.75 0 0 1-1.06-1.06L11.94 10 8.22 6.28a.75.75 0 0 1 0-1.06Z"
                              fill-rule="evenodd"></path>
                    </svg>
                    <a class="ml-2 text-sm font-medium text-slate-500 hover:text-indigo-600"
                       href="${uri}">[@message.print key=breadcrumbs[uri]/]</a>
                </div>
            </li>
          [/#items]
        </ol>
      </nav>
    [/#list]
[/#macro]

[#macro upDownButton upClass="" downClass="" idx="0"]
  <span class="isolate inline-flex rounded-md shadow-xs">
    <a popovertarget="move-up-tooltip-${idx}" id="move-up" class="updown up inline-flex items-center rounded-l-md bg-white px-1 py-1 inset-ring-1 inset-ring-slate-200 hover:bg-slate-100 hover:inset-ring-indigo-200 ring-indigo-100 focus:z-10 group"
            type="button">
      <span class="sr-only">Previous</span>
      <svg aria-hidden="true" class="size-5" data-slot="icon" fill="currentColor" viewBox="0 0 20 20">
        <path fill="none" stroke="#94a3b8" stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="m15 12-5-5-5 5" class="group-hover:stroke-indigo-500"/>
      </svg>
    </a>
    [@wrappers.tooltip id="move-up-tooltip-${idx}" key="{tooltip}move-up" /]
    <a id="move-down" popovertarget="move-down-tooltip-${idx}" class="updown down relative -ml-px inline-flex items-center rounded-r-md bg-white px-1 py-1 inset-ring-1 inset-ring-slate-200 hover:bg-slate-100 hover:inset-ring-indigo-200 focus:z-10 group"
            type="button">
      <span class="sr-only">Next</span>
      <svg aria-hidden="true" class="size-5" data-slot="icon" fill="currentColor" viewBox="0 0 20 20">
        <path fill="none" stroke="#94a3b8" stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5"
              d="m15 8-5 5-5-5"
              class="group-hover:stroke-indigo-500"/>
      </svg>
    </a>
    [@wrappers.tooltip id="move-down-tooltip-${idx}" key="{tooltip}move-down" /]
  </span>
[/#macro]

[#-- Reskinned --]
[#-- Used for square buttons that have custom duotone icons.  Classes hardcoded in comment below so Tailwind includes them. --]
[#-- bg-amber-50 bg-teal-50 bg-rose-50 bg-indigo-50 ring-amber-200 ring-teal-200 ring-rose-200 ring-indigo-200 hover:bg-amber-100 hover:bg-teal-100 hover:bg-rose-100 hover:bg-indigo-100 text-amber-500 text-teal-500 text-rose-500 text-indigo-500 --]
[#macro squareAjaxLink href="#" icon="" color="" id="" additionalClass="" tooltipKey="" ajaxView=false ajaxWideDialog=false ajaxForm=false attributes...]
[#if tooltipKey?has_content][@wrappers.tooltip id="${id}-tooltip" key=tooltipKey /][/#if]
<a [#if id?has_content]id="${id}"[/#if] href="${helpers.getContextPathPrefix(href)}${href}" [#t/]
  [#if tooltipKey?has_content]title="${function.message(tooltipKey)}" popovertarget="${id}-tooltip"[/#if] class="flex rounded-md shadow-xs bg-${color}-50 px-2 py-2 ring-1 ring-${color}-200 ring-inset hover:bg-${color}-100 focus:z-10 ${additionalClass}"[#t/]
  [#if ajaxView]data-ajax-view="true"[/#if][#t/]
  [#if ajaxWideDialog]data-ajax-wide-dialog="true"[/#if][#t/]
  [#if ajaxForm]data-ajax-form="true"[/#if][#t/]
${helpers.hashToAttributes(attributes)}>[@helpers.heroicon type="solid" sprite="${icon}"/]</a>
[/#macro]

[#macro ajaxLink href="#" icon="" color="" id="" additionalClass="" tooltipKey="" ajaxView=false ajaxWideDialog=false ajaxForm=false attributes...]
[#if tooltipKey?has_content][@wrappers.tooltip id="${id}-tooltip" key=tooltipKey /][/#if]
<a [#if id?has_content]id="${id}"[/#if] href="${helpers.getContextPathPrefix(href)}${href}" [#t/]
  [#if tooltipKey?has_content]title="${function.message(tooltipKey)}" popovertarget="${id}-tooltip"[/#if] class="${color} ${additionalClass}"[#t/]
  [#if ajaxView]data-ajax-view="true"[/#if][#t/]
  [#if ajaxWideDialog]data-ajax-wide-dialog="true"[/#if][#t/]
  [#if ajaxForm]data-ajax-form="true"[/#if][#t/]
${helpers.hashToAttributes(attributes)}><i class="fa fa-${icon}"></i></a>
[/#macro]

[#macro formIcon icon="arrow-right" color="blue" textKey="submit" disabled=false autofocus=false name="" value="" id=""]
<button [#if id?has_content]id="${id}"[/#if] class="${color} button${disabled?then(' disabled', '')}"[#if disabled] disabled="disabled"[/#if][#if autofocus] autofocus="autofocus"[/#if][#if name??]name="${name}"[/#if][#if value??]value="${value}"[/#if]><i class="fa fa-${icon}"></i>&nbsp;[@message.print key=textKey/]</button>
[/#macro]

[#macro iconLink href id="" class="square" fileName="heroicons-outline" icon="" color="blue" tooltipKey="" style="" hero=false size="lg" disabled=false attributes...]
[#if style == "primary"]
  [#local class = "bg-indigo-600 text-white hover:bg-indigo-700 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600 " + class /]
[#elseif style == "warning"]
  [#local class = "bg-rose-700 text-white hover:bg-rose-800 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-rose-700 cursor-pointer " + class /]
[#elseif style == "helper"]
  [#local class = "bg-white text-slate-400 ring-1 ring-indigo-200 hover:bg-indigo-100 hover:text-indigo-500 focus:z-10 " + class /]
[#else]
  [#local class = "bg-white text-slate-400 ring-1 ring-indigo-100 hover:bg-slate-50 focus:z-10 " + class /]
[/#if]
[#if tooltipKey?has_content][@wrappers.tooltip id="${id}-tooltip" key=tooltipKey /][/#if]
[#if size == "lg"]
  [#local class = "p-2 " + class /]
[#elseif size == "sm"]
  [#local class = "p-1 " + class /]
[/#if]
<a href="${helpers.getContextPathPrefix(href)}${href}"
   class="relative inline-flex items-center justify-center rounded-md shadow-xs ${class} ${disabled?then(' opacity-50 cursor-not-allowed', '')} aria-disabled:opacity-50 aria-disabled:cursor-not-allowed ${style}" [#if id?has_content]id="${id}"[/#if][#if tooltipKey?has_content]
   title="${function.message(tooltipKey)}"
   popovertarget="${id}-tooltip"[/#if]
   ${helpers.hashToAttributes(attributes)}
   [#if disabled] disabled="disabled"[/#if]
   >
  [#if hero]
    [@helpers.heroicon type="outline" sprite="${icon}"/]
  [#else]
    [@helpers.icon fileName="${fileName}" sprite="${icon}"/]
  [/#if]
  [#nested/]
</a>
[/#macro]

[#macro inlineLink href id="" target="" class="text-sm text-indigo-600 hover:text-indigo-500 hover:underline font-medium focus:outline-none focus:underline"]
  <a href="${helpers.getContextPathPrefix(href)}${href}" [#if id?has_content]id="${id}"[/#if] [#if target?has_content]target="${target}"[/#if] [#if target == "_blank"]rel="noopener noreferrer"[/#if] class="${class}">[#nested /]</a>
[/#macro]

[#-- Compose one sentence with several inline links, without allowing raw HTML in a properties
     file: the prefix comes from a message key, each link's visible text and href come from FTL
     data (never from a translated string), and every link is still rendered through [@inlineLink]
     — the same macro and security posture as every other inline link in the app. Joins links as
     "A", "A or B", or "A, B, or C" and ends with a period. --]
[#macro printWithLinks prefixKey links suffixKey=""]
  [#-- @ftlvariable name="prefixKey" type="java.lang.String" --]
  [#-- @ftlvariable name="links" type="java.util.List" --]
  [#-- @ftlvariable name="suffixKey" type="java.lang.String" --]
  [#-- Build the joined link list as a plain string via explicit concatenation, not through
       output-stream rendering -- avoids FreeMarker's line/indentation whitespace leaking into
       the result, which plagued every attempt at trimming individual rendered fragments in place.
       inlineLink's own body has surrounding whitespace (harmless as a standalone block element,
       visible as a stray space here) — capture and trim each one before concatenating, rather
       than changing the shared macro's internals for every other caller.
       suffixKey is optional, for text after the link(s) but before the closing period, e.g.
       "See the {link} for a full example." (prefixKey="See the", suffixKey="for a full example"). --]
  [#assign _joined = "" /]
  [#list links as link]
    [#assign _linkOutput][@inlineLink href=link.href target="_blank"]${link.text}[/@inlineLink][/#assign]
    [#assign _linkText = _linkOutput?markup_string?trim /]
    [#if link_has_next]
      [#if link_index == links?size - 2]
        [#assign _sep = (links?size == 2)?then(" or ", ", or ") /]
      [#else]
        [#assign _sep = ", " /]
      [/#if]
    [#else]
      [#assign _sep = "" /]
    [/#if]
    [#assign _joined = _joined + _linkText + _sep /]
  [/#list]
  ${message.inline(prefixKey)} ${_joined?no_esc}[#if suffixKey?has_content] ${message.inline(suffixKey)}[/#if].
[/#macro]

[#--Reskinned--]
[#macro linkWithText href id="" class="" fileName="heroicons-outline" icon="plus-circle" color="blue" textKey="submit" tooltipKey="" ajaxView=false ajaxWideDialog=false ajaxForm=false style="primary" size="lg" attributes...]

[#-- cta and ghost are for the dark brand background. --]
[#if style == "cta"]
  [#local class = "inline-flex items-center justify-center rounded-md bg-orange-600 text-sm text-white shadow-lg shadow-orange-600/30 hover:bg-orange-700 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-orange-500 " + class  /]
[#elseif style == "ghost"]
  [#local class = "inline-flex items-center justify-center rounded-md border border-white/30 text-sm text-white hover:border-white/60 hover:bg-white/10 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white " + class  /]
[#elseif style == "primary"]
  [#local class = "inline-flex items-center justify-center rounded-md bg-indigo-600 text-sm text-white shadow-xs hover:bg-indigo-700 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-500 " + class  /]
[#elseif style == "warning"]
  [#local class = "inline-flex items-center justify-center rounded-md bg-rose-700 text-sm text-white shadow-xs hover:bg-rose-800 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-rose-700 cursor-pointer " + class /]
[#else]
  [#local class = "inline-flex items-center justify-center rounded-md bg-white text-sm text-slate-900 shadow-xs ring-1 ring-slate-300 hover:bg-slate-100 " + class /]
[/#if]

[#if size=="lg"]
  [#local class = "px-3 py-2 font-semibold " + class /]
[#elseif size == "md"]
  [#local class = "px-2.5 py-1.5 font-semibold " + class /]
[#else]
  [#local class = "px-2 py-1 font-medium " + class /]
[/#if]

[#if tooltipKey?has_content][@wrappers.tooltip id="${id}-tooltip" key=tooltipKey /][/#if]

<a href="${helpers.getContextPathPrefix(href)}${href}" [#t/]
  class="${class} text-nowrap"
  [#t/]
  [#if id?has_content]id="${id}"[/#if]
  [#if tooltipKey?has_content] title="${function.message(tooltipKey)}" popovertarget="${id}-tooltip"[/#if] [#t/]
  [#if ajaxView]data-ajax-view="true"[/#if][#t/]
  [#if ajaxWideDialog]data-ajax-wide-dialog="true"[/#if][#t/]
  [#if ajaxForm]data-ajax-form="true"[/#if][#t/]
  ${helpers.hashToAttributes(attributes)}>
  <div class="flex gap-x-1 items-center"><div>[@message.print key=textKey/]</div></div>
  [#nested /]
</a>
[#--${helpers.hashToAttributes(attributes)}><i class="fa fa-${icon} inline-block"></i> <div class="inline-block pl-1">[@message.print key=textKey/]</div></a>--]
[/#macro]

[#--Reskinned--]
[#-- FIXME callers shouldnt know or care what "fileName" is, and I think if the icon param is optional we can combine macros --]
[#macro iconLinkWithText href id="" class="" fileName="heroicons-outline" icon="plus-circle" color="blue" textKey="submit" tooltipKey="" ajaxView=false ajaxWideDialog=false ajaxForm=false style="primary" size="lg" target="" useIcon="true" disabled=false attributes...]
[#-- @ftlvariable name="href" type="java.lang.String" --]
[#-- @ftlvariable name="id" type="java.lang.String" --]
[#-- @ftlvariable name="class" type="java.lang.String" --]
[#-- @ftlvariable name="fileName" type="java.lang.String" --]
[#-- @ftlvariable name="icon" type="java.lang.String" --]
[#-- @ftlvariable name="color" type="java.lang.String" --]
[#-- @ftlvariable name="textKey" type="java.lang.String" --]
[#-- @ftlvariable name="tooltipKey" type="java.lang.String" --]
[#-- @ftlvariable name="ajaxView" type="boolean" --]
[#-- @ftlvariable name="ajaxWideDialog" type="boolean" --]
[#-- @ftlvariable name="ajaxForm" type="boolean" --]
[#-- @ftlvariable name="style" type="java.lang.String" --]
[#-- @ftlvariable name="attributes" type="java.util.Map" --]

[#-- FIXME using "blue" in place of "primary" didn't make a lot of sense before and won't make any now. We should kill--]
[#if style="primary"]
  [#local class = "inline-block rounded-md bg-indigo-600 text-sm font-semibold text-white shadow-xs hover:bg-indigo-700 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-500 ${class}"/]
[#elseif style == "warning"]
  [#local class="rounded-md bg-rose-700 text-sm font-semibold text-white shadow-xs hover:bg-rose-800 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-rose-700 cursor-pointer" /]
[#else]
  [#local class = "inline-block rounded-md bg-white text-sm font-semibold text-slate-900 shadow-xs ring-1 ring-slate-300 hover:bg-slate-50 ${class}" /]
[/#if]

[#if size=="lg"]
  [#local class = "px-3 py-2 " + class /]
[#elseif size == "md"]
  [#local class = "px-2.5 py-1.5 " + class /]
[#else]
  [#local class = "px-2 py-1 " + class /]
[/#if]

[#if tooltipKey?has_content]
  [@wrappers.tooltip id="${id}-tooltip" key=tooltipKey /]
[/#if]

[#if !disabled]
<a href="${helpers.getContextPathPrefix(href)}${href}" [#t/]
  class="inline-block rounded-md text-sm font-semibold shadow-xs text-nowrap ${class}"
  [#t/]
  [#if id?has_content]id="${id}"[/#if]
  [#if tooltipKey?has_content]
    title="${function.message(tooltipKey)}"
    popovertarget="${id}-tooltip"
  [/#if] [#t/]
  [#if target?has_content]target="${target}"[/#if] [#t/]
  [#if ajaxView]data-ajax-view="true"[/#if][#t/]
  [#if ajaxWideDialog]data-ajax-wide-dialog="true"[/#if][#t/]
  [#if ajaxForm]data-ajax-form="true"[/#if][#t/]
  ${helpers.hashToAttributes(attributes)}>
  <div class="flex gap-x-1 items-center">
  [#if useIcon=="true"]
    [#if size == "sm"]
      [@helpers.heroicon type="micro" sprite="${icon}" /]
    [#else]
      [@helpers.icon fileName="${fileName}" sprite="${icon}" size=5 /]
    [/#if]
  [/#if]
  <span>[@message.print key=textKey/]</span>
  </div>
</a>
[#else]
      <div class="inline-block rounded-md text-sm font-semibold shadow-xs ${class} opacity-50 cursor-not-allowed aria-disabled:opacity-50 aria-disabled:cursor-not-allowed" [#t/]
           aria-disabled="true" [#t/]
           [#if tooltipKey?has_content]
           popovertarget="${id}-tooltip" [#t/]
           [/#if]
           [#if id?has_content]id="${id}"[/#if]>
        <div class="flex gap-x-1 items-center">
          [@helpers.icon fileName="${fileName}" sprite="${icon}" size=5 /]
          <span>[@message.print key=textKey/]</span>
        </div>
      </div>
[/#if]
    [#--${helpers.hashToAttributes(attributes)}><i class="fa fa-${icon} inline-block"></i> <div class="inline-block pl-1">[@message.print key=textKey/]</div></a>--]
[/#macro]

[#--[#macro formIcon icon="arrow-right" color="blue" textKey="submit" disabled=false autofocus=false name="" value="" id=""]--]
[#--<button [#if id?has_content]id="${id}"[/#if] class="${color} button${disabled?then(' disabled', '')}"[#if disabled] disabled="disabled"[/#if][#if autofocus] autofocus="autofocus"[/#if][#if name??]name="${name}"[/#if][#if value??]value="${value}"[/#if]><i class="fa fa-${icon}"></i>&nbsp;[@message.print key=textKey/]</button>--]
[#--<button [#if id?has_content]id="${id}"[/#if]--]
[#--  class="inline-flex items-center gap-x-2 rounded-md bg-indigo-600 px-3 py-2 text-sm font-semibold text-white shadow-xs hover:bg-indigo-700 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600 cursor-pointer${disabled?then(' opacity-50 cursor-not-allowed', '')}"--]
[#--  [#if disabled] disabled="disabled"[/#if][#if autofocus] autofocus="autofocus"[/#if][#if name??]name="${name}"[/#if][#if value??]value="${value}"[/#if]>--]
[#--  <i class="fa fa-${icon}"></i>&nbsp;[@message.print key=textKey/]--]
[#--</button>--]
[#--[/#macro]--]

[#macro formIcon icon="arrow-right" style="primary" textKey="submit" type="button" disabled=false autofocus=false name="" value="" id="" color=""]
[#if style == "primary"]
  [#local class = "inline-flex items-center gap-x-1 rounded-md bg-indigo-600 px-3 py-2 text-sm font-semibold text-white shadow-xs hover:bg-indigo-700 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600 cursor-pointer"/]
[#elseif style == "warning"]
  [#local class = "inline-flex items-center gap-x-1 rounded-md bg-rose-700 px-3 py-2 text-sm font-semibold text-white shadow-xs hover:bg-rose-800 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-rose-700 cursor-pointer"/]
[#else]
  [#local class = "inline-flex items-center gap-x-1 rounded-md bg-white px-3 py-2 text-sm font-semibold text-slate-900 shadow-xs hover:bg-slate-50 ring-1 ring-slate-300 cursor-pointer"/]
[/#if]
<button [#if id?has_content]id="${id}"[/#if]
  class="${class}${disabled?then(' opacity-50 cursor-not-allowed', '')}"
  [#if disabled] disabled="disabled"[/#if][#if autofocus] autofocus="autofocus"[/#if][#if name??]name="${name}"[/#if][#if value??]value="${value}"[/#if]>
  type="${type}"
  <i class="fa fa-${icon}"></i>&nbsp;[@message.print key=textKey/]
</button>
[/#macro]

[#macro iconButton id="" style="" tooltipKey="" icon="" class="" isRightAddon=false popovertarget="" sprite=""]
[#if style == "primary"]
  [#local class = "bg-indigo-600 text-white hover:bg-indigo-700 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600 " + class /]
[#elseif style == "warning"]
  [#local class = "bg-rose-700 text-white hover:bg-rose-800 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-rose-700 cursor-pointer " + class /]
[#else]
  [#local class = "bg-white text-slate-400 ring-1 ring-indigo-100 hover:bg-slate-50 focus:z-10 " + class /]
[/#if]
[#assign tooltipKey = tooltipKey?has_content?then(tooltipKey, "") /]
<button class="button relative inline-flex items-center [#if !isRightAddon]rounded-md[#else]rounded-r-md[/#if] shadow-xs px-2 py-2 justify-center ${class}" [#t/]
  [#if id?has_content]id="${id}"[/#if]
  [#if popovertarget?has_content]popovertarget="${popovertarget}"[/#if]>
  [#if icon?has_content]
    [@helpers.icon fileName="${icon}" tooltipKey=tooltipKey sprite=sprite/]
  [#else]
    [#nested /]
  [/#if]

</button>
[/#macro]

[#--Reskinned--]
[#macro buttonWithText id="" color="blue" tooltipKey="" textKey="search" style="primary" type="button" class="" dataAttributes={} attributes...]
[#if tooltipKey?has_content][@wrappers.tooltip id="${id}-tooltip" key=tooltipKey /][/#if]
<button [#if id?has_content]id="${id}"[/#if] [#t/]
        [#if style == "primary"]
          class="rounded-md bg-indigo-600 px-3 py-2 text-sm font-semibold text-white shadow-xs hover:bg-indigo-700 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600 cursor-pointer button disabled:cursor-not-allowed disabled:bg-indigo-300 disabled:hover:bg-indigo-300 ${class}"
        [#elseif style == "warning"]
          class="rounded-md bg-rose-700 px-3 py-2 text-sm font-semibold text-white shadow-xs hover:bg-rose-800 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-rose-700 cursor-pointer button disabled:cursor-not-allowed disabled:bg-rose-300 disabled:hover:bg-rose-300 ${class}"
        [#else]
          class="rounded-md bg-white px-3 py-2 text-sm font-semibold text-slate-900 shadow-xs ring-1 ring-slate-300 hover:bg-slate-50 cursor-pointer button disabled:cursor-not-allowed disabled:text-slate-400 disabled:hover:bg-white ${class}"
        [/#if]
        type="${type}"
        [#if tooltipKey?has_content] title="${function.message(tooltipKey)}" popovertarget="${id}-tooltip"[/#if]
        ${functions.dataAttributes(dataAttributes)}
        ${helpers.hashToAttributes(attributes)}>
    [@message.print key=textKey/]
</button>
[/#macro]

[#--Reskinned--]
[#macro iconButtonWithText id="" color="blue" tooltipKey="" textKey="reset" icon="plus-circle" class="square" style="primary" type="button" name="" value=""]
[#if tooltipKey?has_content][@wrappers.tooltip id="${id}-tooltip" key=tooltipKey /][/#if]
<button [#if id?has_content]id="${id}"[/#if] [#t/]
        [#if style=="primary"]
          class="inline-flex items-center gap-x-1 rounded-md bg-indigo-600 px-3 py-2 text-sm font-semibold text-white shadow-xs hover:bg-indigo-700 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600 cursor-pointer"
        [#else]
          class="inline-flex items-center gap-x-1 rounded-md bg-white px-3 py-2 text-sm font-semibold text-slate-900 shadow-xs hover:bg-slate-50 ring-1 ring-slate-300 cursor-pointer"
        [/#if]
        type="${type}"
        [#if name??]name="${name}"[/#if]
        [#if value??]value="${value}"[/#if]
        [#if tooltipKey?has_content] title="${function.message(tooltipKey)}" popovertarget="${id}-tooltip"[/#if]>
[#--        <svg class="text-white h-[20px] w-[20px]">--]
[#--          <use href="/assets/icons/heroicons/${icon}.svg"></use>--]
[#--        </svg>--]
    [@helpers.heroicon type="outline" sprite="${icon}"/]
    [@message.print key=textKey/]
</button>
[/#macro]

[#macro actionMenu title="Select"]
  [#-- LISTEN! Every action menu item must go into a action menu section or it will look wrong. --]
  [#-- Also, deletes go into their own section to separate them visually from other actions. --]
  [#-- @ftlvariable name="title" type="java.lang.String" --]
  <el-dropdown class="inline-block">
    <button class="inline-flex items-center justify-center gap-x-1.5 rounded-md px-3 py-2 text-sm font-medium text-slate-600 inset-ring-1 inset-ring-slate-200 hover:bg-slate-100 hover:text-slate-900 focus-visible:outline-indigo-600">
      ${title}
      <svg aria-hidden="true" class="-mr-1 size-5 text-slate-400" data-slot="icon"
           fill="currentColor" viewBox="0 0 20 20">
          <path clip-rule="evenodd"
                d="M5.22 8.22a.75.75 0 0 1 1.06 0L10 11.94l3.72-3.72a.75.75 0 1 1 1.06 1.06l-4.25 4.25a.75.75 0 0 1-1.06 0L5.22 9.28a.75.75 0 0 1 0-1.06Z" fill-rule="evenodd"/>
      </svg>
    </button>
    <el-menu anchor="bottom end" class="w-56 origin-top-right divide-y font-medium text-left text-slate-700 divide-slate-100 rounded-md bg-white shadow-lg outline-1 outline-black/5 transition transition-discrete [--anchor-gap:--spacing(2)] data-closed:scale-95 data-closed:transform data-closed:opacity-0 data-enter:duration-100 data-enter:ease-out data-leave:duration-75 data-leave:ease-in" popover>
      [#nested/]
    </el-menu>
  </el-dropdown>
[/#macro]

[#macro actionMenuSection]
  <div class="py-1">
    [#nested/]
  </div>
[/#macro]

[#macro actionMenuItem href id="" class="" icon="arrow-right" textKey="submit" ajaxView=false ajaxWideDialog=false ajaxForm=false disabled=false resizeDialog=false attributes...]
  <a href="${helpers.getContextPathPrefix(href)}${href}" [#t/]
    class="block px-4 py-2 text-sm focus:bg-slate-100 focus:text-slate-900 focus:outline-hidden [#if class??]${class}[/#if] [#if disabled]disabled opacity-50 cursor-not-allowed pointer-events-none[/#if]" [#t/]
    [#if id?has_content]id="${id}"[/#if]
    [#if textKey == "edit" && !disabled]data-row-edit="true"[/#if]
    [#if ajaxView]data-ajax-view="true"[/#if][#t/]
    [#if ajaxWideDialog]data-ajax-wide-dialog="true"[/#if][#t/]
    [#if ajaxForm]data-ajax-form="true"[/#if][#t/]
    [#if resizeDialog]data-resize-dialog="true"[/#if][#t/]
    [#if disabled]disabled[/#if]
    ${helpers.hashToAttributes(attributes)}>
      [@message.print key=textKey/]
  </a>
[/#macro]

[#macro stopButton id="" href="" tooltipKey=""]
  [#if tooltipKey?has_content][@wrappers.tooltip id="${id}-tooltip" key=tooltipKey /][/#if]
  <a href="${href}" [#if id?has_content]id="${id}"[/#if]
     class="relative inline-flex items-center px-2 py-2 h-9 w-9 rounded-md bg-rose-50 text-sm font-semibold text-slate-900 shadow-xs ring-1 ring-inset ring-rose-200 hover:bg-rose-100 cursor-pointer"
     [#if tooltipKey?has_content]
        title="${function.message(tooltipKey)}"
        popovertarget="${id}-tooltip"
     [/#if]
     >
    <div class="h-5 w-5 bg-rose-300 rounded-full flex items-center justify-center">
      <div class="h-0.5 w-2 bg-rose-600 m-auto"></div>
    </div>
  </a>
[/#macro]

[#macro tertiaryIconLinkWithText href id="" icon="plus-circle" iconPosition="left" textKey="" text="" tooltipKey="" target="" ajaxView=false ajaxWideDialog=false ajaxForm=false useIcon="true" attributes...]
  [#if tooltipKey?has_content][@wrappers.tooltip id="${id}-tooltip" key=tooltipKey /][/#if]
  <a href="${helpers.getContextPathPrefix(href)}${href}" [#t/]
    class="inline-flex items-center justify-center rounded-md text-sm font-normal shadow-xs px-3.5 py-2 border border-slate-300 bg-stone-50 text-slate-600 hover:bg-slate-50 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-slate-600 gap-1"
    [#t/]
    [#if id?has_content]id="${id}"[/#if]
    [#if tooltipKey?has_content]
      title="${message.inline(tooltipKey)}"
      popovertarget="${id}-tooltip"
    [/#if] [#t/]
    [#if target?has_content]target="${target}"[/#if] [#t/]
    [#if ajaxView]data-ajax-view="true"[/#if][#t/]
    [#if ajaxWideDialog]data-ajax-wide-dialog="true"[/#if][#t/]
    [#if ajaxForm]data-ajax-form="true"[/#if][#t/]
    ${helpers.hashToAttributes(attributes)}>
    [#if useIcon=="true" && iconPosition=="left"]
      [@helpers.heroicon type="cards" sprite="${icon}"/]
    [/#if]
    <span>
      [#if textKey?has_content]
        [@message.print key=textKey/]
      [#elseif text?has_content]
        ${text}
      [/#if]
    </span>
    [#if useIcon=="true" && iconPosition=="right"]
      [@helpers.heroicon type="cards" sprite="${icon}"/]
    [/#if]
  </a>
[/#macro]

[#macro secondaryIconLinkWithText href id="" icon="plus-circle" iconPosition="left" textKey="" text="" tooltipKey="" target="" ajaxView=false ajaxWideDialog=false ajaxForm=false useIcon="true" attributes...]
  [#if tooltipKey?has_content][@wrappers.tooltip id="${id}-tooltip" key=tooltipKey /][/#if]
  <a href="${helpers.getContextPathPrefix(href)}${href}" [#t/]
    class="inline-flex items-center justify-center rounded-md px-3.5 py-2 text-sm font-semibold gap-1 border border-indigo-200 bg-indigo-50 text-indigo-600 hover:bg-indigo-100 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600" [#t/]
    [#if id?has_content]id="${id}"[/#if]
    [#if tooltipKey?has_content]
      title="${message.inline(tooltipKey)}"
      popovertarget="${id}-tooltip"
    [/#if] [#t/]
    [#if target?has_content]target="${target}"[/#if] [#t/]
    [#if ajaxView]data-ajax-view="true"[/#if][#t/]
    [#if ajaxWideDialog]data-ajax-wide-dialog="true"[/#if][#t/]
    [#if ajaxForm]data-ajax-form="true"[/#if][#t/]
    ${helpers.hashToAttributes(attributes)}>
    [#if useIcon=="true" && iconPosition=="left"]
      [@helpers.heroicon type="cards" sprite="${icon}"/]
    [/#if]
    <span>
      [#if textKey?has_content]
        [@message.print key=textKey/]
      [#elseif text?has_content]
        ${text}
      [/#if]
    </span>
    [#if useIcon=="true" && iconPosition=="right"]
      [@helpers.heroicon type="cards" sprite="${icon}"/]
    [/#if]
  </a>
[/#macro]

[#-- Badge "type" owns its own styling internally (starter/enterprise/free are the three known
     flavors used on the Plan & Features page) so callers don't pass raw Tailwind classes around.
     badgeClass/badgeHoverClass/badgeFontWeight/useAutoBorderTint remain as a
     fallback for the one other real consumer, panel-info-grid.ftl's generic card badges, which
     take a caller-supplied class per card and have no fixed set of "types" to name. --]
[#macro badgeWithIcon badge="" type="" badgeIcon="" badgeIconPosition="left" badgeLink="" badgeLinkTarget="" badgeClass="" badgeHoverClass="" badgeFontWeight="font-medium" useAutoBorderTint=true popovertarget=""]
[#-- @ftlvariable name="badge" type="java.lang.String" --]
[#-- @ftlvariable name="type" type="java.lang.String" --]
[#-- @ftlvariable name="badgeIcon" type="java.lang.String" --]
[#-- @ftlvariable name="badgeIconPosition" type="java.lang.String" --]
[#-- @ftlvariable name="badgeLink" type="java.lang.String" --]
[#-- @ftlvariable name="badgeLinkTarget" type="java.lang.String" --]
[#-- @ftlvariable name="badgeClass" type="java.lang.String" --]
[#-- @ftlvariable name="badgeHoverClass" type="java.lang.String" --]
[#-- @ftlvariable name="badgeFontWeight" type="java.lang.String" --]
[#-- @ftlvariable name="useAutoBorderTint" type="boolean" --]
[#-- @ftlvariable name="popovertarget" type="java.lang.String" --]
  [#if type == "starter"]
    [#local badgeClass = "bg-tier-starter-bg text-tier-starter-text border-tier-starter-border"/]
    [#local badgeHoverClass = "hover:border-tier-starter-border-hover hover:text-tier-starter-text-hover"/]
    [#local useAutoBorderTint = false/]
  [#elseif type == "enterprise"]
    [#local badgeClass = "bg-tier-enterprise-bg text-tier-enterprise-text border-tier-enterprise-border"/]
    [#local badgeHoverClass = "hover:border-tier-enterprise-border-hover hover:text-tier-enterprise-text-hover"/]
    [#local useAutoBorderTint = false/]
  [#elseif type == "free"]
    [#local badgeClass = "bg-tier-free-bg text-tier-free-text border-tier-free-border"/]
    [#local badgeHoverClass = "hover:bg-tier-free-bg-hover hover:border-tier-free-border-hover hover:text-tier-free-text-hover"/]
    [#local badgeFontWeight = "font-normal"/]
    [#local useAutoBorderTint = false/]
  [/#if]
  [#if badgeLink?has_content]
    <a href="${badgeLink}"[#if badgeLinkTarget?has_content] target="${badgeLinkTarget}"[/#if][#if badgeLinkTarget == "_blank"] rel="noopener noreferrer"[/#if][#if popovertarget?has_content] popovertarget="${popovertarget}"[/#if] class="inline-flex items-center px-2 py-1 rounded border text-xs ${badgeFontWeight} ${badgeClass} ${badgeHoverClass} flex-shrink-0 transition gap-1[#if useAutoBorderTint] badge-auto-border-tint[/#if]">
      [#if badgeIcon?has_content && badgeIconPosition == "left"]
        <span class="w-3.5 h-3.5 flex items-center justify-center">[@helpers.heroicon type="micro" sprite=badgeIcon/]</span>
      [/#if]
      <span>${badge}</span>
      [#if badgeIcon?has_content && badgeIconPosition == "right"]
        <span class="w-3.5 h-3.5 flex items-center justify-center">[@helpers.heroicon type="micro" sprite=badgeIcon/]</span>
      [/#if]
    </a>
  [#else]
    <span class="inline-flex items-center px-2 py-1 rounded border text-xs ${badgeFontWeight} ${badgeClass} flex-shrink-0 gap-1[#if useAutoBorderTint] badge-auto-border-tint[/#if]">
      [#if badgeIcon?has_content]
        <span class="w-3.5 h-3.5 flex items-center justify-center">[@helpers.heroicon type="micro" sprite=badgeIcon/]</span>
      [/#if]
      <span>${badge}</span>
    </span>
  [/#if]
[/#macro]

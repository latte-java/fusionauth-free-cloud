[#ftl/]
[#import "../../../_utils/admin-button.ftl" as button/]
[#import "../../../_utils/details.ftl" as details/]
[#import "../../../_utils/message.ftl" as message/]

[#macro actChainDialog]
  [#-- Outside token-exchange-log-content because SearchForm.js replaces that element on every search. The entrypoint fills it in. --]
  <dialog id="act-chain-dialog" class="m-auto w-full max-w-2xl max-h-[80vh] overflow-y-auto rounded-lg bg-white p-6 shadow-xl backdrop:bg-slate-500/50">
    <header class="grid grid-cols-7 items-start w-full pb-4 mb-4 border-b border-slate-200">
      <div class="flex flex-col gap-4 items-start col-start-1 row-start-1 col-span-6 w-full">
        <h1 class="text-lg font-semibold text-slate-900">[@message.print key="act-chain-dialog-title"/]</h1>
      </div>
      <button class="col-start-7 row-start-1 justify-self-end rounded-md bg-white text-slate-500 hover:bg-slate-100 focus:ring-2 focus:ring-indigo-500 focus:ring-offset-2 focus:outline-hidden"
              type="button" data-widget="act-chain-dialog-close" aria-label="${message.inline('close')}">
        <span class="sr-only">[@message.print key="close"/]</span>
        <svg aria-hidden="true" class="size-6" data-slot="icon" fill="none"
             stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24">
          <path d="M6 18 18 6M6 6l12 12" stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
      </button>
    </header>

    [#-- One column at every width so a long Jti gets the full dialog width. --]
    <dl class="grid grid-cols-1 gap-y-4 mb-6">
      <div class="min-w-0">
        [@details.label labelKey="tenant"/]
        <dd class="mt-1 text-xs text-slate-900" id="act-chain-dialog-tenant"></dd>
      </div>
      <div class="min-w-0" id="act-chain-dialog-issued-token-jti-row">
        [@details.label labelKey="issuedTokenJti"/]
        [@details.copyableValue id="act-chain-dialog-issued-token-jti"/]
      </div>
    </dl>

    [#-- Labels come from here as data attributes so the entrypoint does not hard code English. --]
    <div id="act-chain-dialog-chain" class="flex flex-wrap items-start gap-3 mb-6"
         data-label-exchanger="${message.inline('chain-exchanger')}"
         data-label-intermediate="${message.inline('chain-intermediate-actor')}"
         data-label-subject="${message.inline('chain-original-subject')}"
         data-copy-label="${message.inline('copy')}"
         data-copied-label="${message.inline('copied')}"></div>

    <div>
      [@details.label labelKey="raw-act-claim"/]
      <div class="flex items-center gap-2 mt-1 rounded-md bg-slate-50 px-3 py-1.5 outline-1 -outline-offset-1 outline-slate-300">
        <pre class="formatted-text block w-full text-base text-slate-600 sm:text-sm/6 overflow-x-scroll" id="act-chain-dialog-raw"></pre>
        <i class="fa fa-clone shrink-0 cursor-pointer text-slate-400 hover:text-slate-600" data-widget="copy-button" data-copy-source="act-chain-dialog-raw"
           data-tooltip-value="${message.inline('copied')}" role="button" tabindex="0" aria-label="${message.inline('copy')}"></i>
      </div>
    </div>

    <div class="mt-6 pt-6 flex justify-start border-t border-slate-200">
      [@button.buttonWithText textKey="close" style="secondary" dataAttributes={"widget": "act-chain-dialog-close"}/]
    </div>
  </dialog>
[/#macro]

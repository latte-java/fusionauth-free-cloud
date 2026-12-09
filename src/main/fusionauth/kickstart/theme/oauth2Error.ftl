[#ftl/]
[#-- @ftlvariable name="oauthJSONError" type="java.lang.String" --]
[#-- @ftlvariable name="tenant" type="io.fusionauth.domain.Tenant" --]
[#-- @ftlvariable name="tenantId" type="java.util.UUID" --]
[#import "../_helpers.ftl" as helpers/]

[#-- FusionAuth Free Cloud: this file replaces the default error template from FusionAuth 1.70.1. It asks helpers.ftl for
     the neutral branding panel, keeps the JSON error body closed until it is asked for, and offers a way back to the
     account app. --]
[@helpers.html]
  [@helpers.head title=theme.message("oauth2-error-page-title")]
    [#-- Custom <head> code goes here --]
  [/@helpers.head]
  [@helpers.body]

    [@helpers.header]
      [#-- Custom header code goes here --]
    [/@helpers.header]

    [@helpers.main title="Something went wrong" panel="error"]
      <p class="text-sm">We couldn't complete that request. Go back and try again, or start over from your account.</p>

      [#if oauthJSONError?has_content]
        <details class="fafc:group fafc:mt-5 fafc:text-[0.875rem]">
          <summary class="fafc:cursor-pointer fafc:text-link fafc:w-fit fafc:hover:text-link-hover"><span class="fafc:group-open:hidden">Show error details</span><span class="fafc:hidden fafc:group-open:inline">Hide error details</span></summary>
          <pre class="fafc:bg-gray-50 fafc:border fafc:border-gray-200 fafc:mt-3 fafc:overflow-x-auto fafc:p-3 fafc:rounded fafc:text-[0.75rem] fafc:text-gray-700">${oauthJSONError}</pre>
        </details>
      [/#if]

      <hr class="fafc-actions-rule fafc:border-gray-200 fafc:border-t fafc:my-7 fafc:w-full">
      <a class="text-sm text-link hover:text-link-hover hover:underline" href="${helpers.fafcAppURL}/account/">Go to your account</a>
    [/@helpers.main]

    [@helpers.footer]
      [#-- Custom footer code goes here --]
    [/@helpers.footer]

  [/@helpers.body]
[/@helpers.html]

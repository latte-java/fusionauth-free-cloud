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
        <details class="fafc-error-details">
          <summary><span class="fafc-when-closed">Show error details</span><span class="fafc-when-open">Hide error details</span></summary>
          <pre>${oauthJSONError}</pre>
        </details>
      [/#if]

      <hr class="fafc-actions-rule">
      <a class="text-sm text-link hover:text-link-hover hover:underline" href="${helpers.fafcAppURL}/account/">Go to your account</a>
    [/@helpers.main]

    [@helpers.footer]
      [#-- Custom footer code goes here --]
    [/@helpers.footer]

  [/@helpers.body]
[/@helpers.html]

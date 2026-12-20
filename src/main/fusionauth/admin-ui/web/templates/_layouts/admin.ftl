
[#ftl/]
[#-- @ftlvariable name="customHeaderColor" type="java.lang.String" --]
[#-- @ftlvariable name="customMenuFontColor" type="java.lang.String" --]
[#-- @ftlvariable name="instance" type="io.fusionauth.api.domain.Instance" --]
[#-- @ftlvariable name="installationType" type="io.fusionauth.api.domain.InstallationType" --]
[#-- @ftlvariable name="locale" type="java.util.Locale" --]
[#-- @ftlvariable name="runtimeMode" type="io.fusionauth.api.domain.RuntimeMode" --]
[#-- @ftlvariable name="showAnnouncement" type="java.lang.Boolean" --]

[#import "../_utils/admin-button.ftl" as button/]
[#import "../_utils/details.ftl" as details/]
[#import "../_utils/form.ftl" as form/]
[#import "../_utils/helpers.ftl" as helpers/]
[#import "../_utils/message.ftl" as message/]
[#import "../_utils/panel.ftl" as panel/]
[#import "../_utils/wrappers.ftl" as wrappers/]

[#--Add these to SVG files--]
[#assign svg = { "dashboard": "<svg viewBox=\"0 0 24 24\" fill=\"currentColor\" stroke-width=\"1.5\" data-slot=\"icon\" aria-hidden=\"true\" class=\"size-6 shrink-0 group-hover:text-indigo-600\"><path d=\"M5 12.321c2.334-2.009 4.666-4.017 7-6.03l7.003 6.033.013 6.192c0 .68-.56 1.234-1.25 1.234H15.25c-.69 0-1.25-.55-1.25-1.23v-2.717a.991.991 0 0 0-1-.984h-2c-.553 0-1 .44-1 .984v2.717c0 .68-.56 1.23-1.25 1.23H6.253c-.69 0-1.25-.55-1.25-1.23L5 12.32Z\" opacity=\".4\"/><path d=\"M11.34 4.243c.379-.323.941-.323 1.32 0l8 6.89a.976.976 0 0 1 .093 1.391c-.362.41-.997.45-1.412.092L12 6.292l-7.34 6.324a1.014 1.014 0 0 1-1.413-.092.974.974 0 0 1 .094-1.39l8-6.891Z\" opacity=\".6\"/></svg>",
                   "users": "<svg viewBox=\"0 0 24 24\" fill=\"currentColor\"  data-slot=\"icon\" aria-hidden=\"true\" class=\"size-6 shrink-0 group-hover:text-indigo-600\"><path d=\"M12.92 11.373c.57.58 1.358.94 2.23.94 1.74 0 3.15-1.432 3.15-3.2 0-1.768-1.41-3.199-3.15-3.199-.697 0-1.342.231-1.865.62.33.634.515 1.357.515 2.122a4.595 4.595 0 0 1-.88 2.717Zm1.617 2.773a5.737 5.737 0 0 1 1.963 4.336v.229c0 .334-.087.645-.242.914h3.876a.87.87 0 0 0 .863-.877c.003-2.545-2.028-4.607-4.534-4.607h-1.726c-.068 0-.135.002-.2.005Z\" opacity=\".4\"/><path d=\"M9.3 12.313c1.988 0 3.6-1.637 3.6-3.657C12.9 6.637 11.288 5 9.3 5S5.7 6.637 5.7 8.656c0 2.02 1.612 3.656 3.6 3.656Zm-1.285 1.37c-2.77 0-5.015 2.28-5.015 5.094 0 .468.374.848.835.848h10.93c.46 0 .835-.38.835-.848 0-2.814-2.244-5.093-5.015-5.093h-2.57Z\" opacity=\".6\"/></svg>",
                   "applications": "<svg viewBox=\"0 0 24 24\" fill=\"currentColor\" data-slot=\"icon\" aria-hidden=\"true\" class=\"size-6 shrink-0 group-hover:text-indigo-500\"><path d=\"M4 11.875c0 .29.169.55.434.67l6.832 3.108a1.755 1.755 0 0 0 1.469 0l6.83-3.107a.735.735 0 0 0 0-1.342l-1.662-.756-4.75 2.16a2.793 2.793 0 0 1-2.306 0l-4.75-2.16-1.663.756a.735.735 0 0 0-.434.671Z\" opacity=\".4\"/><path d=\"M11.266 4.16a1.773 1.773 0 0 1 1.468 0l6.832 3.107a.735.735 0 0 1 0 1.341l-6.832 3.107a1.773 1.773 0 0 1-1.468 0L4.434 8.608A.741.741 0 0 1 4 7.938c0-.287.169-.551.434-.671l6.832-3.107Zm6.637 10.225 1.663.757a.735.735 0 0 1 0 1.341l-6.832 3.107a1.773 1.773 0 0 1-1.468 0l-6.832-3.107a.741.741 0 0 1-.434-.67c0-.287.169-.551.434-.671l1.663-.757 4.75 2.16a2.793 2.793 0 0 0 2.306 0l4.75-2.16Z\" opacity=\".8\"/></svg>",
                   "groups": "<svg viewBox=\"0 0 24 24\" fill=\"currentColor\"  data-slot=\"icon\" aria-hidden=\"true\" class=\"size-6 shrink-0 group-hover:text-indigo-500\"><path d=\"M5.125 8.323c.165.095.345.172.534.221a2.008 2.008 0 0 0 .44.074c.024 0 .049.003.077.003h.078c.41 0 .794-.109 1.125-.302v7.351a2.17 2.17 0 0 0-.535-.221 2.008 2.008 0 0 0-.44-.074c-.024 0-.049-.004-.077-.004H6.25c-.411 0-.795.11-1.125.303V8.323ZM8.198 5.25h7.35a2.17 2.17 0 0 0-.22.534 2.008 2.008 0 0 0-.074.44c0 .024-.004.049-.004.077v.078c0 .41.109.794.302 1.125h-7.35a2.17 2.17 0 0 0 .22-.535 2.008 2.008 0 0 0 .074-.44c0-.024.004-.049.004-.077v-.077c0-.411-.109-.795-.302-1.125Zm0 11.25h7.35a2.17 2.17 0 0 0-.22.534 2.008 2.008 0 0 0-.074.44c0 .024-.004.049-.004.077v.078c0 .41.109.794.302 1.125h-7.35a2.17 2.17 0 0 0 .22-.535 2.008 2.008 0 0 0 .074-.44c0-.024.004-.049.004-.077v-.077c0-.411-.109-.795-.302-1.125Zm8.177-8.177c.165.095.345.172.534.221a2.008 2.008 0 0 0 .44.074c.024 0 .049.003.077.003h.078c.41 0 .794-.109 1.125-.302v7.351a2.17 2.17 0 0 0-.535-.221 2.008 2.008 0 0 0-.44-.074c-.024 0-.049-.004-.077-.004H17.5c-.411 0-.795.11-1.125.303V8.323Z\" opacity=\".4\"/><path d=\"M4 6.375a2.25 2.25 0 1 1 4.5 0 2.25 2.25 0 0 1-4.5 0Zm2.25 9a2.25 2.25 0 1 1 0 4.5 2.25 2.25 0 0 1 0-4.5Zm11.25 0a2.25 2.25 0 1 1 0 4.5 2.25 2.25 0 0 1 0-4.5Zm0-11.25a2.25 2.25 0 1 1 0 4.5 2.25 2.25 0 0 1 0-4.5Z\" opacity=\".6\"/></svg>",
                   "tenants": "<svg viewBox=\"0 0 24 24\" fill=\"currentColor\" data-slot=\"icon\" aria-hidden=\"true\" class=\"size-6 shrink-0 group-hover:text-indigo-500\"><path d=\"M5 4.688C5 3.756 5.756 3 6.688 3h10.125c.931 0 1.687.756 1.687 1.688v14.625c0 .931-.756 1.687-1.688 1.687h-3.375v-2.813a1.688 1.688 0 0 0-3.374 0V21H6.687A1.688 1.688 0 0 1 5 19.312V4.688Zm2.25 2.25v1.125c0 .309.253.562.563.562h1.125c.309 0 .562-.253.562-.563V6.938a.564.564 0 0 0-.563-.563H7.813a.564.564 0 0 0-.563.563Zm0 4.5v1.124c0 .31.253.563.563.563h1.125c.309 0 .562-.253.562-.563v-1.124a.564.564 0 0 0-.563-.563H7.813a.564.564 0 0 0-.563.563Zm3.375-4.5v1.125c0 .309.253.562.563.562h1.124c.31 0 .563-.253.563-.563V6.938a.564.564 0 0 0-.563-.563h-1.124a.564.564 0 0 0-.563.563Zm0 4.5v1.124c0 .31.253.563.563.563h1.124c.31 0 .563-.253.563-.563v-1.124a.564.564 0 0 0-.563-.563h-1.124a.564.564 0 0 0-.563.563ZM14 6.938v1.125c0 .309.253.562.563.562h1.124c.31 0 .563-.253.563-.563V6.938a.564.564 0 0 0-.563-.563h-1.124a.564.564 0 0 0-.563.563Zm0 4.5v1.124c0 .31.253.563.563.563h1.124c.31 0 .563-.253.563-.563v-1.124a.564.564 0 0 0-.563-.563h-1.124a.564.564 0 0 0-.563.563Z\" opacity=\".8\"/><path d=\"M7.813 6.375a.564.564 0 0 0-.563.563v1.125c0 .309.253.562.563.562h1.125c.309 0 .562-.253.562-.563V6.938a.564.564 0 0 0-.563-.563H7.813Zm0 4.5a.564.564 0 0 0-.563.563v1.124c0 .31.253.563.563.563h1.125c.309 0 .562-.253.562-.563v-1.124a.564.564 0 0 0-.563-.563H7.813Zm3.375 0a.564.564 0 0 0-.563.563v1.124c0 .31.253.563.563.563h1.124c.31 0 .563-.253.563-.563v-1.124a.564.564 0 0 0-.563-.563h-1.124Zm2.812.563v1.124c0 .31.253.563.563.563h1.124c.31 0 .563-.253.563-.563v-1.124a.564.564 0 0 0-.563-.563h-1.124a.564.564 0 0 0-.563.563Zm-3.375-4.5v1.125c0 .309.253.562.563.562h1.124c.31 0 .563-.253.563-.563V6.938a.564.564 0 0 0-.563-.563h-1.124a.564.564 0 0 0-.563.563Zm3.938-.563a.564.564 0 0 0-.563.563v1.125c0 .309.253.562.563.562h1.124c.31 0 .563-.253.563-.563V6.938a.564.564 0 0 0-.563-.563h-1.124Z\" opacity=\".1\"/></svg>",
                   "reactor": "<svg viewBox=\"0 0 24 24\" fill=\"currentColor\" data-slot=\"icon\" aria-hidden=\"true\" class=\"size-6 shrink-0 group-hover:text-indigo-500\"><path d=\"M10.312 12a1.688 1.688 0 1 0 3.375 0 1.688 1.688 0 0 0-3.375 0Z\" opacity=\".4\"/><path d=\"M9.187 12c0-1.04.566-1.951 1.407-2.436L8.062 5.18c-.309-.538-1.005-.728-1.5-.352a9 9 0 0 0-3.492 6.05C2.993 11.494 3.503 12 4.125 12h5.062Zm1.407 2.436-2.532 4.388c-.309.538-.13 1.234.443 1.473A8.976 8.976 0 0 0 12 21c1.237 0 2.422-.25 3.495-.703.573-.243.752-.935.442-1.473l-2.53-4.388c-.416.24-.894.376-1.407.376s-.991-.137-1.406-.376ZM14.812 12h5.063c.622 0 1.132-.506 1.055-1.122a9 9 0 0 0-3.491-6.05c-.496-.376-1.189-.186-1.502.352l-2.53 4.384A2.812 2.812 0 0 1 14.811 12Z\" opacity=\".8\"/></svg>",
                   "customizations": "<svg viewBox=\"0 0 24 24\" fill=\"currentColor\" aria-hidden=\"true\" class=\"size-6 shrink-0 group-hover:text-indigo-500\"> <path d=\"M3 5.723c0-.44.172-.883.513-1.219C3.853 4.17 4.303 4 4.75 4c.447 0 .897.17 1.237.504l4.085 4.021-2.475 2.436-4.085-4.02A1.708 1.708 0 0 1 3 5.723Zm9.081 11.317 4.166-4.1c1.572.338 2.753 1.716 2.753 3.365 0 .12-.006.24-.019.357-.056.538.319 1.12.869 1.12H20c.553 0 1 .44 1 .984a.991.991 0 0 1-1 .984h-4.5c-1.675 0-3.078-1.16-3.419-2.71Z\" opacity=\".4\"/><path d=\"m15.834 4.594-1.762 1.735 3.562 3.506 1.763-1.734a1.946 1.946 0 0 0 0-2.784l-.731-.723a2.022 2.022 0 0 0-2.829 0h-.003Zm-2.468 2.43-7.963 7.841c-.21.206-.362.465-.444.744l-.928 3.2a.73.73 0 0 0 .19.726c.195.19.476.261.738.187l3.25-.913c.288-.08.547-.231.757-.437l7.962-7.841-3.562-3.507Z\" opacity=\".8\"/></svg>",
                   "entity-management": "<svg viewBox=\"0 0 24 24\" fill=\"currentColor\" data-slot=\"icon\" aria-hidden=\"true\" class=\"size-6 shrink-0 group-hover:text-indigo-500\"><path d=\"M3 15.857v2.572A2.574 2.574 0 0 0 5.571 21H18.43A2.574 2.574 0 0 0 21 18.429v-2.572a2.574 2.574 0 0 0-2.571-2.571H5.57A2.574 2.574 0 0 0 3 15.857Zm12.214 1.286c0 .534-.43.964-.964.964a.962.962 0 0 1-.964-.964c0-.535.43-.964.964-.964s.964.43.964.964Zm3.215 0c0 .534-.43.964-.965.964a.962.962 0 0 1-.964-.964c0-.535.43-.964.964-.964.535 0 .965.43.965.964Z\" opacity=\".8\"/><path d=\"M5.571 3A2.574 2.574 0 0 0 3 5.571v2.572a2.574 2.574 0 0 0 2.571 2.571H18.43A2.574 2.574 0 0 0 21 8.143V5.57A2.574 2.574 0 0 0 18.429 3H5.57Zm8.679 2.893c.534 0 .964.43.964.964 0 .535-.43.964-.964.964a.962.962 0 0 1-.964-.964c0-.534.43-.964.964-.964Zm2.25.964c0-.534.43-.964.964-.964.535 0 .965.43.965.964 0 .535-.43.964-.965.964a.962.962 0 0 1-.964-.964Z\" opacity=\".6\"/></svg>",
                   "settings": "<svg viewBox=\"0 0 24 24\" fill=\"currentColor\" data-slot=\"icon\" aria-hidden=\"true\" class=\"size-6 shrink-0 group-hover:text-indigo-500\"><path d=\"M3 15.857v2.572A2.574 2.574 0 0 0 5.571 21H18.43A2.574 2.574 0 0 0 21 18.429v-2.572a2.574 2.574 0 0 0-2.571-2.571H5.57A2.574 2.574 0 0 0 3 15.857Zm12.214 1.286c0 .534-.43.964-.964.964a.962.962 0 0 1-.964-.964c0-.535.43-.964.964-.964s.964.43.964.964Zm3.215 0c0 .534-.43.964-.965.964a.962.962 0 0 1-.964-.964c0-.535.43-.964.964-.964.535 0 .965.43.965.964Z\" opacity=\".8\"/><path d=\"M5.571 3A2.574 2.574 0 0 0 3 5.571v2.572a2.574 2.574 0 0 0 2.571 2.571H18.43A2.574 2.574 0 0 0 21 8.143V5.57A2.574 2.574 0 0 0 18.429 3H5.57Zm8.679 2.893c.534 0 .964.43.964.964 0 .535-.43.964-.964.964a.962.962 0 0 1-.964-.964c0-.534.43-.964.964-.964Zm2.25.964c0-.534.43-.964.964-.964.535 0 .965.43.965.964 0 .535-.43.964-.965.964a.962.962 0 0 1-.964-.964Z\" opacity=\".6\"/></svg>",
                   "reports": "<svg viewBox=\"0 0 24 24\" fill=\"currentColor\" data-slot=\"icon\" aria-hidden=\"true\" class=\"size-6 shrink-0 group-hover:text-indigo-500\"><path d=\"M3 15.857v2.572A2.574 2.574 0 0 0 5.571 21H18.43A2.574 2.574 0 0 0 21 18.429v-2.572a2.574 2.574 0 0 0-2.571-2.571H5.57A2.574 2.574 0 0 0 3 15.857Zm12.214 1.286c0 .534-.43.964-.964.964a.962.962 0 0 1-.964-.964c0-.535.43-.964.964-.964s.964.43.964.964Zm3.215 0c0 .534-.43.964-.965.964a.962.962 0 0 1-.964-.964c0-.535.43-.964.964-.964.535 0 .965.43.965.964Z\" opacity=\".8\"/><path d=\"M5.571 3A2.574 2.574 0 0 0 3 5.571v2.572a2.574 2.574 0 0 0 2.571 2.571H18.43A2.574 2.574 0 0 0 21 8.143V5.57A2.574 2.574 0 0 0 18.429 3H5.57Zm8.679 2.893c.534 0 .964.43.964.964 0 .535-.43.964-.964.964a.962.962 0 0 1-.964-.964c0-.534.43-.964.964-.964Zm2.25.964c0-.534.43-.964.964-.964.535 0 .965.43.965.964 0 .535-.43.964-.965.964a.962.962 0 0 1-.964-.964Z\" opacity=\".6\"/></svg>",
                   "system": "<svg viewBox=\"0 0 24 24\" fill=\"currentColor\" data-slot=\"icon\" aria-hidden=\"true\" class=\"size-6 shrink-0 group-hover:text-indigo-500\"><path d=\"M3 15.857v2.572A2.574 2.574 0 0 0 5.571 21H18.43A2.574 2.574 0 0 0 21 18.429v-2.572a2.574 2.574 0 0 0-2.571-2.571H5.57A2.574 2.574 0 0 0 3 15.857Zm12.214 1.286c0 .534-.43.964-.964.964a.962.962 0 0 1-.964-.964c0-.535.43-.964.964-.964s.964.43.964.964Zm3.215 0c0 .534-.43.964-.965.964a.962.962 0 0 1-.964-.964c0-.535.43-.964.964-.964.535 0 .965.43.965.964Z\" opacity=\".8\"/><path d=\"M5.571 3A2.574 2.574 0 0 0 3 5.571v2.572a2.574 2.574 0 0 0 2.571 2.571H18.43A2.574 2.574 0 0 0 21 8.143V5.57A2.574 2.574 0 0 0 18.429 3H5.57Zm8.679 2.893c.534 0 .964.43.964.964 0 .535-.43.964-.964.964a.962.962 0 0 1-.964-.964c0-.534.43-.964.964-.964Zm2.25.964c0-.534.43-.964.964-.964.535 0 .965.43.965.964 0 .535-.43.964-.965.964a.962.962 0 0 1-.964-.964Z\" opacity=\".6\"/></svg>",
                   "circle-questionmark": "<svg viewBox=\"0 0 24 24\" fill=\"currentColor\" data-slot=\"icon\" aria-hidden=\"true\" class=\"size-6 shrink-0 group-hover:text-indigo-500\"><path d=\"M2.25 12C2.25 6.615 6.615 2.25 12 2.25s9.75 4.365 9.75 9.75-4.365 9.75-9.75 9.75S2.25 17.385 2.25 12Z\" opacity=\".4\"/> <path d=\"M13.628 8.083c-.889-.777-2.366-.777-3.255 0-.312.273-.786.241-1.059-.07-.273-.312-.241-.786.07-1.059 1.454-1.272 3.776-1.272 5.23 0 1.513 1.324 1.513 3.517 0 4.841-.257.224-.539.408-.837.552-.676.327-1.028.774-1.028 1.152v.75c0 .414-.336.75-.75.75s-.75-.336-.75-.75v-.75c0-1.279 1.059-2.107 1.874-2.501.183-.088.352-.199.503-.331.83-.726.83-1.857 0-2.583ZM12 18c.414 0 .75-.336.75-.75s-.336-.75-.75-.75-.75.336-.75.75.336.75.75.75Z\" opacity=\".6\"/></svg>"
}]

[#macro html]
<!--suppress HtmlUnknownTarget -->
<!DOCTYPE html>
<html lang="en" class="motion-safe:scroll-smooth">
  [#nested/]
</html>
[/#macro]

[#macro head]
[#-- The browser keeps the stylesheet and scripts for a week under ?version=<FusionAuth version>, and the overlay changes
     them within a version, so their addresses here also carry a hash of the overlay's static files. collect.sh writes
     the hash. --]
[#local version = version + "-2d2fb9cb445a"/]
[#assign layoutScript = request.contextPath + "/js/ui/AdminLayout.js?version=" + version/]
<head>
  <link rel="preload" as="script" href="${layoutScript}">
  <title>[@message.print key="page-title"/] | FusionAuth</title>
  <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
  <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
  <meta name="application-name" content="FusionAuth">
  <meta name="author" content="FusionAuth">

  [#-- https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/Referrer-Policy --]
  [#-- Note that same-origin is required in order to enforce a strict referer policy in FusionAuthUserLoginSecurityScheme.
       This does mean that we will emit origin, path, and query string on the Referer header for all same origin requests.
       Best case is strict-origin, but the risk seems low. We whould not be adding sensitive information to the query string
       in FusionAuth admin as a rule.
   --]
  <meta name="referrer" content="same-origin">

  [#--  Browser Address bar color --]
  <meta name="theme-color" content="#ffffff">

  [#-- Begin Favicon Madness
       You can check if this is working using this site https://realfavicongenerator.net/
       Questions about icon names and sizes? https://realfavicongenerator.net/faq#.XrBnPJNKg3g --]

  [#-- Apple & iOS --]
  <link rel="apple-touch-icon" sizes="57x57" href="${request.contextPath}images/apple-icon-57x57.png">
  <link rel="apple-touch-icon" sizes="60x60" href="${request.contextPath}images/apple-icon-60x60.png">
  <link rel="apple-touch-icon" sizes="72x72" href="${request.contextPath}images/apple-icon-72x72.png">
  <link rel="apple-touch-icon" sizes="76x76" href="${request.contextPath}images/apple-icon-76x76.png">
  <link rel="apple-touch-icon" sizes="114x114" href="${request.contextPath}/images/apple-icon-114x114.png">
  <link rel="apple-touch-icon" sizes="120x120" href="${request.contextPath}/images/apple-icon-120x120.png">
  <link rel="apple-touch-icon" sizes="144x144" href="${request.contextPath}/images/apple-icon-144x144.png">
  <link rel="apple-touch-icon" sizes="152x152" href="${request.contextPath}/images/apple-icon-152x152.png">
  <link rel="apple-touch-icon" sizes="180x180" href="${request.contextPath}/images/apple-icon-180x180.png">

  [#--  Android Icons --]
  <link rel="manifest" href="${request.contextPath}/images/manifest.json">

  [#-- IE 11+ configuration --]
  <meta name="msapplication-config" content="${request.contextPath}/images/browserconfig.xml" />

  [#-- Windows 8 Compatible --]
  <meta name="msapplication-TileColor" content="#ffffff">
  <meta name="msapplication-TileImage" content="${request.contextPath}/images/ms-icon-144x144.png">

  [#--  Standard Favicon Fare --]
  <link rel="icon" type="image/png" sizes="16x16" href="${request.contextPath}/images/favicon-16x16.png">
  <link rel="icon" type="image/png" sizes="32x32" href="${request.contextPath}/images/favicon-32x32.png">
  <link rel="icon" type="image/png" sizes="96x96" href="${request.contextPath}/images/favicon-96x96.png">
  <link rel="icon" type="image/png" sizes="128" href="${request.contextPath}/images/favicon-128.png">

  [#-- End Favicon Madness --]

  <link rel="stylesheet" href="${request.contextPath}/css/codemirror-lint-5.17.0.css">
  <link rel="stylesheet" href="${request.contextPath}/css/font-awesome-4.7.0.min.css">
  [#--  Load this before fusionauth-style so we can override w/out !important --]
  [#if reactorStatus.threatDetection == "ACTIVE"]
  <link href="${request.contextPath}/css/openlayers-6.6.0.css" rel="stylesheet"/>
  [/#if]
  [#-- FusionAuth lets the browser keep a stylesheet for a week. Outside production the address changes on every page,
       so a rebuilt stylesheet shows up on the next reload. --]
  <link rel="stylesheet" href="${request.contextPath}/css/entrypoints/fusionauth-admin.css?version=${version}[#if runtimeMode != "Production"]-${.now?long?c}[/#if]"/>

  [#--  OpenLayers for IP Geo Mapping --]
  [#if reactorStatus.threatDetection == "ACTIVE"]
  <script src="${request.contextPath}/js/openlayers-6.6.0.js"></script>
  [/#if]

  [#-- Timezone --]
  <script src="${request.contextPath}/js/jstz-min-1.0.6.js"></script>

  [#--  Prime --]
  <script src="${request.contextPath}/js/prime-min-1.8.0.js?version=${version}"></script>

  <script src="${request.contextPath}/js/Util.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/ACLForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/ActionMenu.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/AddUserConsentForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/AJAXSearchForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/AJAXSearchWidget.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/APIKeys.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/AuditLogSearch.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/ClientSecret.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/ConnectorForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/ConsentForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/Dashboard.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/EmailTemplateForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/EmailTemplateTestDialog.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/EndpointTable.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/EntityTypeForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/FieldForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/FormForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/GroupForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/IdentityProviderForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/Keys.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/LambdaForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/LastLogins.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/LicenseCta.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/LocalizationTable.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/LoginRecordSearch.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/ManageEntity.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/ManageRolesForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/ManageScopesForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/ManageUser.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/ManageWebhookEventLog.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/message/MessageTemplateForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/MessengerForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/OAuthConfiguration.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/PermissionsForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/Report.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/SearchForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/SMTPTestDialog.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/SystemConfigurationForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/SystemLogs.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/TenantManagerSettingsForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/TenantPolicyManager.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/ThemeForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/TwoFactor.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/UserActionForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/UserActioningForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/UserActionReasonForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/UserSearchBar.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/WebhookForm.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/WebhookTest.js?version=${version}"></script>
  <script src="${request.contextPath}/js/ui/AdvancedControls.js?version=${version}"></script>
  <script src="${request.contextPath}/js/ui/AutoComplete.js?version=${version}"></script>
  <script src="${request.contextPath}/js/ui/Chart.js?version=${version}"></script>
  <script src="${request.contextPath}/js/ui/Colors.js?version=${version}"></script>
  <script src="${request.contextPath}/js/ui/CopyToClipboard-0.1.0.js"></script>
  <script src="${request.contextPath}/js/ui/Errors.js?version=${version}"></script>
  <script src="${request.contextPath}/js/ui/ExpandableTable.js?version=${version}"></script>
  <script src="${request.contextPath}/js/ui/Listing.js?version=${version}"></script>
  <script src="${request.contextPath}/js/ui/TableRows.js?version=${version}"></script>
  <script src="${request.contextPath}/js/ui/SlideOpen.js?version=${version}"></script>
  <script src="${request.contextPath}/js/ui/Main.js?version=${version}"></script>
  <script src="${request.contextPath}/js/ui/Spoiler.js?version=${version}"></script>

  <script src="${request.contextPath}/js/admin/AdminInProgress.js?version=${version}"></script>
  <script src="${request.contextPath}/js/admin/AdminMultipleSelect.js?version=${version}"></script>

  <script src="${request.contextPath}/js/entrypoints/admin/main.js?version=${version}" type="module"></script>
  <script src="${request.contextPath}/js/ui/ChartTheme.js?version=${version}" type="module"></script>

  [#nested/]
</head>
[/#macro]

[#macro body bodyClass="" outputAlerts=true]
<body class="h-full bg-background text-slate-700 group/body relative" data-request-context-path="${request.contextPath}" data-version="${version}"
      data-language-tag="${locale.toLanguageTag()}"
      [#-- The Action only returns a valid hex color, which admin/main.ts hands to the stylesheet as a custom property --]
      [#if customHeaderColor??]data-header-color="${customHeaderColor}"[/#if]
      [#if customMenuFontColor??]data-menu-font-color="${customMenuFontColor}"[/#if]>
  <div id="dialog-overlay" class="${'group-has-[.prime-dialog.open]/body:block'?j_string} h-full w-full fixed inset-0 bg-slate-900/60 z-200 hidden"></div>
  [#if ftlCurrentUser?? && zoneId??]
    <el-dialog>
      <dialog id="sidebar" class="backdrop:bg-transparent lg:hidden">
        <el-dialog-backdrop
          class="fixed inset-0 bg-slate-900/80 transition-opacity duration-300 ease-linear data-closed:opacity-0"
          inert=""></el-dialog-backdrop>

        <div tabindex="0" class="fixed inset-0 flex focus:outline-none">
          <el-dialog-panel
              class="group/dialog-panel relative mr-16 flex w-full max-w-xs flex-1 transform transition duration-300 ease-in-out data-closed:-translate-x-full">
            <div class="absolute top-0 left-full flex w-16 justify-center pt-5 duration-300 ease-in-out group-data-closed/dialog-panel:opacity-0">
              <button type="button" command="close" commandfor="sidebar" class="-m-2.5 p-2.5"
                aria-expanded="false">
                <span class="sr-only">Close sidebar</span>
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"
                   data-slot="icon" aria-hidden="true" class="size-6 text-white">
                  <path d="M6 18 18 6M6 6l12 12" stroke-linecap="round" stroke-linejoin="round"></path>
                </svg>
              </button>
            </div>

            <!-- Mobile Sidebar component, swap this element with another sidebar if you like -->
            <div class="app-sidebar relative flex grow flex-col gap-y-5 overflow-y-auto bg-white focus:outline-none">
              <div class="flex flex-col gap-y-3 border-b border-slate-200 py-3">
                [@sidebarLogo/]
                [#--User Avatar and Name--]
                <div class="px-3">[@helpers.avatarDropdown ftlCurrentUser/]</div>
              </div>
              [#--Sidebar Navigation--]
              <div class="px-6 flex flex-col grow">
                [@sidebarNavigation mobile=true/]
              </div>
            </div>
          </el-dialog-panel>
        </div>
      </dialog>
    </el-dialog>

    <div class="hidden bg-white lg:fixed lg:inset-y-0 lg:z-110 lg:flex lg:w-[270px] lg:flex-col lg:shadow-aside">
      <div class="relative flex flex-col gap-y-3 border-b border-slate-200 bg-white py-3">
        [@sidebarLogo/]
        <div class="px-3">[@helpers.avatarDropdown ftlCurrentUser/]</div>
      </div>

      <div class="app-sidebar relative flex grow flex-col gap-y-5 overflow-y-auto bg-white px-6 pt-4">
        [@sidebarNavigation /]
      </div>
    </div>
  [/#if]

  <script src="${layoutScript}"></script>
  <div class="app-content lg:pl-[270px]">

    [#-- Fixed app header --]
    <header class="sticky top-0 z-100 flex h-14 shrink-0 items-center gap-x-6 bg-brand [--brand-pattern:none] px-4 shadow-md sm:px-6 lg:px-12">
      [#if ftlCurrentUser?? && zoneId??]
        <button type="button" command="show-modal" commandfor="sidebar"
                class="-m-2.5 p-2.5 text-white/80 hover:text-white lg:hidden" aria-expanded="false">
            <span class="sr-only">Open sidebar</span>
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" data-slot="icon"
                 aria-hidden="true" class="size-6">
                <path d="M3.75 6.75h16.5M3.75 12h16.5m-16.5 5.25h16.5" stroke-linecap="round"
                      stroke-linejoin="round"></path>
            </svg>
        </button>
      [/#if]

      <div class="w-full md:flex md:gap-x-3 lg:gap-x-6">

        [#if ftlCurrentUser?? && zoneId??]

          <form action="${request.contextPath}/admin/user/" id="user-search-bar" method="GET" class="grid flex-1 grid-cols-1">
              <input name="queryString" placeholder="${function.message('{placeholder}queryString')}" aria-label="${function.message('{placeholder}queryString')}"
                     class="col-start-1 row-start-1 block h-9 w-full max-w-xl self-center rounded bg-white/10 pl-10 pr-3 text-base text-white outline-hidden ring-1 ring-white/15 ring-inset placeholder:text-white/60 focus:bg-white/15 focus:ring-white/40 sm:text-sm/6">
              <button type="submit" title="${function.message('search')}" aria-label="${function.message('search')}"
                      class="col-start-1 row-start-1 ml-1.5 flex items-center self-center justify-self-start rounded-md p-1.5 text-white/60 hover:bg-white/10 hover:text-white focus-visible:outline-2 focus-visible:outline-white cursor-pointer">
                <svg viewBox="0 0 20 20" fill="currentColor" data-slot="icon" aria-hidden="true" class="size-5">
                  <path d="M9 3.5a5.5 5.5 0 1 0 0 11 5.5 5.5 0 0 0 0-11ZM2 9a7 7 0 1 1 12.452 4.391l3.328 3.329a.75.75 0 1 1-1.06 1.06l-3.329-3.328A7 7 0 0 1 2 9Z"
                        clip-rule="evenodd" fill-rule="evenodd"></path>
                </svg>
              </button>
          </form>
        [/#if]

        <div class="flex-none hidden md:block">
          <nav>
            <ul class="flex items-center gap-x-3">
              [#local actionClass = "group/action relative flex size-10 items-center justify-center rounded-md text-white/90 hover:bg-white/10 hover:text-white focus-visible:outline-2 focus-visible:outline-white"/]
             [#if version.isPreRelease()]
              <li class="runtime-mode-notice hidden">
               <a href="/admin/system/about" class="inline-flex items-center rounded-full border border-white/20 bg-white/10 px-4 py-1.5 text-white text-xs font-semibold tracking-wider uppercase focus:z-10 text-nowrap hover:bg-white/20"> Early Access ${version}  </a>
              </li>
             [/#if]
             [#if runtimeMode != "Production"]
              <li class="runtime-mode-notice hidden">
               <a href="/admin/system/about" class="inline-flex items-center gap-2 rounded-full border border-white/20 bg-white/10 px-4 py-1.5 text-white text-xs font-semibold tracking-wider uppercase focus:z-10 text-nowrap hover:bg-white/20"><span class="size-2 rounded-full bg-highlight"></span>[@message.print key="RuntimeMode.${runtimeMode.name()}" /] Mode </a>
              </li>
              <li class="runtime-mode-notice hidden">
                [@wrappers.tooltip id="pause-runtime-notice-tooltip"
                                   text="Hide the runtime mode, copyright year and version for one hour"/]
                <a id="pause-runtime-notice"
                   popovertarget="pause-runtime-notice-tooltip"
                   href="#"
                   aria-label="Hide runtime information for one hour"
                   class="${actionClass}">
                  <svg class="size-6" viewBox="0 0 24 24" aria-hidden="true" fill="currentColor">
                    <rect x="5" y="4" width="5" height="16" rx="1"/>
                    <rect x="14" y="4" width="5" height="16" rx="1"/>
                  </svg>
                </a>
              </li>
             [/#if]
              [#local labelClass = "absolute top-full mt-1 hidden rounded-md bg-slate-700 px-3 py-2 text-[13px] font-normal text-slate-100 group-hover/action:block group-focus-visible/action:block pointer-events-none"/]
              <li class="help">
                <a target="_blank" href="https://fusionauth.io/docs/deploy/troubleshoot/technical-support?utm_source=adminui&utm_medium=app&utm_campaign=14725651-AppExperience"
                   aria-label="${function.message('help')}" class="${actionClass}">
                  [@helpers.heroicon type="outline" sprite="question-mark-circle"/]
                  <span class="${labelClass}">[@message.print key="help"/]</span>
                </a>
              </li>
              [#if ftlCurrentUser??]
              <li>
                <a href="${request.contextPath}/admin/logout"
                   aria-label="${function.message('logout')}" class="${actionClass}">
                  [@helpers.heroicon type="outline" sprite="arrow-right-start-on-rectangle"/]
                  <span class="${labelClass}">[@message.print key="logout"/]</span>
                </a>
              </li>
              [/#if]
            </ul>
          </nav>
        </div>
      </div>
    </header>

  [#-- Main body that includes the fixed header and the footer --]
  <main class="py-8 lg:px-4">

    [#if outputAlerts]
      <header class="page-alerts container-fluid px-4 sm:px-6 lg:px-8 empty:hidden">
        [@message.printErrorAlerts includeDismissButton=true/]
        [@message.printInfoAlerts includeDismissButton=true/]
        [@message.printWarningAlerts includeDismissButton=true/]
      </header>
    [/#if]

    [#nested/]
  </main>
  </div>

  [#-- TableRows.js uses the same controls for initial and AJAX-loaded rows. --]
  <template id="copy-icon-template">[@details.copyIcon source=""/]</template>
  <template id="row-link-template">[@form.link href="#"][/@form.link]</template>

  [@helpLauncher /]

[#-- Error Alert Template: the same markup as the error variant of message.alert. The id is on the outer element so Errors.destroy() removes the whole alert. --]
<script id="error-alert-template" type="text/x-template">
  <div class="alert border-l-4 border-l-rose-500 border-rose-200 border-y-1 border-r-1 bg-rose-50 rounded-r-md p-3 w-full" id="{{id}}">
    <div class="flex items-center">
      <div class="flex items-center shrink-0">
        <svg aria-hidden="true" class="size-5 text-rose-700" data-slot="icon" fill="currentColor" viewBox="0 0 20 20">
          <path clip-rule="evenodd" d="M10 18a8 8 0 1 0 0-16 8 8 0 0 0 0 16ZM8.28 7.22a.75.75 0 0 0-1.06 1.06L8.94 10l-1.72 1.72a.75.75 0 1 0 1.06 1.06L10 11.06l1.72 1.72a.75.75 0 1 0 1.06-1.06L11.06 10l1.72-1.72a.75.75 0 0 0-1.06-1.06L10 8.94 8.28 7.22Z" fill-rule="evenodd"></path>
        </svg>
      </div>
      <div class="ml-3 flex w-full justify-between items-center">
        <div class="flex flex-col">
          <div class="flex items-center text-sm text-rose-800 my-0">
            <span>{{message}}</span>
          </div>
        </div>
        <a href="#" class="dismiss-button rounded-md bg-rose-50 text-rose-500 hover:bg-rose-100 focus:ring-2 focus:ring-indigo-500 focus:ring-offset-2 focus:outline-hidden p-1"
           type="button" data-dialog-role="close-button">
          <span class="sr-only">[@message.print key="close"/]</span>
          <svg aria-hidden="true" class="size-5" data-slot="icon" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24">
            <path d="M6 18 18 6M6 6l12 12" stroke-linecap="round" stroke-linejoin="round"></path>
          </svg>
        </a>
      </div>
    </div>
  </div>
</script>
</body>
[/#macro]

[#macro helpLauncher]
  [#-- Show docs help launcher only for POC installations. --]
  [#if ((installationType!"")?string) == "poc"]
    <div id="help-launcher-container" class="fixed bottom-4 right-4 z-[150] h-14 w-14 drop-shadow-[0_10px_15px_rgba(15,23,42,0.5)]">
      <div id="help-launcher-tooltip" aria-hidden="true"
           class="pointer-events-none absolute right-full top-1/2 -translate-y-1/2 mr-3 w-56 rounded-lg bg-main-slate px-4 py-3 text-sm text-white shadow-lg opacity-0 transition-opacity duration-500 ease-out">
        [@message.print key='help-docs-tooltip'/]
        <div class="absolute top-1/2 -right-1.5 -translate-y-1/2 h-3 w-3 rotate-45 bg-main-slate"></div>
      </div>
      <button
        id="help-launcher"
        type="button"
        class="absolute inset-0 inline-flex h-14 w-14 items-center justify-center rounded-full border border-slate-700 bg-gradient-to-b from-slate-600 to-main-slate p-0 shadow-[inset_0_1px_0_0_rgba(255,255,255,0.4)] transition hover:from-slate-500 hover:to-slate-700 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:ring-offset-2 animate-[helpLauncherIntro_1.1s_ease-out]"
        aria-label="[@message.print key='help-docs-message' /]">
        <img src="${request.contextPath}/assets/icons/help/fa_logo_white_orange.svg" alt="" aria-hidden="true" class="mx-auto block h-8 w-8 shrink-0" />
      </button>
    </div>
  [/#if]
[/#macro]

[#macro main containerType="container-fluid"]
  <main class="page-body ${containerType}[#if request.path?starts_with('/admin/help/')] help-page[/#if]">
    [#nested/]
  </main>
[/#macro]

[#macro pageForm action method enctype="" id="" class="labels-left full"
    pageTitleKey="page-title" pageTooltipKey="" pageDescKey="" panelTitleKey="" [#-- gitleaks:allow --]
    includeSave=true includeCancel=true includeDelete=false
    cancelURI="" deleteURI="delete" saveColor="blue" saveKey="save" saveIcon="save"
    includeContainer=true breadcrumbs={}]
  [@control.form action=action method=method enctype=enctype class=class id=id]
    [@pageHeader titleKey=pageTitleKey descKey=pageDescKey tooltipKey=pageTooltipKey includeSave=includeSave includeCancel=includeCancel includeDelete=includeDelete cancelURI=cancelURI deleteURI=deleteURI saveColor=saveColor saveKey=saveKey saveIcon=saveIcon breadcrumbs=breadcrumbs/]
    [@main]
      [#if includeContainer]
        [@panel.contentContainer]
          [@panel.full titleKey=panelTitleKey]
            [#nested/]
          [/@panel.full]
        [/@panel.contentContainer]
      [#else]
        [#nested/]
      [/#if]
    [/@main]
  [/@control.form]
[/#macro]

[#macro slideDrawer key sliderTarget toggle=true spoiler=false spoilerStorageKey=""]
  [#-- @ftlvariable name="key" type="java.lang.String" --]
  [#-- @ftlvariable name="sliderTarget" type="java.lang.String" --]
  [#-- @ftlvariable name="toggle" type="boolean" --]
  [#-- @ftlvariable name="spoiler" type="boolean" --]
  [#-- @ftlvariable name="spoilerStorageKey" type="java.lang.String" --]

  <div id="${sliderTarget}" class="flex flex-col gap-y-5 slide-open overflow-hidden transition-all duration-[500ms] ease-in-out ${spoiler?then('h-0', 'max-h-0')}">
    [#nested/]
  </div>
  <div class="slider-drawer relative my-4 h-5">
    <div aria-hidden="true" class="absolute inset-0 flex items-center">
        <div class="w-full border-t border-slate-300"></div>
    </div>
    <div class="relative flex justify-center">
      <a href="#" class="-mt-0.5 flex bg-white pr-1 [#if toggle]slide-open-toggle[/#if]"
        data-expand-open="${sliderTarget}"
        [#if spoiler]data-spoiler="${sliderTarget}"[/#if]
        [#if spoilerStorageKey?has_content]data-spoiler-storage-key="${spoilerStorageKey}"[/#if]>
        <span class="text-indigo-500 bg-white px-1 text-sm ">[@message.print key=key/]</span>
        <div class="text-indigo-500 transition-all ease-in-out duration-300 [.slide-open.open~.slider-drawer_&]:rotate-180 ">
          [@helpers.heroicon type="mini" sprite="chevron-down" /]
        </div>
      </a>
    </div>
  </div>
[/#macro]

[#macro advancedDivider]
  [@slideDrawer key="advanced" sliderTarget="advanced-search-controls" toggle=(searchEngineType == 'elasticsearch')/]
[/#macro]

[#macro pageHeader titleKey="page-title" description="" descKey="" descHref="" tooltipKey="" includeAdd=false includeBack=false includeCancel=false includeSave=false includeDelete=false nestedFirst=false addURI="add" backURI="" cancelURI="" deleteURI="" saveColor="blue" saveKey="save" saveIcon="save" breadcrumbs={}]
  <div class="z-40 top-14 flex flex-col gap-y-4 px-4 sm:px-6 lg:px-8">
    [@button.breadcrumbs breadcrumbs /]
    <header class="flex flex-col lg:flex-row gap-3">
      <div class="flex flex-col grow">
        <h1 class="text-[1.75rem] leading-[1.15] font-semibold tracking-[-0.02em] text-slate-900"><span class="inline-flex items-center gap-2 w-fit">[@message.print key=titleKey/][#if tooltipKey?has_content][@wrappers.tooltipIcon id="${tooltipKey?replace('[^a-zA-Z0-9-]', '-', 'r')}-page-tooltip" tooltipKey=tooltipKey wide=true anchor="bottom"/][/#if]</span></h1>
        [#if (descKey!"")?has_content]
          <p class="max-w-4xl min-h-14 text-[0.9375rem] leading-[1.6] text-slate-600 font-normal pt-2 [&_strong]:font-semibold [&_strong]:text-slate-900">
            [@message.print key=descKey/]
            [#if descHref?has_content][@button.inlineLink href=descHref target="_blank"][@message.print key="learn-more"/][/@button.inlineLink][/#if]
          </p>
        [#elseif (description!"")?has_content]
          <p class="max-w-4xl min-h-14 text-[0.9375rem] leading-[1.6] text-slate-600 font-normal pt-2 [&_strong]:font-semibold [&_strong]:text-slate-900">
            ${description}
          </p>
        [/#if]
      </div>
      <div>
        <div class="buttons flex items-center gap-x-2">
          [#if nestedFirst]
            [#nested/]
          [/#if]
          [#if includeSave]
            [@button.buttonWithText id="save-button" textKey="save" type="submit"/]
          [/#if]
          [#if includeAdd]
            [@button.iconLinkWithText href=addURI icon="plus-circle" textKey="add"/]
          [/#if]
          [#if !nestedFirst]
             [#nested/]
          [/#if]
          [#if includeBack]
            [@button.linkWithText href=backURI textKey="back" style="secondary"/]
          [/#if]
          [#if includeDelete]
            [@button.buttonWithText href=deleteURI icon="trash" textKey="delete" style="warning" type="submit"/]
          [/#if]
          [#if includeCancel]
            [@button.linkWithText href=cancelURI textKey="cancel" style="secondary"/]
          [/#if]
        </div>
      </div>
    </header>
  </div>
[/#macro]

[#-- The logo at the top of the sidebar: only one set in System > UI. FusionAuth's own logo is left out, so the
     sidebar starts with the account menu. A logo is kept small and left-aligned, and sits with the account menu above
     the line that starts the nav. --]
[#macro sidebarLogo]
  [#if (systemConfiguration.uiConfiguration.logoURL)?has_content]
    <div id="logo" class="flex shrink-0 items-center px-6">
      <img src="${systemConfiguration.uiConfiguration.logoURL}" alt="Logo" class="h-8 w-auto max-w-full object-contain"/>
    </div>
  [/#if]
[/#macro]

[#macro navigationButton icon="" nameKey="empty" path="/" roles=[] children=[] requiresAttention=false]
  [#assign active = leafNodeActive(path children)/]
  <li>
    <a href="${request.contextPath}${path}" class="${leafNodeStyle(active)}">[#rt]
      <div class="group [#if active] text-highlight [#else] text-slate-500 [/#if]">
        [@helpers.icon fileName="sidebar-navigation" path="/assets/icons/" sprite="${icon}"/]
      </div>
      [@message.print key=nameKey/][#t]
      [#if requiresAttention]
        <svg viewBox="0 0 24 24" fill="currentColor" data-slot="icon" aria-hidden="true"
             class="size-6 shrink-0 text-slate-400 group-hover:text-indigo-500 ml-auto">
            <circle cx="12" cy="12" r="3" fill="#818CF8" fill-rule="evenodd"/>
        </svg>
      [/#if]
    </a>[#lt]
  </li>
[/#macro]

[#macro navigationNode icon="question-circle" nameKey="empty" children=[] roles=[] excludes=[] mobile=false]
  [#if roles?size == 0 || fusionAuth.has_one_role(roles)]
  [#assign parentActive = parentMenuActive(children, excludes)/]
  <li class="folder [#if parentActive]active open[/#if]">
    <button type="button" command="--toggle" commandfor="[#if mobile==true]mobile-[/#if]${nameKey}-sub-menu"
      class="${leafNodeStyle(parentActive)} flex w-full items-center">
      <div class="group [#if parentActive] text-highlight [#else] text-slate-500 [/#if]">
        [@helpers.icon fileName="sidebar-navigation" path="/assets/icons/" sprite="${icon}"/]
      </div>
      [@message.print key=nameKey/][#t]
      <svg viewBox="0 0 20 20" fill="currentColor" data-slot="icon"
        aria-hidden="true"
        class="ml-auto size-5 shrink-0 not-in-aria-expanded:text-slate-400 in-aria-expanded:rotate-90 in-aria-expanded:text-slate-500">
        <path d="M8.22 5.22a.75.75 0 0 1 1.06 0l4.25 4.25a.75.75 0 0 1 0 1.06l-4.25 4.25a.75.75 0 0 1-1.06-1.06L11.94 10 8.22 6.28a.75.75 0 0 1 0-1.06Z"
          clip-rule="evenodd" fill-rule="evenodd"></path>
      </svg>
    </button>

    <el-disclosure id="[#if mobile==true]mobile-[/#if]${nameKey}-sub-menu" class="contents" [#if parentActive]open[#else]hidden[/#if]>
      <ul class="mt-1 mb-2 ml-9 border-l border-slate-200">
        [#nested/]
      </ul>
    </el-disclosure>
  </li>
  [/#if]
[/#macro]

[#macro navigationLeafNode path="/" icon="question-circle" nameKey="empty" children=[] roles=[] excludes=[] additionalIconClass=""]
  [#if roles?size == 0 || fusionAuth.has_one_role(roles)]
  <li>
    <!-- 44px -->
    <a href="${request.contextPath}${path}"
       class="${subNodeStyle(leafNodeActive(path children excludes))}">
       [@message.print key=nameKey/][#t]
    </a>[#lt]
  </li>
  [/#if]
[/#macro]

[#macro navigationIcon path="/" icon="question-circle" nameKey="empty" children=[] roles=[] excludes=[] additionalIconClass=""]
  [#if roles?size == 0 || fusionAuth.has_one_role(roles)]
  <li>
    <!-- 44px -->
    <a href="${request.contextPath}${path}"
       class="block rounded-md py-2 pr-2 pl-9 text-sm/6 font-medium ${leafNodeActive(path children excludes)}">
       [@message.print key=nameKey/][#t]
    </a>[#lt]
  </li>
  [/#if]
[/#macro]

[#function parentMenuActive prefixes excludes=[]]
  [#list prefixes as prefix]
    [#if request.path?starts_with(prefix) && !excludes?seq_contains(request.path?split('?')[0])]
      [#return true/]
    [/#if]
  [/#list]
  [#return false/]
[/#function]

[#function leafNodeActive path uris excludes=[]]
  [#if request.path == path]
    [#return true/]
  [#else]
    [#list uris as uri]
      [#if request.path?starts_with(uri) && !excludes?seq_contains(request.path?split('?')[0])]
        [#return true/]
      [/#if]
    [/#list]
    [#return false/]
  [/#if]
[/#function]

[#function leafNodeStyle isActive]
  [#if isActive]
    [#return 'group flex items-center gap-x-3 rounded-r-full bg-slate-200 py-2 pl-6 pr-4 text-sm/6 font-medium text-slate-900'/]
  [#else]
    [#return 'group flex items-center gap-x-3 rounded-r-full py-2 pl-6 pr-4 text-sm/6 font-normal text-slate-700 hover:bg-slate-200 hover:text-slate-900'/]
  [/#if]
[/#function]

[#-- The links inside a folder of the sidebar. --]
[#function subNodeStyle isActive]
  [#if isActive]
    [#return 'block rounded-r-full bg-slate-200 py-1.5 pl-4 pr-2 text-sm/6 font-medium text-slate-900'/]
  [#else]
    [#return 'block rounded-r-full py-1.5 pl-4 pr-2 text-sm/6 font-normal text-slate-700 hover:bg-slate-200 hover:text-slate-900'/]
  [/#if]
[/#function]

[#macro sidebarNavigation mobile=false]
<div class="flex flex-col grow">
  <nav class="flex flex-1 flex-col">
    <ul role="list" class="treeview flex flex-1 flex-col gap-y-7 [#if showAnnouncement!false]announcement-active[/#if]">
      <li>
        <ul role="list" class="-ml-6 mr-2 space-y-1">

          [#-- First time setup --]
          [#if !instance.firstTimeSetup.complete]
            [@navigationButton icon="magic" nameKey="first-time-setup" path="/admin/first-time-setup" roles=["admin"] requiresAttention=true/]
          [/#if]

          [#-- Dashboard --]
          [@navigationButton icon="dashboard" nameKey="dashboard" path="/admin/"/]

          [#-- Users --]
          [@navigationButton icon="users" nameKey="users" path="/admin/user/" children=["/admin/user/"] roles=["admin", "user_manager", "user_support_manager", "user_support_viewer"]/]

          [#-- Applications --]
          [@navigationButton icon="applications" nameKey="applications" path="/admin/application/" children=["/admin/application/"] roles=["admin", "application_manager"]/]

          [#-- CIMD Domains --]
          [@navigationButton path="/admin/cimd-domain/" icon="cimd-domains" nameKey="cimd-domains" children=["/admin/cimd-domain/"] roles=["admin", "cimd_domain_manager"]/]

          [#-- Groups --]
          [@navigationButton path="/admin/group/" icon="groups" nameKey="groups" children=["/admin/group/"] roles=["admin", "group_manager"]/]

          [#-- Tenants --]
          [@navigationButton path="/admin/tenant/" icon="tenants" nameKey="tenants" children=["/admin/tenant/"] roles=["admin", "tenant_manager"]/]

          [#-- TODO remove, this is mostly just for ease of development --]
          [#--          [@navigationButton path="/tenant-manager/?tenantId=${ftlCurrentUser.tenantId}" nameKey="tenant-manager" icon="book" children=["/tenant-manager"] /]--]

          [#-- Nav Break --]
          <li class="nav-break"></li>

          [#-- Customizations --]
          [@navigationNode icon="customizations" nameKey="customizations"
                          roles=["admin", "email_template_manager", "form_manager", "lambda_manager", "message_template_manager", "theme_manager"]
                          children=["/admin/email", "/admin/form/", "/admin/field", "/admin/lambda", "/admin/message", "/admin/theme/"]
                          mobile=mobile]
            [@navigationLeafNode path="/admin/email/template/" icon="envelope" nameKey="email-templates" roles=["admin", "email_template_manager"] children=["/admin/email/template/"]/]
            [@navigationLeafNode path="/admin/form/" icon="check-square-o" nameKey="forms" roles=["admin", "form_manager"] children=["/admin/form/"]/]
            [@navigationLeafNode path="/admin/field/" icon="i-cursor" nameKey="form-fields" roles=["admin", "form_manager"] children=["/admin/field/"]/]
            [@navigationLeafNode path="/admin/lambda/" icon="terminal" nameKey="lambdas" roles=["admin", "lambda_manager"] children=["/admin/lambda/"]/]
            [@navigationLeafNode path="/admin/message/template/" icon="comment" nameKey="message-templates" roles=["admin", "message_template_manager"] children=["/admin/message/template"]/]
            [@navigationLeafNode path="/admin/theme/" icon="paint-brush" nameKey="themes" roles=["admin", "theme_manager"] children=["/admin/theme/"]/]
          [/@navigationNode]

          [#-- Entity Management --]
          [@navigationNode icon="entity-management" nameKey="entity-management"
                          roles=["admin", "entity_manager"]
                          children=["/admin/entity/"]
                          mobile=mobile]
            [@navigationLeafNode path="/admin/entity/" icon="clone" nameKey="entities" roles=["admin", "entity_manager"] children=["/admin/entity/"] excludes=["/admin/entity/type/", "/admin/entity/type/add/", "/admin/entity/type/add", "/admin/entity/type/edit/", "/admin/entity/type/edit", "/admin/entity/type/delete/", "/admin/entity/type/add/scim-client", "/admin/entity/type/add/scim-server"]/]
            [@navigationLeafNode path="/admin/entity/type/" icon="square-o" nameKey="entity-types" roles=["admin", "entity_manager"] children=["/admin/entity/type/"] excludes=["/admin/entity/"]/]
          [/@navigationNode]

          [#-- Settings --]
          [@navigationNode icon="settings" nameKey="settings"
                          roles=["acl_manager", "admin", "api_key_manager", "connector_manager", "consent_manager", "key_manager", "messenger_manager", "system_manager", "user_action_manager", "webhook_manager" ]
                          children=["/admin/ip-acl/", "/admin/api", "/admin/connector/", "/admin/consent/", "/admin/identity-provider", "/admin/integration", "/admin/key/", "/admin/messenger", "/admin/system-configuration", "/admin/user-action", "/admin/webhook"]
                          mobile=mobile]
            [@navigationLeafNode path="/admin/api-key/" icon="key" nameKey="api-authentication-keys" roles=["admin", "api_key_manager"] children=["/admin/api-key/"]/]
            [@navigationLeafNode path="/admin/connector/" icon="chevron-right" nameKey="connectors" roles=["admin", "connector_manager"] children=["/admin/connector/"]/]
            [@navigationLeafNode path="/admin/consent/" icon="check" nameKey="consents" roles=["admin", "consent_manager"] children=["/admin/consent/"]/]
            [@navigationLeafNode path="/admin/identity-provider/" icon="id-badge" nameKey="identity-providers" roles=["admin", "system_manager"] children=["/admin/identity-provider/"]/]
            [@navigationLeafNode path="/admin/integration/" icon="exchange" nameKey="integrations" roles=["admin", "system_manager"] children=["/admin/integration/"]/]
            [@navigationLeafNode path="/admin/ip-acl/" icon="shield" nameKey="ip-acl" roles=["admin", "acl_manager"] children=["/admin/ip-acl/"]/]
            [@navigationLeafNode path="/admin/key/" icon="lock" nameKey="key-master" roles=["admin", "key_manager"] children=["/admin/key/"]/]
            [@navigationLeafNode path="/admin/messenger/" icon="comments" nameKey="messengers" roles=["admin", "messenger_manager"] children=["/admin/messenger/"]/]
            [@navigationLeafNode path="/admin/system-configuration/edit" icon="gear" nameKey="system" roles=["admin", "system_manager"]/]
            [@navigationLeafNode path="/admin/tenant-manager/edit" icon="gear" nameKey="tenant-manager" roles=["admin", "system_manager"]/]
            [@navigationLeafNode path="/admin/user-action/" icon="trophy" nameKey="user-actions" roles=["admin", "user_action_manager"] children=["/admin/user-action/"]/]
            [@navigationLeafNode path="/admin/webhook/" icon="feed" nameKey="webhooks" roles=["admin", "webhook_manager"] children=["/admin/webhook/"]/]
          [/@navigationNode]

          [#-- Reports --]
          [@navigationNode icon="reports" nameKey="reports"
                          roles=["admin", "report_viewer"]
                          children=["/admin/report/"]
                          mobile=mobile]
            [@navigationLeafNode path="/admin/report/login/" icon="sign-in" nameKey="login"/]
            [@navigationLeafNode path="/admin/report/registration/" icon="area-chart" nameKey="registration"/]
            [@navigationLeafNode path="/admin/report/daily-active-user/" icon="bar-chart" nameKey="daily-active-user"/]
            [@navigationLeafNode path="/admin/report/monthly-active-user/" icon="line-chart" nameKey="monthly-active-user"/]
            [@navigationLeafNode path="/admin/report/totals/" icon="tasks" nameKey="totals"/]
          [/@navigationNode]

          [#-- System --]
          [@navigationNode icon="system" nameKey="system"
                          [#-- About panel does not require any particular role, so always show the System menu --]
                          roles=[]
                          children=["/admin/system/"]
                          mobile=mobile]
            [@navigationLeafNode path="/admin/system/audit-log/" icon="eye" nameKey="audit-log" roles=["admin", "audit_log_viewer"]/]
            [@navigationLeafNode path="/admin/system/token-exchange-log/" icon="eye" nameKey="token-exchange-log" roles=["admin", "token_exchange_log_viewer"]/]
            [@navigationLeafNode path="/admin/system/event-log/" icon="exclamation-triangle" nameKey="event-log" roles=["admin", "event_log_viewer"]/]
            [@navigationLeafNode path="/admin/system/webhook-event-log/" icon="rss" nameKey="webhook-event-log" roles=["admin", "webhook_event_log_viewer"] children=["/admin/system/webhook-event-log/"]/]
            [@navigationLeafNode path="/admin/system/login-record/" icon="sign-in" nameKey="login-records" roles=["admin", "system_manager"]/]
            [@navigationLeafNode path="/admin/system/log/" icon="file-o" nameKey="system-logs" roles=["admin", "system_manager"]/]
            [#if searchEngineType == "elasticsearch"]
              [@navigationLeafNode path="/admin/system/reindex/" icon="wrench" nameKey="reindex" roles=["admin", "system_manager"]/]
            [/#if]
            [#if runtimeMode != "Production"]
              [@navigationLeafNode path="/admin/system/reset/" icon="exclamation" nameKey="reset" roles=["admin"] additionalIconClass="orange-text"/]
            [/#if]
            [@navigationLeafNode path="/admin/system/about/" icon="question-circle" nameKey="about" /]
           [/@navigationNode]

          [#-- Plan & Features --]
          [@navigationButton path="/admin/reactor/" icon="reactor" nameKey="reactor" children=["/admin/reactor/"] roles=["admin", "reactor_manager"]/]

          [#-- Help --]
          [@navigationNode icon="circle-questionmark" nameKey="help"
                          [#-- Help panel does not require any particular role, so always show the Help menu --]
                          roles=[]
                          children=["/admin/help/"]
                          mobile=mobile]
            [@navigationLeafNode path="/admin/help/get-started/" nameKey="get-started" roles=[]/]
            [@navigationLeafNode path="/admin/help/documentation/" nameKey="documentation" roles=[]/]
           [/@navigationNode]
        </ul>
      </li>

      [#if showAnnouncement!false]
      <li id="announcement" class="-mx-6 mt-auto">
        <div class="rounded-md bg-sky-50 border border-sky-200 p-4 mx-6">
          <div class="flex justify-between">
            <div>
              <svg class="h-5 w-5 -mx-1.5 -my-1.5" viewBox="0 0 16 16" fill="currentColor" data-slot="icon" aria-hidden="true">
                <use xlink:href="/assets/icons/sidebar-navigation.svg#info" />
              </svg>
            </div>
            <div class="ml-4">
              <p class="text-xs font-medium slate-700">${function.message('license-cta-content')}</p>
              <a href="/admin/reactor/"><p class="text-xs font-medium text-indigo-500">${function.message('license-cta-button')}</p></a>
            </div>
            <div class="ml-auto">
              <div class="-mx-1.5 -my-1.5 announcement-container">
                <a href="/ajax/announcement/license-cta/dismiss"
                   id="dismiss-license-cta"
                   class="inline-flex rounded-md bg-sky-50 p-[0.5] text-sky-500 hover:bg-sky-100 focus:ring-2 focus:ring-sky-600 focus:ring-offset-2 focus:ring-offset-sky-50 focus:outline-hidden size-"
                   title="Dismiss" data-ajax-view="true" data-ajax-wide-dialog="true">
                  <span class="sr-only">Dismiss</span>
                  <svg aria-hidden="true" class="size-5 pointer-events-none" data-slot="icon" fill="currentColor" viewBox="0 0 20 20">
                    <path d="M6.28 5.22a.75.75 0 0 0-1.06 1.06L8.94 10l-3.72 3.72a.75.75 0 1 0 1.06 1.06L10 11.06l3.72 3.72a.75.75 0 1 0 1.06-1.06L11.06 10l3.72-3.72a.75.75 0 0 0-1.06-1.06L10 8.94 6.28 5.22Z"></path>
                  </svg>
                </a>
              </div>
            </div>
          </div>
        </div>
      </li>
      [/#if]

      <li class="lg:hidden">
          <a href="/admin/logout"
             class="group -ml-6 mr-2 flex items-center gap-x-3 rounded-r-full py-2 pl-6 pr-4 text-sm/6 text-slate-700 hover:bg-slate-200 hover:text-slate-900">
              <div class="group text-slate-500">
                [@helpers.icon fileName="sidebar-navigation" path="/assets/icons/" sprite="logout"/]
              </div>
              Logout
          </a>
      </li>
    </ul>
  </nav>

  [#-- Footer Copyright and version --]
  <div class="flex items-center gap-x-4 py-3 text-sm/6 border-t-1 border-slate-200 -mx-6 px-6 bottom-0">
    <div class="flex-auto">
      <div class="flex flex-col gap-1">
        <p class="text-sm/6 text-slate-500">&copy; FusionAuth <span class="footer-copyright-year">${.now?string["yyyy"]}</span></p>
        <p class="text-sm/6 text-slate-500 footer-version">Version [#if version.isPreRelease()]${version.toString()?substring(0, version.toString()?index_of("-"))}[#else]${version}[/#if]</p>
      </div>
    </div>
  </div>
</div>
[/#macro]

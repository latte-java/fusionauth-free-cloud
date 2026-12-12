[#ftl/]
[#setting url_escaping_charset='UTF-8'/]
[#-- @ftlvariable name="actions" type="java.util.List<io.fusionauth.domain.UserActionLog>" --]
[#-- @ftlvariable name="actionsAvailable" type="boolean" --]
[#-- @ftlvariable name="application" type="io.fusionauth.domain.Application" --]
[#-- @ftlvariable name="availableTwoFactorMethods" type="java.util.List<java.lang.String>" --]
[#-- @ftlvariable name="families" type="java.util.List<io.fusionauth.domain.Family>" --]
[#-- @ftlvariable name="groups" type="java.util.List<io.fusionauth.domain.Group>" --]
[#-- @ftlvariable name="hasEntityGrants" type="boolean" --]
[#-- @ftlvariable name="hasUnverifiedIdentity" type="boolean" --]
[#-- @ftlvariable name="hasVerifiableIdentity" type="boolean" --]
[#-- @ftlvariable name="multiFactorAvailable" type="boolean" --]
[#-- @ftlvariable name="refreshTokens" type="java.util.List<io.fusionauth.domain.jwt.RefreshToken>" --]
[#-- @ftlvariable name="registrationsAvailable" type="boolean" --]
[#-- @ftlvariable name="tenant" type="io.fusionauth.domain.Tenant" --]
[#-- @ftlvariable name="user" type="io.fusionauth.domain.User" --]

[#import "../../_utils/dialog.ftl" as dialog/]
[#import "../../_utils/helpers.ftl" as helpers/]
[#import "../../_layouts/admin.ftl" as layout/]
[#import "../../_utils/message.ftl" as message /]
[#import "../../_utils/panel.ftl" as panel/]
[#import "../../_utils/properties.ftl" as properties/]
[#import "_macros.ftl" as userMacros/]
[#import "../../_utils/form.ftl" as form /]
[#import "../../_components/functions.ftl" as functions /]
[#import "../../_components/controls.ftl" as controls /]
[#import "../_macros.ftl" as adminMacros /]
[#import "../../_utils/wrappers.ftl" as wrappers /]
[#import "../../_utils/admin-button.ftl" as button /]

[#assign canDelete = functions.has_one_role("admin", "user_deleter")/]
[#assign canVerifyIdentity = functions.has_one_role("admin", "user_manager")/]
[#assign readOnly = !(functions.has_one_role("admin", "user_manager", "user_support_manager"))/]

[@layout.html]
  [@layout.head]
  <script src="${request.contextPath}/js/qrcode-min-1.0.js"></script>
  <script src="${request.contextPath}/js/WebAuthnHelper.js?version=${version}"></script>
  <script type="module" id="user-manage-script" src="${request.contextPath}/js/entrypoints/admin/user/manage.js?version=${version}" data-user-id="${user.id}"></script>

  [/@layout.head]
  [@layout.body]
    [@layout.pageHeader descKey="{description}page-user-manage" titleKey="page-title" breadcrumbs={"/admin/user/": "users", "/admin/user/manage/${user.id}?tenantId=${user.tenantId}": "manage"}]
      [#if !readOnly]
        [#assign buttonTextKey = (user.id == ftlCurrentUser.id)?then("edit-profile", "edit")/]
        [@form.splitButton href="${request.contextPath}/admin/user/edit/${user.id}?tenantId=${user.tenantId}" name="edit" label=message.inline(buttonTextKey) variant="secondary" ]
          <div class="py-1">
          [@form.splitButtonLink id="add-user-comment" href="${request.contextPath}/ajax/user/comment/${user.id}" labelKey="comment-user" dataAttributes={"ajax-form": "true"} grouped=true/]

            [#if actionsAvailable]
              [@form.splitButtonLink id="add-user-action" href="${request.contextPath}/ajax/user/action/${user.id}" labelKey="action-user" dataAttributes={"ajax-form": "true", "ajax-wide-dialog": "true"} grouped=true/]
            [/#if]

            [#if user.active]
              [#if user.id != ftlCurrentUser.id]
                [@form.splitButtonLink id="deactivate-user" href="${request.contextPath}/ajax/user/deactivate/${user.id}" labelKey="lock-account" dataAttributes={"ajax-form": "true"} grouped=true/]
              [/#if]
            [#else]
              [@form.splitButtonLink id="reactivate-user" href="${request.contextPath}/ajax/user/reactivate/${user.id}" labelKey="unlock-account" dataAttributes={"ajax-form": "true"} grouped=true/]
            [/#if]
            [#if (tenant.emailConfiguration.forgotPasswordEmailTemplateId?? && user.email??) || (tenant.phoneConfiguration.forgotPasswordTemplateId?? && user.phoneNumber??)]
              [@form.splitButtonLink id="send-password-reset" href="${request.contextPath}/ajax/user/send-password-reset/${user.id}" labelKey="send-password-reset" dataAttributes={"ajax-form": "true"} grouped=true/]
            [/#if]
            [#if hasVerifiableIdentity]
              [@form.splitButtonLink id="resend-identity-verification" href="${request.contextPath}/ajax/user/resend-identity-verification/${user.id}" labelKey="resend-identity-verification" dataAttributes={"ajax-form": "true"} grouped=true/]
            [/#if]
            [#if hasUnverifiedIdentity && canVerifyIdentity]
              [@form.splitButtonLink id="verify-identity" href="${request.contextPath}/ajax/user/verify-identity/${user.id}" labelKey="verify-identity" dataAttributes={"ajax-form": "true"} grouped=true/]
            [/#if]
            [#-- Only show require-password-change if the user has a password set. Use the passwordLastUpdateInstant as a proxy. --]
            [#if user.passwordLastUpdateInstant??]
              [@form.splitButtonLink id="require-password-change" href="${request.contextPath}/ajax/user/require-password-change/${user.id}?tenantId=${user.tenantId}" labelKey="require-password-change" dataAttributes={"ajax-form": "true"} grouped=true/]
            [/#if]
            [#if refreshTokens?has_content]
              [@form.splitButtonLink id="delete-all-sessions" href="${request.contextPath}/ajax/user/refresh-token/delete?userId=${user.id}&tenantId=${user.tenantId}" labelKey="delete-all-sessions" dataAttributes={"ajax-form": "true"} grouped=true/]
            [/#if]
          </div>
          [#if user.id != ftlCurrentUser.id && canDelete]
            [@form.splitButtonLink id="delete-user" href="${request.contextPath}/admin/user/delete/${user.id}?tenantId=${user.tenantId}" labelKey="delete" /]
          [/#if]
        [/@form.splitButton]
      [/#if]
    [/@layout.pageHeader]

    [@layout.main]
      [#if user.breachedPasswordStatus?? && user.breachedPasswordStatus != "None"]
      <div class="row">
        <div class="col-xs">
          [@message.alert message=message.inline('[Breached' + user.breachedPasswordStatus + ']') type="warning" icon="exclamation-triangle" includeDismissButton=false/]
        </div>
      </div>
      [/#if]

      [#assign panelColor = user.active?then('blue', 'red')/]
      [#if user.breachedPasswordStatus?? && user.breachedPasswordStatus != "None"]
        [#assign panelColor = 'orange'/]
      [/#if]

      [@panel.contentContainer accent=user.active?then("", "red")]

        [@userMacros.details user=user /]

        [@controls.tabsPanel id="manage-user"
          keys=[
            "registrations",
            "multi-factor",
            "passkeys",
            "families",
            "user-links",
            "groups",
            "entity-grants",
            "recent-logins",
            "consent",
            "sessions",
            "current-actions",
            "user-history",
            "user-data",
            "raw-user"
        ] ; key ]
          [#if key == "registrations"]
            <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">[@message.print key="{description}tab-registrations"/]</p></div>
            [@userMacros.registrationsTable readOnly=readOnly/]
          [#elseif key == "multi-factor"]
            <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">[@message.print key="{description}tab-multi-factor"/]</p></div>
            [@userMacros.multiFactorTable readOnly=readOnly/]
          [#elseif key == "passkeys"]
            <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">[@message.print key="{description}tab-passkeys"/]</p></div>
            [@userMacros.webauthnTable readOnly=readOnly/]
          [#elseif key == "families"]
            <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">[@message.print key="{description}tab-families"/]</p></div>
            [@userMacros.familiesTable/]
          [#elseif key == "user-links"]
            <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">[@message.print key="{description}tab-user-links"/]</p></div>
            [@userMacros.userLinksTable/]
          [#elseif key == "groups"]
            <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">[@message.print key="{description}tab-groups"/]</p></div>
            [@userMacros.membershipsTable/]
          [#elseif key == "entity-grants"]
            <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">[@message.print key="{description}tab-entity-grants"/] [@button.inlineLink href="/admin/entity/"][@message.print key="add-more"/] [@message.print key="{description}tab-entity-grants-suffix"/][/@button.inlineLink]</p></div>
            [@userMacros.entityTable readOnly=readOnly/]
          [#elseif key == "recent-logins"]
            <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">[@message.print key="{description}tab-recent-logins"/]</p></div>
            <div id="user-last-logins">
              [#include "*/ajax/user/recent-logins.ftl"/]
            </div>
          [#elseif key == "consent"]
            <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">[@message.print key="{description}tab-consent"/]</p></div>
            [@userMacros.consentTable/]
          [#elseif key == "sessions"]
            <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">[@message.print key="{description}tab-sessions"/]</p></div>
            [@userMacros.session readOnly=readOnly/]
          [#elseif key == "current-actions"]
            <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">[@message.print key="{description}tab-current-actions"/]</p></div>
            [@userMacros.currentActionsTable/]
          [#elseif key == "user-history"]
            <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">[@message.print key="{description}tab-user-history"/]</p></div>
            [@userMacros.historyTable/]
          [#elseif key == "user-data"]
            <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">[@message.print key="{description}tab-user-data"/]</p></div>
            [@userMacros.data/]
          [#elseif key == "raw-user"]
            <div class="pb-3 mb-3 border-b border-slate-200"><p class="text-sm text-slate-500 font-normal">[@message.print key="{description}raw-user"/]</p></div>
            <fieldset class="min-w-0 overflow-hidden">
              [@controls.formattedText]${functions.stringify(user)}[/@controls.formattedText]
            </fieldset>
          [/#if]
        [/@controls.tabsPanel]

      [/@panel.contentContainer]

      <div id="error-dialog" class="prime-dialog hidden">
        [@dialog.basic titleKey="error" includeFooter=true]
          <p>
            [@message.print key="[AJAXError]"/]
          </p>
        [/@dialog.basic]
      </div>
    [/@layout.main]
  [/@layout.body]
[/@layout.html]

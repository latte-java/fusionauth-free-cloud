[#setting url_escaping_charset="UTF-8"]
[#-- The link carries the login request the person started from, so FusionAuth returns them to the app logged in once
     the password is set. FusionAuth passes that request in as state when forgot password starts on its login page. --]
[#assign url = "${tenant.issuer}/password/change/${changePasswordId}?client_id=${(application.oauthConfiguration.clientId)!''}&tenantId=${user.tenantId}"/]
[#list state!{} as key, value][#if key != "tenantId" && key != "client_id" && value??][#assign url = url + "&" + key?url + "=" + value?url/][/#if][/#list]
Someone asked to reset the password for your FusionAuth Free Cloud account. Open this link to choose a new one:
${url}

If that wasn't you, you can ignore this email. Your password will not change.

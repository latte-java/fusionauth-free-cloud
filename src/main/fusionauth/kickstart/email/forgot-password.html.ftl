[#setting url_escaping_charset="UTF-8"]
[#-- Kickstart strips backslash escapes from the files it includes, so none are used in this file. --]
[#-- The link carries the login request the person started from, so FusionAuth returns them to the app logged in once
     the password is set. FusionAuth passes that request in as state when forgot password starts on its login page. --]
[#assign url = "${tenant.issuer}/password/change/${changePasswordId}?client_id=${(application.oauthConfiguration.clientId)!''}&tenantId=${user.tenantId}"/]
[#list state!{} as key, value][#if key != "tenantId" && key != "client_id" && value??][#assign url = url + "&" + key?url + "=" + value?url/][/#if][/#list]
[#-- The fallback link shows a shortened address so it stays on one line. The href is the full link. --]
[#assign shown = url?replace("https://", "")?replace("http://", "")/]
[#if shown?length > 48][#assign shown = shown[0..47] + "…"/][/#if]
[#-- The colors and type match the login theme in theme/stylesheet.css: the dark indigo branding panel, the indigo
     button, the orange links, and the rule above the secondary text. Email clients need them inline. The wordmark is
     text, because an image would have to be loaded from a public address. --]
[#assign font = "-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,Helvetica,Arial,sans-serif"/]
<!DOCTYPE html>
<html lang="en" xmlns="http://www.w3.org/1999/xhtml">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta http-equiv="X-UA-Compatible" content="IE=edge">
  <meta name="color-scheme" content="light">
  <title>Reset your FusionAuth Free Cloud password</title>
</head>
<body style="margin:0; padding:0; background-color:#f1f5f9;">
  <div style="display:none; max-height:0; overflow:hidden;">Choose a new password for your FusionAuth Free Cloud account.</div>
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="background-color:#f1f5f9;">
    <tr>
      <td align="center" style="padding:40px 12px;">
        <table role="presentation" width="560" cellpadding="0" cellspacing="0" border="0" style="width:560px; max-width:560px;">

          <tr>
            <td bgcolor="#1e1b4b" style="background-color:#1e1b4b; background-image:linear-gradient(226deg,#5b21b6,#3730a3 30%,#15203a 70%,#0f172a); border-radius:6px 6px 0 0; padding:32px 40px;">
              <p style="margin:0 0 12px 0; font-family:${font}; font-size:24px; font-weight:600; letter-spacing:-0.01em; line-height:1.2; color:#ffffff;">Fusion<span style="color:#f97316;">Auth</span></p>
              <table role="presentation" cellpadding="0" cellspacing="0" border="0">
                <tr>
                  <td style="background-color:#312e81; border:1px solid #4f46e5; border-radius:999px; padding:5px 14px; font-family:${font}; font-size:11px; font-weight:700; letter-spacing:0.08em; line-height:1.2; color:#ffffff;">FUSIONAUTH FREE CLOUD</td>
                </tr>
              </table>
            </td>
          </tr>

          <tr>
            <td style="background-color:#ffffff; border-radius:0 0 6px 6px; padding:36px 40px 32px 40px; font-family:${font}; color:#334155; font-size:15px; line-height:1.6;">
              <h1 style="margin:0 0 20px 0; font-family:${font}; font-size:26px; font-weight:400; line-height:1.25; color:#334155;">Reset your password</h1>
              <p style="margin:0 0 28px 0;">Someone asked to reset the password for your FusionAuth Free Cloud account. Use the button below to choose a new one.</p>
              <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
                <tr>
                  <td align="center" bgcolor="#4f46e5" style="border-radius:4px;">
                    <a href="${url}" target="_blank" style="display:block; padding:12px 28px; font-family:${font}; font-size:15px; font-weight:600; line-height:1.4; color:#ffffff; text-decoration:none; border-radius:4px;">Reset password</a>
                  </td>
                </tr>
              </table>
              <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
                <tr>
                  <td style="border-bottom:1px solid #e2e8f0; height:28px; line-height:28px; font-size:0;">&nbsp;</td>
                </tr>
                <tr>
                  <td style="height:28px; line-height:28px; font-size:0;">&nbsp;</td>
                </tr>
              </table>
              <p style="margin:0 0 8px 0; font-size:14px; line-height:1.5;">If the button doesn't work, use this link: <a href="${url}" target="_blank" style="color:#f97316; text-decoration:none;">${shown}</a></p>
              <p style="margin:0; font-size:14px; line-height:1.5; color:#64748b;">If that wasn't you, you can ignore this email. Your password will not change.</p>
            </td>
          </tr>

          <tr>
            <td align="center" style="padding:20px 0 0 0; font-family:${font}; color:#94a3b8; font-size:12px; line-height:1.5;">
              FusionAuth Free Cloud &middot; fusionauth-free.cloud
            </td>
          </tr>

        </table>
      </td>
    </tr>
  </table>
</body>
</html>

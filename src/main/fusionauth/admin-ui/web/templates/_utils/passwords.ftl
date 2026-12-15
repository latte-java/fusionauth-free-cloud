[#ftl/]
[#import "message.ftl" as message/]

[#macro rules passwordValidationRules tenantId]
<div class="text-rose-900 text-xs" id="password-rules-${tenantId}">
  [@message.print "password-rules"/]
  <ul class="list-disc list-inside ml-3 mt-1">
    <li>[@message.print key="password-length" values=[passwordValidationRules.minLength, passwordValidationRules.maxLength]/]</li>
    [#if passwordValidationRules.requireMixedCase]
      <li>[@message.print "password-mixedCase"/]</li>
    [/#if]
    [#if passwordValidationRules.requireNonAlpha]
      <li>[@message.print "password-nonAlpha"/]</li>
    [/#if]
    [#if passwordValidationRules.requireNumber]
      <li>[@message.print "password-requireNumber"/]</li>
    [/#if]
    [#if passwordValidationRules.rememberPreviousPasswords.enabled]
      <li>[@message.print key="password-previously-used" values=[passwordValidationRules.rememberPreviousPasswords.count]/]</li>
    [/#if]
    [#if passwordValidationRules.disallowUserLoginId]
      <li>[@message.print "password-containsLogin"/]</li>
    [/#if]
  </ul>
</div>
[/#macro]
@import org.lattejava.fafc.error.Error
@import org.lattejava.fafc.error.Errors
@import org.lattejava.fafc.model.HomeView
@import org.lattejava.fafc.model.User
@import org.lattejava.fafc.service.validation.OrganizationValidator
@import java.util.List
@param User viewer
@param String name = ""
@param String cloudId = ""
@param Errors errors = new Errors()

<%-- The box around a field. It turns red when the field has an error. --%>
!{String inputBox = "bg-white flex items-center outline-1 -outline-offset-1 rounded w-full focus-within:outline-2 focus-within:-outline-offset-2";}
!{String inputError = "outline-red-600";}
!{String inputOK = "outline-gray-900/50 focus-within:outline-indigo-600";}
!{List<Error> nameErrors = errors.fieldErrors.getOrDefault("name", List.of());}
!{List<Error> cloudIdErrors = errors.fieldErrors.getOrDefault("cloudId", List.of());}

@template.layout.split(pageTitle="Create your organization", title="Create your organization", step=2,
content=@`
  @for(Error error : errors.generalErrors)
    <p class="bg-red-50 border border-red-200 mb-6 px-4 py-3 rounded text-red-800 text-sm" role="alert">${error.message()}</p>
  @endfor

  <form method="post" action="/account/organizations/new">
    <div class="space-y-4">
      <div>
        <label for="name" class="block font-medium mb-1 text-gray-900 text-xs">Organization name <span class="text-red-600">*</span></label>
        <div class="${inputBox} ${nameErrors.isEmpty() ? inputOK : inputError}">
          <input type="text" class="flex-1 min-h-10 min-w-0 outline-hidden px-3 py-1.5 text-gray-900 text-sm/6 placeholder:text-gray-900/50" id="name" name="name" value="${name}" maxlength="${OrganizationValidator.NAME_MAX_LENGTH}" required autofocus autocomplete="organization" placeholder="Acme, Inc." aria-invalid="${!nameErrors.isEmpty()}">
        </div>
        @for(Error error : nameErrors)
          <p class="mt-1.5 text-red-600 text-xs" data-field-error>${error.message()}</p>
        @endfor
      </div>

      <div>
        <label for="cloud_id" class="block font-medium mb-1 text-gray-900 text-xs">Host name <span class="text-red-600">*</span></label>
        <div class="${inputBox} ${cloudIdErrors.isEmpty() ? inputOK : inputError}">
          <input type="text" class="flex-1 min-h-10 min-w-0 outline-hidden px-3 py-1.5 text-gray-900 text-sm/6 placeholder:text-gray-900/50" id="cloud_id" name="cloud_id" value="${cloudId}" data-fill-from="name" maxlength="${OrganizationValidator.CLOUD_ID_MAX_LENGTH}" required autocapitalize="none" autocomplete="off" autocorrect="off" spellcheck="false" placeholder="acme" aria-invalid="${!cloudIdErrors.isEmpty()}">
          <span class="flex-none pr-3 select-none text-[0.875rem] text-gray-500 whitespace-nowrap">.${HomeView.DOMAIN}</span>
        </div>
        @for(Error error : cloudIdErrors)
          <p class="mt-1.5 text-red-600 text-xs" data-field-error>${error.message()}</p>
        @endfor
      </div>

      <div class="bg-gray-50 border border-gray-200 px-4 py-3 rounded text-[0.8125rem]/5">
        <p>The host name becomes the address of your FusionAuth instance. It must meet the following requirements:</p>
        <ul class="list-disc mt-2 pl-4.5 [&>li+li]:mt-1">
          <li>Between ${OrganizationValidator.CLOUD_ID_MIN_LENGTH} and ${OrganizationValidator.CLOUD_ID_MAX_LENGTH} characters in length</li>
          <li>Lowercase letters, numbers, and hyphens only</li>
          <li>Starts with a letter and ends with a letter or number</li>
        </ul>
      </div>
    </div>

    <div class="mt-6">
      <button class="bg-indigo-600 duration-150 font-semibold h-11 rounded text-sm text-white transition-colors w-full focus-visible:outline-2 focus-visible:outline-indigo-600/30 focus-visible:outline-offset-2 hover:bg-indigo-700">Create my instance</button>
    </div>
  </form>
  <script src="/static/js/HostNameFill-0.1.0.js"></script>

  <hr class="border-gray-200 my-7 w-full">
  <div class="space-y-2 text-sm [&_a]:text-highlight [&_a]:hover:text-orange-700 [&_a]:hover:underline [&_b]:font-medium">
    <p>Signed in as <b>${viewer.email()}</b></p>
    <p><a href="/logout">Log out</a></p>
  </div>
`)

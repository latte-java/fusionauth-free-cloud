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

!{List<Error> nameErrors = errors.fieldErrors.getOrDefault("name", List.of());}
!{List<Error> cloudIdErrors = errors.fieldErrors.getOrDefault("cloudId", List.of());}
!{String fieldClass = "border-gray-300 focus-within:border-indigo-500 focus-within:ring-indigo-500";}
!{String fieldErrorClass = "border-red-500 focus-within:border-red-500 focus-within:ring-red-500";}

@template.layout.card(pageTitle="Create your organization",
content=@`
  <h1 class="font-normal mb-3 text-3xl text-center">Create your organization</h1>
  <p class="mb-10 text-center text-sm text-gray-500">Signed in as <span class="text-gray-700 font-medium">${viewer.email()}</span></p>

  <form method="post" action="/account/organizations/new" class="grid grid-cols-1 gap-y-7">
    @for(Error error : errors.generalErrors)
      <p class="field-error">${error.message()}</p>
    @endfor

    <div class="border ring-1 ring-transparent focus:outline-none focus-within:border bg-white flex-col items-start justify-between relative rounded shadow-sm w-full ${nameErrors.isEmpty() ? fieldClass : fieldErrorClass}">
      <label for="name" class="inline-block font-medium leading-none text-sm relative bg-white left-2 px-1 mr-8 mb-1 -top-3 text-gray-700">Organization name*</label>
      <input type="text" id="name" name="name" value="${name}" maxlength="${OrganizationValidator.NAME_MAX_LENGTH}" required autofocus class="appearance-none relative bg-transparent block border-none -top-2 px-3 pt-0 pb-0 w-full focus:border-0 focus:outline-none focus:ring-0 placeholder:text-gray-400 sm:text-sm" autocomplete="organization" placeholder="Acme, Inc." aria-invalid="${!nameErrors.isEmpty()}">
    </div>
    @for(Error error : nameErrors)
      <p class="field-error">${error.message()}</p>
    @endfor

    <div class="border ring-1 ring-transparent focus:outline-none focus-within:border bg-white flex-col items-start justify-between relative rounded shadow-sm w-full ${cloudIdErrors.isEmpty() ? fieldClass : fieldErrorClass}">
      <label for="cloud_id" class="inline-block font-medium leading-none text-sm relative bg-white left-2 px-1 mr-8 mb-1 -top-3 text-gray-700">Cloud id*</label>
      <div class="cloud-id-row">
        <input type="text" id="cloud_id" name="cloud_id" value="${cloudId}" maxlength="${OrganizationValidator.CLOUD_ID_MAX_LENGTH}" required class="appearance-none relative bg-transparent block border-none px-3 pt-0 pb-0 w-full focus:border-0 focus:outline-none focus:ring-0 placeholder:text-gray-400 sm:text-sm pr-0" autocapitalize="none" autocomplete="off" autocorrect="off" spellcheck="false" placeholder="acme" aria-invalid="${!cloudIdErrors.isEmpty()}">
        <span class="cloud-id-suffix">.${HomeView.DOMAIN}</span>
      </div>
    </div>
    @for(Error error : cloudIdErrors)
      <p class="field-error">${error.message()}</p>
    @endfor

    <div class="bg-gray-50 border border-gray-300 p-4 rounded-md">
      <p class="mb-4 text-sm">The cloud id becomes the address of your FusionAuth instance. It must meet the following requirements:</p>
      <ul>
        <li class="flex items-start mb-2">
          <i class="far fa-fw fa-circle-small -mt-1 text-gray-700 text-xl"></i>
          <span class="pl-2 text-sm w-full">Between ${OrganizationValidator.CLOUD_ID_MIN_LENGTH} and ${OrganizationValidator.CLOUD_ID_MAX_LENGTH} characters in length</span>
        </li>
        <li class="flex items-start mb-2">
          <i class="far fa-fw fa-circle-small -mt-1 text-gray-700 text-xl"></i>
          <span class="pl-2 text-sm w-full">Lowercase letters, numbers, and hyphens only</span>
        </li>
        <li class="flex items-start">
          <i class="far fa-fw fa-circle-small -mt-1 text-gray-700 text-xl"></i>
          <span class="pl-2 text-sm w-full">Starts with a letter and ends with a letter or number</span>
        </li>
      </ul>
    </div>

    <button class="bg-orange-600 border-orange-600 text-white hover:bg-orange-700 hover:text-white align-top border duration-200 inline-flex font-semibold items-center justify-center rounded px-4 py-3 transition focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500">
      Create my instance
    </button>
  </form>

  <p class="mt-7 text-center">
    <a class="text-orange-500 hover:text-orange-700" href="/logout"><i class="far fa-arrow-left"></i>&nbsp; Log out</a>
  </p>
`)

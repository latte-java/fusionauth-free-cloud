@import org.lattejava.fafc.model.User
@param User viewer
@param String host
@param String pageTitle
@param String activeNav = "home"
@param gg.jte.Content content

<!DOCTYPE html>
<html lang="en" class="h-full">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, shrink-to-fit=no">
  <title>${pageTitle} - FusionAuth Free Cloud</title>
  <meta name="robots" content="noindex">
  <link rel="icon" type="image/png" sizes="32x32" href="/static/images/favicon-32x32.png">
  <link rel="stylesheet" href="/static/css/app.css">
  <script src="/static/js/ConfirmSubmit-0.1.0.js"></script>
  <script src="/static/js/CopyButton-0.1.0.js"></script>
  <script src="/static/js/Navigation-0.1.0.js"></script>
</head>
<body class="bg-background h-full text-gray-700">
<aside id="nav" class="absolute bg-white duration-500 h-0 left-0 overflow-hidden transition-[height] w-full z-30 lg:block lg:fixed lg:h-full lg:shadow-aside lg:top-0 lg:w-[270px]">
  <img src="/static/images/logo-account-gray.svg" alt="FusionAuth Account" class="hidden lg:block lg:mx-auto lg:mt-6 lg:mb-10 lg:w-[180px]">
  <div class="bg-gray-700 border flex font-medium h-[100px] items-center justify-center mb-6 mt-6 mx-auto rounded-full text-[2.25rem] text-white uppercase w-[100px] lg:mt-0" aria-hidden="true">${viewer.initial()}</div>
  <h2 class="mb-1 px-3 text-lg text-center truncate">${viewer.email()}</h2>
  <h3 class="mb-4 text-gray-500 text-center">${host}</h3>
  <hr class="mx-3 mb-4">
  <nav id="fa-side-nav">
    <ul class="mb-10 lg:h-[calc(100vh-350px)] lg:overflow-y-auto flex flex-col">
      <li>
        <a href="/account/" class="flex items-center mr-8 py-1 rounded-r-full text-sm hover:bg-gray-200 mb-4 pl-4 ${activeNav.equals("home") ? "bg-gray-200" : "bg-white"}">
          <i class="duration-200 fas fa-fw fa-caret-right text-lg text-transparent transition-all"></i>
          <i class="fal fa-fw fa-house text-2xl mr-3"></i>
          <span>Home</span>
        </a>
      </li>
      <li>
        <a href="#" class="flex items-center mr-8 py-1 rounded-r-full text-sm hover:bg-gray-200 mb-4 pl-4 bg-white">
          <i class="duration-200 fas fa-fw fa-caret-right text-lg text-transparent transition-all"></i>
          <i class="fal fa-fw fa-cloud text-2xl mr-3"></i>
          <span>Free Cloud</span>
        </a>
      </li>
      <li>
        <a href="#" class="flex items-center mr-8 py-1 rounded-r-full text-sm hover:bg-gray-200 mb-4 pl-4 bg-white">
          <i class="duration-200 fas fa-fw fa-caret-right text-lg text-transparent transition-all"></i>
          <i class="fal fa-fw fa-box text-2xl mr-3"></i>
          <span>Plan</span>
        </a>
      </li>
      <li>
        <a href="#" class="flex items-center mr-8 py-1 rounded-r-full text-sm hover:bg-gray-200 mb-4 pl-4 bg-white">
          <i class="duration-200 fas fa-fw fa-caret-right text-lg text-transparent transition-all"></i>
          <i class="fal fa-fw fa-user-headset text-2xl mr-3"></i>
          <span>Support</span>
        </a>
      </li>
      <li data-widget="sub-menu">
        <a href="#" class="flex items-center mr-8 py-1 rounded-r-full text-sm hover:bg-gray-200 mb-4 pl-4 bg-white" data-widget="sub-menu-button">
          <i class="duration-200 fas fa-fw fa-caret-right text-lg transition-all"></i>
          <i class="fal fa-fw fa-user text-2xl mr-3"></i>
          <span>Account</span>
        </a>
        <ul class="border-l border-gray-200 ml-7 hidden">
          <li>
            <a href="#" class="flex items-center mr-8 py-1 rounded-r-full text-sm hover:bg-gray-200 mb-2 pl-1 bg-white">
              <i class="duration-200 fas fa-fw fa-caret-right text-lg text-transparent transition-all"></i>
              <span>My Profile</span>
            </a>
          </li>
          <li>
            <a href="#" class="flex items-center mr-8 py-1 rounded-r-full text-sm hover:bg-gray-200 mb-2 pl-1 bg-white">
              <i class="duration-200 fas fa-fw fa-caret-right text-lg text-transparent transition-all"></i>
              <span>Edit</span>
            </a>
          </li>
          <li>
            <a href="#" class="flex items-center mr-8 py-1 rounded-r-full text-sm hover:bg-gray-200 mb-2 pl-1 bg-white">
              <i class="duration-200 fas fa-fw fa-caret-right text-lg text-transparent transition-all"></i>
              <span>MFA</span>
            </a>
          </li>
          <li>
            <a href="#" class="flex items-center mr-8 py-1 rounded-r-full text-sm hover:bg-gray-200 mb-2 pl-1 bg-white">
              <i class="duration-200 fas fa-fw fa-caret-right text-lg text-transparent transition-all"></i>
              <span>Passkeys</span>
            </a>
          </li>
        </ul>
      </li>
      @if(viewer.admin())
        <li>
          <a href="/account/admin/deployments/" class="flex items-center mr-8 py-1 rounded-r-full text-sm hover:bg-gray-200 mb-4 pl-4 ${activeNav.equals("deployments") ? "bg-gray-200" : "bg-white"}">
            <i class="duration-200 fas fa-fw fa-caret-right text-lg text-transparent transition-all"></i>
            <i class="fal fa-fw fa-server text-2xl mr-3"></i>
            <span>Deployments</span>
          </a>
        </li>
      @endif
      <li>
        <a href="/logout" class="flex items-center mr-8 py-1 rounded-r-full text-sm hover:bg-gray-200 mb-4 pl-4 bg-white">
          <i class="duration-200 fas fa-fw fa-caret-right text-lg text-transparent transition-all"></i>
          <i class="fal fa-fw fa-sign-out text-2xl mr-3"></i>
          <span>Logout</span>
        </a>
      </li>
    </ul>
  </nav>
  <div class="lg:bottom-0 lg:mb-3 lg:fixed lg:w-[270px]">
    <hr class="mx-3 mb-4">
    <p class="text-center text-gray-500">
      &copy; ${java.time.Year.now().getValue()} FusionAuth
    </p>
  </div>
</aside>

<main class="mt-[56px] pb-16 w-full lg:mt-0 lg:pl-[270px]">
  <header class="bg-gray-800 fixed flex items-center justify-between px-5 py-3 shadow-md top-0 w-full z-30 lg:hidden">
    <img src="/static/images/logo-account-white.svg" alt="FusionAuth Account" class="h-[35px]">
    <a href="#" id="mobile-nav-button" class="p-1 pt-2 rounded text-white" aria-label="Menu"><i class="fal fa-bars fa-fw fa-2x"></i></a>
  </header>

  <section class="p-6 lg:p-12">
    ${content}
  </section>

  <a href="#" class="align-top border duration-200 inline-flex font-semibold inline-block items-center justify-between rounded px-4 py-2 transition focus:outline-hidden focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500 bg-indigo-500 border-indigo-500 text-white hover:bg-indigo-700 hover:text-white float-right fixed bottom-0 right-0 mr-3 mb-3"><i class="fa-regular fa-circle-question"></i>&nbsp;Support</a>
</main>
</body>
</html>

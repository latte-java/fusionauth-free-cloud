@import org.lattejava.fafc.model.HomeView
@param HomeView view

@template.layout.main(viewer=view.viewer(), host=view.host(), pageTitle="Account",
content=@`
  <ul class="inline-flex items-center mb-6">
    <li class="inline-flex items-center"><a href="/account/" class="font-semibold text-indigo-500 text-sm hover:text-indigo-700">Dashboard</a></li>
  </ul>

  <!-- The Free Cloud instance -->
  <div class="bg-white rounded shadow-panel overflow-hidden relative after:absolute after:-bottom-10 after:font-awesome after:-right-4 after:text-gray-200 after:text-9xl watermark-cloud border-orange-500 border-l-10">
    <div class="panel-body px-10 py-6">
      <h2 class="flex items-center flex-wrap">
        <i class="text-3xl far fa-cloud"></i>
        <span class="ml-4 mr-4 text-xl">FusionAuth Free Cloud</span>
        <span class="status-pill">Running</span>
      </h2>

      <div class="instance-facts mt-6">
        <div>
          <p class="text-sm text-gray-500">Cloud id</p>
          <p class="mt-1 text-3xl text-gray-700">${view.cloudId()}</p>
        </div>
        <div>
          <p class="text-sm text-gray-500">Instance URL</p>
          <p class="instance-fact">
            <span class="instance-url">${view.url()}</span>
            <button type="button" class="copy-button" data-copy="${view.url()}" aria-label="Copy instance URL" title="Copy"><i class="far fa-copy"></i></button>
          </p>
        </div>
        <div>
          <p class="text-sm text-gray-500">Created</p>
          <p class="instance-fact">${view.createdDisplay()}</p>
        </div>
      </div>

      <div class="instance-actions mt-10">
        <a href="${view.url()}" target="_blank" rel="noopener" class="align-top border duration-200 inline-flex font-semibold inline-block items-center justify-between rounded px-4 py-2 transition focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500 bg-orange-600 border-orange-600 text-white hover:bg-orange-700 hover:text-white whitespace-nowrap">Go to your instance&nbsp;&nbsp;<i class="far fa-arrow-up-right-from-square"></i></a>
        @if(view.owner())
          <form method="post" action="/account/organizations/delete" data-confirm="Delete the instance ${view.host()}? Everything stored in it is deleted and cannot be recovered.">
            <button type="submit" class="delete-button align-top border duration-200 inline-flex font-semibold items-center justify-between rounded px-4 py-2 transition focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500 whitespace-nowrap">Delete instance&nbsp;&nbsp;<i class="far fa-trash"></i></button>
          </form>
        @endif
      </div>
    </div>
  </div>

  <div class="grid grid-cols-1 gap-x-6 gap-y-4 mt-6 lg:grid-cols-2 xl:gap-x-10">
    <div class="bg-white rounded shadow-panel overflow-hidden relative after:absolute after:-bottom-10 after:font-awesome after:-right-4 after:text-gray-200 after:text-9xl watermark-box border-blue-500 border-l-10">
      <div class="panel-body px-10 py-6">
        <h2 class="flex items-center"><i class="text-3xl far fa-box"></i> <span class="ml-4 text-xl">Plan</span></h2>
        <p class="mt-6 text-sm text-gray-500">Current plan</p>
        <p class="mt-1 text-3xl text-gray-700">Free Cloud</p>
        <p class="mt-10">
          <a href="#" class="align-top border duration-200 inline-flex font-semibold inline-block items-center justify-between rounded px-4 py-2 transition focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500 bg-blue-500 border-blue-500 text-white hover:bg-blue-700 hover:text-white whitespace-nowrap">Compare plans</a>
        </p>
      </div>
    </div>

    <div class="bg-white rounded shadow-panel overflow-hidden relative after:absolute after:-bottom-10 after:font-awesome after:-right-4 after:text-gray-200 after:text-9xl watermark-rocket">
      <div class="panel-body px-10 py-6">
        <h2 class="flex items-center"><i class="text-3xl far fa-rocket-launch"></i> <span class="ml-4 text-xl">Get started</span></h2>
        <ul class="checklist mt-6">
          <li class="is-done"><i class="fas fa-fw fa-circle-check"></i> <span>Create your account</span></li>
          <li class="is-done"><i class="fas fa-fw fa-circle-check"></i> <span>Choose your cloud id</span></li>
          <li><i class="far fa-fw fa-circle"></i> <span><a href="${view.url()}" target="_blank" rel="noopener" class="text-indigo-500 hover:text-indigo-700 font-semibold">Log into your instance</a></span></li>
          <li><i class="far fa-fw fa-circle"></i> <span><a href="https://fusionauth.io/docs/quickstarts/" target="_blank" rel="noopener" class="text-indigo-500 hover:text-indigo-700 font-semibold">Follow a quickstart</a> to add login to your app</span></li>
        </ul>
      </div>
    </div>
  </div>

  <div class="mt-[65.5px] mb-[45.5px]">
    <hr class="border-gray-300">
  </div>

  <div class="bg-white rounded shadow-panel">
    <header class="flex items-center justify-between px-10 py-4 rounded-tr rounded-tl bg-gray-100">
      <h3 class="font-semibold text-xl text-gray-700">Resources &amp; Tools</h3>
    </header>
    <div class="grid grid-cols-1 md:grid-cols-1 lg:grid-cols-6 xl:grid-cols-2 gap-y-0 gap-x-0">
      <div class="sm:col-span-1 md:col-span-1 lg:col-span-6 xl:col-span-1 p-11">
        <div class="mb-10">
          <h3 class="text-xl font-semibold text-gray-700">Using FusionAuth Free Cloud</h3>
          <p class="py-4 text-sm text-gray-500">
            FusionAuth Free Cloud is a managed FusionAuth instance in the cloud. There is nothing to install or run. Learn how to get the most out of your instance with the link below.
          </p>
          <span>
            <a href="https://fusionauth.io/docs/get-started/run-in-the-cloud/cloud" target="_blank" rel="noopener" class="text-indigo-500 hover:text-indigo-700 font-semibold">Running In The Cloud</a>
            <i class="text-gray-400 fa fa-circle-small text-[10px] mx-2.5"></i>
            <a href="https://fusionauth.io/docs/get-started" target="_blank" rel="noopener" class="text-indigo-500 hover:text-indigo-700 font-semibold">Documentation</a>
          </span>
        </div>
        <div class="mb-10">
          <h3 class="text-xl font-semibold text-gray-700">Download and Running FusionAuth</h3>
          <p class="py-4 text-sm text-gray-500">
            Want to run FusionAuth yourself? With a variety of technologies like Docker, Kubernetes, and Homebrew at your disposal, spinning up a FusionAuth instance could not be easier.
          </p>
          <span>
            <a href="https://fusionauth.io/download" target="_blank" rel="noopener" class="text-indigo-500 hover:text-indigo-700 font-semibold">Download</a>
          </span>
        </div>
        <div>
          <h3 class="text-xl font-semibold text-gray-700">Release Notes</h3>
          <p class="py-4 text-sm text-gray-500">
            Learn about the release cadence and features included in recent versions of FusionAuth.
          </p>
          <span>
            <a href="https://fusionauth.io/docs/release-notes" target="_blank" rel="noopener" class="text-indigo-500 hover:text-indigo-700 font-semibold">Learn More</a>
          </span>
        </div>
      </div>
      <div class="sm:col-span-1 md:col-span-1 lg:col-span-6 xl:col-span-1 p-11">
        <div class="mb-10">
          <img src="/static/images/community-support.svg" alt="FusionAuth Community" class="mb-2">
          <h3 class="text-xl font-semibold text-gray-700">Community and Support</h3>
          <p class="py-4 text-sm text-gray-500">
            Join our online community forum, an active worldwide community of developers sharing challenges and solutions every day.
          </p>
          <span>
            <a href="https://fusionauth.io/community" target="_blank" rel="noopener" class="text-indigo-500 hover:text-indigo-700 font-semibold">Join Our Community</a>
          </span>
        </div>
        <div class="mb-10">
          <img src="/static/images/quickstarts.svg" alt="FusionAuth Quickstarts" class="mb-2">
          <h3 class="text-xl font-semibold text-gray-700">Quickstarts</h3>
          <p class="py-4 text-sm text-gray-500">
            Step-by-step guides to quickly integrate FusionAuth into your application. Includes web application, mobile app, single page app and backend/API examples.
          </p>
          <span>
            <a href="https://fusionauth.io/docs/quickstarts/" target="_blank" rel="noopener" class="text-indigo-500 hover:text-indigo-700 font-semibold">Explore Quickstarts</a>
          </span>
        </div>
        <div>
          <img src="/static/images/popular-use-cases.svg" alt="FusionAuth Popular Use Cases" class="mb-2">
          <h3 class="text-xl font-semibold text-gray-700">Popular Use Cases</h3>
          <p class="py-4 text-sm text-gray-500">
            Explore our docs covering popular use cases like adding registration/login, MFA, SSO, social logins, and more.
          </p>
          <span>
            <a href="https://fusionauth.io/docs" target="_blank" rel="noopener" class="text-indigo-500 hover:text-indigo-700 font-semibold">Explore Use Cases</a>
          </span>
        </div>
      </div>
    </div>
  </div>
`)

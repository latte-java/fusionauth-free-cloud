@import org.lattejava.fafc.model.HomeView
@param HomeView view

<%-- The account home page. It has the look of the brochure page and of the FusionAuth theme: the dark brand
     background, the orange highlight, and the white cards. --%>

<%-- Classes that several elements share. Tailwind reads them from here like any other class in a template. --%>
!{String button = "bg-orange-600 border border-orange-600 duration-200 font-semibold gap-2.5 h-12 inline-flex items-center justify-center px-6 rounded shadow-lg shadow-orange-600/30 text-white transition-colors whitespace-nowrap hover:bg-orange-700 hover:border-orange-700 hover:text-white motion-reduce:transition-none";}
!{String card = "bg-white duration-200 flex flex-col p-8 rounded shadow-panel transition hover:-translate-y-1 hover:shadow-xl motion-reduce:transition-none motion-reduce:hover:translate-y-0";}
!{String cardIcon = "bg-indigo-50 flex items-center justify-center rounded shrink-0 size-12 text-[1.25rem] text-indigo-600";}
!{String cardText = "leading-[1.6] mt-2 text-[0.9375rem] text-gray-600";}
!{String cardTitle = "font-semibold text-[1.125rem] text-gray-900";}
!{String container = "max-w-7xl mx-auto w-full";}
!{String ghostButton = "bg-transparent border border-white/30 duration-200 font-semibold gap-2.5 h-12 inline-flex items-center justify-center px-6 rounded text-white transition-colors whitespace-nowrap hover:bg-white/8 hover:border-white/50 hover:text-white motion-reduce:transition-none";}
!{String kicker = "font-semibold text-[0.75rem] text-orange-600 tracking-[0.08em] uppercase";}
!{String link = "font-semibold text-indigo-500 hover:text-indigo-700";}
!{String pill = "border font-semibold gap-2 inline-flex items-center px-3.5 py-1.5 rounded-full text-[0.75rem] tracking-wider uppercase";}
!{String step = "flex gap-4 items-start pb-7 relative before:absolute before:bg-gray-200 before:bottom-0 before:left-[calc(1.25rem-1px)] before:top-10 before:w-[2px] last:pb-0 last:before:hidden";}
!{String stepDot = "flex font-semibold items-center justify-center relative rounded-full shrink-0 size-10";}
!{String stepText = "leading-[1.6] mt-0.5 text-[0.9375rem] text-gray-600";}
!{String stepTitle = "font-semibold text-[1.0625rem]";}
!{String tick = "flex gap-3 items-start py-1.5 text-[0.9375rem] text-gray-600";}

@template.layout.main(viewer=view.viewer(), host=view.host(), pageTitle="Account",
content=@`
  <!-- The instance. The negative margins take it to the edges of the page, over the padding of the layout. -->
  <div class="bg-brand bg-position-[right_-24rem_top_-27rem,0_0,0_0] bg-size-[40rem_auto,auto,auto] -mt-6 -mx-6 overflow-hidden pb-28 pt-10 px-6 text-gray-300 lg:bg-position-[right_-20rem_top_-27rem,0_0,0_0] lg:bg-size-[48rem_auto,auto,auto] lg:-mt-12 lg:-mx-12 lg:pb-36 lg:pt-14 lg:px-12">
    <div class="${container} gap-12 grid grid-cols-1 items-center xl:grid-cols-[minmax(0,3fr)_minmax(0,2fr)]">
      <div>
        <p class="flex flex-wrap gap-2.5 items-center">
          <span class="${pill} bg-white/8 border-white/16 text-white"><i class="fa fa-cloud text-highlight"></i> FusionAuth Free Cloud</span>
          <span class="${pill} bg-teal-500/15 border-teal-500/40 text-teal-100">
            <span class="flex relative size-2">
              <span class="absolute animate-ping bg-teal-500 opacity-75 rounded-full size-full motion-reduce:animate-none"></span>
              <span class="bg-teal-500 relative rounded-full size-2"></span>
            </span>
            Running
          </span>
        </p>
        <h1 class="font-semibold leading-[1.05] mt-5 text-[clamp(2.25rem,4.4vw,3.5rem)] text-white tracking-[-0.02em] [&>b]:font-semibold [&>b]:text-highlight">Your <b>FusionAuth</b> instance is live.</h1>
        <p class="leading-[1.6] max-w-136 mt-4 text-[1.125rem]">It runs at its own address, with login, registration, SSO, and MFA ready to use. Open it and add login to your app.</p>

        <div class="bg-gray-900/55 border border-white/16 flex gap-3 items-center max-w-136 mt-7 pl-4 pr-1.5 py-1.5 rounded-lg shadow-[0_0_40px_rgb(99_102_241/0.35)]">
          <i class="fa fa-lock text-teal-500" aria-hidden="true"></i>
          <span class="sr-only">Instance URL</span>
          <a href="${view.url()}" target="_blank" rel="noopener" class="duration-200 font-mono grow min-w-0 text-[1rem] text-white transition-colors wrap-anywhere hover:text-indigo-300">${view.url()}</a>
          <button type="button" class="duration-200 px-3 py-2 rounded text-gray-300 transition-colors hover:bg-white/12 hover:text-white" data-copy="${view.url()}" aria-label="Copy instance URL" title="Copy"><i class="far fa-copy"></i></button>
        </div>

        <div class="flex flex-wrap gap-3 mt-6">
          <a href="${view.adminURL()}" target="_blank" rel="noopener" class="${button}">Go to your instance <i class="fa fa-arrow-up-right-from-square"></i></a>
          <a href="https://fusionauth.io/docs/quickstarts/" target="_blank" rel="noopener" class="${ghostButton}">Follow a quickstart</a>
        </div>

        <dl class="border-t border-white/12 flex flex-wrap gap-x-12 gap-y-4 mt-9 pt-5 [&_dd]:font-semibold [&_dd]:mt-1 [&_dd]:text-[1.0625rem] [&_dd]:text-white [&_dt]:font-semibold [&_dt]:text-[0.75rem] [&_dt]:text-indigo-300 [&_dt]:tracking-wider [&_dt]:uppercase">
          <div>
            <dt>Cloud id</dt>
            <dd>${view.cloudId()}</dd>
          </div>
          <div>
            <dt>Created</dt>
            <dd>${view.createdDisplay()}</dd>
          </div>
          <div>
            <dt>Plan</dt>
            <dd>Free Cloud</dd>
          </div>
        </dl>
      </div>
      <img src="/static/images/fusionauth-io/cloud-hero.png" class="animate-float drop-shadow-[0_30px_40px_rgb(0_0_0/0.35)] hidden justify-self-center max-w-[min(100%,26rem)] xl:block motion-reduce:animate-none" alt="" width="1000" height="1010">
    </div>
  </div>

  <!-- The next steps and the plan. They sit over the bottom edge of the dark background. -->
  <div class="${container} gap-6 grid grid-cols-1 -mt-16 relative lg:-mt-20 xl:grid-cols-3">
    <section class="bg-white p-8 rounded shadow-xl xl:col-span-2" aria-labelledby="next-steps">
      <div class="flex flex-wrap gap-x-8 gap-y-4 items-end justify-between">
        <div>
          <p class="${kicker}">Next steps</p>
          <h2 id="next-steps" class="font-semibold leading-[1.15] mt-2 text-[1.75rem] text-gray-900 tracking-[-0.02em]">Add login to your app</h2>
        </div>
        <div class="w-full sm:w-56">
          <p class="flex font-semibold justify-between text-[0.8125rem] text-gray-600"><span>2 of 4 done</span><span class="text-orange-600">50%</span></p>
          <div class="bg-gray-200 h-2 mt-2 overflow-hidden rounded-full"><div class="bg-linear-to-r from-orange-500 h-full rounded-full to-orange-600 w-1/2"></div></div>
        </div>
      </div>

      <ol class="mt-8">
        <li class="${step}">
          <span class="${stepDot} bg-teal-600 text-white"><i class="fa fa-check"></i></span>
          <div class="pt-2">
            <h3 class="${stepTitle} text-gray-500">Create your account</h3>
          </div>
        </li>
        <li class="${step}">
          <span class="${stepDot} bg-teal-600 text-white"><i class="fa fa-check"></i></span>
          <div class="pt-2">
            <h3 class="${stepTitle} text-gray-500">Choose your cloud id</h3>
          </div>
        </li>
        <li class="${step}">
          <span class="${stepDot} bg-orange-600 ring-4 ring-orange-600/18 text-white">3</span>
          <div class="flex flex-wrap gap-x-6 gap-y-3 grow items-center justify-between">
            <div>
              <h3 class="${stepTitle} text-gray-900">Log into your instance</h3>
              <p class="${stepText}">Open the admin UI at <span class="font-mono text-[0.875em] text-gray-900 wrap-anywhere">${view.host()}</span>.</p>
            </div>
            <a href="${view.url()}" target="_blank" rel="noopener" class="${link} whitespace-nowrap">Open your instance <i class="fa fa-arrow-right ml-1 text-[0.8125rem]"></i></a>
          </div>
        </li>
        <li class="${step}">
          <span class="${stepDot} bg-white border-2 border-gray-300 text-gray-500">4</span>
          <div class="flex flex-wrap gap-x-6 gap-y-3 grow items-center justify-between">
            <div>
              <h3 class="${stepTitle} text-gray-900">Follow a quickstart</h3>
              <p class="${stepText}">A step-by-step guide adds login to your app.</p>
            </div>
            <a href="https://fusionauth.io/docs/quickstarts/" target="_blank" rel="noopener" class="${link} whitespace-nowrap">Explore quickstarts <i class="fa fa-arrow-right ml-1 text-[0.8125rem]"></i></a>
          </div>
        </li>
      </ol>
    </section>

    <section class="bg-white flex flex-col p-8 rounded shadow-xl" aria-labelledby="plan">
      <span class="${cardIcon}"><i class="fa fa-box"></i></span>
      <p class="${kicker} mt-5">Your plan</p>
      <h2 id="plan" class="font-semibold leading-[1.15] mt-2 text-[1.75rem] text-gray-900 tracking-[-0.02em]">Free Cloud</h2>
      <ul class="mb-6 mt-4">
        <li class="${tick}"><i class="fa fa-fw fa-circle-check mt-[0.2rem] text-teal-600"></i><span>Login, registration, SSO, and MFA</span></li>
        <li class="${tick}"><i class="fa fa-fw fa-circle-check mt-[0.2rem] text-teal-600"></i><span>Your own FusionAuth and database</span></li>
        <li class="${tick}"><i class="fa fa-fw fa-circle-check mt-[0.2rem] text-teal-600"></i><span>Your own address, served over HTTPS</span></li>
        <li class="${tick}"><i class="fa fa-fw fa-circle-check mt-[0.2rem] text-teal-600"></i><span>Free, with no credit card</span></li>
      </ul>
      <a href="#" class="border border-indigo-500 duration-200 font-semibold gap-2.5 h-11 inline-flex items-center justify-center mt-auto px-5 rounded text-indigo-600 transition-colors whitespace-nowrap hover:bg-indigo-500 hover:text-white motion-reduce:transition-none">Compare plans <i class="fa fa-arrow-right text-[0.8125rem]"></i></a>
    </section>
  </div>

  <!-- Resources -->
  <section class="${container} mt-16 lg:mt-20" aria-labelledby="resources">
    <p class="${kicker}">You are not on your own</p>
    <h2 id="resources" class="font-semibold leading-[1.15] mt-3 text-[clamp(1.75rem,3.2vw,2.25rem)] text-gray-900 tracking-[-0.02em]">Everything you need to add login to your app</h2>

    <div class="gap-6 grid grid-cols-1 mt-10 md:grid-cols-3">
      <div class="${card}">
        <img src="/static/images/quickstarts.svg" class="h-14 self-start w-auto" alt="">
        <h3 class="${cardTitle} mt-5">Quickstarts</h3>
        <p class="${cardText} mb-4">Step-by-step guides for web apps, mobile apps, single page apps, and APIs.</p>
        <a href="https://fusionauth.io/docs/quickstarts/" target="_blank" rel="noopener" class="${link} mt-auto">Explore quickstarts <i class="fa fa-arrow-right ml-1 text-[0.8125rem]"></i></a>
      </div>
      <div class="${card}">
        <img src="/static/images/popular-use-cases.svg" class="h-14 self-start w-auto" alt="">
        <h3 class="${cardTitle} mt-5">Popular use cases</h3>
        <p class="${cardText} mb-4">Docs for registration and login, MFA, SSO, social logins, and more.</p>
        <a href="https://fusionauth.io/docs" target="_blank" rel="noopener" class="${link} mt-auto">Explore use cases <i class="fa fa-arrow-right ml-1 text-[0.8125rem]"></i></a>
      </div>
      <div class="${card}">
        <img src="/static/images/community-support.svg" class="h-14 self-start w-auto" alt="">
        <h3 class="${cardTitle} mt-5">Community and support</h3>
        <p class="${cardText} mb-4">A worldwide community of developers for when you get stuck.</p>
        <a href="https://fusionauth.io/community" target="_blank" rel="noopener" class="${link} mt-auto">Join the community <i class="fa fa-arrow-right ml-1 text-[0.8125rem]"></i></a>
      </div>
    </div>

    <div class="gap-6 grid grid-cols-1 mt-6 md:grid-cols-3">
      <div class="${card}">
        <span class="${cardIcon}"><i class="fa fa-cloud"></i></span>
        <h3 class="${cardTitle} mt-5">Using Free Cloud</h3>
        <p class="${cardText} mb-4">A managed FusionAuth instance, with nothing to install or run. Learn how to get the most out of it.</p>
        <p class="flex flex-wrap gap-x-5 gap-y-1 mt-auto">
          <a href="https://fusionauth.io/docs/get-started/run-in-the-cloud/cloud" target="_blank" rel="noopener" class="${link}">Running in the cloud</a>
          <a href="https://fusionauth.io/docs/get-started" target="_blank" rel="noopener" class="${link}">Documentation</a>
        </p>
      </div>
      <div class="${card}">
        <span class="${cardIcon}"><i class="fa fa-download"></i></span>
        <h3 class="${cardTitle} mt-5">Run FusionAuth yourself</h3>
        <p class="${cardText} mb-4">Docker, Kubernetes, and Homebrew make it easy to start FusionAuth on your own machine.</p>
        <a href="https://fusionauth.io/download" target="_blank" rel="noopener" class="${link} mt-auto">Download <i class="fa fa-arrow-right ml-1 text-[0.8125rem]"></i></a>
      </div>
      <div class="${card}">
        <span class="${cardIcon}"><i class="fa fa-bullhorn"></i></span>
        <h3 class="${cardTitle} mt-5">Release notes</h3>
        <p class="${cardText} mb-4">The release cadence and the features in recent versions of FusionAuth.</p>
        <a href="https://fusionauth.io/docs/release-notes" target="_blank" rel="noopener" class="${link} mt-auto">Read the release notes <i class="fa fa-arrow-right ml-1 text-[0.8125rem]"></i></a>
      </div>
    </div>
  </section>

  @if(view.owner())
    <!-- Only an owner may repair the login of the instance. -->
    <section id="repair-login" class="${container} bg-white border border-gray-200 flex flex-wrap gap-x-8 gap-y-4 items-center justify-between mt-16 px-8 py-6 rounded" aria-labelledby="repair">
      <div>
        <h2 id="repair" class="${cardTitle}">Repair login</h2>
        <p class="${cardText} mt-1">Sets up the login with your FusionAuth Free Cloud account again, if it was changed or deleted in <span class="font-mono text-[0.875em] text-gray-900 wrap-anywhere">${view.host()}</span>. Nothing in the instance is deleted.</p>
        @if("done".equals(view.repair()))
          <p class="font-semibold mt-2 text-[0.9375rem] text-teal-700" role="status">The login was repaired.</p>
        @elseif("failed".equals(view.repair()))
          <p class="font-semibold mt-2 text-[0.9375rem] text-red-700" role="alert">The login could not be repaired. If the API key of FusionAuth Free Cloud was deleted from the instance, it cannot be repaired from here.</p>
        @endif
      </div>
      <form method="post" action="/account/deployment/repair-login">
        <button type="submit" class="border border-indigo-500 duration-200 font-semibold gap-2.5 h-11 inline-flex items-center justify-center px-5 rounded text-indigo-600 transition-colors whitespace-nowrap hover:bg-indigo-500 hover:text-white motion-reduce:transition-none">Repair login <i class="fa fa-arrow-right text-[0.8125rem]"></i></button>
      </form>
    </section>

    <!-- Only an owner may delete the instance. -->
    <section class="${container} bg-white border border-red-200 flex flex-wrap gap-x-8 gap-y-4 items-center justify-between mt-6 px-8 py-6 rounded" aria-labelledby="delete">
      <div>
        <h2 id="delete" class="${cardTitle}">Delete this instance</h2>
        <p class="${cardText} mt-1">Everything stored in <span class="font-mono text-[0.875em] text-gray-900 wrap-anywhere">${view.host()}</span> is deleted and cannot be recovered.</p>
      </div>
      <form method="post" action="/account/organizations/delete" data-confirm="Delete the instance ${view.host()}? Everything stored in it is deleted and cannot be recovered.">
        <button type="submit" class="bg-white border border-red-600 duration-200 font-semibold gap-2.5 h-11 inline-flex items-center justify-center px-5 rounded text-red-600 transition-colors whitespace-nowrap hover:bg-red-600 hover:text-white motion-reduce:transition-none">Delete instance <i class="far fa-trash"></i></button>
      </form>
    </section>
  @endif
`)

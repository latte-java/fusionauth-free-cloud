@import org.lattejava.fafc.model.Instance

<%-- The public brochure page. Anyone can see it without logging in. It has the look of the FusionAuth theme in
     src/main/fusionauth/theme. The buttons that start a visitor off lead to /register, which opens
     FusionAuth's registration page. The log in links lead to /account/, which opens its login page. --%>

<%-- Classes that several elements share. Tailwind reads them from here like any other class in a template. --%>
!{String description = "FusionAuth Free Cloud is your own hosted FusionAuth instance. It takes under a minute to get started. No servers to run, no credit card.";}
!{String button = "bg-orange-600 border border-orange-600 duration-200 font-semibold gap-2.5 items-center justify-center rounded text-white transition-colors whitespace-nowrap hover:bg-orange-700 hover:border-orange-700 motion-reduce:transition-none";}
!{String ghostButton = "bg-transparent border border-white/30 duration-200 font-semibold gap-2.5 h-12 inline-flex items-center justify-center px-6 rounded text-white transition-colors whitespace-nowrap hover:bg-white/8 hover:border-white/50 motion-reduce:transition-none";}
!{String card = "bg-white p-8 rounded shadow-panel";}
!{String cardIcon = "bg-indigo-50 flex items-center justify-center rounded size-12 text-[1.25rem] text-indigo-600";}
!{String cardText = "leading-[1.6] mt-2 text-[0.9375rem] text-gray-600";}
!{String cardTitle = "font-semibold mt-5 text-[1.125rem] text-gray-900";}
!{String code = "font-mono inline-block max-w-full text-[0.875em] text-gray-900 wrap-anywhere";}
!{String container = "max-w-6xl mx-auto px-6 w-full";}
!{String dark = "bg-brand bg-position-[right_-24rem_top_-27rem,0_0,0_0] bg-size-[40rem_auto,auto,auto] overflow-hidden text-gray-300 lg:bg-position-[right_-22rem_top_-27rem,0_0,0_0] lg:bg-size-[48rem_auto,auto,auto]";}
!{String kicker = "font-semibold text-[0.75rem] text-orange-600 tracking-[0.08em] uppercase";}
!{String navLink = "duration-200 font-medium text-[0.9375rem] text-gray-200 transition-colors hover:text-white motion-reduce:transition-none";}
!{String resourceLink = "font-semibold inline-block mt-4 text-indigo-500 hover:text-indigo-700";}
!{String section = "py-18 lg:py-26";}
!{String sectionHead = "max-w-176 mb-14 mx-auto text-center";}
!{String sectionLead = "leading-[1.6] mt-4 text-[1.0625rem] text-gray-600";}
!{String sectionTitle = "font-semibold leading-[1.15] mt-3 text-[clamp(1.75rem,3.2vw,2.5rem)] text-gray-900 tracking-[-0.02em]";}
!{String step = "relative text-center";}
!{String stepDot = "bg-white border-2 border-orange-600 flex font-semibold items-center justify-center mx-auto relative ring-4 ring-orange-600/18 rounded-full size-12 text-orange-700 z-1";}
!{String stepLine = "md:before:absolute md:before:bg-orange-600/35 md:before:h-[2px] md:before:right-1/2 md:before:top-[calc(1.5rem-1px)] md:before:w-[calc(100%+2rem)]";}
!{String stepText = "leading-[1.6] max-w-80 mt-2 mx-auto text-[0.9375rem] text-gray-600";}
!{String stepTitle = "font-semibold mt-6 text-[1.1875rem] text-gray-900";}
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, shrink-to-fit=no">
  <title>FusionAuth Free Cloud - Your own FusionAuth, free in the cloud</title>
  <meta name="description" content="${description}">
  @template.layout.open-graph(title="Your own FusionAuth, free in the cloud", description=description, path="/", image="home")
  <link rel="icon" type="image/png" sizes="32x32" href="/static/images/favicon-32x32.png">
  <link rel="stylesheet" href="/static/css/app.css">
</head>
<body class="bg-white text-base text-gray-700 [&_a]:focus-visible:outline-2 [&_a]:focus-visible:outline-indigo-300 [&_a]:focus-visible:outline-offset-2 [&_a]:focus-visible:rounded">
<a href="#content" class="absolute bg-white font-semibold left-4 px-3 py-2 text-gray-900 -top-16 z-50 focus:top-4">Skip to content</a>

<header class="absolute left-0 top-0 w-full z-20">
  <div class="${container} flex h-20 items-center justify-between">
    <a href="/" aria-label="FusionAuth Free Cloud"><img src="/static/images/fusionauth-io/logo-white-orange.svg" class="w-38" alt="FusionAuth"></a>
    <nav class="flex gap-7 items-center" aria-label="Main">
      <a href="#how-it-works" class="${navLink} hidden md:inline">How it works</a>
      <a href="#features" class="${navLink} hidden md:inline">Features</a>
      <a href="https://fusionauth.io/docs/" target="_blank" rel="noopener" class="${navLink} hidden md:inline">Docs</a>
      <a class="${navLink}" href="/account/">Log in</a>
      <a class="${button} h-9 hidden px-4 text-[0.875rem] min-[480px]:inline-flex" href="/register">Get started free</a>
    </nav>
  </div>
</header>

<main id="content">
  <section class="${dark} pb-16 pt-32 lg:pb-26 lg:pt-40">
    <div class="${container} gap-12 grid grid-cols-1 items-center lg:gap-16 lg:grid-cols-[minmax(0,6fr)_minmax(0,5fr)]">
      <div>
        <p class="bg-white/8 border border-white/16 font-semibold gap-2 inline-flex items-center px-3.5 py-1.5 rounded-full text-[0.75rem] text-white tracking-wider uppercase"><i class="fa fa-cloud text-highlight"></i> FusionAuth Free Cloud</p>
        <h1 class="font-semibold leading-[1.05] mt-5 text-[clamp(2.5rem,5.2vw,4rem)] text-white tracking-[-0.02em] [&>b]:font-semibold [&>b]:text-highlight">Your own <b>FusionAuth</b>, free in the cloud.</h1>
        <p class="leading-[1.6] max-w-136 mt-5 text-[1.1875rem] [&>b]:font-semibold [&>b]:text-white">A hosted FusionAuth instance at your own address. It takes <b>under a minute</b> to get started. No servers to run, no credit card.</p>
        <div class="flex flex-wrap gap-3 mt-8">
          <a class="${button} h-12 inline-flex px-6" href="/register">Create my free instance <i class="fa fa-arrow-right"></i></a>
          <a href="#how-it-works" class="${ghostButton}">See how it works</a>
        </div>
        <ul class="border-t border-white/12 flex flex-wrap gap-x-7 gap-y-2 mt-9 pt-5 text-[0.9375rem] [&>li]:flex [&>li]:gap-2 [&>li]:items-center [&>li>i]:text-indigo-300">
          <li><i class="fa fa-fw fa-stopwatch"></i><span>Started in under a minute</span></li>
          <li><i class="fa fa-fw fa-credit-card"></i><span>No credit card</span></li>
          <li><i class="fa fa-fw fa-server"></i><span>Nothing to install</span></li>
        </ul>
      </div>
      <img src="/static/images/fusionauth-io/cloud-hero.png" class="drop-shadow-[0_30px_40px_rgb(0_0_0/0.35)] justify-self-center max-w-[min(100%,22rem)] lg:max-w-[min(100%,30rem)]" alt="" width="1000" height="1010">
    </div>
  </section>

  <section id="how-it-works" class="${section}">
    <div class="${container}">
      <div class="${sectionHead}">
        <p class="${kicker}">How it works</p>
        <h2 class="${sectionTitle}">Get started in under a minute</h2>
        <p class="${sectionLead}">Three short steps take you from this page to your own FusionAuth instance.</p>
      </div>
      <ol class="gap-10 grid grid-cols-1 md:gap-8 md:grid-cols-3">
        <li class="${step}">
          <span class="${stepDot}">1</span>
          <h3 class="${stepTitle}">Create your account</h3>
          <p class="${stepText}">An email address and a password are all it takes.</p>
        </li>
        <li class="${step} ${stepLine}">
          <span class="${stepDot}">2</span>
          <h3 class="${stepTitle}">Choose your cloud id</h3>
          <p class="${stepText}">It becomes the address of your instance: <code class="${code}">{your-name}.${Instance.DOMAIN}</code></p>
        </li>
        <li class="${step} ${stepLine}">
          <span class="${stepDot}">3</span>
          <h3 class="${stepTitle}">Log into your instance</h3>
          <p class="${stepText}">We create the database, start FusionAuth, and set up the address while you watch.</p>
        </li>
      </ol>
      <p class="mt-14 text-[0.9375rem] text-center text-gray-600"><i class="fa fa-stopwatch mr-1.5 text-orange-600"></i>That is the whole setup. No downloads, no configuration files, no credit card.</p>
    </div>
  </section>

  <section id="features" class="${section} bg-gray-100">
    <div class="${container}">
      <div class="${sectionHead}">
        <p class="${kicker}">Why Free Cloud</p>
        <h2 class="${sectionTitle}">All of FusionAuth, with nothing to run</h2>
        <p class="${sectionLead}">FusionAuth Free Cloud is a managed FusionAuth instance in the cloud. You build your app. We run the servers.</p>
      </div>
      <div class="gap-6 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3">
        <div class="${card}">
          <span class="${cardIcon}"><i class="fa fa-shield"></i></span>
          <h3 class="${cardTitle}">Login out of the box</h3>
          <p class="${cardText}">Login, registration, SSO, and MFA are ready the moment your instance starts.</p>
        </div>
        <div class="${card}">
          <span class="${cardIcon}"><i class="fa fa-globe"></i></span>
          <h3 class="${cardTitle}">Your own address</h3>
          <p class="${cardText}">Your instance lives at <code class="${code}">{your-name}.${Instance.DOMAIN}</code>, served over HTTPS.</p>
        </div>
        <div class="${card}">
          <span class="${cardIcon}"><i class="fa fa-database"></i></span>
          <h3 class="${cardTitle}">An instance of your own</h3>
          <p class="${cardText}">You get your own FusionAuth and your own database, not a seat in someone else's.</p>
        </div>
        <div class="${card}">
          <span class="${cardIcon}"><i class="fa fa-code"></i></span>
          <h3 class="${cardTitle}">Built for developers</h3>
          <p class="${cardText}">Every identity feature is available by API, with quickstarts for the way you build.</p>
        </div>
        <div class="${card}">
          <span class="${cardIcon}"><i class="fa fa-server"></i></span>
          <h3 class="${cardTitle}">Nothing to install</h3>
          <p class="${cardText}">No servers, no containers, and no database to set up. Open your browser and go.</p>
        </div>
        <div class="${card}">
          <span class="${cardIcon}"><i class="fa fa-credit-card"></i></span>
          <h3 class="${cardTitle}">Free, with no credit card</h3>
          <p class="${cardText}">Sign up with an email address. We never ask for payment details.</p>
        </div>
      </div>
    </div>
  </section>

  <section class="${section}">
    <div class="${container}">
      <div class="${sectionHead}">
        <p class="${kicker}">You are not on your own</p>
        <h2 class="${sectionTitle}">Everything you need to add login to your app</h2>
      </div>
      <div class="gap-12 grid grid-cols-1 md:grid-cols-3">
        <div>
          <img src="/static/images/quickstarts.svg" class="h-14 w-auto" alt="">
          <h3 class="${cardTitle}">Quickstarts</h3>
          <p class="${cardText}">Step-by-step guides for web apps, mobile apps, single page apps, and APIs.</p>
          <a href="https://fusionauth.io/docs/quickstarts/" target="_blank" rel="noopener" class="${resourceLink}">Explore quickstarts <i class="fa fa-arrow-right ml-1 text-[0.8125rem]"></i></a>
        </div>
        <div>
          <img src="/static/images/popular-use-cases.svg" class="h-14 w-auto" alt="">
          <h3 class="${cardTitle}">Popular use cases</h3>
          <p class="${cardText}">Docs for registration and login, MFA, SSO, social logins, and more.</p>
          <a href="https://fusionauth.io/docs" target="_blank" rel="noopener" class="${resourceLink}">Read the docs <i class="fa fa-arrow-right ml-1 text-[0.8125rem]"></i></a>
        </div>
        <div>
          <img src="/static/images/community-support.svg" class="h-14 w-auto" alt="">
          <h3 class="${cardTitle}">Community</h3>
          <p class="${cardText}">A worldwide community of developers for when you get stuck.</p>
          <a href="https://fusionauth.io/community" target="_blank" rel="noopener" class="${resourceLink}">Join the community <i class="fa fa-arrow-right ml-1 text-[0.8125rem]"></i></a>
        </div>
      </div>
    </div>
  </section>

  <section class="${dark} py-20 text-center">
    <div class="${container}">
      <h2 class="font-semibold leading-[1.15] text-[clamp(1.875rem,3.6vw,2.75rem)] text-white tracking-[-0.02em] [&>b]:font-semibold [&>b]:text-highlight">Your <b>FusionAuth</b> instance is under a minute away.</h2>
      <p class="leading-[1.6] max-w-136 mt-4 mx-auto text-[1.0625rem]">Pick a name, and we do the rest. No servers to run, no credit card.</p>
      <div class="flex flex-wrap gap-3 justify-center mt-8">
        <a class="${button} h-12 inline-flex px-6" href="/register">Create my free instance <i class="fa fa-arrow-right"></i></a>
        <a class="${ghostButton}" href="/account/">Log in</a>
      </div>
    </div>
  </section>
</main>

<footer class="bg-gray-900 border-t border-white/8 py-8 text-[0.875rem] text-gray-400">
  <div class="${container} flex flex-col gap-5 items-center md:flex-row md:justify-between">
    <p>&copy; ${java.time.Year.now().getValue()} FusionAuth</p>
    <nav class="flex flex-wrap gap-x-6 gap-y-2 justify-center [&>a]:hover:text-white" aria-label="Footer">
      <a href="https://fusionauth.io/docs/" target="_blank" rel="noopener">Docs</a>
      <a href="https://fusionauth.io/docs/quickstarts/" target="_blank" rel="noopener">Quickstarts</a>
      <a href="https://fusionauth.io/community" target="_blank" rel="noopener">Community</a>
      <a href="/account/">Log in</a>
    </nav>
  </div>
</footer>
</body>
</html>

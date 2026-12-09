@param String pageTitle
@param String title
@param int step = 0
@param gg.jte.Content content

<%-- The split layout: a branding panel next to a form. It matches the login and registration pages of the FusionAuth
     theme in src/main/fusionauth/kickstart/theme. A step of 1 or more shows the setup steps with that one active. --%>
<!DOCTYPE html>
<html lang="en" class="text-[16px]" data-fafc-context="setup">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, shrink-to-fit=no">
  <title>${pageTitle} - FusionAuth Free Cloud</title>
  <meta name="robots" content="noindex">
  <link rel="icon" type="image/png" sizes="32x32" href="/static/images/favicon-32x32.png">
  <link rel="stylesheet" href="/static/css/app.css">
  <script src="/static/js/DeploymentProgress-0.1.0.js"></script>
  <script src="/static/js/LayoutFlip-0.1.0.js"></script>
</head>
<body class="bg-white min-h-screen text-gray-700 text-xs/4">
<main class="grid grid-cols-1 grid-rows-[auto_1fr] min-h-screen lg:grid-cols-[minmax(0,3fr)_minmax(0,2fr)] lg:grid-rows-none lg:flipped:grid-cols-[minmax(0,2fr)_minmax(0,3fr)]">
  @template.layout.brand-panel()
  <div class="bg-white flex items-center justify-center pb-20 pt-12 px-6">
    <div class="max-w-[400px] w-full">
      @if(step > 0)
        @template.layout.stepper(step=step)
      @endif
      <h1 class="font-normal mb-7 text-3xl text-gray-700">${title}</h1>
      ${content}
    </div>
  </div>
</main>
<div id="fafc-flip-zone" class="bottom-0 group h-36 hidden items-end justify-end p-4 right-0 w-64 z-40 lg:fixed lg:flex">
  <div class="bg-gray-800 border border-gray-600 duration-200 flex gap-0.5 items-center opacity-0 p-1 rounded-full shadow-[0_10px_15px_-3px_rgb(0_0_0/0.25)] transition-[opacity,translate] translate-y-1 focus-within:opacity-100 focus-within:translate-y-0 group-hover:opacity-100 group-hover:translate-y-0 motion-reduce:transition-none" role="group" aria-label="Page layout">
    <span class="font-semibold pl-3 pr-2 text-[0.6875rem] text-gray-400 tracking-wider uppercase">Layout</span>
    <button type="button" id="fafc-flip-button" class="duration-200 font-medium px-3 py-1.5 rounded-full text-[0.8125rem] text-gray-200 transition-colors whitespace-nowrap aria-pressed:bg-indigo-600 aria-pressed:text-white focus-visible:outline-2 focus-visible:outline-indigo-300 focus-visible:outline-offset-2 hover:bg-gray-700" aria-pressed="false" title="Swap the form and the branding panel"><i class="fa fa-exchange"></i> Flip</button>
  </div>
</div>
</body>
</html>

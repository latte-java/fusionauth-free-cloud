[#import "../_utils/helpers.ftl" as helpers/]
[#import "../_utils/message.ftl" as message/]
[#import "../_layouts/user.ftl" as user/]

[#macro setupLayout wide=true]
  <body class="bg-brand bg-fixed bg-position-[right_-24rem_top_-27rem,0_0,0_0] bg-size-[40rem_auto,auto,auto] min-h-screen text-slate-700 lg:bg-position-[right_-18rem_top_-23rem,0_0,0_0] lg:bg-size-[48rem_auto,auto,auto]">
  [@setupHeader /]
  [@message.printErrorAlerts top=false /]
  [@message.printInfoAlerts top=false /]
  <main class="page-body w-full flex flex-col pt-6 pb-12 items-center">

      [@setupPanel wide=wide]
          [#nested /]
      [/@setupPanel]
  </main>
  </body>
[/#macro]

[#macro setupHeader]
  <div class="flex items-center justify-between w-full h-20 py-4 px-6 z-50 lg:px-12">
    <div class="text-lg font-semibold">
      <img src="/images/logo-white-orange.svg" alt="FusionAuth logo" class="h-10 w-auto">
    </div>

    <div>
      <a target="_blank" href="https://fusionauth.io/docs/deploy/troubleshoot/technical-support?utm_source=adminui&utm_medium=app&utm_campaign=14725651-AppExperience"
         class="relative inline-flex items-center rounded px-2 py-2 text-white/70 hover:bg-white/10 hover:text-white focus:z-10">
          [@helpers.heroicon type="outline" sprite="question-mark-circle"/]
      </a>
    </div>
  </div>
[/#macro]

[#macro setupPanel wide=true]
[#if wide??]
<div class="p-4 sm:px-6 lg:px-8 content-container w-full max-w-3xl">
    [#else]
  <div class="p-4 sm:px-6 lg:px-8 content-container w-full max-w-md">
      [/#if]
    <div class="overflow-hidden rounded-md bg-white shadow-2xl panel relative p-8 flex flex-col card mb-8 lg:p-12">
        [#nested /]
    </div>
  </div>
    [/#macro]

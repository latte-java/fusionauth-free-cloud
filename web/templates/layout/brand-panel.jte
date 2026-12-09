@import org.lattejava.fafc.model.HomeView

<%-- The branding panel of the split layout. It explains what Free Cloud is to someone who is setting it up. --%>
<aside class="bg-brand bg-position-[right_-24rem_top_-27rem,0_0,0_0] bg-size-[40rem_auto,auto,auto] flex overflow-hidden p-6 text-gray-300 lg:bg-position-[right_-18rem_top_-23rem,0_0,0_0] lg:p-12 lg:flipped:order-2" aria-label="FusionAuth Free Cloud">
  <div class="flex flex-col max-w-136 mx-auto w-full">
    <img src="/static/images/fusionauth-io/logo-white-orange.svg" class="w-38" alt="FusionAuth">
    <p class="bg-white/8 border border-white/16 font-semibold gap-2 hidden items-center mt-auto px-3.5 py-1.5 rounded-full self-start text-white text-xs tracking-wider uppercase lg:inline-flex"><i class="fa fa-cloud text-highlight"></i> FusionAuth Free Cloud</p>
    <h2 class="font-semibold hidden leading-[1.1] mt-5 text-[clamp(2rem,3.2vw,3rem)] text-white tracking-[-0.02em] lg:block [&>b]:font-semibold [&>b]:text-highlight">Your own <b>FusionAuth</b>, free in the cloud.</h2>
    <p class="hidden leading-[1.6] max-w-120 mt-4 text-[1.0625rem] lg:block">Pick a hostname and get a hosted FusionAuth instance in minutes. No servers to run, no credit card.</p>
    <img src="/static/images/fusionauth-io/cloud-hero.png" class="drop-shadow-[0_30px_40px_rgb(0_0_0/0.35)] hidden max-h-[38vh] max-w-full my-8 object-contain self-center w-auto lg:block" alt="">
    <ul class="border-t border-white/12 hidden leading-[calc(1/0.75)] mb-auto pt-5 text-[0.9375rem] lg:block [&>li]:flex [&>li]:gap-3 [&>li]:items-start [&>li]:py-1.5 [&>li>i]:mt-1 [&>li>i]:text-indigo-300">
      <li><i class="fa fa-fw fa-globe"></i><span>Your instance at <code class="font-mono text-[0.875em] text-white">{your-name}.${HomeView.DOMAIN}</code></span></li>
      <li><i class="fa fa-fw fa-shield"></i><span>Login, registration, SSO, and MFA out of the box</span></li>
      <li><i class="fa fa-fw fa-code"></i><span>Every identity feature available by API</span></li>
    </ul>
  </div>
</aside>

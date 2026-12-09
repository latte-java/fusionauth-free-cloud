@import org.lattejava.fafc.model.DeploymentView
@param DeploymentView view

<%-- The third and last setup step. The split layout draws the steps, and the widget follows the deployment. --%>
@template.layout.split(pageTitle="Creating your instance", title="Creating your instance", step=3,
content=@`
  <p class="-mt-4 mb-8 text-gray-500 text-sm">Your FusionAuth instance will be at <b class="block break-all font-medium text-gray-900">${view.host()}</b></p>

  <ol class="[&>li]:flex [&>li]:gap-3 [&>li]:items-center [&>li]:py-2 [&>li]:text-[0.875rem] [&>li]:text-gray-400 [&>li.is-active]:text-gray-700 [&>li.is-done]:text-gray-700 [&>li.is-done>i]:text-teal-600" data-widget="deployment-progress" data-status-url="/account/deployment/status" data-done-url="/account/" aria-live="polite">
    @for(DeploymentView.Step step : view.steps())
      <li class="${step.status().cssClass}" data-state="${step.state().name()}"><i class="${step.status().icon}"></i> <span>${step.state().label}</span></li>
    @endfor
  </ol>
`)

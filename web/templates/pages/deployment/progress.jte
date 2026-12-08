@import org.lattejava.fafc.model.DeploymentView
@param DeploymentView view

@template.layout.card(pageTitle="Creating your instance",
content=@`
  <h1 class="font-normal mb-3 text-3xl text-center">Creating your instance</h1>
  <p class="mb-10 text-center text-sm text-gray-500">${view.host()}</p>

  <ol class="deployment-steps" data-widget="deployment-progress" data-status-url="/account/deployment/status" data-done-url="/account/" aria-live="polite">
    @for(DeploymentView.Step step : view.steps())
      <li class="${step.status().cssClass}" data-state="${step.state().name()}"><i class="${step.status().icon}"></i> <span>${step.state().label}</span></li>
    @endfor
  </ol>
`)

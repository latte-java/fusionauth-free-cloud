@import org.lattejava.fafc.model.DeploymentView
@param DeploymentView view

@template.layout.card(pageTitle="Deleting your instance",
content=@`
  <h1 class="font-normal mb-3 text-3xl text-center">Deleting your instance</h1>
  <p class="mb-10 text-center text-sm text-gray-500">${view.host()}</p>

  <%-- The step has no data-state, so the widget only polls. When the organization is gone, the status request is
       redirected, the widget reloads the page, and the user lands on the form that creates an organization. --%>
  <ol class="deployment-steps" data-widget="deployment-progress" data-status-url="/account/deployment/status" data-done-url="/account/" aria-live="polite">
    <li class="is-active"><i class="far fa-fw fa-circle-notch fa-spin"></i> <span>${view.state().label}</span></li>
  </ol>
`)

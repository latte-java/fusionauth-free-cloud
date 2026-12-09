@import org.lattejava.fafc.model.DeploymentView
@param DeploymentView view

@template.layout.card(pageTitle="Deleting your instance",
content=@`
  <h1 class="font-normal mb-3 text-3xl text-center">Deleting your instance</h1>
  <p class="mb-10 text-center text-sm text-gray-500">${view.host()}</p>

  <%-- The step has no data-state, so the widget only polls. When the organization is gone, the status request is
       redirected, the widget reloads the page, and the user lands on the form that creates an organization. --%>
  <ol class="[&>li]:flex [&>li]:gap-3 [&>li]:items-center [&>li]:py-2 [&>li]:text-[0.875rem] [&>li]:text-gray-400 [&>li.is-active]:text-gray-700 [&>li.is-done]:text-gray-700 [&>li.is-done>i]:text-teal-600" data-widget="deployment-progress" data-status-url="/account/deployment/status" data-done-url="/account/" aria-live="polite">
    <li class="is-active"><i class="far fa-fw fa-circle-notch fa-spin"></i> <span>${view.state().label}</span></li>
  </ol>
`)

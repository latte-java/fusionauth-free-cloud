@import org.lattejava.fafc.model.ClusterState
@import org.lattejava.fafc.model.DeploymentsView
@param DeploymentsView view

<%-- The admin page that lists every active deployment, with what the EKS cluster holds for each one. --%>

<%-- Classes that several elements share. Tailwind reads them from here like any other class in a template. --%>
!{String badge = "border font-semibold gap-2 inline-flex items-center px-3 py-1 rounded-full text-[0.75rem] tracking-wider uppercase whitespace-nowrap";}
!{String cell = "px-6 py-4 align-middle";}
!{String figure = "font-semibold leading-none text-[2rem] text-gray-900";}
!{String figureLabel = "font-semibold mt-2 text-[0.75rem] text-gray-500 tracking-wider uppercase";}
!{String heading = "font-semibold px-6 py-3 text-[0.75rem] text-gray-500 text-left tracking-wider uppercase whitespace-nowrap";}
!{String tile = "bg-white px-6 py-5 rounded shadow-panel";}

@template.layout.main(viewer=view.viewer(), host="Administrator", pageTitle="Deployments", activeNav="deployments",
content=@`
  <div class="max-w-7xl mx-auto w-full">
    <p class="font-semibold text-[0.75rem] text-orange-600 tracking-[0.08em] uppercase">Admin</p>
    <h1 class="font-semibold leading-[1.15] mt-2 text-[1.75rem] text-gray-900 tracking-[-0.02em]">Active deployments</h1>
    <p class="leading-[1.6] mt-2 text-[0.9375rem] text-gray-600">Every instance that the database records as deployed, checked against the EKS cluster when this page loaded.</p>

    <dl class="gap-4 grid grid-cols-2 mt-8 lg:grid-cols-4">
      <div class="${tile}">
        <dd class="${figure}" data-figure="total">${view.rows().size()}</dd>
        <dt class="${figureLabel}">Deployments</dt>
      </div>
      <div class="${tile}">
        <dd class="${figure}" data-figure="running">${view.count(ClusterState.RUNNING)}</dd>
        <dt class="${figureLabel}">Running</dt>
      </div>
      <div class="${tile}">
        <dd class="${figure}" data-figure="not-ready">${view.count(ClusterState.NOT_READY)}</dd>
        <dt class="${figureLabel}">Not ready</dt>
      </div>
      <div class="${tile}">
        <dd class="${figure}" data-figure="missing">${view.count(ClusterState.MISSING)}</dd>
        <dt class="${figureLabel}">Missing from EKS</dt>
      </div>
    </dl>

    @if(view.count(ClusterState.UNKNOWN) > 0)
      <p class="bg-orange-500/10 border border-orange-500/40 mt-6 px-5 py-4 rounded text-[0.9375rem] text-orange-700" data-notice="not-checked"><i class="fa fa-fw fa-triangle-exclamation mr-1"></i> ${view.count(ClusterState.UNKNOWN)} of these could not be checked against EKS. Provisioning is off, or the cluster did not answer.</p>
    @endif

    <div class="bg-white mt-6 overflow-x-auto rounded shadow-panel">
      @if(view.rows().isEmpty())
        <p class="px-6 py-10 text-center text-gray-500">There are no active deployments.</p>
      @else
        <table class="w-full">
          <thead class="border-b border-gray-200">
            <tr>
              <th scope="col" class="${heading}">Instance</th>
              <th scope="col" class="${heading}">Organization</th>
              <th scope="col" class="${heading}">Members</th>
              <th scope="col" class="${heading}">Namespace</th>
              <th scope="col" class="${heading}">Created</th>
              <th scope="col" class="${heading}">EKS</th>
              <th scope="col" class="${heading}"><span class="sr-only">Actions</span></th>
            </tr>
          </thead>
          <tbody class="divide-y divide-gray-200 text-[0.9375rem]">
            @for(DeploymentsView.Row row : view.rows())
              <tr data-host="${row.host()}" data-cluster="${row.cluster().name()}">
                <td class="${cell}"><a href="${row.url()}" target="_blank" rel="noopener" class="font-semibold text-indigo-500 whitespace-nowrap hover:text-indigo-700">${row.host()}</a></td>
                <td class="${cell} text-gray-900">${row.name()}</td>
                <td class="${cell} text-gray-600 whitespace-nowrap" data-cell="members">
                  @if(row.emails().isEmpty())
                    <span class="text-gray-400">Unknown</span>
                  @else
                    <ul>
                      @for(String email : row.emails())
                        <li><a href="mailto:${email}" class="hover:text-indigo-700">${email}</a></li>
                      @endfor
                    </ul>
                  @endif
                </td>
                <td class="${cell} font-mono text-[0.8125rem] text-gray-600 whitespace-nowrap">${row.namespace()}</td>
                <td class="${cell} text-gray-600 whitespace-nowrap">${row.created()}</td>
                <td class="${cell}">
                  @if(row.cluster() == ClusterState.RUNNING)
                    <span class="${badge} bg-teal-100 border-teal-500/40 text-teal-700"><i class="fa fa-circle-check"></i> ${row.cluster().label}</span>
                  @elseif(row.cluster() == ClusterState.NOT_READY)
                    <span class="${badge} bg-orange-500/10 border-orange-500/40 text-orange-700"><i class="fa fa-circle-notch"></i> ${row.cluster().label}</span>
                  @elseif(row.cluster() == ClusterState.MISSING)
                    <span class="${badge} bg-red-50 border-red-200 text-red-700"><i class="fa fa-circle-xmark"></i> ${row.cluster().label}</span>
                  @else
                    <span class="${badge} bg-gray-100 border-gray-200 text-gray-600"><i class="fa fa-circle-question"></i> ${row.cluster().label}</span>
                  @endif
                </td>
                <td class="${cell} text-right">
                  <form method="post" action="${row.deletePath()}" data-confirm="Delete the instance ${row.host()} and its organization? Everything stored in it is deleted and cannot be recovered.">
                    <button type="submit" class="bg-white border border-red-600 duration-200 font-semibold gap-2 h-9 inline-flex items-center justify-center px-3 rounded text-[0.8125rem] text-red-600 transition-colors whitespace-nowrap hover:bg-red-600 hover:text-white motion-reduce:transition-none">Delete <i class="far fa-trash"></i></button>
                  </form>
                </td>
              </tr>
            @endfor
          </tbody>
        </table>
      @endif
    </div>
  </div>
`)

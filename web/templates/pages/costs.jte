<%-- The cost model of FusionAuth Free Cloud, for a pitch on a projector. It has the look of the brochure page. Every
     figure is worked out in the browser by /static/js/CostModel-0.1.0.js from the model in that file, so nothing on
     this page states a number. An element with a data-cost attribute is filled in with the figure of that name. --%>

<%-- Classes that several elements share. Tailwind reads them from here like any other class in a template. --%>
!{String card = "bg-white p-8 rounded shadow-panel";}
!{String container = "max-w-[88rem] mx-auto px-8 w-full";}
!{String dark = "bg-brand bg-position-[right_-24rem_top_-27rem,0_0,0_0] bg-size-[40rem_auto,auto,auto] overflow-hidden text-gray-300 lg:bg-position-[right_-22rem_top_-27rem,0_0,0_0] lg:bg-size-[48rem_auto,auto,auto]";}
!{String est = "font-medium ml-1.5 text-[0.9375rem] text-gray-500 tracking-normal";}
!{String field = "bg-white border border-gray-300 h-13 mt-2 px-4 rounded text-[1.25rem] text-gray-900 w-full focus:border-indigo-600 focus:outline-2 focus:outline-indigo-600/30";}
!{String fieldLabel = "block font-semibold text-[1.0625rem] text-gray-900";}
!{String key = "inline-block mr-2 rounded-sm size-3.5";}
!{String kicker = "font-semibold text-[0.9375rem] text-orange-600 tracking-[0.08em] uppercase";}
!{String lead = "leading-[1.55] max-w-[60rem] mt-3 text-[1.25rem] text-gray-600";}
!{String marketingTile = "bg-black/30 border border-indigo-300/40 border-l-4 border-l-indigo-300 p-6 rounded";}
!{String natButton = "border border-gray-300 font-semibold h-11 px-5 text-[1.0625rem] first:rounded-l last:rounded-r last:-ml-px focus-visible:outline-2 focus-visible:outline-indigo-600/40 focus-visible:outline-offset-2";}
!{String result = "font-semibold leading-none mt-2 tabular-nums text-[2.75rem] text-gray-900 tracking-[-0.02em]";}
!{String resultLabel = "font-semibold text-[1rem] text-gray-600 tracking-[0.04em] uppercase";}
!{String rowLead = "mt-2 text-[1.0625rem] text-gray-300";}
!{String rowTitle = "font-semibold text-[1.625rem] text-white tracking-[-0.01em]";}
!{String section = "py-16";}
!{String shardNote = "bg-orange-500/10 border border-orange-500/40 hidden mt-5 px-4 py-3 rounded text-[1.0625rem] text-gray-900";}
!{String table = "bg-white overflow-x-auto rounded shadow-panel";}
!{String tableHead = "bg-gray-100 font-semibold px-5 py-3.5 text-[1rem] text-gray-700 tracking-[0.04em] uppercase whitespace-nowrap";}
!{String tile = "bg-white/8 border border-white/16 p-6 rounded";}
!{String tileLabel = "font-semibold text-[1rem] text-gray-300 tracking-[0.02em] uppercase xl:text-[0.875rem] xl:whitespace-nowrap";}
!{String tileNote = "mt-3 text-[1.0625rem] text-gray-300";}
!{String tileValue = "font-semibold leading-none mt-4 tabular-nums text-[clamp(2.75rem,4.4vw,4.25rem)] text-white tracking-[-0.02em]";}
!{String title = "font-semibold leading-[1.15] mt-2 text-[clamp(2rem,3vw,2.75rem)] text-gray-900 tracking-[-0.02em]";}
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, shrink-to-fit=no">
  <title>Cost model - FusionAuth Free Cloud</title>
  <meta name="robots" content="noindex">
  @template.layout.open-graph(title="What FusionAuth Free Cloud costs to run", description="The fixed cost each month, the cost of each free customer, and a calculator to try your own numbers. All figures are estimates.", path="/costs", image="costs")
  <link rel="icon" type="image/png" sizes="32x32" href="/static/images/favicon-32x32.png">
  <link rel="stylesheet" href="/static/css/app.css">
  <script src="/static/js/CostModel-0.1.0.js"></script>
</head>
<body class="bg-white text-[1.1875rem] text-gray-700 [&_a]:focus-visible:outline-2 [&_a]:focus-visible:outline-indigo-300 [&_a]:focus-visible:outline-offset-2 [&_a]:focus-visible:rounded">
<main data-widget="cost-model">
  <section class="${dark} pb-14 pt-10">
    <div class="${container}">
      <div class="flex items-center justify-between">
        <a href="/" aria-label="FusionAuth Free Cloud"><img src="/static/images/fusionauth-io/logo-white-orange.svg" class="w-44" alt="FusionAuth"></a>
        <p class="bg-white/8 border border-white/16 font-semibold px-3.5 py-1.5 rounded-full text-[0.9375rem] text-white tracking-wider uppercase">All figures are estimates</p>
      </div>
      <p class="font-semibold mt-12 text-[1rem] text-highlight tracking-[0.08em] uppercase">FusionAuth Free Cloud &middot; Cost model</p>
      <h1 class="font-semibold leading-[1.1] max-w-[72rem] mt-4 text-[clamp(2.25rem,3.8vw,3.5rem)] text-white tracking-[-0.02em] [&>b]:font-semibold [&>b]:text-highlight">~<b data-cost="baseMonthly"></b>/month fixed, then ~<b data-cost="heroPod"></b> per free customer. About <b data-cost="heroPerCustomer"></b> all-in per customer at <span data-cost="target"></span> customers.</h1>
      <h2 class="${rowTitle} mt-12"><i class="fa fa-cloud mr-3 text-highlight"></i>Free Cloud infrastructure</h2>
      <p class="${rowLead}">What it costs to run the free tier. Estimates.</p>
      <div class="gap-5 grid grid-cols-1 mt-5 sm:grid-cols-2 xl:grid-cols-4">
        <div class="${tile}">
          <p class="${tileLabel}">Base cost / month</p>
          <p class="${tileValue}" data-cost="baseMonthly"></p>
          <p class="${tileNote}">Fixed, before any customer. est.</p>
        </div>
        <div class="${tile}">
          <p class="${tileLabel}">Base cost / year</p>
          <p class="${tileValue}" data-cost="baseYearly"></p>
          <p class="${tileNote}">12 months of the base. est.</p>
        </div>
        <div class="${tile} border-highlight/70">
          <p class="${tileLabel}">All-in per customer / month</p>
          <p class="${tileValue} text-highlight" data-cost="heroPerCustomer"></p>
          <p class="${tileNote}">Recommended: 320 MiB pods, 1-yr Savings Plan. est.</p>
        </div>
        <div class="${tile}">
          <p class="${tileLabel}">Total / month at <span data-cost="targetShort"></span> customers</p>
          <p class="${tileValue}" data-cost="heroTotal"></p>
          <p class="${tileNote}">Recommended scenario. est.</p>
        </div>
      </div>

      <div class="border-t-2 border-white/25 mt-14 pt-12">
      <h2 class="${rowTitle}"><i class="fa fa-bullhorn mr-3 text-indigo-300"></i>For comparison: marketing spend today</h2>
      <p class="${rowLead}">Assumed from industry benchmarks for a developer tools company at <span data-cost="marketingArr"></span> ARR. These are not actual figures.</p>
      <div class="gap-5 grid grid-cols-1 mt-5 sm:grid-cols-2 xl:grid-cols-4">
        <div class="${marketingTile}">
          <p class="${tileLabel}">Marketing / month</p>
          <p class="${tileValue}" data-cost="marketingMonthly"></p>
          <p class="${tileNote}">One twelfth of the year. assumed</p>
        </div>
        <div class="${marketingTile}">
          <p class="${tileLabel}">Marketing / year</p>
          <p class="${tileValue}" data-cost="marketingYearly"></p>
          <p class="${tileNote}"><span data-cost="marketingShare"></span> of <span data-cost="marketingArr"></span> ARR. assumed</p>
        </div>
        <div class="${marketingTile}">
          <p class="${tileLabel}">Marketing cost per lead</p>
          <p class="${tileValue} text-indigo-300" data-cost="marketingPerLead"></p>
          <p class="${tileNote}">B2B SaaS benchmark. About <span data-cost="marketingLeads"></span> leads a month. assumed</p>
        </div>
        <div class="${marketingTile}">
          <p class="${tileLabel}">Total / month at <span data-cost="marketingLeadsTarget"></span> leads</p>
          <p class="${tileValue}" data-cost="marketingAtTarget"></p>
          <p class="${tileNote}">Hosting <span data-cost="targetShort"></span> free customers: <span data-cost="heroTotal"></span>. assumed</p>
        </div>
      </div>
      <ul class="gap-x-12 gap-y-2 grid grid-cols-1 mt-6 text-[1.0625rem] text-gray-300 lg:grid-cols-2" data-list="marketing"></ul>
      </div>
    </div>
  </section>

  <section class="${section} bg-gray-100">
    <div class="${container}">
      <p class="${kicker}">What is being priced</p>
      <h2 class="${title}">One database, one cluster, one load balancer</h2>
      <div class="gap-5 grid grid-cols-1 mt-8 md:grid-cols-2 xl:grid-cols-4 [&_h3]:font-semibold [&_h3]:mt-4 [&_h3]:text-[1.3125rem] [&_h3]:text-gray-900 [&_i]:text-[1.75rem] [&_i]:text-indigo-600 [&_p]:leading-[1.5] [&_p]:mt-2 [&_p]:text-[1.0625rem] [&_p]:text-gray-600">
        <div class="${card}">
          <i class="fa fa-database"></i>
          <h3>One RDS PostgreSQL</h3>
          <p>A Multi-AZ db.r7g.xlarge with 32 GiB holds a separate database and role for each customer.</p>
        </div>
        <div class="${card}">
          <i class="fa fa-server"></i>
          <h3>One EKS cluster</h3>
          <p>One single-replica FusionAuth pod per customer across 3 zones. Database search, no OpenSearch.</p>
        </div>
        <div class="${card}">
          <i class="fa fa-globe"></i>
          <h3>One load balancer</h3>
          <p>One ALB with a wildcard certificate fronts an in-cluster ingress that routes by host name.</p>
        </div>
        <div class="${card}">
          <i class="fa fa-stopwatch"></i>
          <h3>Signup with no AWS calls</h3>
          <p>Create the database and role, create the namespace and secret, then install with Helm and Kickstart.</p>
        </div>
      </div>
      <p class="mt-6 text-[1.0625rem] text-gray-600">Target: <b class="font-semibold text-gray-900"><span data-cost="target"></span> free customers</b> on one set of RDS, EKS and ALB. Tiny volume of 1&ndash;2 logins a day, everything rate-limited. Region <span data-cost="region"></span>.</p>
    </div>
  </section>

  <section class="${section}">
    <div class="${container}">
      <div class="flex flex-wrap gap-6 items-end justify-between">
        <div>
          <p class="${kicker}">Fixed costs</p>
          <h2 class="${title}">Base cost: <span data-cost="baseMonthly"></span> a month<span class="${est}">est.</span></h2>
          <p class="${lead}">This is paid before the first customer signs up, and it does not grow with customers.</p>
        </div>
        <div>
          <p class="${fieldLabel}">NAT gateways</p>
          <div class="flex mt-2" role="group" aria-label="NAT gateways">
            <button type="button" class="${natButton}" data-nat="1">1</button>
            <button type="button" class="${natButton}" data-nat="3">3 (one per zone)</button>
          </div>
        </div>
      </div>
      <div class="${table} mt-8">
        <table class="text-[1.125rem] w-full">
          <thead>
          <tr>
            <th class="${tableHead} text-left">Line item</th>
            <th class="${tableHead} text-right">Monthly</th>
            <th class="${tableHead} text-right">12 months</th>
            <th class="${tableHead} text-center">Reservable?</th>
            <th class="${tableHead} text-center">Confidence</th>
          </tr>
          </thead>
          <tbody data-table="base"></tbody>
        </table>
      </div>
    </div>
  </section>

  <section class="${section} bg-gray-100">
    <div class="${container}">
      <p class="${kicker}">Cost of one more customer</p>
      <h2 class="${title}">Pod cost per customer, per month<span class="${est}">est.</span></h2>
      <p class="${lead}">Memory is what a customer costs. A node costs <span data-cost="perGiBOnDemand"></span> per GiB a month on demand, <span data-cost="perGiBSavings"></span> on a 1-yr Savings Plan and about <span data-cost="perGiBSpot"></span> on Spot. Each pod carries <span data-cost="overhead"></span> overhead for <span data-cost="overheadNote"></span>.</p>
      <p class="flex flex-wrap gap-x-7 gap-y-2 mt-6 text-[1.0625rem] text-gray-900">
        <span><span class="${key} bg-gray-500"></span>On-demand</span>
        <span><span class="${key} bg-indigo-600"></span>1-yr Savings Plan</span>
        <span><span class="${key} bg-teal-500"></span>Spot</span>
      </p>
      <div class="${card} mt-6 space-y-7" data-chart="pods"></div>
    </div>
  </section>

  <section class="${section}">
    <div class="${container}">
      <div class="flex flex-wrap gap-6 items-end justify-between">
        <div>
          <p class="${kicker}">The whole bill</p>
          <h2 class="${title}">All-in at <span data-cost="customers"></span> customers<span class="${est}">est.</span></h2>
          <p class="${lead}">The base, one spare node, and a pod for every customer.</p>
        </div>
        <label class="block w-full sm:w-96">
          <span class="${fieldLabel}">Customers: <span data-cost="customers"></span></span>
          <input type="range" class="accent-indigo-600 mt-3 w-full" data-input="slider" min="100" max="1000" step="50" value="1000">
        </label>
      </div>
      <p class="flex flex-wrap gap-x-7 gap-y-2 mt-6 text-[1.0625rem] text-gray-900">
        <span><span class="${key} bg-gray-700"></span>Base</span>
        <span><span class="${key} bg-orange-500"></span>Spare node</span>
        <span><span class="${key} bg-indigo-600"></span>Customer pods</span>
      </p>
      <div class="${table} mt-6">
        <table class="text-[1.125rem] w-full">
          <thead>
          <tr>
            <th class="${tableHead} text-left">Scenario</th>
            <th class="${tableHead} text-left">Pricing</th>
            <th class="${tableHead} text-right">Pod / customer</th>
            <th class="${tableHead} text-right">Total / month</th>
            <th class="${tableHead} text-right">All-in / customer</th>
            <th class="${tableHead} text-left">Split</th>
          </tr>
          </thead>
          <tbody data-table="all-in"></tbody>
        </table>
      </div>
      <p class="${shardNote}" data-shard-note>More than <span data-cost="target"></span> customers needs a second set of RDS, EKS and ALB. The figures here stop at <span data-cost="target"></span>.</p>
    </div>
  </section>

  <section class="${section} bg-gray-100">
    <div class="${container}">
      <p class="${kicker}">Try your own numbers</p>
      <h2 class="${title}">Calculator<span class="${est}">est.</span></h2>
      <div class="gap-6 grid grid-cols-1 mt-8 lg:grid-cols-[minmax(0,5fr)_minmax(0,6fr)]">
        <div class="${card} gap-5 grid grid-cols-1 sm:grid-cols-2">
          <label class="block">
            <span class="${fieldLabel}">Customers</span>
            <input type="number" class="${field}" data-input="customers" min="1" step="50" value="1000">
          </label>
          <label class="block">
            <span class="${fieldLabel}">Pod memory (MiB)</span>
            <input type="number" class="${field}" data-input="podMiB" min="256" max="2048" step="32" value="320">
          </label>
          <label class="block">
            <span class="${fieldLabel}">Pricing model</span>
            <select class="${field}" data-input="pricing"></select>
          </label>
          <div>
            <p class="${fieldLabel}">NAT gateways</p>
            <div class="flex mt-2" role="group" aria-label="NAT gateways">
              <button type="button" class="${natButton} h-13" data-nat="1">1</button>
              <button type="button" class="${natButton} h-13" data-nat="3">3</button>
            </div>
          </div>
          <p class="text-[1rem] text-gray-600 sm:col-span-2">Nodes are <span data-cost="calcNode"></span>. Pod memory runs from 256 to 2,048 MiB; 128 MiB is not viable.</p>
        </div>
        <div class="${card} gap-6 grid grid-cols-1 items-center sm:grid-cols-3">
          <div>
            <p class="${resultLabel}">Monthly total</p>
            <p class="${result}" data-cost="calcTotal"></p>
          </div>
          <div>
            <p class="${resultLabel}">Per customer</p>
            <p class="${result} text-indigo-700" data-cost="calcPerCustomer"></p>
          </div>
          <div>
            <p class="${resultLabel}">Annual</p>
            <p class="${result}" data-cost="calcYearly"></p>
          </div>
          <p class="text-[1rem] text-gray-600 sm:col-span-3">At <span data-cost="customers"></span> customers. Base, one spare node and the customer pods. est.</p>
        </div>
      </div>
      <p class="${shardNote}" data-shard-note>More than <span data-cost="target"></span> customers needs a second set of RDS, EKS and ALB. The figures here stop at <span data-cost="target"></span>.</p>
    </div>
  </section>

  <section class="${section}">
    <div class="${container}">
      <p class="${kicker}">Alternative</p>
      <h2 class="${title}">Docker on EC2, no Kubernetes<span class="${est}">est.</span></h2>
      <div class="${card} gap-8 grid grid-cols-1 mt-8 lg:grid-cols-[minmax(0,5fr)_minmax(0,6fr)]">
        <div class="gap-6 grid grid-cols-2">
          <div>
            <p class="${resultLabel}">1-yr Savings Plan</p>
            <p class="${result}" data-cost="dockerSavings"></p>
            <p class="mt-2 text-[1.0625rem] text-gray-600">per customer &middot; <span data-cost="dockerSavingsTotal"></span> a month</p>
          </div>
          <div>
            <p class="${resultLabel}">On-demand</p>
            <p class="${result}" data-cost="dockerOnDemand"></p>
            <p class="mt-2 text-[1.0625rem] text-gray-600">per customer &middot; <span data-cost="dockerOnDemandTotal"></span> a month</p>
          </div>
          <p class="col-span-2 text-[1.0625rem] text-gray-600">At <span data-cost="customers"></span> customers and <span data-cost="dockerDensity"></span> instances per r7g.4xlarge: <span data-cost="dockerHosts"></span> hosts, one of them a standby. On a Savings Plan the range is <span data-cost="dockerLow"></span> per customer at <span data-cost="dockerDensityLow"></span> per host to <span data-cost="dockerHigh"></span> at <span data-cost="dockerDensityHigh"></span> per host.</p>
        </div>
        <ul class="leading-[1.5] space-y-3 text-[1.125rem] [&>li]:flex [&>li]:gap-3 [&>li>i]:mt-1">
          <li><i class="fa fa-fw fa-check text-teal-600"></i><span>Dense packing, and no EKS control plane fee.</span></li>
          <li><i class="fa fa-fw fa-xmark text-red-600"></i><span>Less resilience. <span data-cost="dockerNote"></span></span></li>
          <li><i class="fa fa-fw fa-xmark text-red-600"></i><span>No Spot: one host failure takes hundreds of customers down.</span></li>
          <li><i class="fa fa-fw fa-arrow-right text-gray-500"></i><span>It costs more per customer than the recommended EKS scenario at <span data-cost="heroPerCustomer"></span>.</span></li>
        </ul>
      </div>
    </div>
  </section>

  <section class="${section} bg-gray-100">
    <div class="${container}">
      <p class="${kicker}">Read before quoting</p>
      <h2 class="${title}">Assumptions and risks</h2>
      <details class="${card} mt-8 [&[open]>summary>i]:rotate-90">
        <summary class="cursor-pointer flex font-semibold gap-3 items-center list-none text-[1.3125rem] text-gray-900 [&::-webkit-details-marker]:hidden"><i class="duration-200 fa fa-caret-right text-indigo-600 transition-transform"></i>8 assumptions and risks behind these estimates</summary>
        <ul class="leading-[1.55] list-disc mt-5 pl-7 space-y-3 text-[1.125rem] [&_b]:font-semibold [&_b]:text-gray-900 [&_code]:font-mono [&_code]:text-[0.9em] [&_code]:text-gray-900">
          <li>Prices are us-east-1 list prices gathered Nov 2026. The RDS Multi-AZ reserved price is estimated at 2x Single-AZ. Storage, NAT and miscellaneous are rough estimates.</li>
          <li><b>Per-pod memory is the dominant variable and is not yet measured.</b> 320 MiB assumes a tuned JVM (<code>-Xmx128m</code>, SerialGC, C1 only, <code>ActiveProcessorCount=1</code>, <code>MALLOC_ARENA_MAX=2</code>). Validate with NMT and RSS under a login and admin pass.</li>
          <li>Pod density is also capped by <code>max-pods</code> (VPC CNI guidance: 110 for nodes under 30 vCPU), so small pods need small nodes. The r7g.xlarge is used for the tuned scenario.</li>
          <li>RDS <code>max_connections</code> is about 3,400 on 32 GiB. At a pool of 2&ndash;3 per tenant, 1,000 tenants fit with headroom. PgBouncer in transaction mode is an option if needed.</li>
          <li>Single-replica pods: brief downtime on upgrades and node drains (use <code>strategy: Recreate</code>).</li>
          <li>A spare node is included so a node failure does not leave about 100 tenants down until capacity returns.</li>
          <li>Spot pricing implies interruptions. Each one restarts about 100 tenants' JVMs.</li>
          <li>Biggest remaining lever: scale-to-zero for dormant tenants. It needs fast restore, such as CRaC or the JDK AOT cache.</li>
        </ul>
      </details>
    </div>
  </section>
</main>

<footer class="bg-gray-900 border-t border-white/8 py-10 text-[1rem] text-gray-400">
  <div class="${container}">
    <h2 class="font-semibold text-[1.0625rem] text-white tracking-[0.04em] uppercase">Sources</h2>
    <ul class="gap-x-10 gap-y-2 grid grid-cols-1 mt-4 md:grid-cols-2 [&_a]:underline [&_a]:hover:text-white">
      <li><a href="https://aws.amazon.com/eks/pricing/" target="_blank" rel="noopener">AWS EKS pricing</a></li>
      <li><a href="https://aws.amazon.com/rds/postgresql/pricing" target="_blank" rel="noopener">AWS RDS for PostgreSQL pricing</a></li>
      <li><a href="https://docs.aws.amazon.com/AmazonRDS/latest/DeveloperGuide/USER_WorkingWithReservedDBInstances.html" target="_blank" rel="noopener">AWS RDS reserved instances</a></li>
      <li><a href="https://docs.aws.amazon.com/prescriptive-guidance/latest/tuning-postgresql-parameters/max-connections.html" target="_blank" rel="noopener">RDS max_connections formula</a></li>
      <li><a href="https://www.bytebase.com/dbcost/rds/instance/db.r7g.xlarge/" target="_blank" rel="noopener">db.r7g.xlarge RDS pricing (Bytebase)</a></li>
      <li><a href="https://calculator.holori.com/aws/ec2/r7g.4xlarge/us-east-1" target="_blank" rel="noopener">r7g.4xlarge EC2 pricing (Holori)</a></li>
      <li><a href="https://www.doit.com/compute/spot/us-east-1/r7g.large" target="_blank" rel="noopener">r7g on-demand, Savings Plan and Spot (DoiT)</a></li>
      <li><a href="https://www.opslyft.com/blog/aws-load-balancer-pricing" target="_blank" rel="noopener">ELB pricing (OpsLyft)</a></li>
      <li><a href="https://www.saas-capital.com/blog-posts/spending-benchmarks/" target="_blank" rel="noopener">Marketing spend as a share of ARR (SaaS Capital)</a></li>
      <li><a href="https://www.saashero.net/strategy/enterprise-saas-marketing-budget-benchmarks/" target="_blank" rel="noopener">Marketing budget by ARR band (SaaS Hero)</a></li>
      <li><a href="https://sopro.io/resources/blog/b2b-cost-per-lead-benchmarks/" target="_blank" rel="noopener">B2B cost per lead benchmarks (Sopro)</a></li>
      <li><a href="https://daily.dev/blog/developer-event-marketing-how-to-maximize-conference-sponsorship-roi/" target="_blank" rel="noopener">Developer conference sponsorship costs (daily.dev)</a></li>
    </ul>
    <p class="mt-8">&copy; ${java.time.Year.now().getValue()} FusionAuth &middot; Every figure on this page is an estimate.</p>
  </div>
</footer>
</body>
</html>

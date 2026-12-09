// Cost model — works out every number on the costs page from MODEL, so the tiles, tables and charts always agree.

class CostModel {
  // The source of truth. Change a price here and every figure on the page follows.
  static MODEL = {
    region: 'us-east-1',
    hoursPerMonth: 730,
    customersTarget: 1000,
    overheadFactor: 1.10,
    overheadNote: 'kube-reserved memory, DaemonSets, imperfect bin-packing',

    base: [
      {id: 'rds', label: 'RDS PostgreSQL db.r7g.xlarge (32 GiB), Multi-AZ, 1-yr reserved', monthly: 510, reservable: true, confidence: 'medium', note: '~2x Single-AZ RI ($255). Confirm exact Multi-AZ RI price.'},
      {id: 'rdsStorage', label: 'RDS storage + backups (~100 GB gp3, Multi-AZ)', monthly: 30, reservable: false, confidence: 'low'},
      {id: 'eks', label: 'EKS control plane (standard support)', monthly: 73, reservable: false, confidence: 'high', note: '$0.10/hr. Jumps to $0.60/hr if the K8s version falls into extended support.'},
      {id: 'alb', label: 'Application Load Balancer (hourly + ~1–2 LCU + public IPv4)', monthly: 30, reservable: false, confidence: 'high'},
      {id: 'nat', label: 'NAT Gateway', monthlyPerUnit: 35, units: 1, unitsOptions: [1, 3], reservable: false, confidence: 'low'},
      {id: 'misc', label: 'Node root volumes, ingress controller, CloudWatch', monthly: 75, reservable: false, confidence: 'low', note: 'Logging from 1,000 JVMs can exceed this — cap log volume.'}
    ],

    nodes: {
      'r7g.4xlarge': {vcpu: 16, memGiB: 128, hourly: {onDemand: 0.8568, savingsPlan1yr: 0.6208, spot: 0.2508}},
      'r7g.xlarge': {vcpu: 4, memGiB: 32, hourly: {onDemand: 0.2142, savingsPlan1yr: 0.1552, spot: 0.0618}}
    },
    pricingModels: {onDemand: 'On-demand', savingsPlan1yr: '1-yr Savings Plan', spot: 'Spot'},

    eksScenarios: [
      {id: 'eks-1g', label: 'EKS pod, 1 GiB (default-ish JVM)', podMiB: 1024, node: 'r7g.4xlarge', spareNode: 'r7g.4xlarge'},
      {id: 'eks-768', label: 'EKS pod, 768 MiB', podMiB: 768, node: 'r7g.4xlarge', spareNode: 'r7g.4xlarge'},
      {id: 'eks-320', label: 'EKS pod, 320 MiB (tuned JVM) — recommended', podMiB: 320, node: 'r7g.xlarge', spareNode: 'r7g.xlarge', recommended: true},
      {id: 'eks-128', label: 'EKS pod, 128 MiB', podMiB: 128, notViable: true, note: 'Not viable: JVM metaspace + internals exceed 128 MiB; pod OOMKills at startup.'}
    ],

    dockerOnEc2: {
      label: 'Docker on EC2 (r7g.4xlarge), no Kubernetes',
      host: 'r7g.4xlarge',
      instancesPerHost: {low: 220, planning: 250, high: 370},
      standbyHosts: 1,
      baseExcludes: ['eks'],
      note: 'Shared CDS/AOT pages across containers raise density; no automatic rescheduling if a host dies.'
    },

    recommendedScenario: {scenario: 'eks-320', pricing: 'savingsPlan1yr'}
  };

  // What FusionAuth spends on marketing today. These are assumptions from industry benchmarks, not actual figures:
  // marketing as a share of ARR, how that budget is split, and what a lead costs.
  static MARKETING = {
    arr: 20000000,
    shareOfArr: 0.11,
    costPerLead: 190,
    leadsTarget: 1000,
    split: [
      {id: 'team', label: 'Marketing and developer relations team', share: 0.45},
      {id: 'ads', label: 'Ad campaigns (search, social, newsletters)', share: 0.20},
      {id: 'events', label: 'Conferences (about 8 a year: sponsorship, booth, travel)', share: 0.15},
      {id: 'content', label: 'Content, SEO and tools', share: 0.12},
      {id: 'pocs', label: 'POCs on HA infrastructure (about 12 running at once)', share: 0.08}
    ]
  };

  // The calculator puts pods of this size or smaller on the small node, as the tuned scenario does.
  static SMALL_NODE_MAX_POD_MIB = 320;

  static BAR_COLORS = {onDemand: 'bg-gray-500', savingsPlan1yr: 'bg-indigo-600', spot: 'bg-teal-500'};

  // ---- Formulas ----

  static nodeMonthly(node, pricing) {
    return CostModel.MODEL.nodes[node].hourly[pricing] * CostModel.MODEL.hoursPerMonth;
  }

  static perGiBMonth(node, pricing) {
    return CostModel.nodeMonthly(node, pricing) / CostModel.MODEL.nodes[node].memGiB;
  }

  static podMonthly(scenario, pricing) {
    return (scenario.podMiB / 1024) * CostModel.perGiBMonth(scenario.node, pricing) * CostModel.MODEL.overheadFactor;
  }

  static baseItemMonthly(item, natUnits) {
    return item.monthlyPerUnit !== undefined ? item.monthlyPerUnit * natUnits : item.monthly;
  }

  static baseMonthly(natUnits, excludes = []) {
    return CostModel.MODEL.base
        .filter((item) => !excludes.includes(item.id))
        .reduce((sum, item) => sum + CostModel.baseItemMonthly(item, natUnits), 0);
  }

  static spareMonthly(scenario, pricing) {
    return CostModel.nodeMonthly(scenario.spareNode, pricing);
  }

  // The parts of the monthly bill of an EKS scenario at n customers.
  static eks(scenario, pricing, n, natUnits) {
    const base = CostModel.baseMonthly(natUnits);
    const spare = CostModel.spareMonthly(scenario, pricing);
    const pod = CostModel.podMonthly(scenario, pricing);
    const pods = pod * n;
    const total = pods + base + spare;
    return {base, spare, pod, pods, total, perCustomer: total / n};
  }

  static dockerHosts(n, density) {
    return Math.ceil(n / density) + CostModel.MODEL.dockerOnEc2.standbyHosts;
  }

  static docker(n, density, pricing, natUnits) {
    const docker = CostModel.MODEL.dockerOnEc2;
    const hosts = CostModel.dockerHosts(n, density);
    const total = hosts * CostModel.nodeMonthly(docker.host, pricing) + CostModel.baseMonthly(natUnits, docker.baseExcludes);
    return {hosts, total, perCustomer: total / n};
  }

  // The scenario the calculator prices for a pod size that the user picks.
  static customScenario(podMiB) {
    const node = podMiB <= CostModel.SMALL_NODE_MAX_POD_MIB ? 'r7g.xlarge' : 'r7g.4xlarge';
    return {podMiB, node, spareNode: node};
  }

  // ---- Formatting ----

  // Whole dollars from $10 up, cents below.
  static money(value) {
    const digits = value >= 10 ? 0 : 2;
    return '$' + value.toLocaleString('en-US', {minimumFractionDigits: digits, maximumFractionDigits: digits});
  }

  // A count in thousands, such as 1K, when it is a whole number of thousands.
  static short(count) {
    return count >= 1000 && count % 1000 === 0 ? (count / 1000) + 'K' : count.toLocaleString('en-US');
  }

  // Large amounts in short form, such as $183K and $2.2M.
  static compact(value) {
    if (value >= 1000000) return '$' + (value / 1000000).toLocaleString('en-US', {maximumFractionDigits: 1}) + 'M';
    if (value >= 10000) return '$' + Math.round(value / 1000) + 'K';
    return CostModel.money(value);
  }

  static marketingYearly() {
    return CostModel.MARKETING.arr * CostModel.MARKETING.shareOfArr;
  }

  static el(tag, classes, text) {
    const element = document.createElement(tag);
    if (classes) element.className = classes;
    if (text !== undefined) element.textContent = text;
    return element;
  }

  // ---- Page ----

  static state = {customers: 0, natUnits: 1, typedCustomers: 0, podMiB: 320, pricing: 'savingsPlan1yr'};

  static attach() {
    const root = document.querySelector('[data-widget="cost-model"]');
    if (!root) return;

    const model = CostModel.MODEL;
    const state = CostModel.state;
    state.customers = model.customersTarget;
    state.typedCustomers = model.customersTarget;
    state.natUnits = model.base.find((item) => item.id === 'nat').units;
    state.pricing = model.recommendedScenario.pricing;
    state.podMiB = model.eksScenarios.find((scenario) => scenario.id === model.recommendedScenario.scenario).podMiB;

    const pricingSelect = root.querySelector('[data-input="pricing"]');
    Object.entries(model.pricingModels).forEach(([id, label]) => {
      const option = CostModel.el('option', null, label);
      option.value = id;
      pricingSelect.append(option);
    });

    root.querySelectorAll('[data-nat]').forEach((button) => {
      button.addEventListener('click', () => {
        state.natUnits = Number(button.dataset.nat);
        CostModel.render(root);
      });
    });
    root.querySelector('[data-input="slider"]').addEventListener('input', (e) => CostModel.setCustomers(root, e.target.value));
    root.querySelector('[data-input="customers"]').addEventListener('input', (e) => CostModel.setCustomers(root, e.target.value));
    root.querySelector('[data-input="podMiB"]').addEventListener('input', (e) => {
      const value = Number(e.target.value);
      if (value >= Number(e.target.min) && value <= Number(e.target.max)) {
        state.podMiB = value;
        CostModel.render(root);
      }
    });
    pricingSelect.addEventListener('change', (e) => {
      state.pricing = e.target.value;
      CostModel.render(root);
    });

    CostModel.render(root);
  }

  // One set of RDS, EKS and ALB holds customersTarget customers, so the figures stop there.
  static setCustomers(root, value) {
    const typed = Math.floor(Number(value));
    if (!Number.isFinite(typed) || typed < 1) return;
    CostModel.state.typedCustomers = typed;
    CostModel.state.customers = Math.min(typed, CostModel.MODEL.customersTarget);
    CostModel.render(root);
  }

  static render(root) {
    const model = CostModel.MODEL;
    const state = CostModel.state;
    const recommended = model.eksScenarios.find((scenario) => scenario.id === model.recommendedScenario.scenario);
    const hero = CostModel.eks(recommended, model.recommendedScenario.pricing, model.customersTarget, state.natUnits);
    const base = CostModel.baseMonthly(state.natUnits);
    const custom = CostModel.eks(CostModel.customScenario(state.podMiB), state.pricing, state.customers, state.natUnits);
    const docker = model.dockerOnEc2;
    const marketing = CostModel.MARKETING;
    const marketingYearly = CostModel.marketingYearly();

    const values = {
      baseMonthly: CostModel.money(base),
      baseYearly: CostModel.money(base * 12),
      heroPerCustomer: CostModel.money(hero.perCustomer),
      heroPod: CostModel.money(hero.pod),
      heroTotal: CostModel.money(hero.total),
      target: model.customersTarget.toLocaleString('en-US'),
      targetShort: CostModel.short(model.customersTarget),
      customers: state.customers.toLocaleString('en-US'),
      calcTotal: CostModel.money(custom.total),
      calcPerCustomer: CostModel.money(custom.perCustomer),
      calcYearly: CostModel.money(custom.total * 12),
      calcNode: CostModel.customScenario(state.podMiB).node,
      dockerOnDemand: CostModel.money(CostModel.docker(state.customers, docker.instancesPerHost.planning, 'onDemand', state.natUnits).perCustomer),
      dockerOnDemandTotal: CostModel.money(CostModel.docker(state.customers, docker.instancesPerHost.planning, 'onDemand', state.natUnits).total),
      dockerSavings: CostModel.money(CostModel.docker(state.customers, docker.instancesPerHost.planning, 'savingsPlan1yr', state.natUnits).perCustomer),
      dockerSavingsTotal: CostModel.money(CostModel.docker(state.customers, docker.instancesPerHost.planning, 'savingsPlan1yr', state.natUnits).total),
      dockerLow: CostModel.money(CostModel.docker(state.customers, docker.instancesPerHost.low, 'savingsPlan1yr', state.natUnits).perCustomer),
      dockerHigh: CostModel.money(CostModel.docker(state.customers, docker.instancesPerHost.high, 'savingsPlan1yr', state.natUnits).perCustomer),
      dockerHosts: String(CostModel.dockerHosts(state.customers, docker.instancesPerHost.planning)),
      dockerDensity: String(docker.instancesPerHost.planning),
      dockerDensityLow: String(docker.instancesPerHost.low),
      dockerDensityHigh: String(docker.instancesPerHost.high),
      dockerNote: docker.note,
      perGiBOnDemand: CostModel.money(CostModel.perGiBMonth(docker.host, 'onDemand')),
      perGiBSavings: CostModel.money(CostModel.perGiBMonth(docker.host, 'savingsPlan1yr')),
      perGiBSpot: CostModel.money(CostModel.perGiBMonth(docker.host, 'spot')),
      marketingMonthly: CostModel.compact(marketingYearly / 12),
      marketingYearly: CostModel.compact(marketingYearly),
      marketingPerLead: CostModel.money(marketing.costPerLead),
      marketingAtTarget: CostModel.compact(marketing.costPerLead * marketing.leadsTarget),
      marketingLeads: Math.round(marketingYearly / 12 / marketing.costPerLead).toLocaleString('en-US'),
      marketingLeadsTarget: CostModel.short(marketing.leadsTarget),
      marketingShare: Math.round(marketing.shareOfArr * 100) + '%',
      marketingArr: CostModel.compact(marketing.arr),
      overhead: Math.round((model.overheadFactor - 1) * 100) + '%',
      overheadNote: model.overheadNote,
      region: model.region
    };
    root.querySelectorAll('[data-cost]').forEach((element) => {
      element.textContent = values[element.dataset.cost];
    });

    root.querySelectorAll('[data-nat]').forEach((button) => {
      const active = Number(button.dataset.nat) === state.natUnits;
      button.classList.toggle('bg-indigo-600', active);
      button.classList.toggle('text-white', active);
      button.classList.toggle('bg-white', !active);
      button.classList.toggle('text-gray-700', !active);
      button.setAttribute('aria-pressed', String(active));
    });
    root.querySelector('[data-input="slider"]').value = state.customers;
    const customersInput = root.querySelector('[data-input="customers"]');
    if (document.activeElement !== customersInput) customersInput.value = state.typedCustomers;
    root.querySelector('[data-input="podMiB"]').value = state.podMiB;
    root.querySelector('[data-input="pricing"]').value = state.pricing;
    root.querySelectorAll('[data-shard-note]').forEach((note) => {
      note.classList.toggle('hidden', state.typedCustomers <= model.customersTarget);
    });

    CostModel.renderBase(root.querySelector('[data-table="base"]'));
    CostModel.renderMarketing(root.querySelector('[data-list="marketing"]'));
    CostModel.renderPods(root.querySelector('[data-chart="pods"]'));
    CostModel.renderAllIn(root.querySelector('[data-table="all-in"]'));
  }

  // How the assumed marketing budget is split, one item per part.
  static renderMarketing(list) {
    const yearly = CostModel.marketingYearly();
    list.replaceChildren();
    CostModel.MARKETING.split.forEach((part) => {
      const item = CostModel.el('li', 'flex gap-3 justify-between');
      item.append(CostModel.el('span', null, part.label));
      item.append(CostModel.el('span', 'font-semibold tabular-nums text-white whitespace-nowrap', CostModel.compact(yearly * part.share) + ' / year'));
      list.append(item);
    });
  }

  static renderBase(body) {
    const natUnits = CostModel.state.natUnits;
    const cell = 'px-5 py-3.5';
    const amount = cell + ' font-medium tabular-nums text-gray-900 text-right whitespace-nowrap';
    body.replaceChildren();
    CostModel.MODEL.base.forEach((item) => {
      const monthly = CostModel.baseItemMonthly(item, natUnits);
      const row = CostModel.el('tr', 'border-gray-200 border-t');
      const label = CostModel.el('td', cell);
      label.append(CostModel.el('span', 'text-gray-900', item.monthlyPerUnit !== undefined ? item.label + ' × ' + natUnits : item.label));
      if (item.note) label.append(CostModel.el('span', 'block mt-0.5 text-[1rem] text-gray-500', item.note));
      row.append(label);
      row.append(CostModel.el('td', amount, CostModel.money(monthly)));
      row.append(CostModel.el('td', amount, CostModel.money(monthly * 12)));
      row.append(CostModel.el('td', cell + ' text-center', item.reservable ? 'Yes' : 'No'));
      row.append(CostModel.el('td', cell + ' capitalize text-center text-gray-600', item.confidence));
      body.append(row);
    });

    const total = CostModel.baseMonthly(natUnits);
    const row = CostModel.el('tr', 'bg-gray-100 border-gray-300 border-t-2 font-semibold text-gray-900');
    row.append(CostModel.el('td', cell, 'Total base cost'));
    row.append(CostModel.el('td', amount + ' font-semibold', CostModel.money(total)));
    row.append(CostModel.el('td', amount + ' font-semibold', CostModel.money(total * 12)));
    row.append(CostModel.el('td', cell));
    row.append(CostModel.el('td', cell));
    body.append(row);
  }

  // One group of bars per scenario, one bar per pricing model. The longest bar is the dearest pod.
  static renderPods(chart) {
    const model = CostModel.MODEL;
    const pricings = Object.keys(model.pricingModels);
    const viable = model.eksScenarios.filter((scenario) => !scenario.notViable);
    const max = Math.max(...viable.flatMap((scenario) => pricings.map((pricing) => CostModel.podMonthly(scenario, pricing))));

    chart.replaceChildren();
    model.eksScenarios.forEach((scenario) => {
      const group = CostModel.el('div', 'gap-x-6 gap-y-2 grid grid-cols-1 items-center lg:grid-cols-[19rem_minmax(0,1fr)]');
      const label = CostModel.el('p', 'font-semibold text-[1.1875rem] ' + (scenario.recommended ? 'text-indigo-700' : 'text-gray-900'), scenario.label);
      group.append(label);

      if (scenario.notViable) {
        group.append(CostModel.el('p', 'bg-red-50 border border-red-200 px-4 py-2.5 rounded text-[1.0625rem] text-red-800', scenario.note));
      } else {
        const bars = CostModel.el('div', 'space-y-1.5');
        pricings.forEach((pricing) => {
          const value = CostModel.podMonthly(scenario, pricing);
          const line = CostModel.el('div', 'flex gap-3 items-center');
          const track = CostModel.el('div', 'flex-1 min-w-0');
          const bar = CostModel.el('div', 'h-7 rounded-r ' + CostModel.BAR_COLORS[pricing]);
          bar.style.width = (value / max * 100).toFixed(2) + '%';
          bar.title = model.pricingModels[pricing];
          track.append(bar);
          line.append(track);
          line.append(CostModel.el('span', 'font-semibold tabular-nums text-[1.1875rem] text-gray-900 text-right w-18', CostModel.money(value)));
          bars.append(line);
        });
        group.append(bars);
      }
      chart.append(group);
    });
  }

  // One row per scenario and pricing model, with the bill split into base, spare node and customer pods.
  static renderAllIn(body) {
    const model = CostModel.MODEL;
    const state = CostModel.state;
    const pricings = Object.keys(model.pricingModels);
    const viable = model.eksScenarios.filter((scenario) => !scenario.notViable);
    const max = Math.max(...viable.flatMap((scenario) => pricings.map((pricing) => CostModel.eks(scenario, pricing, state.customers, state.natUnits).total)));
    const cell = 'px-5 py-3';
    const amount = cell + ' tabular-nums text-right whitespace-nowrap';

    body.replaceChildren();
    model.eksScenarios.forEach((scenario) => {
      if (scenario.notViable) {
        const row = CostModel.el('tr', 'border-gray-300 border-t-2');
        row.append(CostModel.el('td', cell + ' font-semibold text-gray-900', scenario.label));
        const note = CostModel.el('td', cell + ' text-red-700', scenario.note);
        note.colSpan = 5;
        row.append(note);
        body.append(row);
        return;
      }

      pricings.forEach((pricing, index) => {
        const cost = CostModel.eks(scenario, pricing, state.customers, state.natUnits);
        const pick = scenario.id === model.recommendedScenario.scenario && pricing === model.recommendedScenario.pricing;
        const row = CostModel.el('tr', (index === 0 ? 'border-gray-300 border-t-2' : 'border-gray-200 border-t') + (pick ? ' bg-indigo-50' : ''));
        row.append(CostModel.el('td', cell + ' font-semibold text-gray-900', index === 0 ? scenario.label : ''));
        const name = CostModel.el('td', cell + ' whitespace-nowrap' + (pick ? ' font-semibold text-indigo-700' : ''), model.pricingModels[pricing]);
        row.append(name);
        row.append(CostModel.el('td', amount, CostModel.money(cost.pod)));
        row.append(CostModel.el('td', amount + ' font-semibold text-gray-900', CostModel.money(cost.total)));
        row.append(CostModel.el('td', amount + ' font-semibold text-gray-900', CostModel.money(cost.perCustomer)));

        const chart = CostModel.el('td', cell + ' min-w-56 w-[28%]');
        const stack = CostModel.el('div', 'flex h-6 overflow-hidden rounded');
        stack.style.width = (cost.total / max * 100).toFixed(2) + '%';
        [['bg-gray-700', cost.base, 'Base'], ['bg-orange-500', cost.spare, 'Spare node'], ['bg-indigo-600', cost.pods, 'Customer pods']].forEach(([color, value, title]) => {
          const part = CostModel.el('div', color);
          part.style.width = (value / cost.total * 100).toFixed(2) + '%';
          part.title = title + ' ' + CostModel.money(value);
          stack.append(part);
        });
        chart.append(stack);
        row.append(chart);
        body.append(row);
      });
    });
  }
}

if (typeof document !== 'undefined') {
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', () => CostModel.attach());
  } else {
    CostModel.attach();
  }
}

if (typeof module !== 'undefined') {
  module.exports = CostModel;
}

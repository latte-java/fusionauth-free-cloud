/*
 * FusionAuth Free Cloud: restyles the dashboard and report charts through Chart.js's own defaults, so FusionAuth's
 * chart code stays as it is.
 *
 * It loads as a module right after entrypoints/admin/main.js, which puts Chart.js on window, and before the pages draw
 * their charts when the document is ready.
 */
const Chart = window.Chart;

if (Chart) {
  const indigo = FusionAuth.UI.Colors.brand;
  const global = Chart.defaults.global;
  const number = new Intl.NumberFormat(FusionAuth.LanguageTag || undefined).format;

  global.defaultFontFamily = getComputedStyle(document.body).fontFamily;
  global.defaultFontColor = '#64748b';
  global.defaultFontSize = 12;

  // A report chart without a set height is three times as wide as it is tall, rather than two, so it fits on the
  // screen with its controls.
  global.aspectRatio = 3;

  // One tooltip for the whole column under the pointer, so a thin line need not be hit exactly. The count in it is
  // formatted like the axis.
  global.hover.mode = 'index';
  global.hover.intersect = false;
  Object.assign(global.tooltips, {
    mode: 'index',
    intersect: false,
    backgroundColor: '#334155',
    titleFontSize: 14,
    bodyFontSize: 13,
    titleFontStyle: '500',
    bodyFontStyle: 'normal',
    xPadding: 10,
    yPadding: 8,
    cornerRadius: 4,
    caretSize: 5,
    displayColors: false
  });
  global.tooltips.callbacks.title = ([item], data) => data.labels[item.index];
  global.tooltips.callbacks.label = (item, data) => {
    const dataset = data.datasets[item.datasetIndex];
    return `${dataset.label}: ${number(dataset.data[item.index])}`;
  };

  // Monotone curves do not swing past the points, and the points show only under the pointer
  global.elements.line.cubicInterpolationMode = 'monotone';
  global.elements.line.borderWidth = 2;
  Object.assign(global.elements.point, {radius: 0, hoverRadius: 4, hitRadius: 12, hoverBorderWidth: 2});
  global.datasets.bar.maxBarThickness = 28;
  global.datasets.bar.categoryPercentage = 0.7;

  // Counts are whole numbers, so the axis has no 0.5 ticks. Only the value axis has grid lines.
  Chart.scaleService.updateScaleDefaults('linear', {
    gridLines: {color: 'rgba(148, 163, 184, 0.2)', zeroLineColor: 'rgba(148, 163, 184, 0.45)', drawBorder: false},
    ticks: {precision: 0, padding: 8, maxTicksLimit: 6}
  });
  Chart.scaleService.updateScaleDefaults('category', {
    gridLines: {display: false, drawBorder: false},
    ticks: {padding: 8, maxRotation: 0, autoSkipPadding: 16}
  });

  Chart.plugins.register({
    // A legend of one series repeats the chart's heading.
    //
    // A report chart is no taller than the room left in the window under its top, so all of it shows when the page
    // loads. The room leaves out the card's padding under the chart and the page's (76px). The dashboard's chart has a
    // set height, so it keeps no ratio.
    beforeInit(chart) {
      if ((chart.data.datasets || []).length < 2) {
        chart.options.legend.display = false;
      }

      if (chart.options.maintainAspectRatio) {
        const top = chart.canvas.getBoundingClientRect().top + window.scrollY;
        const room = Math.max(window.innerHeight - top - 76, 200);
        const width = Chart.helpers.getMaximumWidth(chart.canvas);
        const height = Math.min(room, Math.max(200, width / chart.aspectRatio));
        chart.aspectRatio = width / height;
      }
    },

    // Bars are solid, without the outline FusionAuth gives them. The points under the pointer are white with a colored
    // ring.
    beforeUpdate(chart) {
      const bar = chart.config.type === 'bar';
      chart.data.datasets.forEach(dataset => {
        dataset._faOriginal = dataset._faOriginal || {backgroundColor: dataset.backgroundColor, borderWidth: dataset.borderWidth};
        dataset.pointBackgroundColor = '#ffffff';
        dataset.backgroundColor = bar ? `rgba(${indigo}, 0.85)` : dataset._faOriginal.backgroundColor;
        dataset.hoverBackgroundColor = bar ? `rgba(${indigo}, 1)` : undefined;
        dataset.borderWidth = bar ? 0 : dataset._faOriginal.borderWidth;
      });
    }
  });
}

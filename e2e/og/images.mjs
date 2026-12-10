// Makes the share image of each public page: the picture a chat app or a social site shows next to a link to it.
// Each one is web/static/images/og/<name>.png, 1200 by 630, and is committed.
//
// The figures on the cost and build time images are read from the running app, so the app must be running. Run this
// again after a figure in a headline below changes: `latte og-images`.
//
// APP_URL is where the app answers. The default is the port `latte run` listens on.
import { chromium } from '@playwright/test';
import { fileURLToPath } from 'node:url';

const APP_URL = process.env.APP_URL ?? 'http://localhost:8080';
const CARD = new URL('./card.html', import.meta.url);
const IMAGES = fileURLToPath(new URL('../../web/static/images/og/', import.meta.url));

const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 1200, height: 630 } });

/** Reads the text of each named figure from a page of the app, once the page has filled them all in. */
async function figures(path, attribute, names) {
  await page.goto(APP_URL + path);
  const result = {};
  for (const name of names) {
    const figure = page.locator(`[${attribute}="${name}"]`).first();
    await figure.filter({ hasText: /\S/ }).waitFor();
    result[name] = (await figure.textContent()).trim();
  }
  return result;
}

const cost = await figures('/costs', 'data-cost', ['baseMonthly', 'heroPod', 'heroPerCustomer', 'target', 'targetShort', 'heroTotal']);
const build = await figures('/build-time', 'data-figure', ['total-hours', 'people-hours', 'claude-hours', 'calendar-days', 'hours-times']);

const cards = {
  'home': {
    kicker: 'FusionAuth Free Cloud',
    headline: 'Your own <b>FusionAuth</b>, free in the cloud.',
    hero: true,
    stats: [
      { value: 'Under a minute', label: 'To get started' },
      { value: 'No credit card', label: 'Free to use' },
      { value: 'Nothing to install', label: 'We run the servers' },
    ],
  },
  'costs': {
    kicker: 'FusionAuth Free Cloud · Cost model',
    headline: `~<b>${cost.baseMonthly}</b>/month fixed, then ~<b>${cost.heroPod}</b> per free customer.`,
    stats: [
      { value: cost.heroPerCustomer, label: 'All-in per customer / month' },
      { value: cost.baseMonthly, label: 'Base cost / month' },
      { value: cost.heroTotal, label: `Total / month at ${cost.targetShort} customers` },
    ],
  },
  'build-time': {
    kicker: 'FusionAuth Free Cloud · Build time',
    headline: `Built in <b>${build['total-hours']} hours</b> over <b>${build['calendar-days']} days</b>. The estimate was <b>3 months</b>.`,
    stats: [
      { value: build['hours-times'], label: 'Fewer working hours' },
      { value: `${build['people-hours']} hours`, label: 'People' },
      { value: `${build['claude-hours']} hours`, label: 'Claude' },
    ],
  },
};

for (const [name, card] of Object.entries(cards)) {
  await page.goto(`${CARD}?${encodeURIComponent(JSON.stringify(card))}`);
  await page.evaluate(() => document.fonts.ready);
  await page.screenshot({ path: `${IMAGES}${name}.png` });
  console.log(`Wrote [web/static/images/og/${name}.png]`);
}

await browser.close();

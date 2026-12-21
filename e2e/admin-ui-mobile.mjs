// Run independently of the cloud stack against the admin UI kickstart on port 9031.
import assert from 'node:assert/strict';
import { chromium, webkit } from '@playwright/test';

const engine = process.argv[2] ?? 'chromium';
assert(['chromium', 'webkit'].includes(engine), 'Choose chromium or webkit');
const browser = await (engine === 'webkit' ? webkit : chromium).launch();

try {
  const page = await browser.newPage({
    baseURL: 'http://localhost:9031/admin/',
    isMobile: true,
    hasTouch: true,
    viewport: { width: 390, height: 664 },
  });
  page.setDefaultTimeout(5000);
  await page.goto('./');
  await page.locator('[name=loginId]').fill('admin@fusionauth.io');
  await page.locator('[name=password]').fill('password');
  await page.locator('[name=password]').press('Enter');
  await page.locator('.app-content').waitFor();

  for (const path of ['application/', 'tenant/']) {
    await page.goto(path);
    await page.waitForFunction(() => customElements.get('el-dropdown') && document.fonts.status === 'loaded');
    const row = page.locator('main tbody tr').first();
    await row.locator('el-dropdown > button').first().tap();
    await row.locator('a[href*="/view/"]:visible').tap();
    const dialog = page.locator('.prime-dialog.open');
    await dialog.waitFor();
    const close = dialog.locator('header button[data-dialog-role="close-button"]');

    // Keep the same dialog open through rotation and a reduction in available height.
    for (const [width, height] of [[390, 664], [844, 390], [375, 320], [320, 568]]) {
      await page.setViewportSize({ width, height });
      const label = `${engine} ${path} View at ${width}×${height}`;
      const box = await dialog.boundingBox();
      assert(box && box.y >= 0 && box.y + box.height <= height, label + ' extends past the viewport');
      assert(box.x >= 0 && box.x + box.width <= width && box.width >= width * 0.9, label + ' has the wrong width or position');
      const body = dialog.locator('main').first();
      const reachedEnd = await body.evaluate(el => {
        el.scrollTop = el.scrollHeight;
        return el.clientHeight > 0 && el.scrollTop + el.clientHeight >= el.scrollHeight - 1;
      });
      assert(reachedEnd, label + ' cannot scroll to the last field');
      for (const part of [dialog.locator('header').first(), close, dialog.locator('footer').last()]) {
        const rect = await part.boundingBox();
        assert(rect && rect.y >= 0 && rect.y + rect.height <= height, label + ' lost the heading or a close control');
      }
      await checkWidth(body, label);
    }
    await close.tap();
    await dialog.waitFor({ state: 'hidden' });
    await page.setViewportSize({ width: 390, height: 664 });
  }

  for (const width of [320, 390]) {
    await page.setViewportSize({ width, height: 664 });
    for (const path of ['application/', 'user/', 'webhook/add', 'report/login']) {
      const label = `${engine} ${path} at ${width}px`;
      await page.goto(path);
      await page.locator('main input:visible, main select:visible').first().waitFor();
      await checkWidth(page.locator('html'), label);
      const controls = page.locator('.app-content :is(input:not([type=checkbox], [type=radio]), select:not(.pagination select), textarea):visible');
      const small = await controls.evaluateAll(fields => fields.filter(el => parseFloat(getComputedStyle(el).fontSize) < 16)
        .map(el => el.name || el.id || el.tagName));
      assert.deepEqual(small, [], label + ' has controls below 16px: ' + small.join(', '));
      if (path === 'webhook/add') {
        await checkWidth(page.locator('#webhook-form .card').first(), label + ' form card');
      }
    }
  }
  // The card supplies the gutter. Check the first visible column, including when Keys hides its ID.
  for (const path of ['application/', 'system/audit-log/', 'key/']) {
    await page.goto(path);
    const table = page.locator('main table.listing').first();
    await table.waitFor();
    for (const width of [320, 390, 1360]) {
      await page.setViewportSize({ width, height: 664 });
      const label = engine + ' ' + path + ' at ' + width;
      const edges = await table.evaluate(el => {
        const card = el.closest('.card');
        const field = card.querySelector('form input[type=text]').getBoundingClientRect();
        const heading = [...el.tHead.rows[0].cells].find(cell => cell.offsetWidth);
        const row = el.tBodies[0].rows[0];
        const first = [...row.cells].find(cell => cell.offsetWidth);
        const start = cell => cell.getBoundingClientRect().left + parseFloat(getComputedStyle(cell).paddingLeft);
        return {
          inset: field.left - card.getBoundingClientRect().left,
          offsets: [start(heading), start(first), card.querySelector('.pagination').getBoundingClientRect().left]
            .map(x => x - field.left),
        };
      });
      assert(edges.offsets.every(dx => Math.abs(dx) <= 1), label + ' misaligned search, table or pagination');
      assert(width >= 640 || edges.inset <= 16, label + ' excessive card padding');
      await checkWidth(table.locator('..'), label + ' table');
    }
  }
  await page.setViewportSize({ width: 390, height: 664 });

  await page.goto('webhook/add');
  const icon = page.locator('svg.tooltip-icon:visible').first();
  const tip = page.locator('fa-tooltip:popover-open');
  await icon.tap();
  await tip.waitFor();
  assert.equal(await tip.getAttribute('id'), await icon.getAttribute('popovertarget'));
  const bubble = tip.locator('div').first();
  await page.waitForFunction(() => getComputedStyle(document.querySelector('fa-tooltip:popover-open')).opacity === '1');
  const rect = await bubble.boundingBox();
  assert(rect.x >= 0 && rect.x + rect.width <= 390, 'Tooltip extends past the screen');
  await icon.tap();
  await tip.waitFor({ state: 'hidden' });
  await icon.tap();
  await tip.waitFor();
  await page.locator('h1').first().tap();
  await tip.waitFor({ state: 'hidden' });

  await page.goto('system/login-record/');
  const summary = page.locator('#login-record-content tbody tr').first();
  const toggle = summary.locator('[aria-controls]');
  const detail = page.locator('#' + await toggle.getAttribute('aria-controls'));
  for (const width of [320, 390, 844]) {
    await page.setViewportSize({ width, height: 664 });
    const before = await summary.boundingBox();
    await toggle.tap();
    await detail.waitFor();
    const textStyle = el => {
      const style = getComputedStyle(el);
      return [style.fontFamily, style.fontSize, style.fontWeight];
    };
    assert.deepEqual(await detail.locator('dd:visible').first().evaluate(textStyle), await toggle.evaluate(textStyle));
    assert.equal(await toggle.getAttribute('aria-expanded'), 'true');
    assert.equal((await summary.boundingBox()).height, before.height, 'Expansion changed summary height');
    assert(Math.abs((await detail.boundingBox()).width - before.width) <= 1, 'Details should span the table');
    const hiddenColumns = await summary.locator('td').filter({ visible: false }).count();
    assert.equal(await detail.locator('dt:visible').count(), hiddenColumns, 'Show only hidden columns');
    await checkWidth(page.locator('html'), 'Login Records at ' + width);
    if (width === 844) {
      const pageSize = page.locator('.pagination select:visible').first();
      assert.equal((await pageSize.evaluate(textStyle))[1], (await toggle.evaluate(textStyle))[1], 'Pagination font size');
      const application = await summary.locator('td:visible').nth(1).boundingBox();
      const id = await detail.locator('dd:visible').nth(1).boundingBox();
      assert(Math.abs(id.x - application.x) < 16, 'Application ID should start beneath Application');
      await page.setViewportSize({ width: 1440, height: 900 });
      await toggle.waitFor({ state: 'hidden' });
      await detail.waitFor({ state: 'hidden' });
      await page.setViewportSize({ width, height: 664 });
    }
    await toggle.tap();
    await detail.waitFor({ state: 'hidden' });
    assert.equal(await toggle.getAttribute('aria-expanded'), 'false');
  }

  // Exercise live widget states. The initial page alone misses generated and replaced controls.
  await page.goto('report/login');
  const query = page.locator('.report-filters [name=q]');
  const clear = page.locator('[data-clear-input="q"]');
  const userId = page.locator('.report-filters [name=userId]');
  assert(await clear.isHidden());
  await query.pressSequentially('admin');
  const result = page.locator('.autocomplete a[data-value]').first();
  await result.waitFor();
  const selectedId = await result.getAttribute('data-value');
  await result.tap();
  assert.equal(await userId.inputValue(), selectedId);
  for (const width of [320, 1360]) {
    await page.setViewportSize({ width, height: 750 });
    const field = await query.boundingBox();
    const button = await clear.boundingBox();
    assert(button && button.x >= field.x && button.x + button.width <= field.x + field.width &&
      button.y >= field.y && button.y + button.height <= field.y + field.height, 'Clear outside search at ' + width);
    assert.equal(await clear.evaluate(el => getComputedStyle(el).backgroundColor), 'rgba(0, 0, 0, 0)');
  }
  await clear.press('Enter');
  assert.equal(await query.inputValue(), '');
  assert.equal(await userId.inputValue(), '');
  assert(await query.evaluate(el => document.activeElement === el));
  assert(await clear.isHidden());
  await query.pressSequentially('admin');
  await result.waitFor();
  await clear.tap();
  await result.waitFor({ state: 'hidden' });

  // Clearing via the keyboard must also invalidate the selected user in subsequent chart requests.
  const nextReport = () => page.waitForRequest(request => new URL(request.url()).pathname === '/ajax/report/login');
  await query.pressSequentially('admin');
  const filtered = nextReport();
  await result.tap();
  assert.equal(new URL((await filtered).url()).searchParams.get('userId'), selectedId);
  await query.selectText();
  const cleared = nextReport();
  await query.press('Backspace');
  assert(!new URL((await cleared).url()).searchParams.has('userId'));
  assert.equal(await userId.inputValue(), '');
  const changed = nextReport();
  await page.locator('.report-filters select[name=interval]').selectOption({ index: 1 });
  assert(!new URL((await changed).url()).searchParams.has('userId'));
  await query.pressSequentially('admin');
  await result.tap();
  await query.fill('replacement');
  assert.equal(await userId.inputValue(), '');
  assert.equal(await query.inputValue(), 'replacement');

  // A wide touch viewport still has no hover. Check the mouse state in a desktop context.
  const desktop = await browser.newPage({ storageState: await page.context().storageState() });
  desktop.setDefaultTimeout(5000);
  await desktop.goto(page.url());
  await desktop.locator('.report-filters [name=q]').fill('admin');
  const reset = desktop.locator('[data-clear-input="q"]');
  const background = () => reset.evaluate(el => getComputedStyle(el).backgroundColor);
  const resting = await background();
  assert.equal(resting, 'rgba(0, 0, 0, 0)');
  await reset.hover();
  await desktop.waitForFunction(color => getComputedStyle(document.querySelector('[data-clear-input="q"]')).backgroundColor !== color, resting);
  await desktop.mouse.move(0, 0);
  await desktop.waitForFunction(color => getComputedStyle(document.querySelector('[data-clear-input="q"]')).backgroundColor === color, resting);
  await desktop.close();

  await page.goto('user/');
  const manage = page.locator('a[href*="/user/manage/"]').first();
  await page.goto(await manage.getAttribute('href'));
  await page.setViewportSize({ width: 320, height: 664 });
  const id = await page.locator('#user-manage-script').getAttribute('data-user-id');
  assert(id);
  await checkWidth(page.locator('html'), 'Manage User at 320px');
  // Exercise the actual copy widget without changing the developer's clipboard.
  await page.evaluate(() => Object.defineProperty(navigator, 'clipboard', {
    value: { writeText: async text => { window.copiedUserId = text; } }
  }));
  await page.locator('#upper-details-container [data-copy-source="managed-user-id"]').tap();
  assert.equal(await page.evaluate(() => window.copiedUserId), id);

  await page.goto('user-action/add');
  const temporal = page.locator('#userAction_temporal');
  const optionsPanel = page.locator('#time-based-options');
  for (const enabled of [true, false, true, false]) {
    await temporal.tap();
    assert.equal(await temporal.isChecked(), enabled);
    // Both directions should pass through a partial height before the switch unlocks.
    await page.waitForFunction(() => {
      const panel = document.getElementById('time-based-options');
      return panel.offsetHeight > 0 && panel.offsetHeight < panel.scrollHeight;
    });
    await optionsPanel.and(page.locator(enabled ? '.open' : '.hidden')).waitFor({ state: 'attached' });
    assert.equal(await page.locator('#userAction_preventLogin').isEnabled(), enabled);
    assert.equal(await page.locator('#userAction_sendEndEvent').isEnabled(), enabled);
  }

  await page.goto('form/add');
  await page.locator('#form-step-table .empty-row td').waitFor();
  await page.goto('application/add');
  await page.getByRole('tab', { name: 'Identities', exact: true }).tap();
  await checkTemplateNames(page);
  await page.goto('tenant/');
  await page.locator('tbody a[href*="/tenant/edit/"]:visible').first().tap();
  await page.getByRole('tab', { name: 'Identities', exact: true }).tap();
  await checkTemplateNames(page);
  for (const text of ['No email templates defined', 'No message templates defined']) {
    assert(await page.getByText(text, { exact: true }).count() <= 1, 'Repeated tenant notice: ' + text);
  }
  await page.getByRole('tab', { name: 'Email', exact: true }).click();
  const send = page.locator('#send-test-email');
  await send.waitFor();
  await page.setViewportSize({ width: 390, height: 664 });
  await checkWidth(page.locator('html'), 'Tenant email');
  // Tap the padding, not the label. Only open the dialog, never submit the test email.
  await send.tap({ position: { x: 4, y: 5 } });
  const smtp = page.locator('.prime-dialog.open');
  await smtp.locator('input[name=email]').waitFor();
  assert.equal(await smtp.count(), 1);
  await smtp.locator('header button[data-dialog-role="close-button"]').tap();
  await smtp.waitFor({ state: 'hidden' });

  console.log(`Admin UI mobile checks passed in ${engine}.`);
} finally {
  await browser.close();
}

// An inner table can scroll horizontally. The surrounding page, dialog body or card should fit.
async function checkWidth(locator, label) {
  const overflow = await locator.evaluate(el => el.scrollWidth - el.clientWidth);
  assert(overflow <= 1, `${label} overflows horizontally by ${overflow}px`);
}

// A fresh kickstart may have no templates. Check both channels whenever options are present.
async function checkTemplateNames(page) {
  const grid = page.locator('[name$=".forgotPasswordEmailTemplateId"]').first().locator('xpath=ancestor::fieldset[1]');
  await grid.waitFor({ state: 'attached' });
  const names = await grid.locator('select').evaluateAll(fields => fields.map(el => el.getAttribute('aria-label')));
  assert(names.every(name => /.+, (Email|Phone)$/.test(name)), 'Expected event and channel on template selects');
  assert.equal(new Set(names).size, names.length, 'Template controls need distinct names');
}

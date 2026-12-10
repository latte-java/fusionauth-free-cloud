import { expect, test, type Browser, type BrowserContext, type Page } from '@playwright/test';
import { mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { APP, AUTH, CLIENT_ID, EMAIL_DOMAIN, INSTANCE_TIMEOUT, PREFIX, PROVISIONING } from '../lib/env';
import { query, sql } from '../lib/db';
import { clearMail, htmlView, waitForLink } from '../lib/mail';

// The path a new Free Cloud user takes, walked in a real browser against the local stack: read the brochure page,
// register, choose a cloud id, watch the instance being created, land in the account, log out, come back, mistype a
// password, and reset it through the email. Every page is saved to e2e/screenshots, numbered in the order it was seen, so a person can
// review the whole path without clicking it.

const run = Date.now().toString(36);
const cloudId = `${PREFIX}${run}`;
const email = `${PREFIX}owner-${run}${EMAIL_DOMAIN}`;
// Test-only passwords for the user this run creates. The user is deleted from the local FusionAuth when the run ends.
const firstPassword = `First-${run}-Aa1!`;
const secondPassword = `Second-${run}-Bb2!`;

const AUTH_PATTERN = AUTH.replaceAll('.', '\\.');
const RESET_LINK = new RegExp(`${AUTH_PATTERN}/password/change/[^\\s"<]+`);

const shots = fileURLToPath(new URL('../screenshots', import.meta.url));
let shotNumber = 0;
const problems: string[] = [];

async function shot(page: Page, name: string): Promise<void> {
  mkdirSync(shots, { recursive: true });
  shotNumber += 1;
  // Let fonts, the panel image and any transition finish, so no screenshot catches a half-drawn page.
  await page.waitForLoadState('networkidle');
  await page.waitForTimeout(500);
  await page.screenshot({ path: `${shots}/${String(shotNumber).padStart(2, '0')}-${name}.png`, fullPage: true });
}

/** A fresh browser, as a different person would have, that records script errors and failed requests. */
async function person(browser: Browser, who: string, expected: RegExp[] = []): Promise<{ context: BrowserContext; page: Page }> {
  const context = await browser.newContext();
  const page = await context.newPage();
  page.on('pageerror', (error) => problems.push(`${who}: script error on ${page.url()}: ${error.message}`));
  page.on('console', (message) => {
    // The browser logs every 4xx page load as a console error. The ones a step causes on purpose are passed in.
    if (message.type() === 'error' && !expected.some((pattern) => pattern.test(message.text()))) {
      problems.push(`${who}: console error on ${page.url()}: ${message.text()}`);
    }
  });
  page.on('response', (response) => {
    if (response.status() >= 500) {
      problems.push(`${who}: ${response.status()} from ${response.url()}`);
    }
  });
  return { context, page };
}

/** The brochure page is where a person that is not logged in starts. Its log in link leads to the login page. */
async function toLogin(page: Page): Promise<void> {
  await expect(page).toHaveURL(`${APP}/`);
  await page.getByRole('navigation', { name: 'Main' }).getByRole('link', { name: 'Log in' }).click();
}

async function logIn(page: Page, loginId: string, password: string): Promise<void> {
  await expect(page).toHaveURL(new RegExp(`${AUTH_PATTERN}/oauth2/authorize`));
  await page.locator('#loginId').fill(loginId);
  await page.locator('#password').fill(password);
  await page.locator('#submit-button').click();
}

test('register, choose a cloud id, log out and back in, forgot password, delete the instance', async ({ browser }) => {
  await clearMail(email);
  let password = firstPassword;

  // ---- A new person arrives at the app and sees the brochure page without logging in.
  const owner = await person(browser, 'owner');
  await owner.page.goto(`${APP}/`);
  await expect(owner.page).toHaveURL(`${APP}/`);
  await expect.soft(owner.page.getByRole('heading', { level: 1 }), 'the brochure page has its own heading').toHaveText('Your own FusionAuth, free in the cloud.');
  await expect.soft(owner.page.getByText('under a minute').first(), 'the brochure page says how long it takes to get started').toBeVisible();
  await shot(owner.page, 'brochure');

  // ---- The brochure page's log in link leads to the login page.
  await toLogin(owner.page);
  await expect(owner.page).toHaveURL(new RegExp(`${AUTH_PATTERN}/oauth2/authorize`));
  await expect.soft(owner.page.getByRole('heading', { level: 1 }), 'the login page has its own heading').toHaveText('Account Login');
  await expect.soft(owner.page.locator('html'), 'the login page shows the returning panel').toHaveAttribute('data-fafc-context', 'returning');
  await expect.soft(owner.page.getByRole('link', { name: 'FusionAuth Free Cloud home' }), 'the logo on the login page leads back to the home page').toHaveAttribute('href', `${APP}/`);
  await shot(owner.page, 'login');

  // ---- The layout control stays hidden until the cursor reaches the bottom right corner, then swaps the panels.
  const flip = owner.page.getByRole('group', { name: 'Page layout' });
  await expect.soft(flip, 'the layout control is hidden at rest').toHaveCSS('opacity', '0');
  await owner.page.locator('#fafc-flip-zone').hover();
  await expect.soft(flip, 'the layout control shows in the corner').toHaveCSS('opacity', '1');
  await owner.page.locator('#fafc-flip-button').click();
  await expect.soft(owner.page.locator('html'), 'the panels are swapped').toHaveAttribute('data-fafc-flip', /.+/);
  await shot(owner.page, 'login-flipped');
  await owner.page.locator('#fafc-flip-button').click();
  await owner.page.mouse.move(10, 10);

  // ---- The brochure page's button starts a registration, without the login page in between.
  await owner.page.goto(`${APP}/`);
  await owner.page.getByRole('link', { name: 'Create my free instance' }).first().click();
  await expect(owner.page).toHaveURL(new RegExp(`${AUTH_PATTERN}/oauth2/register`));

  // ---- Registration, first with nothing filled in to see the error state.
  await expect.soft(owner.page.locator('html'), 'registration shows the setup panel').toHaveAttribute('data-fafc-context', 'setup');
  await expect.soft(owner.page.getByText('Already have an account?'), 'the registration page asks whether the person has an account').toBeVisible();
  await expect.soft(owner.page.getByRole('link', { name: 'Login', exact: true }), 'the registration page links to the login page').toHaveAttribute('href', /\/oauth2\/authorize/);
  await shot(owner.page, 'register');
  await owner.page.locator('#email').fill('not-an-email');
  await owner.page.locator('#password').fill('short');
  await owner.page.locator('#register-button').click();
  await shot(owner.page, 'register-errors');

  await owner.page.locator('#email').fill(email);
  await owner.page.locator('#password').fill(firstPassword);
  await owner.page.locator('#register-button').click();

  // ---- A user with no organization is sent to the form that creates one.
  await expect(owner.page).toHaveURL(`${APP}/account/organizations/new`);
  await expect(owner.page.getByText(email)).toBeVisible();
  await shot(owner.page, 'organization-new');

  // The browser's own required and maxlength checks are bypassed, so the server's messages are what is shown.
  // Typing the name fills in the host name, until the person types a host name of their own.
  await owner.page.locator('#name').pressSequentially(' E2E  Organization, Inc. ');
  await expect.soft(owner.page.locator('#cloud_id'), 'the name fills in the host name').toHaveValue('e2e-organization-inc');
  await shot(owner.page, 'organization-new-filled');
  await owner.page.locator('#cloud_id').fill('9-Not-Valid-');
  await owner.page.locator('#name').fill('E2E Organization');
  await expect.soft(owner.page.locator('#cloud_id'), 'a typed host name is kept').toHaveValue('9-Not-Valid-');
  await owner.page.locator('form[action="/account/organizations/new"] button').click();
  await expect.soft(owner.page.locator('[data-field-error]').first(), 'an invalid cloud id is explained').toBeVisible();
  await shot(owner.page, 'organization-new-errors');

  await owner.page.locator('#cloud_id').fill(cloudId);
  await owner.page.locator('form[action="/account/organizations/new"] button').click();
  await expect(owner.page).toHaveURL(`${APP}/account/deployment/progress`);
  await expect(owner.page.getByText(cloudId)).toBeVisible();
  await shot(owner.page, 'deployment-progress');

  // ---- The page polls the status and goes to the account home on its own once the deployment is done. When the
  // app's provisioning is on, the app creates a real instance and the walk-through waits for it. When it is off,
  // nothing creates the instance, so the walk-through moves the deployment along itself.
  if (PROVISIONING) {
    await expect.soft(owner.page.locator('[data-state="STARTING_FUSIONAUTH"]'), 'the page follows the deployment').not.toHaveClass(/is-pending/, { timeout: INSTANCE_TIMEOUT });
    await shot(owner.page, 'deployment-progress-later');
    await expect(owner.page, 'the app creates the instance. It needs AWS credentials for that').toHaveURL(`${APP}/account/`, { timeout: INSTANCE_TIMEOUT });
  } else {
    sql(`UPDATE deployments SET state = 'STARTING_FUSIONAUTH' WHERE organization_id = (SELECT id FROM organizations WHERE cloud_id = :'cloudId');`, { cloudId });
    await expect.soft(owner.page.locator('[data-state="STARTING_FUSIONAUTH"]'), 'the page follows the deployment').not.toHaveClass(/is-pending/);
    await shot(owner.page, 'deployment-progress-later');
    sql(`UPDATE deployments SET state = 'DONE' WHERE organization_id = (SELECT id FROM organizations WHERE cloud_id = :'cloudId');`, { cloudId });
    await expect(owner.page).toHaveURL(`${APP}/account/`);
  }
  await expect(owner.page.getByText(cloudId).first()).toBeVisible();
  await shot(owner.page, 'account-home');

  // ---- FusionAuth's own account page, which the theme dresses in the app's shell.
  await owner.page.goto(`${AUTH}/account/?client_id=${CLIENT_ID}`);
  await expect.soft(owner.page.locator('html'), 'the account page uses the account shell').toHaveAttribute('data-fafc-context', 'account');
  await shot(owner.page, 'fusionauth-account');

  // ---- Log out, which ends on the brochure page, then come back and log in.
  await owner.page.goto(`${APP}/logout`);
  await expect(owner.page).toHaveURL(`${APP}/`);
  await shot(owner.page, 'after-logout');
  await toLogin(owner.page);
  await logIn(owner.page, email, firstPassword);
  await expect(owner.page).toHaveURL(`${APP}/account/`);
  await shot(owner.page, 'account-home-after-return');

  // ---- A wrong password shows the login page's error state.
  await owner.page.goto(`${APP}/logout`);
  await toLogin(owner.page);
  await logIn(owner.page, email, 'not-the-password');
  await expect(owner.page).toHaveURL(new RegExp(AUTH_PATTERN));
  await shot(owner.page, 'login-wrong-password');

  // ---- Forgot password, through the email, back to logged in.
  await clearMail(email);
  await owner.page.getByRole('link', { name: 'Forgot your password?' }).click();
  await expect(owner.page).toHaveURL(new RegExp(`${AUTH_PATTERN}/password/forgot`));
  await shot(owner.page, 'forgot-password');
  await owner.page.locator('#loginId').fill(email);
  await owner.page.locator('form[action$="/password/forgot"] button:not([type="button"])').click();
  await shot(owner.page, 'forgot-password-sent');

  const reset = await waitForLink(email, RESET_LINK);
  expect.soft(reset, 'a forgot password email reached Mailpit').not.toBeNull();
  if (reset) {
    const mail = await person(browser, 'mail');
    await mail.page.goto(htmlView(reset.id));
    await shot(mail.page, 'forgot-password-email');
    await mail.context.close();

    await owner.page.goto(reset.link.replaceAll('&amp;', '&'));
    await expect(owner.page).toHaveURL(new RegExp(`${AUTH_PATTERN}/password/change`));
    await shot(owner.page, 'change-password');
    await owner.page.locator('#password').fill(secondPassword);
    await owner.page.locator('#passwordConfirm').fill(secondPassword);
    await owner.page.locator('form[action$="/password/change"] button:not([type="button"])').click();
    password = secondPassword;
    await owner.page.waitForLoadState('networkidle');
    await shot(owner.page, 'after-password-change');
    if (owner.page.url().includes('/oauth2/authorize')) {
      await logIn(owner.page, email, secondPassword);
    }
    await expect.soft(owner.page, 'the owner is logged in after a password reset').toHaveURL(`${APP}/account/`);
    await shot(owner.page, 'account-home-after-reset');
  }

  // ---- A broken login request shows the themed error page, with the details behind a toggle.
  const stranger = await person(browser, 'stranger');
  await stranger.page.goto(`${AUTH}/oauth2/authorize?client_id=${CLIENT_ID}&response_type=code&redirect_uri=${encodeURIComponent('http://localhost:1/not-allowed')}`);
  await expect.soft(stranger.page.getByRole('heading', { level: 1 }), 'a redirect address that is not allowed is refused').toHaveText('Something went wrong');
  await expect.soft(stranger.page.locator('details pre'), 'the error details start hidden').toBeHidden();
  await shot(stranger.page, 'oauth-error');
  await stranger.page.locator('details summary').click();
  await expect.soft(stranger.page.locator('details pre'), 'the error details open').toBeVisible();
  await shot(stranger.page, 'oauth-error-details');

  // ---- A phone-sized look at the pages a person sees most.
  await owner.page.setViewportSize({ width: 390, height: 844 });
  await owner.page.goto(`${APP}/account/`);
  await shot(owner.page, 'mobile-account-home');
  await owner.page.goto(`${AUTH}/account/?client_id=${CLIENT_ID}`);
  await shot(owner.page, 'mobile-fusionauth-account');
  await owner.page.goto(`${APP}/logout`);
  await expect(owner.page).toHaveURL(`${APP}/`);
  await shot(owner.page, 'mobile-brochure');
  await toLogin(owner.page);
  await expect(owner.page).toHaveURL(new RegExp(`${AUTH_PATTERN}/oauth2/authorize`));
  await shot(owner.page, 'mobile-login');
  await owner.page.getByRole('link', { name: 'Register now' }).click();
  await shot(owner.page, 'mobile-register');

  // ---- The owner deletes the instance, so the run leaves nothing behind. With provisioning on, the app deletes the
  // real instance first, and the page waits for it. Then the owner has no organization, and is sent to the form that
  // creates one.
  await owner.page.setViewportSize({ width: 1280, height: 800 });
  await owner.page.goto(`${APP}/account/`);
  await logIn(owner.page, email, password);
  await expect(owner.page).toHaveURL(`${APP}/account/`);
  owner.page.once('dialog', (dialog) => dialog.accept());
  await owner.page.getByRole('button', { name: 'Delete instance' }).click();
  if (PROVISIONING) {
    await expect.soft(owner.page.getByRole('heading', { level: 1 }), 'the page shows that the instance is being deleted').toHaveText('Deleting your instance');
    await shot(owner.page, 'deployment-deleting');
  }
  await expect(owner.page, 'the app deletes the instance and the organization').toHaveURL(`${APP}/account/organizations/new`, { timeout: INSTANCE_TIMEOUT });
  await shot(owner.page, 'after-delete');
  expect.soft(query(`SELECT cloud_id FROM organizations WHERE cloud_id = :'cloudId';`, { cloudId }), 'the organization is gone').toEqual([]);

  expect.soft(problems, 'no script errors, console errors or 5xx responses along the way').toEqual([]);
});

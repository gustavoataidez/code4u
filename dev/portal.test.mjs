import assert from 'node:assert/strict';
import { chromium } from 'playwright';
const origin = 'http://127.0.0.1:' + (process.env.CODE4U_DEV_PORT || '8084');
const browser = await chromium.launch({ channel: 'chrome', headless: true });
try {
  for (const width of [360, 390, 1280]) {
    const context = await browser.newContext({ viewport: { width, height: 800 } });
    await context.route('**/*', route => new URL(route.request().url()).origin === origin
      ? route.continue() : route.abort());
    const page = await context.newPage();
    const errors = [];
    page.on('pageerror', error => errors.push(error.message));
    await page.goto(origin);
    await page.locator('#aUser').fill('cliente-a');
    await page.locator('#aPass').fill('dev-only-login');
    await page.locator('#loginAction').click();
    await page.locator('#pHome .btn').first().waitFor({ timeout: 10000 });
    assert.match(await page.locator('#pHome').innerText(), /(?:Olá|Hello), Cliente sintético A/);
    const date = await page.evaluate(() => publicationTime({ cid: 'c11', date: '2026-01-10', time: '18:30:00' }));
    if ((await page.locator('#pHome').innerText()).includes('Hello')) assert.match(date, /1\/11\/26/);
    assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
    assert.equal(await page.locator('#portalBottom').isVisible(), width <= 960);
    assert.equal(await page.locator('#pNav').isVisible(), width > 960);
    if (width <= 960) {
      await page.locator('#portalBottom button').filter({ hasText: /Mais|More/ }).click();
      await page.locator('#portalMenu button').filter({ hasText: /Financeiro|Finance/ }).click();
    } else {
      await page.locator('#pt-financeiro').click();
    }
    await page.locator('#pFinContent .invitem').first().waitFor({ timeout: 10000 });
    assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
    assert.equal(await page.evaluate(async () => !!(await navigator.serviceWorker.ready).active), true);
    await page.locator('#portalBottom').isVisible() ? await page.locator('#portalBottom button').last().click() : null;
    if (width <= 960) await page.locator('#portalMenu button').filter({ hasText: 'Onboarding' }).click();
    else await page.locator('#pt-onboarding').click();
    await page.locator('#portalOnboarding > *').first().waitFor({ timeout: 10000 });
    assert.deepEqual(errors, []);
    console.log('Portal e navegação validados em ' + width + ' px.');
    await context.close();
  }
} finally {
  await browser.close();
}

// Uses an existing Playwright installation; adds no website dependency.
// DRAFT_PREVIEW_URL selects a running local draft preview.
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import { homedir } from 'node:os';
import { join } from 'node:path';
const require = createRequire(import.meta.url);
const { chromium } = require(process.env.PLAYWRIGHT_PATH || join(homedir(), '.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright'));
const url = process.env.DRAFT_PREVIEW_URL || 'http://127.0.0.1:4367/projects/nba-draft-success/';
const browser = await chromium.launch({ headless: true, ...(process.env.CHROMIUM_PATH ? {executablePath:process.env.CHROMIUM_PATH} : {}) });
try {
  const page = await browser.newPage({ viewport: { width: 1440, height: 1000 } });
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  const project = new URL(url);
  for (const entry of ['/', '/projects/']) {
    await page.goto(new URL(entry, project).href);
    const hook = page.getByRole('link', {name: /Nikola Jokić went 41st/});
    assert.equal(new URL(await hook.getAttribute('href'), project).pathname, project.pathname);
  }
  await page.getByRole('link', {name: /Nikola Jokić went 41st/}).click();
  await page.waitForFunction(() => document.querySelector('[data-surprise-pick]')?.disabled === false);
  assert.equal(await page.locator('main h1').innerText(), 'What is pick No. 41 worth?');
  const reference = page.locator('[data-reference-pick]:visible');
  assert.match(await reference.locator('.estimate').innerText(), /1\.86/);
  const comparison = reference.locator('details').first();
  assert.match(await comparison.locator('summary').first().innerText(), /Similar production.*Saben Lee, 1\.96/);
  await comparison.locator('summary').first().click();
  assert.match(await comparison.locator('article:visible').innerText(), /Saben Lee went No. 38 in 2020/);
  const chooser = comparison.locator('[data-reference-choice]');
  await chooser.selectOption({index:2});
  const summaryChoice = comparison.locator('summary').first().locator('[data-reference-record]:visible');
  assert.equal(await summaryChoice.getAttribute('data-reference-record'), await chooser.inputValue());
  assert.match(await summaryChoice.innerText(), /Cheick Diallo/);
  await page.getByRole('link', {name:/Jokić.*26\.09.*No\. 41/}).click();
  await page.locator('[data-active-player-record]:visible h3', {hasText:/Joki/}).waitFor();
  const record = page.locator('[data-active-player-record]:visible');
  assert.match(await record.innerText(), /26\.09 wins above replacement.*1\.86/);
  await record.getByText('Playing time and impact rating', {exact:true}).click();
  assert.match(await record.innerText(), /4\.06 points per 100 possessions above league average/);
  await page.goBack();
  await reference.waitFor();
  await reference.getByRole('button', {name:/Explain wins above replacement/}).click();
  await reference.getByRole('button', {name:/See all definitions/}).click();
  assert(await page.locator('#draft-definitions').isVisible());
  await page.goto(url);
  await page.locator('[data-chart] > summary').click();
  const chartReset = page.locator('[data-chart-reset]');
  const warView = page.locator('[data-view="war"]');
  assert(await chartReset.isHidden());
  assert.match(await warView.locator('[data-selected-readout]').innerText(), /3\.81 WAR.*1\.86 WAR/);
  assert(await warView.getByText(/4\.60 WAR prediction error/).isHidden());
  await warView.locator('.model-evidence > summary').click();
  assert(await warView.getByText(/4\.60 WAR prediction error/).isVisible());
  await page.locator('[data-measure]').selectOption('rate');
  assert(await chartReset.isVisible());
  assert(await page.locator('[data-view="rate"]').isVisible());
  assert.match(await reference.locator('.estimate').innerText(), /1\.86/);
  await page.locator('[data-pick]').selectOption('38');
  await chartReset.focus();
  await page.keyboard.press('Enter');
  assert.equal(await page.locator('[data-pick]').inputValue(),'41');
  assert.equal(await page.locator('[data-measure]').inputValue(),'war');
  assert(await chartReset.isHidden());
  assert(await page.locator('[data-pick]').evaluate(el=>el===document.activeElement));
  const button = page.locator('[data-surprise-pick]');
  const pick = page.locator('[data-pick]');
  await button.waitFor();
  await page.waitForFunction(() => !document.querySelector('[data-surprise-pick]').disabled);
  // Wait for the real sheet so the test exercises rendering, not its graceful fallback.
  await page.evaluate(async () => {const image = new Image();image.src=document.querySelector('[data-surprise-pick]').dataset.sparkSrc;await image.decode();});
  const original = await pick.inputValue();
  await button.click();
  assert.notEqual(await pick.inputValue(), original);
  assert.equal(await page.locator('main h1').innerText(), `What is pick No. ${await pick.inputValue()} worth?`);
  await page.waitForFunction(() => document.querySelector('[data-pick-spark]').getContext('2d').getImageData(0,0,112,108).data.some((v,i)=>i%4===3&&v>0));
  await page.waitForFunction(() => document.querySelector('[data-pick-spark]').getContext('2d').getImageData(0,0,112,108).data.every((v,i)=>i%4!==3||v===0));
  for (let i=0;i<20;i++) {
    const previous = await pick.inputValue();
    await button.click();
    const current = await pick.inputValue();
    assert.notEqual(current, previous);
    assert(Number(current)>=1 && Number(current)<=60);
    assert.equal(new URL(page.url()).searchParams.get('pick'), current);
  }
  await button.focus();
  const beforeKey = await pick.inputValue();
  await page.keyboard.press('Enter');
  assert.notEqual(await pick.inputValue(), beforeKey);
  assert(await button.evaluate(el => el===document.activeElement));
  assert.equal(await button.evaluate(el => getComputedStyle(el).outlineWidth), '3px');
  const beforeSpace = await pick.inputValue();
  await page.keyboard.press('Space');
  assert.notEqual(await pick.inputValue(), beforeSpace);
  const selected = await pick.inputValue();
  await page.reload();
  assert.equal(await pick.inputValue(), selected);
  for (const width of [1440,375,320]) {
    await page.setViewportSize({width,height:1000});
    assert(await page.evaluate(() => document.documentElement.scrollWidth<=innerWidth+1));
    const box = await button.boundingBox();
    assert(box.height>=44 && box.width>=44);
    assert(box.x>=0 && box.x+box.width<=width);
  }
  await page.emulateMedia({reducedMotion:'reduce'});
  const beforeReduced = await pick.inputValue();
  await button.click();
  assert.notEqual(await pick.inputValue(), beforeReduced);
  assert.equal(await page.locator('[data-pick-spark]').evaluate(el => getComputedStyle(el).display),'none');
  assert(await page.locator('[data-pick-spark]').evaluate(el => el.getContext('2d').getImageData(0,0,112,108).data.every((v,i)=>i%4!==3||v===0)));
  assert((await page.locator('[data-surprise-status]').textContent()).includes(`Pick ${await pick.inputValue()} selected`));
  // Artwork is optional: a failed sprite request must not stop pick selection.
  await page.route('**/*draft-pick-spark*',route=>route.abort());
  await page.reload();
  await page.waitForFunction(() => !document.querySelector('[data-surprise-pick]').disabled);
  const beforeMissing = await pick.inputValue();
  await button.click();
  assert.notEqual(await pick.inputValue(),beforeMissing);
  assert.deepEqual(errors,[]);
  const noScript = await browser.newPage({javaScriptEnabled:false});
  await noScript.goto(url);
  assert(await noScript.locator('[data-surprise-pick]').isDisabled());
  console.log('PASS: both portfolio hooks, opening estimate and comparison, Jokić record, impact units, glossary, chart measure, sprite plays and clears, repeated picks change, URL/reload, Enter/Space/focus, 1440/375/320px reflow and target size, reduced motion, missing artwork and no-JS fallback.');
} finally {
  await browser.close();
}

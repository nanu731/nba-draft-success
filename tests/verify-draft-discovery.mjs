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
  await page.goto(url);
  const button = page.locator('[data-surprise-pick]');
  const pick = page.locator('[data-pick]');
  await button.waitFor();
  await page.waitForFunction(() => !document.querySelector('[data-surprise-pick]').disabled);
  // Wait for the real sheet so the test exercises rendering, not its graceful fallback.
  await page.evaluate(async () => {const image = new Image();image.src=document.querySelector('[data-surprise-pick]').dataset.sparkSrc;await image.decode();});
  const original = await pick.inputValue();
  await button.click();
  assert.notEqual(await pick.inputValue(), original);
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
  console.log('PASS: sprite plays and clears, repeated picks change, URL/reload, Enter/Space/focus, 1440/375/320px reflow and target size, reduced motion, missing artwork and no-JS fallback.');
} finally {
  await browser.close();
}

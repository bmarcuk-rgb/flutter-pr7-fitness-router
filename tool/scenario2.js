// Друга частина скриншотів ПР7: вага → екран вправи, збереження стану вкладки, фільтр, errorBuilder.
module.exports = async ({ page, shot, wait, tapText }) => {
  const base = new URL(page.url()).origin;
  const click = async (name, i = 0) => { try { await page.getByRole('button', { name, exact: false }).nth(i).click({ timeout: 4000 }); } catch (e) { await tapText(name, i).catch(() => {}); } };
  await click('Набрати силу'); await wait(1500);
  await page.goto(base + '/workouts/push/exercise/0', { waitUntil: 'load' }); await wait(5000);
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click()); await wait(800);
  await click('Набрати силу'); await wait(1500); await shot('03_exercise');
  await click('Обрати вагу'); await wait(1500);
  for (let i = 0; i < 4; i++) { await page.mouse.click(237, 445); await wait(250); }
  await shot('04_weight_picker');
  await page.mouse.click(216, 543); await wait(1500); await shot('05_weight_returned');
  await page.mouse.click(206, 810); await wait(1500); await shot('07_progress_tab');
  await page.mouse.click(69, 810); await wait(1500); await shot('08_tab_state_kept');
};

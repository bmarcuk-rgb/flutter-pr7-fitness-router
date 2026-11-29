// Скриншоти для «Що показати» ПР7 (web: deep link = пряма адреса в браузері).
module.exports = async ({ page, shot, wait, tapText }) => {
  const base = new URL(page.url()).origin;
  const click = async (name, i = 0) => { try { await page.getByRole('button', { name, exact: false }).nth(i).click({ timeout: 4000 }); } catch (e) { await tapText(name, i).catch(() => {}); } };
  const sem = () => page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  // 1. Deep link до онбордингу
  await page.goto(base + '/workouts/push', { waitUntil: 'load' }); await wait(5000); await sem(); await wait(800);
  await shot('01_deeplink_redirects_to_onboarding');
  await click('Набрати силу'); await wait(1500); await shot('02_after_onboarding_back_to_deeplink');
  // 2. Вага повертається на екран вправи
  await click('Жим лежачи'); await wait(1200); await shot('03_exercise');
  await click('Обрати вагу'); await wait(1200); for (let i = 0; i < 4; i++) { await click('плюс 2,5'); await wait(150); } await shot('04_weight_picker');
  await click('Готово'); await wait(1200); await shot('05_weight_returned');
  // 3. PopScope
  await page.getByRole('textbox', { name: /Повтори/ }).fill('8').catch(() => {}); await wait(500);
  await click('Back'); await click('Назад'); await wait(1000); await shot('06_popscope_confirm');
  await click('Залишитись'); await wait(800); await click('Записати підхід'); await wait(1200);
  // 4. Стан вкладки зберігається
  await click('Прогрес'); await wait(1200); await shot('07_progress_tab');
  await click('Тренування'); await wait(1200); await shot('08_tab_state_kept');
  // 5. Фільтр і помилка
  await page.goto(base + '/workouts?level=beginner', { waitUntil: 'load' }); await wait(4000); await sem(); await click('Набрати силу'); await wait(1500); await shot('09_filter_query_param');
  await page.goto(base + '/no/such/page', { waitUntil: 'load' }); await wait(4000); await sem(); await click('Набрати силу'); await wait(1500); await shot('10_error_builder');
};

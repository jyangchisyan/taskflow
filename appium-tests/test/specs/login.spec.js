const { expect } = require('@wdio/globals');
const {
  DEMO_USERNAME,
  DEMO_PASSWORD,
  byId,
  waitForId,
  waitForVisibleId,
  resetApp,
  login,
  loginAsDemo
} = require('../helpers/app');

describe('Login', () => {
  beforeEach(async () => {
    await resetApp();
  });

  it('shows the login screen on a fresh launch', async () => {
    await expect(await waitForVisibleId('login.title')).toBeDisplayed();
    await expect(await byId('login.username')).toBeDisplayed();
    await expect(await byId('login.password')).toBeDisplayed();
    await expect(await byId('login.submit')).toBeDisplayed();
    const hint = await (await byId('login.hint')).getText();
    expect(hint).toContain(`${DEMO_USERNAME} / ${DEMO_PASSWORD}`);
  });

  it('rejects an invalid password', async () => {
    await login(DEMO_USERNAME, 'wrong-password');
    const error = await waitForId('login.error');
    await expect(error).toHaveText('帳號或密碼不正確');
    await expect(await byId('login.screen')).toBeDisplayed();
  });

  it('signs in with the demo account', async () => {
    await loginAsDemo();
    await expect(await byId('tasks.summary')).toHaveText('未完成 0 項 · 已完成 0 項');
    await expect(await byId('tasks.empty')).toBeExisting();
  });
});

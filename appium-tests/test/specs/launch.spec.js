const { expect } = require('@wdio/globals');
const {
  byId,
  waitForVisibleId,
  resetApp
} = require('../helpers/app');

describe('Launch', () => {
  beforeEach(async () => {
    await resetApp();
  });

  it('opens the task list on a fresh launch', async () => {
    await expect(await waitForVisibleId('tasks.add')).toBeDisplayed();
    await expect(await byId('tasks.summary')).toHaveText('未完成 0 項 · 已完成 0 項');
    await expect(await byId('tasks.empty')).toBeExisting();
    await expect(await byId('tasks.settings')).toBeExisting();
    await expect(await byId('tasks.grok')).toBeExisting();
  });
});

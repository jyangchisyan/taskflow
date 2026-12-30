const { expect } = require('@wdio/globals');
const {
  byId,
  waitForVisibleId,
  clickId,
  openSheet,
  fillField,
  sendAssistantPrompt,
  resetApp,
  addTask,
  findTaskTitle,
  scrollUntilVisible,
  dismissSettingsKeyboard
} = require('../helpers/app');


describe('Grok', () => {
  beforeEach(async () => {
    await resetApp();
  });

  it('opens the Grok assistant from the task list', async () => {
    await openSheet('tasks.grok', 'grok.prompt');
    await expect(await waitForVisibleId('grok.send')).toBeDisplayed();
    await expect(await byId('grok.testingHint')).toBeExisting();

    await clickId('grok.close');
    await waitForVisibleId('tasks.add');
  });

  it('replies in UI testing mode without calling the API', async () => {
    await openSheet('tasks.grok', 'grok.prompt');
    await expect(await sendAssistantPrompt('幫我排出今天先做哪幾件事')).toHaveText('UI 測試模式已略過 Grok API。');
  });

  it('applies JSON add, update, and delete actions to the task list', async () => {
    await addTask({ title: '待修改任務' });
    await addTask({ title: '待刪除任務' });

    await openSheet('tasks.grok', 'grok.prompt');
    await expect(await sendAssistantPrompt('請更新任務列表')).toHaveText('UI 測試模式已依 JSON 準備任務變更。');
    await expect(await byId('grok.actions')).toBeExisting();
    await scrollUntilVisible('grok.applyActions');
    await clickId('grok.applyActions');
    await expect(await waitForVisibleId('grok.applyResult')).toHaveText(expect.stringMatching(/新增 1 筆/));

    await clickId('grok.close');
    await waitForVisibleId('tasks.add');
    const addedTitle = await findTaskTitle('UI測試新增任務');
    await expect(addedTitle).toBeDisplayed();
    const addedId = (await addedTitle.getAttribute('name')).replace('tasks.row.', '').replace('.title', '');
    await expect(await waitForVisibleId(`tasks.row.${addedId}.tags`)).toHaveText(expect.stringMatching(/UI測試/));
    await expect(await waitForVisibleId(`tasks.row.${addedId}.subtasks`)).toHaveText('子任務 0/1');
    await expect(
      await $(`-ios predicate string:name ENDSWITH ".title" AND label == "待刪除任務"`)
    ).not.toBeExisting();

    await clickId('tasks.filter.done');
    const updatedTitle = await findTaskTitle('待修改任務');
    await expect(updatedTitle).toBeDisplayed();
    const updatedId = (await updatedTitle.getAttribute('name')).replace('tasks.row.', '').replace('.title', '');
    await expect(await waitForVisibleId(`tasks.row.${updatedId}.tags`)).toHaveText(expect.stringMatching(/已修改/));
    await expect(await waitForVisibleId(`tasks.row.${updatedId}.subtasks`)).toHaveText('子任務 1/1');
  });

  it('shows Grok API key status in settings', async () => {
    await openSheet('tasks.settings', 'settings.keyStatus');
    await scrollUntilVisible('settings.keyStatus');
    const status = await (await byId('settings.keyStatus')).getText();
    expect(status).toMatch(/已設定金鑰|尚未設定/);
    await scrollUntilVisible('settings.apiKey');
    await expect(await byId('settings.apiKey')).toBeExisting();
  });

  it('keeps the Grok API key in Keychain after relaunch', async () => {
    await openSheet('tasks.settings', 'settings.keyStatus');
    await scrollUntilVisible('settings.keyStatus');
    const hadKey = /已設定金鑰/.test(await (await byId('settings.keyStatus')).getText());

    if (!hadKey) {
      await scrollUntilVisible('settings.apiKey');
      await fillField('settings.apiKey', 'keychain-test-key');
      await dismissSettingsKeyboard();
      await scrollUntilVisible('settings.saveKey');
      await clickId('settings.saveKey');
      await expect(await byId('settings.keyStatus')).toHaveText(expect.stringMatching(/已設定金鑰/));
    }

    await driver.execute('mobile: terminateApp', { bundleId: 'com.samueljiang.TaskFlow' });
    await driver.execute('mobile: launchApp', {
      bundleId: 'com.samueljiang.TaskFlow',
      arguments: ['-UITesting']
    });
    await waitForVisibleId('tasks.add');

    await openSheet('tasks.settings', 'settings.keyStatus');
    await scrollUntilVisible('settings.keyStatus');
    await expect(await byId('settings.keyStatus')).toHaveText(expect.stringMatching(/已設定金鑰/));

    if (!hadKey) {
      await scrollUntilVisible('settings.clearKey');
      await clickId('settings.clearKey');
      await expect(await byId('settings.keyStatus')).toHaveText(expect.stringMatching(/尚未設定/));
    }
  });
});

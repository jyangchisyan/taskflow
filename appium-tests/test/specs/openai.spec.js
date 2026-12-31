const { expect } = require('@wdio/globals');
const {
  byId,
  waitForVisibleId,
  clickId,
  openSheet,
  fillField,
  sendAssistantPrompt,
  resetApp,
  scrollUntilVisible,
  scrollUntilVisibleByDistance,
  dismissSettingsKeyboard
} = require('../helpers/app');

describe('OpenAI', () => {
  beforeEach(async () => {
    await resetApp();
  });

  it('shows OpenAI API key status in settings', async () => {
    await openSheet('tasks.settings', 'settings.screen');
    await scrollUntilVisibleByDistance('settings.openAIKeyStatus');
    const status = await (await byId('settings.openAIKeyStatus')).getText();
    expect(status).toMatch(/已設定金鑰|尚未設定/);
    await scrollUntilVisibleByDistance('settings.openAIApiKey');
    await expect(await byId('settings.openAIApiKey')).toBeExisting();
  });

  it('keeps the OpenAI API key in Keychain after relaunch', async () => {
    await openSheet('tasks.settings', 'settings.screen');
    await scrollUntilVisibleByDistance('settings.openAIKeyStatus');
    const hadKey = /已設定金鑰/.test(await (await byId('settings.openAIKeyStatus')).getText());

    if (!hadKey) {
      await scrollUntilVisibleByDistance('settings.openAIApiKey');
      await fillField('settings.openAIApiKey', 'openai-keychain-test-key');
      await dismissSettingsKeyboard();
      await scrollUntilVisibleByDistance('settings.saveOpenAIKey');
      await clickId('settings.saveOpenAIKey');
      await expect(await byId('settings.openAIKeyStatus')).toHaveText(expect.stringMatching(/已設定金鑰/));
    }

    await driver.execute('mobile: terminateApp', { bundleId: 'com.samueljiang.TaskFlow' });
    await driver.execute('mobile: launchApp', {
      bundleId: 'com.samueljiang.TaskFlow',
      arguments: ['-UITesting']
    });
    await waitForVisibleId('tasks.add');

    await openSheet('tasks.settings', 'settings.screen');
    await scrollUntilVisibleByDistance('settings.openAIKeyStatus');
    await expect(await byId('settings.openAIKeyStatus')).toHaveText(expect.stringMatching(/已設定金鑰/));

    if (!hadKey) {
      await scrollUntilVisibleByDistance('settings.clearOpenAIKey');
      await clickId('settings.clearOpenAIKey');
      await expect(await byId('settings.openAIKeyStatus')).toHaveText(expect.stringMatching(/尚未設定/));
    }
  });

  it('replies in UI testing mode after OpenAI is selected', async () => {
    await openSheet('tasks.settings', 'settings.screen');
    await scrollUntilVisible('settings.provider.openai');
    await clickId('settings.provider.openai');
    await clickId('settings.close');
    await waitForVisibleId('tasks.add');

    await openSheet('tasks.grok', 'grok.prompt');
    await expect(await byId('grok.testingHint')).toHaveText('UI 測試模式不會呼叫 OpenAI API。');
    await expect(await sendAssistantPrompt('幫我排出今天先做哪幾件事')).toHaveText('UI 測試模式已略過 OpenAI API。');
  });
});

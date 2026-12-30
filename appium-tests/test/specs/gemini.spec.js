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
  dismissSettingsKeyboard
} = require('../helpers/app');

describe('Gemini', () => {
  beforeEach(async () => {
    await resetApp();
  });

  it('shows Gemini API key status in settings', async () => {
    await openSheet('tasks.settings', 'settings.screen');
    await scrollUntilVisible('settings.geminiKeyStatus');
    const status = await (await byId('settings.geminiKeyStatus')).getText();
    expect(status).toMatch(/已設定金鑰|尚未設定/);
    await scrollUntilVisible('settings.geminiApiKey');
    await expect(await byId('settings.geminiApiKey')).toBeExisting();
  });

  it('keeps the Gemini API key in Keychain after relaunch', async () => {
    await openSheet('tasks.settings', 'settings.screen');
    await scrollUntilVisible('settings.geminiKeyStatus');
    const hadKey = /已設定金鑰/.test(await (await byId('settings.geminiKeyStatus')).getText());

    if (!hadKey) {
      await scrollUntilVisible('settings.geminiApiKey');
      await fillField('settings.geminiApiKey', 'gemini-keychain-test-key');
      await dismissSettingsKeyboard();
      await scrollUntilVisible('settings.saveGeminiKey');
      await clickId('settings.saveGeminiKey');
      await expect(await byId('settings.geminiKeyStatus')).toHaveText(expect.stringMatching(/已設定金鑰/));
    }

    await driver.execute('mobile: terminateApp', { bundleId: 'com.samueljiang.TaskFlow' });
    await driver.execute('mobile: launchApp', {
      bundleId: 'com.samueljiang.TaskFlow',
      arguments: ['-UITesting']
    });
    await waitForVisibleId('tasks.add');

    await openSheet('tasks.settings', 'settings.screen');
    await scrollUntilVisible('settings.geminiKeyStatus');
    await expect(await byId('settings.geminiKeyStatus')).toHaveText(expect.stringMatching(/已設定金鑰/));

    if (!hadKey) {
      await scrollUntilVisible('settings.clearGeminiKey');
      await clickId('settings.clearGeminiKey');
      await expect(await byId('settings.geminiKeyStatus')).toHaveText(expect.stringMatching(/尚未設定/));
    }
  });

  it('replies in UI testing mode after Gemini is selected', async () => {
    await openSheet('tasks.settings', 'settings.screen');
    await scrollUntilVisible('settings.provider.gemini');
    await clickId('settings.provider.gemini');
    await clickId('settings.close');
    await waitForVisibleId('tasks.add');

    await openSheet('tasks.grok', 'grok.prompt');
    await expect(await byId('grok.testingHint')).toHaveText('UI 測試模式不會呼叫 Gemini API。');
    await expect(await sendAssistantPrompt('幫我排出今天先做哪幾件事')).toHaveText('UI 測試模式已略過 Gemini API。');
  });
});

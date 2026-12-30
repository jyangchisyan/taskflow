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

describe('Claude', () => {
  beforeEach(async () => {
    await resetApp();
  });

  it('shows Claude API key status in settings', async () => {
    await openSheet('tasks.settings', 'settings.screen');
    await scrollUntilVisible('settings.claudeKeyStatus');
    const status = await (await byId('settings.claudeKeyStatus')).getText();
    expect(status).toMatch(/已設定金鑰|尚未設定/);
    await scrollUntilVisible('settings.claudeApiKey');
    await expect(await byId('settings.claudeApiKey')).toBeExisting();
  });

  it('keeps the Claude API key in Keychain after relaunch', async () => {
    await openSheet('tasks.settings', 'settings.screen');
    await scrollUntilVisible('settings.claudeKeyStatus');
    const hadKey = /已設定金鑰/.test(await (await byId('settings.claudeKeyStatus')).getText());

    if (!hadKey) {
      await scrollUntilVisible('settings.claudeApiKey');
      await fillField('settings.claudeApiKey', 'claude-keychain-test-key');
      await dismissSettingsKeyboard();
      await scrollUntilVisible('settings.saveClaudeKey');
      await clickId('settings.saveClaudeKey');
      await expect(await byId('settings.claudeKeyStatus')).toHaveText(expect.stringMatching(/已設定金鑰/));
    }

    await driver.execute('mobile: terminateApp', { bundleId: 'com.samueljiang.TaskFlow' });
    await driver.execute('mobile: launchApp', {
      bundleId: 'com.samueljiang.TaskFlow',
      arguments: ['-UITesting']
    });
    await waitForVisibleId('tasks.add');

    await openSheet('tasks.settings', 'settings.screen');
    await scrollUntilVisible('settings.claudeKeyStatus');
    await expect(await byId('settings.claudeKeyStatus')).toHaveText(expect.stringMatching(/已設定金鑰/));

    if (!hadKey) {
      await scrollUntilVisible('settings.clearClaudeKey');
      await clickId('settings.clearClaudeKey');
      await expect(await byId('settings.claudeKeyStatus')).toHaveText(expect.stringMatching(/尚未設定/));
    }
  });

  it('replies in UI testing mode after Claude is selected', async () => {
    await openSheet('tasks.settings', 'settings.screen');
    await scrollUntilVisible('settings.provider.claude');
    await clickId('settings.provider.claude');
    await clickId('settings.close');
    await waitForVisibleId('tasks.add');

    await openSheet('tasks.grok', 'grok.prompt');
    await expect(await byId('grok.testingHint')).toHaveText('UI 測試模式不會呼叫 Claude API。');
    await expect(await sendAssistantPrompt('幫我排出今天先做哪幾件事')).toHaveText('UI 測試模式已略過 Claude API。');
  });
});

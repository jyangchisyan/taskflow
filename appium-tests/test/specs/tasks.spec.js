const { expect } = require('@wdio/globals');
const {
  byId,
  waitForId,
  waitForVisibleId,
  clickId,
  openSheet,
  resetApp,
  loginAsDemo,
  addTask,
  findTaskTitle,
  openTask
} = require('../helpers/app');

describe('Tasks', () => {
  beforeEach(async () => {
    await resetApp();
    await loginAsDemo();
  });

  it('requires a title before saving a task', async () => {
    await openSheet('tasks.add', 'addTask.title');
    await clickId('addTask.save');

    const error = await waitForId('addTask.error');
    await expect(error).toHaveText('請輸入任務名稱');

    await clickId('addTask.cancel');
    await waitForId('tasks.empty');
  });

  it('creates a task and shows it in the list', async () => {
    await addTask({
      title: '撰寫 Appium 測試',
      notes: '覆蓋登入與任務流程'
    });

    await expect(await findTaskTitle('撰寫 Appium 測試')).toBeDisplayed();
    await expect(await byId('tasks.summary')).toHaveText('未完成 1 項 · 已完成 0 項');
  });

  it('marks a task complete and filters the list', async () => {
    await addTask({ title: '整理測試報告' });
    await addTask({ title: '更新文件' });

    const firstTitle = await findTaskTitle('更新文件');
    const rowName = await firstTitle.getAttribute('name');
    const taskId = rowName.replace('tasks.row.', '').replace('.title', '');

    await clickId(`tasks.row.${taskId}.toggle`);
    await expect(await byId('tasks.summary')).toHaveText('未完成 1 項 · 已完成 1 項');

    await clickId('tasks.filter.done');
    await expect(await findTaskTitle('更新文件')).toBeDisplayed();
    await expect(
      await $(`-ios predicate string:name ENDSWITH ".title" AND label == "整理測試報告"`)
    ).not.toBeExisting();

    await clickId('tasks.filter.active');
    await expect(await findTaskTitle('整理測試報告')).toBeDisplayed();
  });

  it('deletes a task from the detail screen', async () => {
    await addTask({ title: '暫時任務', notes: '稍後刪除' });
    await openTask('暫時任務');

    await expect(await byId('detail.title')).toHaveText('暫時任務');
    await expect(await byId('detail.notes')).toHaveText('稍後刪除');

    await clickId('detail.delete');
    const confirm = await $('-ios predicate string:label == "刪除"');
    await confirm.waitForDisplayed({ timeout: 8000 });
    await confirm.click();

    await waitForVisibleId('tasks.add');
    await expect(await byId('tasks.empty')).toBeExisting();
    await expect(await byId('tasks.summary')).toHaveText('未完成 0 項 · 已完成 0 項');
  });

  it('logs out from settings', async () => {
    await openSheet('tasks.settings', 'settings.logout');
    const username = await (await byId('settings.username')).getText();
    expect(username).toContain('demo');

    await clickId('settings.logout');
    await waitForVisibleId('login.username');
    await expect(await byId('login.submit')).toBeExisting();
  });
});

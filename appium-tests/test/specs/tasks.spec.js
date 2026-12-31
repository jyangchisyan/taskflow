const { expect } = require('@wdio/globals');
const {
  byId,
  waitForId,
  waitForVisibleId,
  clickId,
  enableSwitch,
  scrollUntilVisible,
  openSheet,
  fillField,
  hideKeyboardIfNeeded,
  dismissKeyboardDone,
  resetApp,
  addTask,
  findTaskTitle,
  openTask
} = require('../helpers/app');

describe('Tasks', () => {
  beforeEach(async () => {
    await resetApp();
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
      notes: '覆蓋任務流程'
    });

    await expect(await findTaskTitle('撰寫 Appium 測試')).toBeDisplayed();
    await expect(await byId('tasks.summary')).toHaveText('未完成 1 項 · 已完成 0 項');
  });

  it('adds and completes a subtask', async () => {
    await addTask({ title: '準備簡報' });
    await openTask('準備簡報');

    await scrollUntilVisible('detail.subtaskTitle');
    await fillField('detail.subtaskTitle', '整理大綱');
    await dismissKeyboardDone('detail.keyboardDone');
    await scrollUntilVisible('detail.addSubtask');
    await clickId('detail.addSubtask');

    const subtaskTitle = await $(
      '-ios predicate string:name BEGINSWITH "detail.subtask." AND name ENDSWITH ".title" AND label == "整理大綱"'
    );
    await subtaskTitle.waitForExist({ timeout: 8000 });
    await expect(await waitForId('detail.subtaskProgress')).toHaveText('子任務 0/1');
    const subtaskName = await subtaskTitle.getAttribute('name');
    const subtaskId = subtaskName.replace('detail.subtask.', '').replace('.title', '');

    await scrollUntilVisible(`detail.subtask.${subtaskId}.toggle`);
    await clickId(`detail.subtask.${subtaskId}.toggle`);
    await expect(await waitForId('detail.subtaskProgress')).toHaveText('子任務 1/1');

    const back = await $('-ios predicate string:type == "XCUIElementTypeButton" AND (label == "任務" OR name == "任務")');
    await back.waitForDisplayed({ timeout: 8000 });
    await back.click();
    await waitForVisibleId('tasks.add');

    const title = await findTaskTitle('準備簡報');
    const taskId = (await title.getAttribute('name')).replace('tasks.row.', '').replace('.title', '');
    await expect(await waitForVisibleId(`tasks.row.${taskId}.subtasks`)).toHaveText('子任務 1/1');
  });

  it('saves tags and shows them on the task', async () => {
    await addTask({
      title: '標籤測試任務',
      tags: '工作、重要'
    });

    const title = await findTaskTitle('標籤測試任務');
    const rowName = await title.getAttribute('name');
    const taskId = rowName.replace('tasks.row.', '').replace('.title', '');
    const listTags = await waitForVisibleId(`tasks.row.${taskId}.tags`);
    await expect(listTags).toHaveText(expect.stringMatching(/工作/));
    await expect(listTags).toHaveText(expect.stringMatching(/重要/));

    await openTask('標籤測試任務');
    await expect(await byId('detail.tags')).toHaveText(expect.stringMatching(/工作/));
  });

  it('saves a due date and shows it on the task', async () => {
    await openSheet('tasks.add', 'addTask.title');
    await fillField('addTask.title', '繳交報告');
    await hideKeyboardIfNeeded();
    await enableSwitch('addTask.hasDueDate');

    const dueLabel = await scrollUntilVisible('addTask.dueDateLabel');
    await expect(dueLabel).toHaveText(expect.stringMatching(/到期/));

    await clickId('addTask.save');
    await waitForVisibleId('tasks.add');

    const title = await findTaskTitle('繳交報告');
    const rowName = await title.getAttribute('name');
    const taskId = rowName.replace('tasks.row.', '').replace('.title', '');
    const listDueDate = await waitForVisibleId(`tasks.row.${taskId}.dueDate`);
    await expect(listDueDate).toHaveText(expect.stringMatching(/到期/));

    await openTask('繳交報告');
    await scrollUntilVisible('detail.dueDate');
    await expect(await byId('detail.dueDate')).toHaveText(expect.stringMatching(/到期/));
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

  it('filters tasks by selected tags', async () => {
    await addTask({ title: '工作任務', tags: '工作' });
    await addTask({ title: '生活任務', tags: '生活' });
    await addTask({ title: '無標籤任務' });

    await chooseTagFilter('工作');
    await expect(await findTaskTitle('工作任務')).toBeDisplayed();
    await expect(await taskTitleMissing('生活任務')).toBe(true);
    await expect(await taskTitleMissing('無標籤任務')).toBe(true);

    await chooseTagFilter('生活');
    await expect(await findTaskTitle('工作任務')).toBeDisplayed();
    await expect(await findTaskTitle('生活任務')).toBeDisplayed();
    await expect(await taskTitleMissing('無標籤任務')).toBe(true);

    await clearTagFilter();
    await expect(await findTaskTitle('工作任務')).toBeDisplayed();
    await expect(await findTaskTitle('生活任務')).toBeDisplayed();
    await expect(await findTaskTitle('無標籤任務')).toBeDisplayed();
  });

  it('reorders tasks manually and keeps the order after relaunch', async () => {
    await addTask({ title: '第一筆任務' });
    await addTask({ title: '第二筆任務' });
    await expect(await visibleTaskTitles()).toEqual(['第二筆任務', '第一筆任務']);

    await chooseSort('tasks.sort.manual');
    await waitForVisibleId('tasks.reorderDone');
    await dragTaskBelow('第二筆任務', '第一筆任務');
    await expect(await visibleTaskTitles()).toEqual(['第一筆任務', '第二筆任務']);

    await clickId('tasks.reorderDone');
    await driver.execute('mobile: terminateApp', { bundleId: 'com.samueljiang.TaskFlow' });
    await driver.execute('mobile: launchApp', {
      bundleId: 'com.samueljiang.TaskFlow',
      arguments: ['-UITesting']
    });
    await waitForVisibleId('tasks.add');
    await expect(await visibleTaskTitles()).toEqual(['第一筆任務', '第二筆任務']);
  });

  it('reorders subtasks and keeps the order', async () => {
    await addTask({ title: '排列子任務' });
    await openTask('排列子任務');

    await addDetailSubtask('先做這件');
    await addDetailSubtask('再做這件');
    await dismissKeyboardDone('detail.keyboardDone');
    await waitForVisibleSubtaskTitle('先做這件');
    await waitForVisibleSubtaskTitle('再做這件');
    await expect(await visibleSubtaskTitles()).toEqual(['先做這件', '再做這件']);

    await scrollUntilVisible('detail.reorderSubtasks');
    await clickId('detail.reorderSubtasks');
    await waitForReorderButtonLabel('完成排列');
    await dragSubtaskBelow('先做這件', '再做這件');
    if ((await visibleSubtaskTitles()).join('\n') !== '再做這件\n先做這件') {
      await dragSubtaskBelow('先做這件', '再做這件');
    }
    await expect(await visibleSubtaskTitles()).toEqual(['再做這件', '先做這件']);

    await clickId('detail.reorderSubtasks');
    const back = await $('-ios predicate string:type == "XCUIElementTypeButton" AND (label == "任務" OR name == "任務")');
    await back.waitForDisplayed({ timeout: 8000 });
    await back.click();
    await waitForVisibleId('tasks.add');

    await openTask('排列子任務');
    await waitForVisibleSubtaskTitle('再做這件');
    await waitForVisibleSubtaskTitle('先做這件');
    await expect(await visibleSubtaskTitles()).toEqual(['再做這件', '先做這件']);
  });

  it('auto sorts tasks in UI testing mode and keeps the order', async () => {
    await addTask({ title: '第一筆任務' });
    await addTask({ title: '第二筆任務' });
    await expect(await visibleTaskTitles()).toEqual(['第二筆任務', '第一筆任務']);

    await chooseSort('tasks.sort.auto');
    await expect(await waitForVisibleId('tasks.autoSortStatus')).toHaveText(
      expect.stringMatching(/UI 測試模式已略過 Grok API，並套用測試排序。/)
    );
    await expect(await visibleTaskTitles()).toEqual(['第一筆任務', '第二筆任務']);

    await driver.execute('mobile: terminateApp', { bundleId: 'com.samueljiang.TaskFlow' });
    await driver.execute('mobile: launchApp', {
      bundleId: 'com.samueljiang.TaskFlow',
      arguments: ['-UITesting']
    });
    await waitForVisibleId('tasks.add');
    await expect(await visibleTaskTitles()).toEqual(['第一筆任務', '第二筆任務']);
  });

  it('sorts tasks by priority and due date', async () => {
    await addTask({ title: '高優先任務', priority: '高' });
    await addTask({ title: '低優先任務', priority: '低' });

    await expect(await visibleTaskTitles()).toEqual(['低優先任務', '高優先任務']);

    await chooseSort('tasks.sort.priorityHigh');
    await expect(await visibleTaskTitles()).toEqual(['高優先任務', '低優先任務']);

    await chooseSort('tasks.sort.priorityLow');
    await expect(await visibleTaskTitles()).toEqual(['低優先任務', '高優先任務']);

    await clickId('tasks.add');
    await waitForVisibleId('addTask.title');
    await fillField('addTask.title', '有到期日任務');
    await hideKeyboardIfNeeded();
    await enableSwitch('addTask.hasDueDate');
    await clickId('addTask.save');
    await waitForVisibleId('tasks.add');

    await chooseSort('tasks.sort.dueSoon');
    const dueSoonTitles = await visibleTaskTitles();
    expect(dueSoonTitles[0]).toBe('有到期日任務');
    expect(dueSoonTitles.slice(1)).toEqual(expect.arrayContaining(['高優先任務', '低優先任務']));

    await chooseSort('tasks.sort.dueLate');
    const dueLateTitles = await visibleTaskTitles();
    expect(dueLateTitles[0]).toBe('有到期日任務');
  });

  it('toggles completion by swiping right', async () => {
    await addTask({ title: '右滑完成任務' });

    await swipeTaskRight('右滑完成任務');
    await expect(await byId('tasks.summary')).toHaveText('未完成 0 項 · 已完成 1 項');
    await expect(await findTaskTitle('右滑完成任務')).toBeDisplayed();

    await swipeTaskRight('右滑完成任務');
    await expect(await byId('tasks.summary')).toHaveText('未完成 1 項 · 已完成 0 項');
    await expect(await findTaskTitle('右滑完成任務')).toBeDisplayed();
  });

  it('deletes a task by swiping left', async () => {
    await addTask({ title: '左滑刪除任務' });

    const title = await findTaskTitle('左滑刪除任務');
    const rowName = await title.getAttribute('name');
    const taskId = rowName.replace('tasks.row.', '').replace('.title', '');
    const row = await waitForVisibleId(`tasks.row.${taskId}`);

    await driver.execute('mobile: swipe', {
      direction: 'left',
      element: row.elementId
    });

    const deleteButton = await waitForVisibleId(`tasks.row.${taskId}.delete`);
    await deleteButton.click();

    await expect(
      await $(`-ios predicate string:name ENDSWITH ".title" AND label == "左滑刪除任務"`)
    ).not.toBeExisting();
    await expect(await byId('tasks.empty')).toBeExisting();
    await expect(await byId('tasks.summary')).toHaveText('未完成 0 項 · 已完成 0 項');
  });

  it('deletes a task from the detail screen', async () => {
    await addTask({ title: '暫時任務', notes: '稍後刪除' });
    await openTask('暫時任務');

    await expect(await byId('detail.title')).toHaveText('暫時任務');
    await expect(await byId('detail.notes')).toHaveText('稍後刪除');

    await scrollUntilVisible('detail.delete');
    await clickId('detail.delete');
    const confirm = await $('-ios predicate string:label == "刪除"');
    await confirm.waitForDisplayed({ timeout: 8000 });
    await confirm.click();

    await waitForVisibleId('tasks.add');
    await expect(await byId('tasks.empty')).toBeExisting();
    await expect(await byId('tasks.summary')).toHaveText('未完成 0 項 · 已完成 0 項');
  });

  it('shows the task count in settings', async () => {
    await addTask({ title: '檢查設定頁' });
    await openSheet('tasks.settings', 'settings.taskCount');

    const taskCount = await (await byId('settings.taskCount')).getText();
    expect(taskCount).toContain('1');

    await clickId('settings.close');
    await waitForVisibleId('tasks.add');
    await expect(await findTaskTitle('檢查設定頁')).toBeDisplayed();
  });

  it('exports the task list as Markdown', async () => {
    await addTask({
      title: '匯出測試任務',
      notes: '寫進 Markdown'
    });
    await openSheet('tasks.settings', 'settings.exportMarkdown');
    await clickId('settings.exportMarkdown');
    await waitForVisibleId('export.preview');

    const preview = await (await byId('export.preview')).getText();
    expect(preview).toContain('# TaskFlow 任務清單');
    expect(preview).toContain('- [ ] **匯出測試任務**');
    expect(preview).toContain('備註：寫進 Markdown');
    expect(preview).toContain('未完成 1 項 · 已完成 0 項');

    await clickId('export.copy');
    await expect(await waitForVisibleId('export.copied')).toHaveText('已複製 Markdown。');

    await clickId('export.close');
    await waitForVisibleId('settings.exportMarkdown');
    await clickId('settings.close');
    await waitForVisibleId('tasks.add');
  });
});

async function swipeTaskRight(title) {
  const titleElement = await findTaskTitle(title);
  const rowName = await titleElement.getAttribute('name');
  const taskId = rowName.replace('tasks.row.', '').replace('.title', '');
  const row = await waitForVisibleId(`tasks.row.${taskId}`);
  const before = await (await byId('tasks.summary')).getText();

  const location = await row.getLocation();
  const size = await row.getSize();
  const y = Math.round(location.y + size.height / 2);
  await driver.execute('mobile: dragFromToForDuration', {
    duration: 0.35,
    fromX: Math.round(location.x + 24),
    fromY: y,
    toX: Math.round(location.x + size.width + 80),
    toY: y
  });

  try {
    await browser.waitUntil(
      async () => (await (await byId('tasks.summary')).getText()) !== before,
      { timeout: 2500 }
    );
    return;
  } catch {
    const action = await waitForVisibleId(`tasks.row.${taskId}.swipeToggle`);
    await action.click();
  }

  await browser.waitUntil(
    async () => (await (await byId('tasks.summary')).getText()) !== before,
    {
      timeout: 8000,
      timeoutMsg: `right swipe did not toggle "${title}"`
    }
  );
}

async function chooseTagFilter(tag) {
  await clickId('tasks.tagFilter');
  const option = await $(
    `-ios predicate string:name == "tasks.tagFilter.${tag}" OR label == "${tag}"`
  );
  await option.waitForDisplayed({ timeout: 8000 });
  await option.click();
  await dismissTagFilterMenu();
}

async function clearTagFilter() {
  await clickId('tasks.tagFilter');
  const clear = await $(
    '-ios predicate string:name == "tasks.tagFilter.clear" OR label == "顯示全部標籤"'
  );
  await clear.waitForDisplayed({ timeout: 8000 });
  await clear.click();
  await dismissTagFilterMenu();
}

async function dismissTagFilterMenu() {
  await browser.pause(300);
  if (await tagFilterMenuOpen()) {
    await clickId('tasks.summary');
  }
  await waitForVisibleId('tasks.tagFilter');
}

async function tagFilterMenuOpen() {
  const markers = await $$(
    '-ios predicate string:name BEGINSWITH "tasks.tagFilter." OR label == "顯示全部標籤" OR label == "目前沒有標籤"'
  );
  for (const marker of markers) {
    if ((await marker.getAttribute('visible')) === 'true' || (await marker.getAttribute('visible')) === true) {
      return true;
    }
  }
  return false;
}

async function taskTitleMissing(title) {
  const matches = await $$(
    `-ios predicate string:name ENDSWITH ".title" AND label == "${title}"`
  );
  return matches.length === 0;
}

async function chooseSort(optionId) {
  await clickId('tasks.sort');
  const option = await $(`-ios predicate string:name == "${optionId}" OR label == "${sortLabel(optionId)}"`);
  await option.waitForDisplayed({ timeout: 8000 });
  await option.click();
  await waitForVisibleId('tasks.sort');
}

function sortLabel(optionId) {
  switch (optionId) {
    case 'tasks.sort.priorityHigh': return '優先：高到低';
    case 'tasks.sort.priorityLow': return '優先：低到高';
    case 'tasks.sort.dueSoon': return '到期日：近到遠';
    case 'tasks.sort.dueLate': return '到期日：遠到近';
    case 'tasks.sort.manual': return '手動排序';
    case 'tasks.sort.auto': return 'AI自動排序';
    default: return '最新建立';
  }
}

async function addDetailSubtask(title) {
  await scrollUntilVisible('detail.subtaskTitle');
  await fillField('detail.subtaskTitle', title);
  await dismissKeyboardDone('detail.keyboardDone');
  await hideKeyboardIfNeeded();
  await scrollUntilVisible('detail.addSubtask');
  await clickId('detail.addSubtask');
  const subtaskTitle = await $(
    `-ios predicate string:name BEGINSWITH "detail.subtask." AND name ENDSWITH ".title" AND label == "${title}"`
  );
  await subtaskTitle.waitForExist({ timeout: 8000 });
}

async function waitForReorderButtonLabel(label) {
  await browser.waitUntil(
    async () => {
      const button = await byId('detail.reorderSubtasks');
      const text = await button.getText();
      const name = await button.getAttribute('label');
      return text === label || name === label;
    },
    {
      timeout: 8000,
      timeoutMsg: `detail.reorderSubtasks did not become ${label}`
    }
  );
}

async function waitForVisibleSubtaskTitle(title) {
  const selector =
    `-ios predicate string:name BEGINSWITH "detail.subtask." AND name ENDSWITH ".title" AND label == "${title}"`;
  for (let attempt = 0; attempt < 8; attempt += 1) {
    const matches = await $$(selector);
    for (const match of matches) {
      if ((await match.getAttribute('visible')) === 'true' || (await match.getAttribute('visible')) === true) {
        return match;
      }
    }
    await driver.execute('mobile: swipe', { direction: 'up' });
    await browser.pause(300);
  }
  const element = await $(selector);
  await element.waitForDisplayed({ timeout: 8000 });
  return element;
}

async function visibleSubtaskTitles() {
  const titles = await $$(
    '-ios predicate string:name BEGINSWITH "detail.subtask." AND name ENDSWITH ".title"'
  );
  const visible = [];
  for (const title of titles) {
    if ((await title.getAttribute('visible')) === 'true' || (await title.getAttribute('visible')) === true) {
      visible.push({
        text: await title.getText(),
        y: (await title.getLocation()).y
      });
    }
  }
  return visible.sort((left, right) => left.y - right.y).map((item) => item.text);
}

async function dragTaskBelow(sourceTitle, targetTitle) {
  await dragTitleBelow(
    `-ios predicate string:name ENDSWITH ".title" AND name BEGINSWITH "tasks.row." AND label == "${sourceTitle}"`,
    `-ios predicate string:name ENDSWITH ".title" AND name BEGINSWITH "tasks.row." AND label == "${targetTitle}"`
  );
}

async function dragSubtaskBelow(sourceTitle, targetTitle) {
  await dragTitleBelow(
    `-ios predicate string:name BEGINSWITH "detail.subtask." AND name ENDSWITH ".title" AND label == "${sourceTitle}"`,
    `-ios predicate string:name BEGINSWITH "detail.subtask." AND name ENDSWITH ".title" AND label == "${targetTitle}"`
  );
}

async function dragTitleBelow(sourcePredicate, targetPredicate) {
  const source = await $(sourcePredicate);
  const target = await $(targetPredicate);
  await source.waitForDisplayed({ timeout: 8000 });
  await target.waitForDisplayed({ timeout: 8000 });

  const sourceLocation = await source.getLocation();
  const sourceSize = await source.getSize();
  const targetLocation = await target.getLocation();
  const targetSize = await target.getSize();
  const window = await driver.getWindowRect();

  await driver.execute('mobile: dragFromToForDuration', {
    duration: 1.5,
    fromX: Math.round(window.width - 28),
    fromY: Math.round(sourceLocation.y + sourceSize.height / 2),
    toX: Math.round(window.width - 28),
    toY: Math.round(targetLocation.y + targetSize.height + 8)
  });
  await browser.pause(500);
}

async function visibleTaskTitles() {
  const titles = await $$(`-ios predicate string:name ENDSWITH ".title" AND name BEGINSWITH "tasks.row."`);
  const visible = [];
  for (const title of titles) {
    if ((await title.getAttribute('visible')) === 'true' || (await title.getAttribute('visible')) === true) {
      visible.push({
        text: await title.getText(),
        y: (await title.getLocation()).y
      });
    }
  }
  return visible.sort((left, right) => left.y - right.y).map((item) => item.text);
}

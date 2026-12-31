function isTruthyAttribute(value) {
  return value === true || value === 'true';
}

async function matchingElements(id) {
  return $$(`~${id}`);
}

async function preferredMatch(matches) {
  const ranked = [];
  for (const match of matches) {
    ranked.push({
      match,
      type: await match.getAttribute('type'),
      visible: await match.getAttribute('visible')
    });
  }

  const visibleButton = ranked.find(
    (item) => item.type === 'XCUIElementTypeButton' && isTruthyAttribute(item.visible)
  );
  if (visibleButton) {
    return visibleButton.match;
  }

  const button = ranked.find((item) => item.type === 'XCUIElementTypeButton');
  if (button) {
    return button.match;
  }

  const visible = ranked.find((item) => isTruthyAttribute(item.visible));
  if (visible) {
    return visible.match;
  }

  return ranked[0]?.match;
}

async function byId(id) {
  const matches = await matchingElements(id);
  const match = await preferredMatch(matches);
  if (match) {
    return match;
  }
  return $(`-ios class chain:**/*[\`name == "${id}"\`]`);
}

async function anyVisible(id) {
  const matches = await matchingElements(id);
  for (const match of matches) {
    if (isTruthyAttribute(await match.getAttribute('visible'))) {
      return true;
    }
  }
  return false;
}

async function waitForId(id, timeout = 15000) {
  await browser.waitUntil(
    async () => {
      const matches = await matchingElements(id);
      return matches.length > 0;
    },
    {
      timeout,
      timeoutMsg: `element (~${id}) still not present after ${timeout}ms`
    }
  );
  return byId(id);
}

async function waitForVisibleId(id, timeout = 15000) {
  await browser.waitUntil(
    async () => anyVisible(id),
    {
      timeout,
      timeoutMsg: `element (~${id}) still not visible after ${timeout}ms`
    }
  );
  return byId(id);
}

async function tapCenter(element) {
  const location = await element.getLocation();
  const size = await element.getSize();
  await driver.execute('mobile: tap', {
    x: Math.round(location.x + size.width / 2),
    y: Math.round(location.y + size.height / 2)
  });
}

async function clickId(id) {
  const element = await waitForVisibleId(id);
  await element.click();
}

async function enableSwitch(id) {
  const element = await scrollUntilVisible(id);
  if ((await element.getAttribute('value')) === '1') {
    return element;
  }

  for (let attempt = 0; attempt < 3; attempt += 1) {
    const current = await byId(id);
    if ((await current.getAttribute('value')) === '1') {
      return current;
    }

    const location = await current.getLocation();
    const size = await current.getSize();
    await driver.execute('mobile: tap', {
      x: Math.round(location.x + size.width - 36),
      y: Math.round(location.y + size.height / 2)
    });

    try {
      await browser.waitUntil(
        async () => (await (await byId(id)).getAttribute('value')) === '1',
        {
          timeout: 2500,
          timeoutMsg: `switch (~${id}) did not turn on`
        }
      );
      return byId(id);
    } catch (error) {
      if (attempt === 2) {
        throw error;
      }
    }
  }

  return byId(id);
}

async function dismissKeyboardDone(id) {
  try {
    if (!(await driver.isKeyboardShown())) {
      return;
    }
  } catch {
    return;
  }

  const matches = await matchingElements(id);
  for (const match of matches) {
    if (isTruthyAttribute(await match.getAttribute('visible'))) {
      await match.click();
      await browser.pause(300);
      return;
    }
  }
}

async function keyboardStillShown() {
  try {
    return await driver.isKeyboardShown();
  } catch {
    return false;
  }
}

async function dismissSettingsKeyboard() {
  if (!(await keyboardStillShown())) {
    return;
  }

  const dismissTargets = [
    'settings.keyStatus',
    'settings.geminiKeyStatus',
    'settings.openAIKeyStatus',
    'settings.claudeKeyStatus',
    'settings.taskCount',
    'settings.screen'
  ];
  for (const id of dismissTargets) {
    const matches = await matchingElements(id);
    for (const match of matches) {
      if (!isTruthyAttribute(await match.getAttribute('visible'))) {
        continue;
      }
      try {
        await match.click();
        await browser.pause(300);
        if (!(await keyboardStillShown())) {
          return;
        }
      } catch {
        // Try the next visible settings control.
      }
    }
  }

  try {
    const title = await $('-ios predicate string:label == "設定" AND type == "XCUIElementTypeStaticText"');
    if (await title.isExisting()) {
      await title.click();
      await browser.pause(300);
      if (!(await keyboardStillShown())) {
        return;
      }
    }
  } catch {
    // The navigation title is only a fallback dismiss target.
  }

  try {
    await driver.hideKeyboard();
    await browser.pause(300);
  } catch {
    // iOS simulators often cannot hide the keyboard through Appium.
  }
}

async function scrollUntilVisible(id, attempts = 8) {
  for (let attempt = 0; attempt < attempts; attempt += 1) {
    if (await anyVisible(id)) {
      return byId(id);
    }
    await driver.execute('mobile: swipe', { direction: 'up' });
    await browser.pause(300);
  }
  return waitForVisibleId(id);
}

function sourceFrames(source, type) {
  return [...source.matchAll(new RegExp(`<${type}[^>]*>`, 'g'))].map((match) => {
    const text = match[0];
    const number = (name) => Number((text.match(new RegExp(`${name}="([^"]*)"`)) || [])[1]);
    return {
      visible: (text.match(/visible="([^"]*)"/) || [])[1] || '',
      x: number(' x'),
      y: number(' y'),
      width: number('width'),
      height: number('height')
    };
  });
}

async function scrollSettingsByDistance(distance) {
  const source = await driver.getPageSource();
  const keyboard = sourceFrames(source, 'XCUIElementTypeKeyboard')
    .find((item) => item.visible === 'true');
  const keyboardTop = keyboard ? keyboard.y : Number.POSITIVE_INFINITY;
  const sections = sourceFrames(source, 'XCUIElementTypeOther')
    .filter((item) => (
      item.visible === 'true'
      && item.x < 0
      && item.width >= 400
      && item.height >= 180
      && item.height <= 500
    ))
    .map((rect) => ({
      rect,
      startY: Math.floor(rect.y + rect.height * 0.75)
    }))
    .filter((item) => item.startY < keyboardTop - 8)
    .sort((left, right) => right.rect.height - left.rect.height);
  const target = sections[0];
  if (!target) {
    return false;
  }

  const element = await $(
    `//XCUIElementTypeOther[@visible="true" and @x="${target.rect.x}" and @y="${target.rect.y}" and @height="${target.rect.height}"]`
  );
  await driver.execute('mobile: scroll', {
    direction: 'down',
    distance,
    elementId: element.elementId
  });
  await browser.pause(300);
  return true;
}

async function scrollUntilVisibleByDistance(id, distance = 0.35, attempts = 16) {
  for (let attempt = 0; attempt < attempts; attempt += 1) {
    if (await anyVisible(id)) {
      return byId(id);
    }
    if (!(await scrollSettingsByDistance(distance))) {
      break;
    }
  }
  return waitForVisibleId(id);
}

async function openSheet(buttonId, readyId) {
  for (let attempt = 0; attempt < 3; attempt += 1) {
    const button = await waitForVisibleId(buttonId);
    if (attempt === 0) {
      await button.click();
    } else {
      await tapCenter(button);
    }

    try {
      await waitForId(readyId, 4000);
      return;
    } catch {
      // The first tap can land while a sheet is still animating.
    }
  }

  await waitForId(readyId);
}

async function fillField(id, value) {
  const field = await waitForVisibleId(id);
  await field.click();
  try {
    await field.clearValue();
  } catch {
    // Some fields do not always support clearValue.
  }
  await field.setValue(value);
}

async function sendAssistantPrompt(text) {
  await fillField('grok.prompt', text);

  await browser.waitUntil(
    async () => {
      const value = await (await byId('grok.prompt')).getAttribute('value');
      return typeof value === 'string' && value.includes(text);
    },
    {
      timeout: 8000,
      timeoutMsg: 'assistant prompt was not filled'
    }
  );

  await browser.waitUntil(
    async () => {
      const enabled = await (await byId('grok.send')).getAttribute('enabled');
      return isTruthyAttribute(enabled);
    },
    {
      timeout: 8000,
      timeoutMsg: 'element (~grok.send) stayed disabled'
    }
  );

  await clickId('grok.send');

  try {
    return await waitForVisibleId('grok.reply', 5000);
  } catch {
    await clickId('grok.send');
    return waitForVisibleId('grok.reply');
  }
}

async function hideKeyboardIfNeeded() {
  try {
    if (!(await driver.isKeyboardShown())) {
      return;
    }
  } catch {
    return;
  }

  const dismissTargets = ['detail.keyboardDone', 'addTask.notes', 'tasks.summary'];
  for (const id of dismissTargets) {
    const matches = await matchingElements(id);
    if (matches.length > 0) {
      try {
        await matches[0].click();
        await browser.pause(200);
        if (!(await driver.isKeyboardShown())) {
          return;
        }
      } catch {
        // Try the next dismiss target.
      }
    }
  }

  // iOS simulators often cannot hide the keyboard through Appium.
}

async function resetApp() {
  const bundleId = 'com.samueljiang.TaskFlow';
  await driver.execute('mobile: terminateApp', { bundleId });
  await driver.execute('mobile: launchApp', {
    bundleId,
    arguments: ['-UITesting', '-ResetState']
  });
  await waitForVisibleId('tasks.add');
}

async function addTask({ title, notes = '', priority = '', tags = '' } = {}) {
  await openSheet('tasks.add', 'addTask.title');

  await fillField('addTask.title', title);

  if (notes) {
    await fillField('addTask.notes', notes);
  }

  if (tags) {
    await fillField('addTask.tags', tags);
  }

  if (priority) {
    await hideKeyboardIfNeeded();
    const priorityButton = await $(`-ios predicate string:label == "${priority}"`);
    await priorityButton.waitForDisplayed({ timeout: 8000 });
    await priorityButton.click();
  }

  await hideKeyboardIfNeeded();
  await clickId('addTask.save');
  await waitForVisibleId('tasks.add');
}

async function findTaskTitle(title) {
  const predicate = `-ios predicate string:name ENDSWITH ".title" AND label == "${title}"`;
  const element = await $(predicate);
  await browser.waitUntil(
    async () => element.isExisting(),
    {
      timeout: 10000,
      timeoutMsg: `task title "${title}" was not found`
    }
  );
  return element;
}

async function openTask(title) {
  const titleElement = await findTaskTitle(title);
  await titleElement.click();
  await waitForId('detail.title');
}

module.exports = {
  byId,
  waitForId,
  waitForVisibleId,
  clickId,
  enableSwitch,
  scrollUntilVisible,
  scrollUntilVisibleByDistance,
  openSheet,
  fillField,
  sendAssistantPrompt,
  hideKeyboardIfNeeded,
  dismissSettingsKeyboard,
  dismissKeyboardDone,
  resetApp,
  addTask,
  findTaskTitle,
  openTask
};

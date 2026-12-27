const DEMO_USERNAME = 'demo';
const DEMO_PASSWORD = 'TaskFlow123';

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
      await dismissSavePasswordIfNeeded();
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
    async () => {
      await dismissSavePasswordIfNeeded();
      return anyVisible(id);
    },
    {
      timeout,
      timeoutMsg: `element (~${id}) still not visible after ${timeout}ms`
    }
  );
  return byId(id);
}

async function dismissSavePasswordIfNeeded() {
  const laterButtons = await $$('~稍後再說');
  if (laterButtons.length === 0) {
    return false;
  }

  for (let attempt = 0; attempt < 3; attempt += 1) {
    const buttons = await $$('~稍後再說');
    if (buttons.length === 0) {
      return true;
    }

    try {
      await tapCenter(buttons[0]);
    } catch {
      try {
        await buttons[0].click();
      } catch {
        // The system sheet can ignore a click while it is still animating.
      }
    }

    await browser.pause(400);
  }

  if ((await $$('~稍後再說')).length > 0) {
    throw new Error('password save sheet did not dismiss');
  }
  return true;
}

async function waitForPasswordSheetToSettle() {
  const appearDeadline = Date.now() + 2500;
  while (Date.now() < appearDeadline) {
    if ((await $$('~稍後再說')).length > 0) {
      await dismissSavePasswordIfNeeded();
      return;
    }
    if (await anyVisible('tasks.add')) {
      return;
    }
    await browser.pause(200);
  }
  await dismissSavePasswordIfNeeded();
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

async function openSheet(buttonId, readyId) {
  for (let attempt = 0; attempt < 3; attempt += 1) {
    await dismissSavePasswordIfNeeded();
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
      // The first tap can land while a system sheet is still dismissing.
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
    // Secure fields do not always support clearValue.
  }
  await field.setValue(value);
}

async function hideKeyboardIfNeeded() {
  try {
    if (!(await driver.isKeyboardShown())) {
      return;
    }
  } catch {
    return;
  }

  const dismissTargets = ['login.title', 'addTask.notes', 'tasks.summary'];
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
  await waitForVisibleId('login.username');
}

async function login(username = DEMO_USERNAME, password = DEMO_PASSWORD) {
  await fillField('login.username', username);
  await fillField('login.password', password);
  await hideKeyboardIfNeeded();
  await clickId('login.submit');
  await dismissSavePasswordIfNeeded();
}

async function loginAsDemo() {
  await login();
  await waitForId('tasks.screen');
  await waitForPasswordSheetToSettle();
  await waitForVisibleId('tasks.add');
}

async function addTask({ title, notes = '' } = {}) {
  await openSheet('tasks.add', 'addTask.title');

  await fillField('addTask.title', title);

  if (notes) {
    await fillField('addTask.notes', notes);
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
  DEMO_USERNAME,
  DEMO_PASSWORD,
  byId,
  waitForId,
  waitForVisibleId,
  clickId,
  openSheet,
  resetApp,
  login,
  loginAsDemo,
  addTask,
  findTaskTitle,
  openTask,
  dismissSavePasswordIfNeeded
};

const fs = require('node:fs');
const path = require('node:path');

const projectRoot = path.resolve(__dirname, '..');
const realDevice = process.env.TASKFLOW_REAL_DEVICE === '1';
const defaultApp = path.join(
  projectRoot,
  realDevice
    ? 'build/Build/Products/Debug-iphoneos/TaskFlow.app'
    : 'build/Build/Products/Debug-iphonesimulator/TaskFlow.app'
);

process.env.DEVELOPER_DIR =
  process.env.DEVELOPER_DIR || '/Applications/Xcode.app/Contents/Developer';
process.env.PATH = `${process.env.DEVELOPER_DIR}/usr/bin:${process.env.PATH}`;

const deviceName = realDevice
  ? process.env.TASKFLOW_DEVICE_NAME || 'iPhone'
  : process.env.TASKFLOW_SIMULATOR_NAME || 'iPhone 17';
const platformVersion = realDevice
  ? process.env.TASKFLOW_DEVICE_OS || '27.0'
  : process.env.TASKFLOW_SIMULATOR_OS || '26.2';
const udid = realDevice
  ? process.env.TASKFLOW_DEVICE_UDID
  : process.env.TASKFLOW_SIMULATOR_UDID;
const requestedApp = process.env.TASKFLOW_APP || defaultApp;
const appPath = fs.existsSync(requestedApp) ? requestedApp : defaultApp;
const xcodeOrgId = process.env.TASKFLOW_XCODE_ORG_ID || '2J646P24H3';

if (!fs.existsSync(appPath)) {
  throw new Error(`TaskFlow.app not found. Build it first. Looked at: ${requestedApp}`);
}

if (realDevice && !udid) {
  throw new Error('TASKFLOW_DEVICE_UDID is required when TASKFLOW_REAL_DEVICE=1');
}

exports.config = {
  runner: 'local',
  hostname: '127.0.0.1',
  port: 4723,
  specs: ['./test/specs/**/*.spec.js'],
  maxInstances: 1,
  capabilities: [
    {
      platformName: 'iOS',
      'appium:automationName': 'XCUITest',
      'appium:deviceName': deviceName,
      'appium:platformVersion': platformVersion,
      ...(udid ? { 'appium:udid': udid } : {}),
      'appium:app': appPath,
      'appium:bundleId': 'com.samueljiang.TaskFlow',
      'appium:noReset': false,
      'appium:fullReset': false,
      'appium:newCommandTimeout': 240,
      'appium:wdaLaunchTimeout': 240000,
      'appium:wdaConnectionTimeout': 240000,
      'appium:simulatorStartupTimeout': 180000,
      'appium:autoAcceptAlerts': false,
      ...(realDevice
        ? {
            'appium:xcodeOrgId': xcodeOrgId,
            'appium:xcodeSigningId': 'Apple Development',
            'appium:updatedWDABundleId': 'com.samueljiang.WebDriverAgentRunner',
            'appium:allowProvisioningDeviceRegistration': true,
            'appium:showXcodeLog': true
          }
        : {}),
      'appium:processArguments': {
        args: ['-UITesting', '-ResetState'],
        env: {}
      },
      'appium:settings': {
        snapshotMaxDepth: 62,
        customSnapshotTimeout: 30
      }
    }
  ],
  logLevel: 'info',
  bail: 0,
  waitforTimeout: 15000,
  strictSelectors: false,
  connectionRetryTimeout: 240000,
  connectionRetryCount: 2,
  services: [
    [
      'appium',
      {
        command: 'appium',
        args: {
          relaxedSecurity: true,
          log: path.join(__dirname, 'logs/appium.log')
        }
      }
    ]
  ],
  framework: 'mocha',
  reporters: ['spec'],
  mochaOpts: {
    ui: 'bdd',
    timeout: 180000
  },
  before: async () => {
    fs.mkdirSync(path.join(__dirname, 'logs'), { recursive: true });
  }
};

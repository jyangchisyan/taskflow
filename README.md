# TaskFlow：iOS App + Appium 自動化測試

這是一個 SwiftUI 任務管理 App，並附上 Appium XCUITest 自動化測試。可用 iOS 模擬器或實體 iPhone 執行。

示範帳號：`demo` / `TaskFlow123`

## 功能

- 使用示範帳號登入
- 新增、完成、篩選、查看與刪除任務
- 在設定頁登出
- 每個主要元件都有穩定的 `accessibilityIdentifier`，方便 Appium 定位

## 環境需求

- macOS
- Xcode 27（含 iOS Simulator）
- Node.js 22.22+ / 24.15+ / 26+
- 本專案使用 Appium 4、XCUITest driver 13、WebdriverIO 10

若 `xcode-select` 仍指向 Command Line Tools，建置腳本會自動改用 `/Applications/Xcode.app`。若要永久切換：

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

實體機另外需要：

- Xcode 已登入 Apple ID，並選好 Development Team
- iPhone 已開啟 Developer Mode
- iPhone 已信任該開發者憑證

## 專案結構

```text
TaskFlow/                              SwiftUI iOS App
TaskFlow/TaskFlow/Support/AccessibilityID.swift
                                       測試用識別碼
TaskFlow/TaskFlow/Support/LaunchConfiguration.swift
                                       -UITesting / -ResetState
appium-tests/wdio.conf.js              Appium capabilities 與測試設定
appium-tests/test/helpers/app.js       找元件、等待、登入、新增任務
appium-tests/test/specs/login.spec.js  登入測試
appium-tests/test/specs/tasks.spec.js  任務流程測試
scripts/build.sh                       編譯模擬器版本
scripts/test.sh                        編譯、啟動模擬器並跑測試
```

## 安裝測試依賴

```bash
cd appium-tests
npm install
```

## 編譯 App

模擬器：

```bash
./scripts/build.sh
```

產出位置：

```text
build/Build/Products/Debug-iphonesimulator/TaskFlow.app
```

實體機需先完成簽章，再編譯 `iphoneos` 版本：

```bash
export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
xcodebuild \
  -project TaskFlow/TaskFlow.xcodeproj \
  -scheme TaskFlow \
  -configuration Debug \
  -destination 'id=<DEVICE_UDID>' \
  -derivedDataPath build \
  -allowProvisioningUpdates \
  -allowProvisioningDeviceRegistration \
  build
```

產出位置：

```text
build/Build/Products/Debug-iphoneos/TaskFlow.app
```

也可以用 Xcode 開啟 `TaskFlow/TaskFlow.xcodeproj` 後執行。

## 執行 Appium 測試

模擬器：

```bash
./scripts/test.sh
```

腳本會：

1. 編譯 `TaskFlow.app`
2. 啟動 iPhone 17 / iOS 26.2 模擬器
3. 啟動 Appium
4. 以 `-UITesting -ResetState` 啟動 App 並執行登入與任務流程測試

只重跑模擬器測試（App 已編譯完成時）：

```bash
./scripts/boot-simulator.sh
cd appium-tests
npm test
```

實體機（先查出 UDID：`xcrun xctrace list devices`）：

```bash
export TASKFLOW_REAL_DEVICE=1
export TASKFLOW_DEVICE_UDID="<DEVICE_UDID>"
export TASKFLOW_DEVICE_NAME="iPhone"
export TASKFLOW_DEVICE_OS="27.0"
export TASKFLOW_APP="$PWD/build/Build/Products/Debug-iphoneos/TaskFlow.app"
cd appium-tests
npx wdio run ./wdio.conf.js
```

自動化測試啟動時，密碼欄會改用一般文字欄位，避免 iOS 系統的「要儲存密碼嗎？」工作表擋住後續操作。一般手動開啟 App 時仍使用安全密碼欄。

第一次執行時，XCUITest driver 需要編譯 WebDriverAgent，可能會花幾分鐘。

## 測試涵蓋範圍

- 登入畫面顯示
- 錯誤密碼
- 成功登入
- 新增任務必填驗證
- 新增任務
- 完成任務與篩選
- 從詳情頁刪除任務
- 從設定頁登出

## 常用指令

```bash
make build
make test
make doctor
```

`make doctor` 會檢查 XCUITest driver 的本機環境。

---

# Appium 教學（依這個範例）

這一段用 TaskFlow 說明 Appium 怎麼操作 iOS App。讀完後應能看懂現有測試，並自己加一條新案例。

## 1. Appium 在做什麼

Appium 負責在 iPhone 上自動操作 TaskFlow：找按鈕、輸入文字、點擊、讀畫面文字，再由測試判斷結果對不對。

Appium 本身不直接畫 UI。它透過 **XCUITest driver** 跟 iOS 溝通。真正在手機上點擊的是 Apple 的 UI 測試框架；Appium 把它包成 WebDriver 指令。

```text
測試腳本 (login.spec.js / tasks.spec.js)
        ↓
WebdriverIO  (wdio.conf.js)
        ↓
Appium Server  (127.0.0.1:4723)
        ↓
XCUITest driver
        ↓
WebDriverAgent  (裝在模擬器或實體 iPhone 上)
        ↓
TaskFlow.app
```

測試腳本說「點 `login.submit`」，Appium 把這句話轉給 WebDriverAgent，WebDriverAgent 再去點畫面上那個按鈕。

## 2. Capabilities：告訴 Appium 要測哪一台、哪一個 App

`appium-tests/wdio.conf.js` 裡最重要的是 capabilities。它們是開測前交給 Appium 的設定。

| Capability | 在這個專案的用途 |
|---|---|
| `platformName: iOS` | 測 iOS |
| `automationName: XCUITest` | 用 Apple 的 UI 測試引擎 |
| `deviceName` / `platformVersion` / `udid` | 指定模擬器或實體機 |
| `app` | 要安裝的 `TaskFlow.app` 路徑 |
| `bundleId` | App 的識別碼 `com.samueljiang.TaskFlow` |
| `processArguments` | 啟動時帶 `-UITesting -ResetState` |
| `xcodeOrgId` / `xcodeSigningId` | 實體機才需要，用來簽 WebDriverAgent |
| `updatedWDABundleId` | 實體機上幫 WDA 換成可簽章的 bundle id |

`maxInstances: 1` 代表一次只跑一台裝置。iPhone 只有一塊螢幕，平行點擊會互相干擾。

模擬器預設讀 `Debug-iphonesimulator/TaskFlow.app`。設定 `TASKFLOW_REAL_DEVICE=1` 後，改讀 `Debug-iphoneos/TaskFlow.app`，並加上簽章相關 capabilities。

## 3. 讓 App 變得測得到

Appium 找元件，靠的是 iOS 的 accessibility tree，也就是 VoiceOver 看到的那棵樹。SwiftUI 畫面如果沒有穩定識別碼，測試只能靠「登入」這種顯示文字，文字一改測試就斷。

識別碼集中在 `TaskFlow/TaskFlow/Support/AccessibilityID.swift`：

```swift
static let username = "login.username"
static let password = "login.password"
static let submit = "login.submit"
```

畫面再把它掛上去：

```swift
TextField("帳號", text: $username)
    .accessibilityIdentifier(AccessibilityID.Login.username)
```

測試端用 `~login.username` 找它。`~` 是 WebdriverIO 對 accessibility id 的簡寫。

命名規則是 `畫面.元件`，例如：

- `login.submit`
- `tasks.add`
- `addTask.save`
- `tasks.row.<uuid>.toggle`

動態列表用任務 UUID，避免依賴「第 1 列」這種會因排序改變的位置：

```swift
static func title(_ id: UUID) -> String { "tasks.row.\(id.uuidString).title" }
static func toggle(_ id: UUID) -> String { "tasks.row.\(id.uuidString).toggle" }
```

識別碼要掛在真正要找的那個元件上。若把畫面級識別碼掛在會蓋掉子元件的容器上，子元件的 id 會消失。

## 4. 啟動參數：讓每次測試從同一狀態開始

自動化最怕上次登入還留著。這個範例用兩個 launch argument：

- `-ResetState`：清掉登入狀態和任務資料
- `-UITesting`：關掉動畫，並把密碼欄改成一般文字欄，避免系統跳出「要儲存密碼嗎？」

App 端在 `LaunchConfiguration.swift` 讀這些參數。測試端每次案例前重開 App：

```javascript
await driver.execute('mobile: terminateApp', { bundleId });
await driver.execute('mobile: launchApp', {
  bundleId,
  arguments: ['-UITesting', '-ResetState']
});
await waitForVisibleId('login.username');
```

`mobile: terminateApp`、`mobile: launchApp` 是 Appium 的 iOS 專用指令。看到 `driver.execute('mobile: ...')` 就是在呼叫這類擴充指令。

## 5. 怎麼找元件

這個專案用了三種定位方式。

**Accessibility id，最穩**

```javascript
await $('~login.submit')
await $$('~tasks.add')   // 可能找到多個
```

SwiftUI 的 toolbar 按鈕有時會同時出現 `Other` 和 `Button` 兩個同名節點。`appium-tests/test/helpers/app.js` 會優先選可見的 Button。

**iOS predicate，適合「名稱結尾 + 顯示文字」**

任務標題的 id 含 UUID，測試事先不知道 UUID，就用標題文字反查：

```javascript
const predicate = `-ios predicate string:name ENDSWITH ".title" AND label == "${title}"`;
const element = await $(predicate);
```

意思是：名稱以 `.title` 結尾，而且畫面上的文字等於這個任務名稱。

**Class chain，當備援**

```javascript
$(`-ios class chain:**/*[\`name == "${id}"\`]`)
```

日常優先用 accessibility id。Predicate 和 class chain 留給動態列表、系統對話框這類情況。

## 6. 一條測試在做什麼

登入成功這條：

```javascript
it('signs in with the demo account', async () => {
  await loginAsDemo();
  await expect(await byId('tasks.summary')).toHaveText('未完成 0 項 · 已完成 0 項');
  await expect(await byId('tasks.empty')).toBeExisting();
});
```

步驟是：

1. `beforeEach` 先 `resetApp()`，回到登入頁
2. 在 `login.username`、`login.password` 輸入 `demo` / `TaskFlow123`
3. 點 `login.submit`
4. 等到 `tasks.add` 出現
5. 斷言摘要是「未完成 0 項 · 已完成 0 項」

任務測試也是同一套路：先登入，再操作，再斷言。完成任務時，先用標題找到那一列，再從 `name` 取出 UUID，最後點該列的完成按鈕：

```javascript
const firstTitle = await findTaskTitle('更新文件');
const rowName = await firstTitle.getAttribute('name');
const taskId = rowName.replace('tasks.row.', '').replace('.title', '');
await clickId(`tasks.row.${taskId}.toggle`);
```

## 7. 為什麼測試裡一直在 wait

手機畫面不是瞬間完成的。點了登入，任務頁可能還在轉場。如果立刻找 `tasks.add`，常常找不到。

所以 helper 等到條件成立，而不是固定睡幾秒：

```javascript
await browser.waitUntil(
  async () => anyVisible(id),
  { timeout: 15000, timeoutMsg: `element (~${id}) still not visible after ${timeout}ms` }
);
```

原則：

- 找得到，不代表看得到。轉場中的元件可能存在但 `visible=false`
- 點擊前先等到可見
- 斷言前先等到目標畫面出現

`waitforTimeout: 15000` 是預設等待上限。單一測試的 Mocha timeout 是 180 秒，因為第一次啟動還要等 WebDriverAgent。

## 8. 這個範例實際遇過的狀況

**系統對話框會擋住整個 App**  
登入後 iOS 可能跳出「要儲存密碼嗎？」。這時 App 視窗會變成 `visible=false`，後面的 `tasks.add` 會找不到。處理方式有兩層：UI 測試時改用一般文字欄；若還是出現，就點「稍後再說」。

**同一個 accessibility id 可能對到兩個節點**  
SwiftUI toolbar 常見。解法是 `strictSelectors: false`，再優先選可見的 Button。

**實體機比模擬器多幾道準備**

1. App 和 WebDriverAgent 都要用 Apple Development 簽章
2. iPhone 要在「設定 → 一般 → VPN 與裝置管理」信任開發者
3. 開測前先讓 WebDriverAgent 處於未啟動狀態，避免舊 session 被新的 WDA 行程取代

**第一次跑會比較久**  
XCUITest driver 要先編譯 WebDriverAgent。之後同一台機器會快很多。

## 9. 建議練習順序

1. 跑 `./scripts/test.sh`，看 8 項測試怎麼過
2. 打開 `login.spec.js`，對照畫面上的 `login.username`、`login.submit`
3. 改一個斷言，例如把錯誤訊息改成錯的字，看測試如何失敗
4. 在 `tasks.spec.js` 加一條新測試：新增任務後，用 `tasks.filter.active` 確認它還在未完成列表
5. 用 Appium Inspector 連上模擬器，看 accessibility tree 裡的 `name` 是否等於你設的 `accessibilityIdentifier`

加測試時，最小骨架是：

```javascript
it('shows the new task in the active filter', async () => {
  await addTask({ title: '新任務' });
  await clickId('tasks.filter.active');
  await expect(await findTaskTitle('新任務')).toBeDisplayed();
});
```

開始寫測試時記住三件事：

- App 先給穩定的 `accessibilityIdentifier`
- 測試用 `~id` 找元件，並等待畫面就緒
- 每條案例都從 `resetApp()` 開始，避免互相污染

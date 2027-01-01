# TaskFlow：iOS App + Appium 自動化測試

這是一個 SwiftUI 任務管理 App，並附上 Appium XCUITest 自動化測試。可用 iOS 模擬器或實體 iPhone 執行。

開啟 App 後即可直接使用，不需要帳號或密碼。若要讓任務與 AI 連動，在設定頁選擇 Grok、Gemini、OpenAI 或 Claude，並貼上對應的 `XAI_API_KEY`、`GEMINI_API_KEY`、`OPENAI_API_KEY` 或 `ANTHROPIC_API_KEY`。

公開專案：[github.com/jyangchisyan/taskflow](https://github.com/jyangchisyan/taskflow)

本專案採用 [MIT License](LICENSE)。

## 做過的事

1. 做出 SwiftUI 任務 App `TaskFlow`，並用 Appium XCUITest 做自動化測試。
2. 在模擬器與實體 iPhone 跑過測試；實體機需完成簽章、開啟 Developer Mode，並信任開發者憑證。
3. 依這個範例寫了後面的 Appium 教學。
4. 把專案上傳成公開 GitHub repo `taskflow`。
5. 做了 App icon：紙飛機，並帶有任務飛出去的感覺。
6. 移除帳號密碼，開啟 App 後直接進入任務列表。
7. 串接 Grok API，讓任務列表、新增任務、任務詳情都能跟 Grok 連動。
8. Grok API 金鑰改存在本機 Keychain，不寫進 UserDefaults、程式碼或 Git。
9. 任務可設定到期日期與時間，列表與詳情會標明到期日。
10. Grok 助理改回傳 JSON；確認後可依回覆新增、修改、刪除任務列表。
11. 可把任務清單匯出成 Markdown，並複製或分享。
12. 任務列表可左滑刪除任務。
13. 任務列表可用排序圖示，依優先順序高低或到期日排列。
14. 新增任務時可填標籤，列表與詳情會顯示，詳情頁也可修改。
15. 任務列表往下滑時，「任務」標題固定在上方，不跟著清單移動。
16. 把目前版本安裝到實體 iPhone，並保留原本的任務與 Keychain 金鑰。
17. 任務列表可用標籤圖示，勾選要顯示的標籤任務。
18. 任務列表可右滑切換完成狀態：右滑一次標為已完成，再右滑一次回到未完成。
19. 新增 MIT License。
20. 新增 Google Gemini API。設定頁可選擇 Grok 或 Gemini，Gemini 金鑰另外存在 Keychain。「AI 服務」放在「資料」下方。
21. JSON 任務變更新增 `tags` 欄位，套用後可把標籤寫進新增或修改的任務。
22. 任務可新增子任務；詳情頁可勾選、刪除，列表會顯示完成進度。
23. JSON 任務變更新增 `subtasks` 欄位，套用後 AI 可新增、修改、完成或拿掉子任務。
24. 把含子任務與 JSON 子任務欄位的版本安裝到實體 iPhone，並保留原本的任務與 Keychain 金鑰。
25. 新增 OpenAI 與 Claude API。設定頁可選擇這兩個服務，金鑰另外存在 Keychain。
26. 任務與子任務可自由排列順序。排序選單可選「手動排序」，詳情頁可排列子任務。
27. 排序選單新增「自動排序」，會請目前選擇的 AI 依任務內容排出建議順序。
28. 把含自動排序的版本安裝到實體 iPhone，並保留原本的任務與 Keychain 金鑰。
29. 設定頁輸入 API 金鑰時，不再顯示鍵盤上的「完成」按鈕。
30. 把拿掉設定頁鍵盤「完成」按鈕的版本安裝到實體 iPhone，並保留原本的任務與 Keychain 金鑰。
31. OpenAI 金鑰測試改用 `mobile: scroll` 往下捲設定區塊，每次 `distance` 為 `0.35`。
32. 排序選單的「自動排序」改名為「AI自動排序」。
33. 把排序選單改為「AI自動排序」的版本安裝到實體 iPhone，並保留原本的任務與 Keychain 金鑰。
34. 任務詳情輸入標籤或子任務時，不再顯示鍵盤上的「完成」按鈕。
35. 把拿掉任務詳情鍵盤「完成」按鈕的版本安裝到實體 iPhone，並保留原本的任務與 Keychain 金鑰。

## 功能

- 啟動後直接進入任務列表；「任務」標題固定在摘要與篩選列上方，清單捲動時標題不跟著移動
- 新增、完成、篩選、排序、查看任務；列表可右滑切換完成狀態，左滑刪除，也可從詳情頁刪除
- 排序圖示可依最新建立、手動排序、AI自動排序、優先順序高到低、低到高，或到期日近到遠、遠到近排列；選擇會記住，重開 App 後仍使用上次的排序
- 手動排序時可拖曳任務調整順序；任務詳情可排列子任務。順序會保存，重開 App 後仍在
- AI自動排序會呼叫目前選擇的 AI，依急迫程度、優先順序、到期日與完成狀態排出建議順序；排出的順序會保存
- 新增任務時可設定到期日期與時間，列表與詳情會標明到期日
- 新增任務時可填標籤，多個標籤用頓號或逗號分隔；列表與詳情會顯示，詳情頁可再修改
- 任務詳情可新增子任務、勾選完成、刪除或排列順序；列表會顯示子任務進度
- 標籤圖示可勾選要顯示的標籤；勾選後只列出帶有那些標籤的任務，選擇會記住
- 設定頁的「AI 服務」在「資料」下方，可選擇 Grok、Gemini、OpenAI 或 Claude。助理、補完備註與拆解任務會使用目前選擇的服務
- 用助理依目前任務給建議；助理會讀到標籤與子任務。回覆使用 JSON，按「套用變更」後可新增、修改、刪除任務，並寫入標籤與子任務
- 新增任務時可用目前選擇的 AI 補完備註與優先順序
- 任務詳情頁可請目前選擇的 AI 拆解步驟，並把步驟加入該任務的子任務
- 在設定頁查看任務數量、把任務清單匯出成 Markdown、把 Grok、Gemini、OpenAI 與 Claude API 金鑰分別存進 Keychain，以及查看 App 資訊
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
TaskFlow/TaskFlow/Networking/GrokClient.swift
                                       Grok Responses API 與 JSON schema
TaskFlow/TaskFlow/Networking/GeminiClient.swift
                                       Gemini Interactions API 與 JSON schema
TaskFlow/TaskFlow/Networking/OpenAIClient.swift
                                       OpenAI Responses API 與 JSON schema
TaskFlow/TaskFlow/Networking/ClaudeClient.swift
                                       Claude Messages API 與 JSON schema
TaskFlow/TaskFlow/Networking/TaskAssistantSupport.swift
                                       各 AI 服務共用的提示與 JSON schema
TaskFlow/TaskFlow/Support/KeychainStore.swift
                                       Keychain 讀寫
TaskFlow/TaskFlow/Models/APIKeyStore.swift
                                       Grok、Gemini、OpenAI 與 Claude API 金鑰狀態
TaskFlow/TaskFlow/Models/AIProviderStore.swift
                                       目前選擇的 AI 服務
TaskFlow/TaskFlow/Views/GrokAssistantView.swift
                                       AI 助理與 JSON 任務變更
TaskFlow/TaskFlow/Support/TaskMarkdownExporter.swift
                                       任務清單轉成 Markdown
TaskFlow/TaskFlow/Views/ExportMarkdownView.swift
                                       Markdown 預覽、複製與分享
TaskFlow/TaskFlow/Models/TaskItem.swift
                                       任務、標籤與排序規則
TaskFlow/TaskFlow/Support/AccessibilityID.swift
                                       測試用識別碼
TaskFlow/TaskFlow/Support/LaunchConfiguration.swift
                                       -UITesting / -ResetState
TaskFlow/TaskFlow/Assets.xcassets/AppIcon.appiconset/
                                       App icon
appium-tests/wdio.conf.js              Appium capabilities 與測試設定
appium-tests/test/helpers/app.js       找元件、等待、新增任務
appium-tests/test/specs/launch.spec.js 啟動測試
appium-tests/test/specs/tasks.spec.js  任務流程測試
appium-tests/test/specs/grok.spec.js   Grok 畫面與 JSON 變更測試
appium-tests/test/specs/gemini.spec.js Gemini 金鑰與服務選擇測試
appium-tests/test/specs/openai.spec.js OpenAI 金鑰與服務選擇測試
appium-tests/test/specs/claude.spec.js Claude 金鑰與服務選擇測試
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

安裝並啟動到實體 iPhone（先查出 UDID：`xcrun xctrace list devices`）。覆蓋安裝會保留手機上既有的任務與 Keychain 金鑰：

```bash
export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
xcrun devicectl device install app --device <DEVICE_UDID> \
  build/Build/Products/Debug-iphoneos/TaskFlow.app
xcrun devicectl device process launch --device <DEVICE_UDID> \
  --terminate-existing com.samueljiang.TaskFlow
```

一般使用時不要帶 `-UITesting` 或 `-ResetState`。若手機鎖定，先解鎖再啟動。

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
4. 以 `-UITesting -ResetState` 啟動 App，並執行啟動、任務流程、Grok、Gemini、OpenAI 與 Claude 測試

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

第一次執行時，XCUITest driver 需要編譯 WebDriverAgent，可能會花幾分鐘。

## 串接 Grok API

1. 到 [console.x.ai](https://console.x.ai) 建立 API 金鑰
2. 打開 TaskFlow 設定頁，在「資料」下方的「AI 服務」選擇 Grok
3. 貼上 `XAI_API_KEY` 並儲存
4. 金鑰會存在本機 Keychain，不會寫進 UserDefaults、程式碼或 Git

模擬器裡的 App 不會自動讀到 Mac 終端機的環境變數。請在設定頁貼上金鑰。App 會呼叫 `https://api.grok.com/v1/responses`，模型為 `grok-4.7`，並要求結構化 JSON 回覆。

## 串接 Gemini API

1. 到 [Google AI Studio](https://aistudio.google.com/apikey) 建立 API 金鑰
2. 打開 TaskFlow 設定頁，在「資料」下方的「AI 服務」選擇 Gemini
3. 貼上 `GEMINI_API_KEY` 並儲存
4. 金鑰會存在本機 Keychain，帳號與 Grok 金鑰分開，不會寫進 UserDefaults、程式碼或 Git

模擬器裡的 App 不會自動讀到 Mac 終端機的環境變數。請在設定頁貼上金鑰。App 會呼叫 `https://generativelanguage.googleapis.com/v1beta/interactions`，模型為 `gemini-helium`，並要求結構化 JSON 回覆。請求使用 `x-goog-api-key`，並設定 `store: false`。

選擇 Gemini 後，任務列表的助理、新增任務的補完備註，以及任務詳情的拆解，都會改呼叫 Gemini。JSON 任務變更的格式與 Grok 相同。

## 串接 OpenAI API

1. 到 [OpenAI API keys](https://platform.openai.com/api-keys) 建立 API 金鑰
2. 打開 TaskFlow 設定頁，在「資料」下方的「AI 服務」選擇 OpenAI
3. 貼上 `OPENAI_API_KEY` 並儲存
4. 金鑰會存在本機 Keychain，帳號與其他服務的金鑰分開，不會寫進 UserDefaults、程式碼或 Git

模擬器裡的 App 不會自動讀到 Mac 終端機的環境變數。請在設定頁貼上金鑰。App 會呼叫 `https://api.openai.com/v1/responses`，模型為 `gpt-6.3-astra`，並要求結構化 JSON 回覆。請求使用 `Authorization: Bearer`，並設定 `store: false`。

選擇 OpenAI 後，任務列表的助理、新增任務的補完備註，以及任務詳情的拆解，都會改呼叫 OpenAI。JSON 任務變更的格式與 Grok 相同。

## 串接 Claude API

1. 到 [Claude Console](https://platform.claude.com) 建立 API 金鑰
2. 打開 TaskFlow 設定頁，在「資料」下方的「AI 服務」選擇 Claude
3. 貼上 `ANTHROPIC_API_KEY` 並儲存
4. 金鑰會存在本機 Keychain，帳號與其他服務的金鑰分開，不會寫進 UserDefaults、程式碼或 Git

模擬器裡的 App 不會自動讀到 Mac 終端機的環境變數。請在設定頁貼上金鑰。App 會呼叫 `https://api.anthropic.com/v1/messages`，模型為 `claude-opus-5-6`，並要求結構化 JSON 回覆。請求使用 `Authorization: Bearer` 與 `anthropic-version: 2026-10-21`。

選擇 Claude 後，任務列表的助理、新增任務的補完備註，以及任務詳情的拆解，都會改呼叫 Claude。JSON 任務變更的格式與 Grok 相同。

## 任務列表

「任務」是列表上方的固定標題。標籤與排序圖示和這個標題在同一列右側。往下滑時，只有任務清單移動，標題、摘要與篩選列留在原處。

列表列可向右滑，把未完成任務標為已完成；再向右滑一次會回到未完成。整列滑到底也會切換。列表列可向左滑，按「刪除」或整列滑到底即可刪除，不會再跳出確認。從詳情頁刪除仍會先確認。

## 排序

「任務」標題右側的上下箭頭會打開排序選單：

- 最新建立
- 手動排序
- AI自動排序
- 優先：高到低
- 優先：低到高
- 到期日：近到遠
- 到期日：遠到近

最新建立、優先順序與到期日排序只改變目前畫面的顯示順序。依到期日排序時，沒有到期日的任務排在後面。選擇「手動排序」後，可拖曳列表右側把手調整任務順序；按「完成」後仍維持這個順序。手動順序會保存，重開 App 後仍在。選擇「AI自動排序」後，會請設定頁目前選擇的 AI 讀取任務的優先順序、到期日、標籤、備註與子任務，排出建議順序。若尚未設定該服務的金鑰，列表會提示先到設定頁貼上金鑰。AI自動排序的結果會保存，重開 App 後仍在，不會在啟動時再次呼叫 AI。選擇會存在本機，重開 App 後仍使用上次的排序。

## 到期日

新增任務或打開詳情時，可開啟「設定到期日」。預設是明天 18:00。列表與詳情會顯示 `到期 M月d日 HH:mm`。未完成且已過期的任務，到期日會以紅字顯示。

## 標籤

新增任務或打開詳情時，可填標籤。多個標籤用頓號、逗號或半形逗號分隔，例如 `工作、重要`。空白與重複標籤會去掉。列表與詳情會顯示標籤，詳情頁修改後會直接儲存。

「任務」標題右側的標籤圖示會列出目前任務用到的標籤。勾選一個或多個標籤後，列表只顯示帶有其中任一標籤的任務；沒有標籤的任務會先隱藏。按「顯示全部標籤」可取消勾選。選擇會存在本機，重開 App 後仍使用上次的標籤篩選。

## 子任務

打開任務詳情後，可在「子任務」新增步驟。點圓圈可切換完成狀態，向左滑可刪除。有兩筆以上子任務時，可按「排列子任務」，再拖曳右側把手調整順序。列表會顯示 `子任務 已完成數/總數`。刪除主任務時，底下的子任務也會一起刪除。舊資料沒有子任務欄位時，仍可正常讀取。子任務順序會保存。

任務詳情的 AI 拆解會提出較小步驟。按「把拆解步驟加入子任務」後，這些步驟會成為該任務的子任務。

## Grok 助理與 JSON 任務變更

任務列表右上角的 sparkles 會打開目前選擇的 AI 助理。預設是 Grok。助理會讀目前任務，並只回傳 JSON：

```json
{
  "reply": "已新增一筆明天要做的事，並刪除已完成任務。",
  "actions": [
    {
      "type": "add",
      "id": "",
      "title": "整理會議紀錄",
      "notes": "補上決議與待辦",
      "priority": "medium",
      "dueAt": "2026-12-29T18:00:00+08:00",
      "isDone": false,
      "clearDueAt": false,
      "tags": ["工作"],
      "subtasks": [
        {"id": "", "title": "整理決議", "isDone": false}
      ]
    },
    {
      "type": "update",
      "id": "任務 UUID",
      "title": "回覆設計稿意見",
      "notes": "已由 Grok 修改",
      "priority": "high",
      "dueAt": "",
      "isDone": true,
      "clearDueAt": false,
      "tags": ["設計"],
      "subtasks": [
        {"id": "子任務 UUID", "title": "確認首頁", "isDone": true}
      ]
    },
    {
      "type": "delete",
      "id": "任務 UUID",
      "title": "預約牙醫",
      "notes": "",
      "priority": "low",
      "dueAt": "",
      "isDone": true,
      "clearDueAt": false,
      "tags": ["生活"],
      "subtasks": []
    }
  ]
}
```

欄位說明：

- `reply`：給使用者看的繁體中文說明
- `actions`：要套用的任務變更；若只是詢問或討論，這裡是空陣列
- `type`：只能是 `add`、`update` 或 `delete`
- `id`：`update` 與 `delete` 使用現有任務 UUID；`add` 用空字串
- `title`、`notes`、`priority`、`isDone`：新增或修改後的內容
- `dueAt`：ISO8601 到期時間；沒有到期日就用空字串
- `clearDueAt`：只有要清掉既有到期日時才是 `true`
- `tags`：字串陣列，例如 `["工作","重要"]`；沒有標籤就用空陣列。新增與修改會寫入這些標籤
- `subtasks`：子任務陣列。每筆有 `id`、`title`、`isDone`。新增子任務時 `id` 用空字串；修改既有子任務時填該子任務 UUID。沒有子任務就用空陣列。新增與修改會用這份清單取代該任務的子任務

助理畫面會列出「JSON 任務變更」。按下「套用變更」後，App 才會新增、修改或刪除任務。修改與刪除優先用任務 UUID 對應；若沒對到，才用完全相同的標題。

助理讀目前任務時會看到每筆任務的標籤與子任務，以及子任務 UUID。修改時若不改標籤或子任務，請把該任務目前的標籤填回 `tags`，並把目前的子任務填回 `subtasks`。

新增任務頁的補完備註按鈕，以及任務詳情的拆解按鈕，會顯示目前選擇的服務名稱。補完會更新備註與優先順序。拆解會提出較小步驟，確認後可加入該任務的子任務。拆解時也會帶上該任務的標籤與既有子任務。

UI 測試帶 `-UITesting` 時不會真的打 API。一般提問會得到略過 API 的回覆；若提問包含「更新任務列表」，測試模式會準備固定的 JSON 新增、修改、刪除動作，方便驗證套用流程。

## 匯出 Markdown

1. 打開設定頁
2. 在「資料」按「匯出 Markdown」
3. 預覽內容包含標題、完成狀態、優先順序、到期日、標籤、備註與子任務
4. 可按「複製」，或用分享按鈕把 `TaskFlow-tasks.md` 存到檔案、傳到其他 App

Markdown 會分成「進行中」與「已完成」兩段，例如：

```markdown
# TaskFlow 任務清單

匯出時間：2026年12月28日 19:21
未完成 1 項 · 已完成 0 項

## 進行中

- [ ] **匯出測試任務**
  - 優先順序：中
  - 到期：12月29日 18:00
  - 標籤：工作、文件
  - 備註：寫進 Markdown
  - 子任務：
    - [ ] 整理大綱

## 已完成

還沒有完成的任務。
```

## 測試涵蓋範圍

- 啟動後直接顯示任務列表
- 新增任務必填驗證
- 新增任務
- 新增任務時設定到期日，並在列表與詳情顯示
- 新增任務時填標籤，並在列表與詳情顯示
- 在任務詳情新增子任務，勾選完成後列表顯示進度
- 用標籤圖示勾選要顯示的標籤任務
- 完成任務與篩選
- 在任務列表右滑切換完成與未完成
- 從詳情頁刪除任務
- 在任務列表左滑刪除任務
- 用排序圖示依優先順序與到期日排列任務
- 手動排列任務順序，重開 App 後仍維持
- 在任務詳情排列子任務順序
- UI 測試模式下選擇 AI自動排序會略過 API，並套用測試排序
- 設定頁顯示任務數量
- 設定頁可把任務清單匯出成 Markdown
- 開啟 Grok 助理畫面
- UI 測試模式下送出提問會得到略過 API 的回覆
- UI 測試模式下可用 JSON 變更新增、修改、刪除任務，並寫入標籤與子任務
- 設定頁的 Grok API 金鑰存在 Keychain，重開 App 後仍在；若原本已有金鑰，測試不會覆寫或清除它
- 設定頁顯示 Gemini API 金鑰狀態
- 設定頁的 Gemini API 金鑰存在 Keychain，重開 App 後仍在；若原本已有金鑰，測試不會覆寫或清除它
- 選擇 Gemini 後，UI 測試模式會略過 Gemini API
- 設定頁顯示 OpenAI API 金鑰狀態
- 設定頁的 OpenAI API 金鑰存在 Keychain，重開 App 後仍在；若原本已有金鑰，測試不會覆寫或清除它。輸入金鑰時用 `mobile: scroll` 往下捲設定區塊，每次 `distance` 為 `0.35`
- 選擇 OpenAI 後，UI 測試模式會略過 OpenAI API
- 設定頁顯示 Claude API 金鑰狀態
- 設定頁的 Claude API 金鑰存在 Keychain，重開 App 後仍在；若原本已有金鑰，測試不會覆寫或清除它
- 選擇 Claude 後，UI 測試模式會略過 Claude API

## 常用指令

```bash
make build
make test
make doctor
```

`make doctor` 會檢查 XCUITest driver 的本機環境。

## 授權

本專案以 MIT License 授權，全文見 [LICENSE](LICENSE)。

---

# Appium 教學（依這個範例）

這一段用 TaskFlow 說明 Appium 怎麼操作 iOS App。讀完後應能看懂現有測試，並自己加一條新案例。

## 1. Appium 在做什麼

Appium 負責在 iPhone 上自動操作 TaskFlow：找按鈕、輸入文字、點擊、讀畫面文字，再由測試判斷結果對不對。

Appium 本身不直接畫 UI。它透過 **XCUITest driver** 跟 iOS 溝通。真正在手機上點擊的是 Apple 的 UI 測試框架；Appium 把它包成 WebDriver 指令。

```text
測試腳本 (launch.spec.js / tasks.spec.js / grok.spec.js / gemini.spec.js / openai.spec.js / claude.spec.js)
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

測試腳本說「點 `tasks.add`」，Appium 把這句話轉給 WebDriverAgent，WebDriverAgent 再去點畫面上那個按鈕。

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

Appium 找元件，靠的是 iOS 的 accessibility tree，也就是 VoiceOver 看到的那棵樹。SwiftUI 畫面如果沒有穩定識別碼，測試只能靠「新增任務」這種顯示文字，文字一改測試就斷。

識別碼集中在 `TaskFlow/TaskFlow/Support/AccessibilityID.swift`：

```swift
static let add = "tasks.add"
static let settings = "tasks.settings"
static let save = "addTask.save"
```

畫面再把它掛上去：

```swift
Button {
    isPresentingAdd = true
} label: {
    Image(systemName: "plus")
}
.accessibilityIdentifier(AccessibilityID.Tasks.add)
```

測試端用 `~tasks.add` 找它。`~` 是 WebdriverIO 對 accessibility id 的簡寫。

命名規則是 `畫面.元件`，例如：

- `tasks.add`
- `tasks.sort`
- `tasks.sort.manual`
- `tasks.sort.auto`
- `tasks.autoSortStatus`
- `tasks.autoSortError`
- `tasks.reorder`
- `tasks.reorderDone`
- `tasks.tagFilter`
- `addTask.save`
- `addTask.tags`
- `detail.tags`
- `detail.subtaskTitle`
- `detail.addSubtask`
- `detail.reorderSubtasks`
- `detail.subtask.<uuid>.toggle`
- `settings.taskCount`
- `settings.provider.grok`
- `settings.provider.gemini`
- `settings.provider.openai`
- `settings.provider.claude`
- `settings.keyStatus`
- `settings.geminiKeyStatus`
- `tasks.row.<uuid>.toggle`
- `tasks.row.<uuid>.swipeToggle`
- `tasks.row.<uuid>.delete`

動態列表用任務 UUID，避免依賴「第 1 列」這種會因排序改變的位置：

```swift
static func title(_ id: UUID) -> String { "tasks.row.\(id.uuidString).title" }
static func toggle(_ id: UUID) -> String { "tasks.row.\(id.uuidString).toggle" }
```

識別碼要掛在真正要找的那個元件上。若把畫面級識別碼掛在會蓋掉子元件的容器上，子元件的 id 會消失。

## 4. 啟動參數：讓每次測試從同一狀態開始

自動化最怕上次留下的任務還在。這個範例用兩個 launch argument：

- `-ResetState`：清掉任務資料、記住的排序、標籤篩選與 AI 服務選擇，不會刪除 Keychain 裡的 Grok、Gemini、OpenAI 或 Claude API 金鑰
- `-UITesting`：關掉動畫，讓畫面切換更穩定，並略過真正的 Grok、Gemini、OpenAI 與 Claude API 呼叫

App 端在 `LaunchConfiguration.swift` 讀這些參數。測試端每次案例前重開 App：

```javascript
await driver.execute('mobile: terminateApp', { bundleId });
await driver.execute('mobile: launchApp', {
  bundleId,
  arguments: ['-UITesting', '-ResetState']
});
await waitForVisibleId('tasks.add');
```

`mobile: terminateApp`、`mobile: launchApp` 是 Appium 的 iOS 專用指令。看到 `driver.execute('mobile: ...')` 就是在呼叫這類擴充指令。

## 5. 怎麼找元件

這個專案用了三種定位方式。

**Accessibility id，最穩**

```javascript
await $('~tasks.add')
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

啟動後直接進入任務列表這條：

```javascript
it('opens the task list on a fresh launch', async () => {
  await expect(await waitForVisibleId('tasks.add')).toBeDisplayed();
  await expect(await byId('tasks.summary')).toHaveText('未完成 0 項 · 已完成 0 項');
  await expect(await byId('tasks.empty')).toBeExisting();
});
```

步驟是：

1. `beforeEach` 先 `resetApp()`，回到空白任務列表
2. 等到 `tasks.add` 出現
3. 斷言摘要是「未完成 0 項 · 已完成 0 項」
4. 確認空狀態存在

任務測試也是同一套路：先重開 App，再操作，再斷言。完成任務時，先用標題找到那一列，再從 `name` 取出 UUID，最後點該列的完成按鈕：

```javascript
const firstTitle = await findTaskTitle('更新文件');
const rowName = await firstTitle.getAttribute('name');
const taskId = rowName.replace('tasks.row.', '').replace('.title', '');
await clickId(`tasks.row.${taskId}.toggle`);
```

## 7. 為什麼測試裡一直在 wait

手機畫面不是瞬間完成的。點了新增，表單可能還在轉場。如果立刻找 `addTask.title`，常常找不到。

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

**同一個 accessibility id 可能對到兩個節點**  
SwiftUI toolbar 常見。解法是 `strictSelectors: false`，再優先選可見的 Button。

**實體機比模擬器多幾道準備**

1. App 和 WebDriverAgent 都要用 Apple Development 簽章
2. iPhone 要在「設定 → 一般 → VPN 與裝置管理」信任開發者
3. 開測前先讓 WebDriverAgent 處於未啟動狀態，避免舊 session 被新的 WDA 行程取代

**第一次跑會比較久**  
XCUITest driver 要先編譯 WebDriverAgent。之後同一台機器會快很多。

**鍵盤可能擋住下方按鈕**  
新增任務頁加上標籤欄後，到期日開關、AI 補完按鈕，以及助理的「套用變更」，都可能被鍵盤擋住。測試會先捲到元件可見再點。iOS Switch 用整列點擊常常不會切換，測試改點右側開關。OpenAI 金鑰輸入改對設定區塊做 `mobile: scroll`，`direction` 為 `down`，`distance` 為 `0.35`。手勢起點避開金鑰欄與鍵盤，避免一次捲太遠把儲存按鈕捲出畫面。

**左滑刪除要先滑出按鈕**  
任務列的刪除按鈕平常不在畫面上。測試先對該列做 `mobile: swipe`，再點 `tasks.row.<uuid>.delete`。

**右滑切換完成狀態**  
測試對任務列做較長的向右拖曳，確認滑動本身會切換完成狀態。若只露出按鈕，再點 `tasks.row.<uuid>.swipeToggle`。

**排序選單用識別碼選項**  
排序按鈕是 `tasks.sort`。選項識別碼是 `tasks.sort.manual`、`tasks.sort.auto`、`tasks.sort.priorityHigh`、`tasks.sort.priorityLow`、`tasks.sort.dueSoon`、`tasks.sort.dueLate`。手動排序時，完成排列是 `tasks.reorderDone`。AI自動排序的狀態是 `tasks.autoSortStatus`，錯誤是 `tasks.autoSortError`。

**標籤篩選用勾選**  
標籤按鈕是 `tasks.tagFilter`。選項識別碼是 `tasks.tagFilter.<標籤>`，例如 `tasks.tagFilter.工作`。取消勾選用 `tasks.tagFilter.clear`。

**子任務在詳情頁操作**  
新增欄位是 `detail.subtaskTitle`，加入按鈕是 `detail.addSubtask`。勾選用 `detail.subtask.<uuid>.toggle`。排列子任務是 `detail.reorderSubtasks`。列表進度是 `tasks.row.<uuid>.subtasks`。任務詳情不再顯示鍵盤上方的「完成」按鈕；輸入子任務後，測試會按鍵盤上的 Done 鍵加入子任務並收起鍵盤。

**Grok、Gemini、OpenAI 與 Claude 測試預設不打真的 API**  
`wdio.conf.js` 會帶 `-UITesting`。要驗證真實回覆時，需重開 App 且不要帶 `-UITesting`、`-ResetState`，並使用 `noReset: true`，以免清掉 Keychain 金鑰。

## 9. 建議練習順序

1. 跑 `./scripts/test.sh`，看 31 項測試怎麼過
2. 打開 `launch.spec.js`，對照畫面上的 `tasks.add`、`tasks.summary`
3. 改一個斷言，例如把摘要文字改成錯的字，看測試如何失敗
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

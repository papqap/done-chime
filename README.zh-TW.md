# 🔔 done-chime

**每當 Claude Code 完成一輪,就播放提示音並彈出桌面通知——這樣你大可去忙別的,它一做完你立刻就知道。**

![platform](https://img.shields.io/badge/platform-Windows-0078D6)
![license](https://img.shields.io/badge/license-MIT-green)
![Claude Code plugin](https://img.shields.io/badge/Claude%20Code-plugin-8A2BE2)

**語言:** [English](./README.md) · [简体中文](./README.zh-CN.md) · **繁體中文**

<!-- 發佈前可在此加一段示範 GIF,例如 ![demo](docs/demo.gif) -->

---

## 為什麼要用它

你把一個長任務丟給 Claude Code,轉頭去開別的視窗,結果忘了它什麼時候做完。**done-chime** 掛在 Claude 的 **Stop** 事件上:Claude 一交還控制權,就播放提示音並彈出一個署名 *「Claude Code」* 的 Windows 通知。不必再死盯終端機——去做點別的,聲音會把你叫回來。

- 🔊 **一定聽得見**——直接播放 WAV,連全螢幕應用和遊戲都能穿透。
- 🪟 **原生 Windows 通知**——真正署名 *Claude Code* 的系統通知,會進通知中心。
- 🌐 **文案自動本地化**——通知文字跟隨系統語言:English、简体中文、繁體中文。
- 🎛️ **一條控制指令**——`/done-chime` 試聽、靜音、換音、改語言。
- 🪶 **零相依**——純 PowerShell + Windows 內建 API,不需要任何 Node 模組或外部播放器。

## 環境需求

- **Windows**(10 / 11),內建 **Windows PowerShell 5.1**(`powershell.exe`)。
- 支援外掛的 **Claude Code**。

> 僅限 Windows——提示音和通知都用 Windows 原生 API(WinRT 通知、`System.Media.SoundPlayer`)。

## 安裝

```text
/plugin marketplace add YOUR_GITHUB_USERNAME/done-chime
/plugin install done-chime@done-chime
```

然後重新啟動 Claude Code(或開新工作階段)。**Stop** 掛鉤會自動生效——隨便跑完一輪,就能聽到提示音、看到通知。

> 喜歡用選單?執行 `/plugin`,在 **Marketplaces** 分頁裡加入 `YOUR_GITHUB_USERNAME/done-chime`,再到 **Discover** 分頁裝上 **done-chime**。

## 用法 —— `/done-chime` 指令

| 指令 | 作用 |
| --- | --- |
| `/done-chime` 或 `/done-chime status` | 檢視目前狀態(是否靜音?用哪個音?哪種語言?) |
| `/done-chime test` | 立即試聽提示音 + 彈一次通知(忽略靜音) |
| `/done-chime off` | 暫時靜音(聲音**和**彈窗都停),不解除安裝 |
| `/done-chime on` | 恢復提示 |
| `/done-chime set <名稱.wav>` | 換成 `C:\Windows\Media\` 下的其他音(如 `notify.wav`) |
| `/done-chime lang <auto\|en\|cn\|tw>` | 強制通知語言,或用 `auto` 跟隨系統 |
| `/done-chime uninstall` | 清理署名登錄機碼 + 執行期狀態(再 `/plugin uninstall done-chime@done-chime`) |

## 運作原理

- 外掛註冊了一個 **Stop 掛鉤**(`hooks/hooks.json`),Claude 每輪結束時執行 `scripts/notify.ps1`。
- `notify.ps1` **先**彈通知,**再**播放(阻塞式)提示音。這個順序是刻意的:行程在 `ToastNotifier.Show()` 之後立刻結束,可能把還在非同步投遞中的通知截斷;而那 1~2 秒的音訊正好撐住行程,讓 Windows 把通知投遞完。
- 通知文字讀自 `assets/messages.json`,依系統介面語言挑 `en` / `zh-CN` / `zh-TW`(可用 `/done-chime lang` 覆寫)。
- 通知署名 *Claude Code*,靠的是註冊在 `HKCU\Software\Classes\AppUserModelId\Claude.Code` 的 AppUserModelId。

### 執行期狀態

會在執行時變動的狀態都放在 `%LOCALAPPDATA%\done-chime\`(一個使用者可寫目錄,這樣外掛安裝位置可保持唯讀安全):

| 檔案 | 含義 |
| --- | --- |
| `muted.flag` | 存在 ⇒ 已靜音 |
| `sound.wav` | 存在 ⇒ 用它取代內建提示音 |
| `lang` | `en` / `zh-CN` / `zh-TW` ⇒ 強制該語言(不存在 ⇒ 自動) |

## 須知

- **全螢幕勿擾:** 當全螢幕應用/遊戲在前景時,Windows 會自動抑制通知*橫幅*(通知仍會進通知中心)。但**聲音永遠會響**,因為它是直接播放 WAV、不走通知系統。想讓橫幅也穿透,把 Claude Code 加進 **專注輔助 / 高優先順序** 清單。
- **要用 `powershell.exe`,不要用 `pwsh`:** 這裡用到的 WinRT 通知投影面向 Windows PowerShell 5.1。

## 解除安裝

```text
/plugin uninstall done-chime@done-chime
```

可先用 `/done-chime uninstall` 清掉署名登錄機碼和執行期狀態。

## 授權

[MIT](./LICENSE)

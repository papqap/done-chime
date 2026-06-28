# 🔔 done-chime

**每当 Claude Code 完成一轮,就播放提示音并弹出桌面通知——这样你大可去忙别的,它一做完你立刻就知道。**

![platform](https://img.shields.io/badge/platform-Windows-0078D6)
![license](https://img.shields.io/badge/license-MIT-green)
![Claude Code plugin](https://img.shields.io/badge/Claude%20Code-plugin-8A2BE2)

**语言:** [English](./README.md) · **简体中文** · [繁體中文](./README.zh-TW.md)

<!-- 发布前可在此加一段演示 GIF,例如 ![demo](docs/demo.gif) -->

---

## 为什么要用它

你把一个长任务丢给 Claude Code,转头去开别的窗口,结果忘了它什么时候干完。**done-chime** 挂在 Claude 的 **Stop** 事件上:Claude 一交还控制权,就播放提示音并弹出一个署名 *"Claude Code"* 的 Windows 通知。不必再死盯终端——去干点别的,声音会把你叫回来。

- 🔊 **一定听得见**——直接播放 WAV,连全屏应用和游戏都能穿透。
- 🪟 **原生 Windows 通知**——真正署名 *Claude Code* 的系统通知,会进操作中心。
- 🌐 **文案自动本地化**——通知文字跟随系统语言:English、简体中文、繁體中文。
- 🎛️ **一条控制命令**——`/done-chime` 试听、静音、换音、改语言。
- 🪶 **零依赖**——纯 PowerShell + Windows 内置 API,不需要任何 Node 模块或外部播放器。

## 环境要求

- **Windows**(10 / 11),自带 **Windows PowerShell 5.1**(`powershell.exe`)。
- 支持插件的 **Claude Code**。

> 仅限 Windows——提示音和通知都用 Windows 原生 API(WinRT 通知、`System.Media.SoundPlayer`)。

## 安装

```text
/plugin marketplace add YOUR_GITHUB_USERNAME/done-chime
/plugin install done-chime@done-chime
```

然后重启 Claude Code(或开新会话)。**Stop** 钩子会自动生效——随便跑完一轮,就能听到提示音、看到通知。

> 喜欢用菜单?运行 `/plugin`,在 **Marketplaces** 标签里添加 `YOUR_GITHUB_USERNAME/done-chime`,再到 **Discover** 标签装上 **done-chime**。

## 用法 —— `/done-chime` 命令

| 命令 | 作用 |
| --- | --- |
| `/done-chime` 或 `/done-chime status` | 查看当前状态(是否静音?用哪个音?哪种语言?) |
| `/done-chime test` | 立即试听提示音 + 弹一次通知(忽略静音) |
| `/done-chime off` | 临时静音(声音**和**弹窗都停),不卸载插件 |
| `/done-chime on` | 恢复提示 |
| `/done-chime set <名字.wav>` | 换成 `C:\Windows\Media\` 下的其他音(如 `notify.wav`) |
| `/done-chime lang <auto\|en\|cn\|tw>` | 强制通知语言,或用 `auto` 跟随系统 |
| `/done-chime uninstall` | 清理署名注册表项 + 运行期状态(再 `/plugin uninstall done-chime@done-chime`) |

## 工作原理

- 插件注册了一个 **Stop 钩子**(`hooks/hooks.json`),Claude 每轮结束时运行 `scripts/notify.ps1`。
- `notify.ps1` **先**弹通知,**再**播放(阻塞式)提示音。这个顺序是刻意的:进程在 `ToastNotifier.Show()` 之后立刻退出,可能把还在异步投递中的通知掐掉;而那 1~2 秒的音频正好撑住进程,让 Windows 把通知投递完。
- 通知文字读自 `assets/messages.json`,根据系统界面语言挑 `en` / `zh-CN` / `zh-TW`(可用 `/done-chime lang` 覆盖)。
- 通知署名 *Claude Code*,靠的是注册在 `HKCU\Software\Classes\AppUserModelId\Claude.Code` 的 AppUserModelId。

### 运行期状态

会在运行时变化的状态都放在 `%LOCALAPPDATA%\done-chime\`(一个用户可写目录,这样插件安装位置可保持只读安全):

| 文件 | 含义 |
| --- | --- |
| `muted.flag` | 存在 ⇒ 已静音 |
| `sound.wav` | 存在 ⇒ 用它代替自带提示音 |
| `lang` | `en` / `zh-CN` / `zh-TW` ⇒ 强制该语言(不存在 ⇒ 自动) |

## 须知

- **全屏免打扰:** 当全屏应用/游戏在前台时,Windows 会自动压制通知*横幅*(通知仍会进操作中心)。但**声音永远会响**,因为它是直接播放 WAV、不走通知系统。想让横幅也穿透,把 Claude Code 加进 **专注助手 / 高优先级** 名单。
- **要用 `powershell.exe`,不要用 `pwsh`:** 这里用到的 WinRT 通知投影面向 Windows PowerShell 5.1。

## 卸载

```text
/plugin uninstall done-chime@done-chime
```

可先用 `/done-chime uninstall` 清掉署名注册表项和运行期状态。

## 许可证

[MIT](./LICENSE)
